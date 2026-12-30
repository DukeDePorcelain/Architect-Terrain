#pragma once
#include <array>
#include <vector>
#include <cstdint>
#include <cmath>
#include <algorithm>
#include <utility>
namespace brush {
constexpr int Side=64,Grid=65,Words=Grid*Grid;
constexpr uint32_t MaterialMask=0xfffff;
using Image=std::array<uint32_t,Words>;
enum class Mode{Raise,Lower,Flatten,Smooth};
enum class Status{Ok,NoChange,Invalid,Edge,Overflow,Conflict,Empty};
struct Format{double base=0,step=.05;};
struct Params{Mode mode=Mode::Raise;double x=32,y=32,radius=3,strength=.5,level=0;};
struct Plan{Image before{},after{};unsigned changed=0;double minDelta=0,maxDelta=0;};
inline bool format(Format f){return std::isfinite(f.base)&&std::abs(f.base)<=10000&&std::isfinite(f.step)&&f.step>=.0001&&f.step<=.2;}
inline size_t index(int x,int y){return size_t(x)*Grid+y;}
inline double z(uint32_t w,Format f){return f.base+double(w>>20)*f.step;}
inline double falloff(double d,double r){double a=std::clamp(1-d/r,0.,1.);return a*a*(3-2*a);}
inline Status plan(Image const& src,Format f,Params p,Plan& out){
 if(!format(f)||!std::isfinite(p.x)||!std::isfinite(p.y)||!std::isfinite(p.radius)||!std::isfinite(p.strength)||
    !std::isfinite(p.level)||p.radius<1||p.radius>30||p.strength<=0||p.strength>2||
    unsigned(p.mode)>unsigned(Mode::Smooth))return Status::Invalid;
 // Interior only: no border vertices, including one sample for the smooth kernel.
 if(p.x-p.radius<1||p.y-p.radius<1||p.x+p.radius>63||p.y+p.radius>63)return Status::Edge;
 Plan q{};q.before=src;q.after=src;
 for(int x=1;x<64;++x)for(int y=1;y<64;++y){
  double d=std::hypot(x-p.x,y-p.y);if(d>=p.radius)continue;
  double h=z(src[index(x,y)],f),lim=p.strength*falloff(d,p.radius),delta=0;
  switch(p.mode){
  case Mode::Raise:delta=lim;break;
  case Mode::Lower:delta=-lim;break;
  case Mode::Flatten:delta=std::clamp(p.level-h,-lim,lim);break;
  case Mode::Smooth:{
   double mean=0;for(int a=-1;a<=1;++a)for(int b=-1;b<=1;++b)mean+=z(src[index(x+a,y+b)],f);
   delta=std::clamp(mean/9-h,-lim,lim);break;}
  }
  double code=(h+delta-f.base)/f.step;
  if(!std::isfinite(code)||code<-.0000001||code>4095.0000001)return Status::Overflow;
  auto n=uint32_t(std::llround(std::clamp(code,0.,4095.)));
  auto idx=index(x,y);q.after[idx]=(n<<20)|(src[idx]&MaterialMask);
  if(q.after[idx]!=src[idx]){
   double actual=(double(n)-double(src[idx]>>20))*f.step;
   if(!q.changed)q.minDelta=q.maxDelta=actual;
   else{q.minDelta=std::min(q.minDelta,actual);q.maxDelta=std::max(q.maxDelta,actual);}
   ++q.changed;
  }
 }
 if(!q.changed)return Status::NoChange;
 out=std::move(q);return Status::Ok;
}
struct Key{uint64_t generation=0;int sx=0,sy=0;Format f{};};
inline bool same(Key a,Key b){return a.generation&&a.generation==b.generation&&a.sx==b.sx&&a.sy==b.sy&&a.f.base==b.f.base&&a.f.step==b.f.step;}
inline bool valid_key(Key k){return k.generation&&k.sx>=0&&k.sx<64&&k.sy>=0&&k.sy<64&&format(k.f);}
inline bool valid_plan(Plan const&p){
 unsigned count=0;
 for(size_t i=0;i<Words;++i){
  if((p.before[i]&MaterialMask)!=(p.after[i]&MaterialMask))return false;
  if(p.before[i]!=p.after[i]){
   auto x=i/Grid,y=i%Grid;if(!x||!y||x==64||y==64)return false;++count;
  }
 }
 return count&&count==p.changed;
}
// Memory owned by the editor only; this API cannot accept an engine IO backend.
class Journal{
 static constexpr size_t Limit=16;
 std::vector<Plan> records;
 size_t cursor=0;
 Key key{};
public:
 explicit Journal(Key k):key(k){records.reserve(Limit+1);}
 size_t undo_count()const{return cursor;}
 size_t redo_count()const{return records.size()-cursor;}
 Status apply(Key k,Plan const&p,Image& image){
  if(!valid_key(key)||!same(key,k)||!valid_plan(p)||image!=p.before)return Status::Conflict;
  // reject divergent history even if caller constructs an otherwise valid plan
  if(cursor&&records[cursor-1].after!=image)return Status::Conflict;
  if(!cursor&&!records.empty()&&records[0].before!=image)return Status::Conflict;
  records.erase(records.begin()+cursor,records.end());
  records.push_back(p);++cursor;
  if(records.size()>Limit){records.erase(records.begin());--cursor;}
  image=p.after;return Status::Ok;
 }
 Status undo(Key k,Image& image){
  if(!same(key,k))return Status::Conflict;
  if(!cursor)return Status::Empty;
  auto const&p=records[cursor-1];if(image!=p.after)return Status::Conflict;
  image=p.before;--cursor;return Status::Ok;
 }
 Status redo(Key k,Image& image){
  if(!same(key,k))return Status::Conflict;
  if(cursor==records.size())return Status::Empty;
  auto const&p=records[cursor];if(image!=p.before)return Status::Conflict;
  image=p.after;++cursor;return Status::Ok;
 }
};
}
