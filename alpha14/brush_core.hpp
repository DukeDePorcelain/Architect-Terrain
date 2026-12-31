#pragma once
// Portable brush / history logic. No Windows API: tested on any host.
// Io must provide:
//   const Layout& layout() const;
//   bool snapshot(int key, View& out);   // key = sx*64+sy, checked live copy
//   bool put(int key, const View& v, size_t index, uint32_t expected, uint32_t value);
#include "snapshot.hpp"
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <map>
#include <functional>
#include <memory>
#include <vector>
namespace brush {
using Words=std::array<uint32_t,at::Words>;
constexpr uint32_t MaterialMask=0x000fffffu;   // same mask as confirmed Alpha13
constexpr int World=4096, Side=64, Grid=65;
constexpr int MinRadius=2, MaxRadius=16;
constexpr double MinStrength=.05, MaxStrength=1.0;
constexpr size_t HistoryLimit=256;
struct View { uintptr_t node=0; Node n{}; Words w{}; };
struct SectorHeights { float base=0,step=0; Words baseline{},expected{}; };
struct Edit { int key=0; uint32_t index=0, from=0, to=0; };
using Stroke=std::vector<Edit>;
enum class Status { Ok, Empty, Refused, Conflict, Failed, Locked, RefreshRefused };
struct Result {
 Status status=Status::Refused; const char* why="";
 unsigned vertices=0, words=0, clamped=0, purged=0;
 float min[3]{}, max[3]{};           // world bounds of changed vertices
 std::vector<int> sectors;
};
// A refresh callback returns false ONLY before any native invalidation was invoked.
using Refresh = std::function<bool(const Result&)>;
inline double falloff(double d,double radius){
 if(!(d<radius))return 0;
 const double t=1-d/radius;return t*t*(3-2*t);
}
inline double word_height(uint32_t w,const Node&n){return double(n.base)+(w>>20)*double(n.step);}

// Height is the top 12 bits; the rest is material data that others may change.
inline bool same_heights(const Words&a,const Words&b){
 for(size_t i=0;i<a.size();++i)if((a[i]^b[i])&~MaterialMask)return false;
 return true;
}

class Editor {
 using Tracked=SectorHeights;
 std::map<int,std::unique_ptr<Tracked>> tracked;
 std::vector<Stroke> undoStack,redoStack;
 unsigned purgedCount=0;
 bool lockedFlag=false;

 void purge(int key){
  for(auto*stack:{&undoStack,&redoStack}){
   for(auto&s:*stack){
    auto it=std::remove_if(s.begin(),s.end(),[&](const Edit&e){return e.key==key;});
    purgedCount+=unsigned(s.end()-it);s.erase(it,s.end());
   }
   stack->erase(std::remove_if(stack->begin(),stack->end(),[](const Stroke&s){return s.empty();}),stack->end());
  }
 }
public:
 void reset(){tracked.clear();undoStack.clear();redoStack.clear();purgedCount=0;lockedFlag=false;}
 bool locked()const{return lockedFlag;}
 bool sector_heights(int key,SectorHeights&out)const{auto it=tracked.find(key);if(it==tracked.end())return false;out=*it->second;return true;}
 size_t undo_depth()const{return undoStack.size();}
 size_t redo_depth()const{return redoStack.size();}

