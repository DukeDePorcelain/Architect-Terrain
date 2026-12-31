#pragma once
#include "brush_core.hpp"
#include "proc_sync.hpp"
#include <cstdio>
#include <cstdlib>
#include <random>
#include <set>
#define CHECK(x) do{if(!(x)){std::fprintf(stderr,"FAIL line %d: %s\n",__LINE__,#x);std::exit(1);}}while(0)
using namespace brush;
static double ref_height(int x,int y){ // bilinear between the real 16 m reference points
 auto at_ref=[](int wx,int wy){
  int fx=std::min(wx/file_side,file_width-1),fy=std::min(wy/file_side,file_width-1);
  return refs[fx*file_width+fy][((wx-fx*file_side)/ref_spacing)*5+(wy-fy*file_side)/ref_spacing]*double(file_quant);
 };
 int x0=x/16*16,y0=y/16*16,x1=std::min(x0+16,4096),y1=std::min(y0+16,4096);
 double u=(x-x0)/16.,v=(y-y0)/16.;
 return (1-u)*((1-v)*at_ref(x0,y0)+v*at_ref(x0,y1))+u*((1-v)*at_ref(x1,y0)+v*at_ref(x1,y1));
}
struct Mock {
 Layout l{};std::map<int,View> world;std::set<int> unavailable;
 int puts=0,failAt=-1,landAt=-1,dieAt=-1;float step=.05f;
 Mock(){l.shift=6;l.unit=l.inv=1;l.sectorMetres=64;}
 const Layout&layout()const{return l;}
 View&sector(int key){
  auto it=world.find(key);if(it!=world.end())return it->second;
  View&v=world[key];v.node=0x1000+key;v.n.size=65;v.n.step=step;
  const int sx=key/64,sy=key%64;double lo=1e9;
  for(int i=0;i<65;i++)for(int j=0;j<65;j++)lo=std::min(lo,ref_height(sx*64+i,sy*64+j));
  v.n.base=float(std::floor(lo)-(key%3));   // different base per sector
  for(int i=0;i<65;i++)for(int j=0;j<65;j++){
   auto code=std::llround((ref_height(sx*64+i,sy*64+j)-v.n.base)/step);CHECK(code>=0&&code<=4095);
   v.w[i*65+j]=(uint32_t(code)<<20)|uint32_t((i*977+j*13)&MaterialMask);
  }
  return v;
 }
 bool snapshot(int key,View&out){if(unavailable.count(key))return false;out=sector(key);return true;}
 bool put(int key,const View&,size_t i,uint32_t expected,uint32_t value){
  const int call=puts++;if(call==failAt||(dieAt>=0&&call>=dieAt))return false;
  View&v=sector(key);if(v.w[i]!=expected)return false;
  v.w[i]=value;return call!=landAt;
 }
 std::map<int,Words> dump()const{std::map<int,Words>d;for(auto&p:world)d[p.first]=p.second.w;return d;}
 double h(int key,int x,int y){View&v=sector(key);return word_height(v.w[(x-key/64*64)*65+(y-key%64*64)],v.n);}
};
static bool same_as(Mock&m,const std::map<int,Words>&d){for(auto&p:d)if(m.world.at(p.first).w!=p.second)return false;return true;}
// Every vertex stored in two sectors stays within one quantization step.
static void check_seams(Mock&m,int sx,int sy){
 for(int i=0;i<=64;i++){
  CHECK(std::abs(m.h(sx*64+sy,sx*64+64,sy*64+i)-m.h((sx+1)*64+sy,sx*64+64,sy*64+i))<=.0501);
  CHECK(std::abs(m.h(sx*64+sy,sx*64+i,sy*64+64)-m.h(sx*64+sy+1,sx*64+i,sy*64+64))<=.0501);
 }
}
static bool passes(int sx,int sy){Mock m;int k=sx*64+sy;Editor e;View v;return e.load(m,k,v);}
