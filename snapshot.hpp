#pragma once
#include "reader_core.hpp"
#include "height_core.hpp"
#include <vector>
#include <memory>
#include <cstring>
namespace at {
constexpr unsigned Sectors=64,Side=TerrainSectorSide,Grid=Side+1,Words=Grid*Grid,MaxTouched=32;
inline bool geometry(const Layout& l){
 return l.width==64&&l.shift==6&&l.units==4096&&l.sectorMetres==64&&l.worldExtent==4096&&l.unit==1&&l.inv==1;
}
inline bool same_node(const Node&a,const Node&b){return a.samples==b.samples&&a.base==b.base&&a.step==b.step&&a.size==b.size&&a.lod==b.lod&&a.sectorShift==b.sectorShift;}
struct Copy {int x=0,y=0;uintptr_t ptr=0;Node n{};std::array<uint32_t,Words> raw{};};
// Source implements current(Layout&), locate(Layout,int,int,uintptr_t&,Node&),
// copy(uintptr_t,uint32_t*,size_t). It never exposes a direct dereference to this class.
template<class Source> class Batch {
 Source& src;Layout start;std::vector<std::unique_ptr<Copy>> copies;
 bool invalid=false;
 ATStatus fetch(int x,int y,const Copy*&out){
  if(invalid)return AT_CHANGED;
  for(auto&c:copies)if(c->x==x&&c->y==y){out=c.get();return AT_OK;}
  if(x<0||y<0||x>=64||y>=64)return AT_OUTSIDE;
  if(copies.size()>=MaxTouched)return AT_BUDGET;
  Layout check{};if(!src.current(check)||!same(start,check)){invalid=true;return AT_CHANGED;}
  auto c=std::make_unique<Copy>();c->x=x;c->y=y;
  if(!src.locate(start,x,y,c->ptr,c->n))return AT_NOT_READY;
  if(c->n.lod!=0)return AT_UNSUPPORTED;
  for(auto&other:copies)if(other->ptr==c->ptr||other->n.samples==c->n.samples)return AT_UNVERIFIED;
  if(!node_shape(c->n,start)||c->n.size!=Grid||c->n.step>.2f||!src.copy(c->n.samples,c->raw.data(),Words))return AT_UNVERIFIED;
  auto q=compare_node(c->n,start,x,y,c->raw.data());
  // Require a substantial shape match. Flat/unmatched sectors intentionally unavailable.
  if(!q.pass(c->n.step))return AT_UNVERIFIED;
  uintptr_t p=0;Node n{};if(!src.locate(start,x,y,p,n)||p!=c->ptr||!same_node(c->n,n)){invalid=true;return AT_CHANGED;}
  out=c.get();copies.push_back(std::move(c));return AT_OK;
 }
 ATStatus vertex(int wx,int wy,int ownerX,int ownerY,double&out){
   const Copy* main=nullptr;auto s=fetch(ownerX,ownerY,main);if(s!=AT_OK)return s;
   auto decode=[&](const Copy*c,float&h){int x=wx-c->x*64,y=wy-c->y*64;return x>=0&&x<=64&&y>=0&&y<=64&&decode_height(c->raw[size_t(x)*65+y],c->n.base,c->n.step,h);};
   float z=0;if(!decode(main,z))return AT_UNVERIFIED;
   int ax=std::min(wx/64,63),ay=std::min(wy/64,63);
   int bx=(wx>0&&wx<4096&&wx%64==0)?ax-1:ax,by=(wy>0&&wy<4096&&wy%64==0)?ay-1:ay;
   // At a four-sector junction validate all six pairs, not only the owner.
   float heights[4]{z},steps[4]{main->n.step};unsigned count=1;
   for(int x=bx;x<=ax;++x)for(int y=by;y<=ay;++y){
     if(x==ownerX&&y==ownerY)continue;
     const Copy*c=nullptr;s=fetch(x,y,c);if(s!=AT_OK)return s;
     float other=0;if(!decode(c,other))return AT_UNVERIFIED;
     for(unsigned i=0;i<count;++i){
       double tol=std::min(MaxVerifiedSeam,std::max(.055,double(steps[i])+c->n.step+.005));
       if(std::abs(double(heights[i])-other)>tol)return AT_SEAM;
     }
     heights[count]=other;steps[count]=c->n.step;++count;
   }
   out=z;return AT_OK;
 }
public:
 Batch(Source&s,Layout l):src(s),start(l){}
 int extent()const{return 4096;}
 ATStatus cell(int x,int y,Cell&c){
  if(x<0||y<0||x>=4096||y>=4096)return AT_OUTSIDE;
  int sx=x/64,sy=y/64;ATStatus s;
  if((s=vertex(x,y,sx,sy,c.z00))!=AT_OK)return s;
  if((s=vertex(x+1,y,sx,sy,c.z10))!=AT_OK)return s;
  if((s=vertex(x,y+1,sx,sy,c.z01))!=AT_OK)return s;
  return vertex(x+1,y+1,sx,sy,c.z11);
 }
 ATStatus verify_sector(int x,int y){const Copy*c=nullptr;return fetch(x,y,c);}
 unsigned unique()const{
   unsigned n=0;for(size_t i=0;i<copies.size();++i){bool u=true;for(size_t j=0;j<i;++j)if(copies[i]->ptr==copies[j]->ptr||copies[i]->n.samples==copies[j]->n.samples){u=false;break;}if(u)++n;}return n;
 }
 ATStatus finish(){
   Layout check{};if(invalid||!src.current(check)||!same(start,check))return AT_CHANGED;
   std::array<uint32_t,Words> second{};
   for(auto&c:copies){
     uintptr_t p=0,p2=0;Node n{},n2{};
     if(!src.locate(start,c->x,c->y,p,n)||p!=c->ptr||!same_node(n,c->n)||
        !src.copy(n.samples,second.data(),Words)||memcmp(second.data(),c->raw.data(),Words*4)||
        !src.locate(start,c->x,c->y,p2,n2)||p2!=p||!same_node(n,n2))return AT_CHANGED;
   }
   return src.current(check)&&same(start,check)?AT_OK:AT_CHANGED;
 }
};
}