 // Checked sector read. An untouched sector must match the reference heights.
 // A sector we edited must hold exactly what we left there. If the game has
 // reloaded the original data, its history is dropped; anything else drops the
 // history and requires the reference check again. Nothing is ever written here.
 template<class Io> bool load(Io&io,int key,View&v){
  if(key<0||key>=Side*Side||!io.snapshot(key,v))return false;
  if(v.n.size!=Grid||v.n.lod!=0||!std::isfinite(v.n.base)||!std::isfinite(v.n.step)||v.n.step<=0||v.n.step>.2f)return false;
  auto it=tracked.find(key);
  if(it!=tracked.end()){
   Tracked&t=*it->second;const bool format=t.base==v.n.base&&t.step==v.n.step;
   if(format&&same_heights(v.w,t.expected)){t.expected=v.w;return true;}
   purge(key);
   if(format&&same_heights(v.w,t.baseline)){t.baseline=t.expected=v.w;return true;}
   tracked.erase(it);
  }
  return compare_node(v.n,io.layout(),key/Side,key%Side,v.w.data()).pass(v.n.step);
 }

private:
 using Views=std::map<int,std::unique_ptr<View>>;
 template<class Io> View* view(Io&io,Views&views,int key){
  auto it=views.find(key);if(it!=views.end())return it->second.get();
  auto v=std::make_unique<View>();if(!load(io,key,*v))return nullptr;
  return views.emplace(key,std::move(v)).first->second.get();
 }
 static void describe(const Stroke&s,const Views&views,Result&r){
  bool first=true;std::map<uint64_t,bool> unique;
  for(const auto&e:s){
   const Node&n=views.at(e.key)->n;
   const int x=(e.key/Side)*Side+int(e.index/Grid),y=(e.key%Side)*Side+int(e.index%Grid);
   unique[uint64_t(x)*(World+1)+y]=true;
   const float a=float(word_height(e.from,n)),b=float(word_height(e.to,n));
   const float lo[3]={float(x),float(y),std::min(a,b)},hi[3]={float(x),float(y),std::max(a,b)};
   for(int i=0;i<3;i++){if(first||lo[i]<r.min[i])r.min[i]=lo[i];if(first||hi[i]>r.max[i])r.max[i]=hi[i];}
   first=false;
  }
  r.words=unsigned(s.size());r.vertices=unsigned(unique.size());
  for(auto&p:views)r.sectors.push_back(p.first);
 }
 // All-or-nothing write of one stroke over already loaded sectors.
 template<class Io> Status commit(Io&io,Views&views,Stroke&s,const Result&r,const Refresh&refresh){
  for(auto&e:s){
   const uint32_t now=views.at(e.key)->w[e.index];
   if((now^e.from)&~MaterialMask)return Status::Conflict;
   e.from=now;e.to=(e.to&~MaterialMask)|(now&MaterialMask); // keep current material
  }
  for(auto&p:views)if(!tracked.count(p.first)){
   auto t=std::make_unique<Tracked>();t->base=p.second->n.base;t->step=p.second->n.step;
   t->baseline=t->expected=p.second->w;tracked.emplace(p.first,std::move(t));
  }
  size_t done=0;
  for(;done<s.size();++done){
   const Edit&e=s[done];View&v=*views.at(e.key);
   if(!io.put(e.key,v,e.index,e.from,e.to))break;
   v.w[e.index]=e.to;
  }
  Status result=Status::Ok;
  auto verified=[&](){
   for(auto&p:views){
    auto now=std::make_unique<View>(); const auto&v=*p.second;
    if(!io.snapshot(p.first,*now)||now->node!=v.node||!at::same_node(now->n,v.n)||now->w!=v.w)return false;
   }
   return true;
  };
  if(done!=s.size()){
   result=Status::Failed;
   // A failed store may have landed. Never restore through a replaced node.
   const Edit&f=s[done];auto now=std::make_unique<View>();auto&v=*views.at(f.key);
   if(!io.snapshot(f.key,*now)||now->node!=v.node||!at::same_node(now->n,v.n))result=Status::Locked;
   else if(now->w[f.index]==f.to){v.w[f.index]=f.to;++done;}
   else if(now->w[f.index]!=f.from)result=Status::Locked;
  }
  if(result!=Status::Locked&&!verified())result=Status::Locked;
  // No history is published before the native invocation returns. A refused
  // preflight has not run the native call, so restore all exact edited words.
  if(result==Status::Ok&&refresh&&!refresh(r))result=Status::RefreshRefused;
  if(result==Status::Failed||result==Status::RefreshRefused){
   while(done){
    const Edit&e=s[done-1];View&v=*views.at(e.key);
    if(!io.put(e.key,v,e.index,e.to,e.from)){result=Status::Locked;break;}
    v.w[e.index]=e.from;--done;
   }
   if(result!=Status::Locked&&!verified())result=Status::Locked;
  }
  if(result==Status::Locked){lockedFlag=true;return result;}
  if(result==Status::Ok)for(auto&p:views)tracked.at(p.first)->expected=p.second->w;
  return result;
 }

public:
 // delta > 0 raises, < 0 lowers. (cx,cy) is the centre vertex.
 template<class Io> Result stroke(Io&io,int cx,int cy,int radius,double delta,const Refresh&refresh={}){
  Result r;purgedCount=0;
  auto refuse=[&](Status s,const char*why){r.status=s;r.why=why;r.purged=purgedCount;return r;};
  if(lockedFlag)return refuse(Status::Locked,"editor locked");
  if(cx<0||cy<0||cx>World||cy>World||radius<MinRadius||radius>MaxRadius||
     !std::isfinite(delta)||std::abs(delta)<MinStrength-1e-9||std::abs(delta)>MaxStrength+1e-9)
   return refuse(Status::Refused,"bad brush");
  Views views;Stroke s;
  for(int x=std::max(0,cx-radius);x<=std::min(World,cx+radius);++x)
  for(int y=std::max(0,cy-radius);y<=std::min(World,cy+radius);++y){
   const double dh=delta*falloff(std::hypot(double(x-cx),double(y-cy)),radius);
   if(dh==0)continue;
   // Every sector that stores this vertex (1, 2 on an edge, 4 at a corner).
   const int ax=std::min(x/Side,Side-1),ay=std::min(y/Side,Side-1);
   const int bx=(x>0&&x<World&&x%Side==0)?ax-1:ax,by=(y>0&&y<World&&y%Side==0)?ay-1:ay;
   struct Copy{int key;uint32_t index;View*v;} c[4];int n=0;
   for(int sx=bx;sx<=ax;++sx)for(int sy=by;sy<=ay;++sy){
    const int key=sx*Side+sy;View*v=view(io,views,key);
    if(!v)return refuse(Status::Refused,"sector unavailable (not LOD0, flat or unverified)");
    c[n++]={key,uint32_t((x-sx*Side)*Grid+(y-sy*Side)),v};
   }
   double sum=0,blo=1e30,bhi=-1e30,lo=-1e30,hi=1e30,step=0;
   for(int i=0;i<n;i++){
    const Node&nd=c[i].v->n;const uint32_t w=c[i].v->w[c[i].index];
    sum+=word_height(w,nd);
    // Seam check uses original data, so leftovers of our own edits can heal.
    auto t=tracked.find(c[i].key);
    const double b=word_height(t==tracked.end()?w:t->second->baseline[c[i].index],nd);
    blo=std::min(blo,b);bhi=std::max(bhi,b);
    lo=std::max(lo,double(nd.base));hi=std::min(hi,nd.base+4095*double(nd.step));
    step=std::max(step,double(nd.step));
   }
   if(n>1&&bhi-blo>std::min(at::MaxVerifiedSeam,std::max(.055,2*step+.005))+1e-6)
    return refuse(Status::Refused,"sector seam too large");
   if(std::abs(dh)<step*.5)continue;              // below quantization
   if(lo>hi)return refuse(Status::Refused,"sector height ranges do not overlap");
   const double mean=sum/n;double target=mean+dh;
   if(target>hi+1e-6||target<lo-1e-6){
    ++r.clamped;target=dh>0?std::min(target,hi):std::max(target,lo);
    if(dh>0?target<=mean+step*.5:target>=mean-step*.5)continue;
   }
   for(int i=0;i<n;i++){
    const Node&nd=c[i].v->n;const uint32_t old=c[i].v->w[c[i].index];
    const long long code=std::clamp<long long>(std::llround((target-nd.base)/nd.step),0,4095);
    const uint32_t value=(uint32_t(code)<<20)|(old&MaterialMask);
    if(value!=old)s.push_back({c[i].key,c[i].index,old,value});
   }
  }
  // Loading may have found reloaded sectors: keep only sectors we will write.
  std::map<int,bool> used;for(auto&e:s)used[e.key]=true;
  for(auto it=views.begin();it!=views.end();)it=used.count(it->first)?std::next(it):views.erase(it);
  if(s.empty())return refuse(Status::Empty,r.clamped?"sector height limit reached":"nothing to change");
  describe(s,views,r);
  r.status=commit(io,views,s,r,refresh);r.purged=purgedCount;
  r.why=r.status==Status::Ok?"ok":r.status==Status::Conflict?"sector changed":r.status==Status::Failed?"write failed, restored":r.status==Status::RefreshRefused?"refresh preflight refused, heights restored":"write/verify failed";
  if(r.status==Status::Ok){
   redoStack.clear();undoStack.push_back(std::move(s));
   if(undoStack.size()>HistoryLimit)undoStack.erase(undoStack.begin());
  }
  return r;
 }

private:
 template<class Io> Result step_history(Io&io,std::vector<Stroke>&source,std::vector<Stroke>&target,bool reverse,const Refresh&refresh){
  Result r;purgedCount=0;
  auto done=[&](Status s,const char*why){r.status=s;r.why=why;r.purged=purgedCount;return r;};
  if(lockedFlag)return done(Status::Locked,"editor locked");
  Views views;
  // Loading can purge entries, so restart until the top stroke is stable.
  for(;;){
   if(source.empty())return done(Status::Empty,"history empty");
   views.clear();const unsigned before=purgedCount;bool available=true;
   std::vector<int> keys;for(auto&e:source.back())if(keys.empty()||keys.back()!=e.key)keys.push_back(e.key);
   for(int k:keys)if(!view(io,views,k)){available=false;break;}
   if(purgedCount!=before)continue;
   if(!available)return done(Status::Refused,"sector not loaded - move closer");
   break;
  }
  Stroke s=source.back();
  if(reverse){std::reverse(s.begin(),s.end());for(auto&e:s)std::swap(e.from,e.to);}
  describe(s,views,r);
  const Status status=commit(io,views,s,r,refresh);
  if(status==Status::Ok){target.push_back(std::move(source.back()));source.pop_back();}
  return done(status,status==Status::Ok?"ok":status==Status::Conflict?"sector changed":status==Status::Failed?"write failed, restored":status==Status::RefreshRefused?"refresh preflight refused, heights restored":"write/verify failed");
 }
public:
 template<class Io> Result undo(Io&io,const Refresh&refresh={}){return step_history(io,undoStack,redoStack,true,refresh);}
 template<class Io> Result redo(Io&io,const Refresh&refresh={}){return step_history(io,redoStack,undoStack,false,refresh);}

 // Used on the render thread right before mesh invalidation.
 template<class Io> bool still_expected(Io&io,const std::vector<int>&keys){
  auto v=std::make_unique<View>();
  for(int k:keys){auto it=tracked.find(k);if(it==tracked.end()||!io.snapshot(k,*v)||v->w!=it->second->expected)return false;}
  return true;
 }
};

// Terrain source for cursor raycast and ring over checked sector copies.
template<class Io> class Surface {
 Editor&ed;Io&io;std::map<int,std::unique_ptr<View>> views;
public:
 Surface(Editor&e,Io&i):ed(e),io(i){}
 int extent()const{return World;}
 ATStatus cell(int x,int y,at::Cell&c){
  if(x<0||y<0||x>=World||y>=World)return AT_OUTSIDE;
  const int key=(x/Side)*Side+y/Side;
  auto it=views.find(key);
  if(it==views.end()){
   if(views.size()>=at::MaxTouched)return AT_BUDGET;
   auto v=std::make_unique<View>();if(!ed.load(io,key,*v))v.reset();
   it=views.emplace(key,std::move(v)).first;
  }
  if(!it->second)return AT_UNVERIFIED;
  const View&v=*it->second;const size_t i=size_t(x%Side)*Grid+y%Side;
  c={word_height(v.w[i],v.n),word_height(v.w[i+Grid],v.n),word_height(v.w[i+1],v.n),word_height(v.w[i+Grid+1],v.n)};
  return AT_OK;
 }
};
}
