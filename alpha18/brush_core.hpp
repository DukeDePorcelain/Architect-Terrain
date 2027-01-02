#pragma once
// Portable brush / history logic. No Windows API: tested on any host.
// Io must provide:
//   const Layout& layout() const;
//   bool snapshot(int key, View& out);   // key = sx*64+sy, checked live copy
//   bool put(int key, const View& v, size_t index, uint32_t expected, uint32_t value);
#include "snapshot.hpp"
#include "brush_tools.hpp"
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
constexpr size_t HistoryLimit=256,HistorySegmentLimit=4096;
struct View { uintptr_t node=0; Node n{}; Words w{}; };
struct SectorHeights { float base=0,step=0; Words baseline{},expected{}; };
struct Edit { int key=0; uint32_t index=0, from=0, to=0; };
using Stroke=std::vector<Edit>;
// A second restore tile is allowed only for a compact, interior same-sector
// pair. Never bridge a sector seam, a missing tile or distant terrain.
// The original 8m replay remains the default for Undo/session rollback.
inline bool compact_replay_pair(const Stroke&patch){
 if(patch.empty()||patch.size()>128)return false;
 const int key=patch.front().key;
 if(key<0||key>=Side*Side)return false;
 int minx=8,miny=8,maxx=-1,maxy=-1;
 for(const auto&e:patch){
  if(e.key!=key||e.index>=at::Words)return false;
  const int x=int(e.index/Grid),y=int(e.index%Grid);
  if(x<=0||x>=64||y<=0||y>=64)return false;
  minx=std::min(minx,x/8);maxx=std::max(maxx,x/8);
  miny=std::min(miny,y/8);maxy=std::max(maxy,y/8);
 }
 return maxx-minx+maxy-miny==1;
}
enum class Status { Ok, Empty, Refused, Conflict, Failed, Locked, RefreshRefused };
struct Result {
 Status status=Status::Refused; const char* why="";
 unsigned vertices=0, words=0, clamped=0, purged=0;
 float min[3]{}, max[3]{};           // world bounds of changed vertices
 std::vector<int> sectors;
};
// A refresh callback returns false ONLY before any native invalidation was invoked.
using Refresh = std::function<bool(const Result&)>;
using ViewGuard = std::function<bool(int,const View&)>;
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
 struct History : Stroke { unsigned group=0; History(Stroke&& p,unsigned g):Stroke(std::move(p)),group(g){} };
 std::vector<History> undoStack,redoStack;
 unsigned group=0,serial=0;bool lostHistory=false;
 unsigned purgedCount=0;
 bool lockedFlag=false;
 ViewGuard editGuard{};

 void purge(int key){
  // Persistence must never leave half a cross-seam history transaction.
  if(editGuard){
   bool hit=false;for(auto*stack:{&undoStack,&redoStack})for(auto&s:*stack)for(auto&e:s)if(e.key==key)hit=true;
   if(hit){lostHistory=true;for(auto*stack:{&undoStack,&redoStack}){for(auto&s:*stack)purgedCount+=unsigned(s.size());stack->clear();}}
   return;
  }
  for(auto*stack:{&undoStack,&redoStack}){
   for(auto&s:*stack){
    auto it=std::remove_if(s.begin(),s.end(),[&](const Edit&e){return e.key==key;});
    if(it!=s.end())lostHistory=true;purgedCount+=unsigned(s.end()-it);s.erase(it,s.end());
   }
   stack->erase(std::remove_if(stack->begin(),stack->end(),[](const History&s){return s.empty();}),stack->end());
  }
 }
public:
 void clear_history(){undoStack.clear();redoStack.clear();purgedCount=0;group=serial=0;lostHistory=false;}
 void reset(){tracked.clear();clear_history();lockedFlag=false;}
 void begin_stroke(){if(!group)group=++serial;}
 void end_stroke(){group=0;}
 bool history_complete()const{return !lostHistory;}
 unsigned undo_group()const{return undoStack.empty()?0:undoStack.back().group;}
 unsigned redo_group()const{return redoStack.empty()?0:redoStack.back().group;}
 bool locked()const{return lockedFlag;}
 void set_edit_guard(ViewGuard g){editGuard=std::move(g);}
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
   if(format&&same_heights(v.w,t.baseline)){
    // Persistent profiles verify and replay the original sector before any edit.
    // Keep the action IDs across ordinary streaming, not an external height conflict.
    if(!editGuard)purge(key);t.baseline=t.expected=v.w;return true;
   }
   purge(key);
   tracked.erase(it);
  }
  return compare_node(v.n,io.layout(),key/Side,key%Side,v.w.data()).pass(v.n.step);
 }

private:
 using Views=std::map<int,std::unique_ptr<View>>;
 template<class Io> View* view(Io&io,Views&views,int key,bool replay=false){
  auto it=views.find(key);if(it!=views.end())return it->second.get();
  auto v=std::make_unique<View>();if(!load(io,key,*v)||(!replay&&editGuard&&!editGuard(key,*v)))return nullptr;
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

 // The same checked vertex copies drive all modes. Smooth reads the
 // immutable pre-stroke neighbourhood; no writes are issued while planning.
 struct VertexCopy {int key=0;uint32_t index=0;View*v=nullptr;};
 struct Vertex {
  std::array<VertexCopy,4> copies{};unsigned n=0;
  double mean=0,lo=-1e30,hi=1e30,step=0;
 };
 template<class Io> const char* vertex(Io&io,Views&views,int x,int y,Vertex&out,bool replay=false){
  if(x<0||y<0||x>World||y>World)return "vertex outside world";
  out={};
  const int ax=std::min(x/Side,Side-1),ay=std::min(y/Side,Side-1);
  const int bx=(x>0&&x<World&&x%Side==0)?ax-1:ax,by=(y>0&&y<World&&y%Side==0)?ay-1:ay;
  double sum=0,blo=1e30,bhi=-1e30;
  for(int sx=bx;sx<=ax;++sx)for(int sy=by;sy<=ay;++sy){
   const int key=sx*Side+sy;View*v=view(io,views,key,replay);
   if(!v)return "sector unavailable or saved terrain not restored";
   const uint32_t index=uint32_t((x-sx*Side)*Grid+(y-sy*Side));
   out.copies[out.n++]={key,index,v};
   const Node&nd=v->n;const uint32_t w=v->w[index];
   sum+=word_height(w,nd);
   auto t=tracked.find(key);
   const double original=word_height(t==tracked.end()?w:t->second->baseline[index],nd);
   blo=std::min(blo,original);bhi=std::max(bhi,original);
   out.lo=std::max(out.lo,double(nd.base));out.hi=std::min(out.hi,nd.base+4095*double(nd.step));
   out.step=std::max(out.step,double(nd.step));
  }
  if(out.n>1&&bhi-blo>std::min(at::MaxVerifiedSeam,std::max(.055,2*out.step+.005))+1e-6)return "sector seam too large";
  out.mean=sum/out.n;
  return nullptr;
 }
 template<class Io> const char* smooth_target(Io&io,Views&views,int x,int y,double center,double&target){
  // Separable 1-2-1 Gaussian kernel on a 3x3 neighbourhood (sum=16).
  // At world bounds clamp sample coordinates, never read beyond the world.
  double sum=4*center;
  for(int dx=-1;dx<=1;dx++)for(int dy=-1;dy<=1;dy++){
   if(!dx&&!dy)continue;
   Vertex v{};
   if(const char*why=vertex(io,views,std::clamp(x+dx,0,World),std::clamp(y+dy,0,World),v))return why;
   sum+=(dx==0||dy==0?2.:1.)*v.mean;
  }
  target=sum/16.;return nullptr;
 }
public:
 // Compatibility entry point: identical signed Raise/Lower to Rev4.
 template<class Io> Result stroke(Io&io,int cx,int cy,int radius,double delta,const Refresh&refresh={}){
  return apply(io,cx,cy,radius,Tool{delta>0?Mode::Raise:Mode::Lower,std::abs(delta),{},{}},refresh);
 }
 template<class Io> Result apply(Io&io,int cx,int cy,int radius,const Tool&tool,const Refresh&refresh={}){
  Result r;purgedCount=0;
  auto refuse=[&](Status s,const char*why){r.status=s;r.why=why;r.purged=purgedCount;return r;};
  if(lockedFlag)return refuse(Status::Locked,"editor locked");
  if(group&&undoStack.size()>=HistorySegmentLimit&&undoStack.front().group==group)return refuse(Status::Refused,"long stroke limit - release mouse");
  if(cx<0||cy<0||cx>World||cy>World||radius<MinRadius||radius>MaxRadius||
     !valid_mode(tool.mode)||!std::isfinite(tool.strength)||tool.strength<MinStrength-1e-9||tool.strength>MaxStrength+1e-9)
   return refuse(Status::Refused,"bad brush");
  if(tool.mode==Mode::Flatten&&(!tool.level||!valid_height(*tool.level)))return refuse(Status::Refused,"pick a valid level first (F5)");
  if(tool.mode==Mode::Slope&&!tool.ramp.ready())return refuse(Status::Refused,"pick valid slope A and B first (F4)");
  Views views;Stroke s;
  for(int x=std::max(0,cx-radius);x<=std::min(World,cx+radius);++x)
  for(int y=std::max(0,cy-radius);y<=std::min(World,cy+radius);++y){
   const double d=std::hypot(double(x-cx),double(y-cy));
   const double weight=(tool.mode==Mode::Flatten||tool.mode==Mode::Slope)?platform_weight(d,radius):falloff(d,radius);
   if(weight==0)continue;
   Vertex v{};
   if(const char*why=vertex(io,views,x,y,v))return refuse(Status::Refused,why);
   if(tool.mode==Mode::Reset){
    // Exact original code (not a quantized mean); keep live materials.
    // Every duplicate vertex is restored in the same transaction.
    for(unsigned i=0;i<v.n;i++){
     const auto&c=v.copies[i];const auto it=tracked.find(c.key);const uint32_t old=c.v->w[c.index];
     if(it==tracked.end())continue;
     const uint32_t value=(it->second->baseline[c.index]&~MaterialMask)|(old&MaterialMask);
     if(value!=old)s.push_back({c.key,c.index,old,value});
    }
    continue;
   }
   double target=v.mean,dh=0;
   switch(tool.mode){
   case Mode::Raise: dh=tool.strength*weight;break;
   case Mode::Lower: dh=-tool.strength*weight;break;
   case Mode::Flatten: target=*tool.level;dh=toward(v.mean,target,tool.strength,weight);break;
   case Mode::Slope: target=tool.ramp.height(x,y);dh=toward(v.mean,target,tool.strength,weight);break;
   case Mode::Reset:break; // handled above
   case Mode::Smooth:
    if(const char*why=smooth_target(io,views,x,y,v.mean,target))return refuse(Status::Refused,why);
    dh=toward(v.mean,target,tool.strength,weight);break;
   }
   if(!std::isfinite(dh))return refuse(Status::Refused,"invalid target height");
   if(std::abs(dh)<v.step*.5)continue;
   if(v.lo>v.hi)return refuse(Status::Refused,"sector height ranges do not overlap");
   target=v.mean+dh;
   if(target>v.hi+1e-6||target<v.lo-1e-6){
    ++r.clamped;target=dh>0?std::min(target,v.hi):std::max(target,v.lo);
    if(dh>0?target<=v.mean+v.step*.5:target>=v.mean-v.step*.5)continue;
   }
   for(unsigned i=0;i<v.n;i++){
    const auto&c=v.copies[i];const Node&nd=c.v->n;const uint32_t old=c.v->w[c.index];
    const long long code=std::clamp<long long>(std::llround((target-nd.base)/nd.step),0,4095);
    const uint32_t value=(uint32_t(code)<<20)|(old&MaterialMask);
    if(value!=old)s.push_back({c.key,c.index,old,value});
   }
  }
  // Smoothing includes read-only halo sectors. Certify the same immutable
  // neighbourhood before the first write, even if a halo won't be edited.
  // Raise/Lower retain their original Rev4 path.
  if(tool.mode==Mode::Smooth&&!s.empty()){
   auto now=std::make_unique<View>();
   for(auto&kv:views)if(!io.snapshot(kv.first,*now)||now->node!=kv.second->node||
    !at::same_node(now->n,kv.second->n)||now->w!=kv.second->w)
    return refuse(Status::Conflict,"smooth neighbourhood changed");
  }
  // Loading may have found reloaded sectors: keep only sectors we will write.
  std::map<int,bool> used;for(auto&e:s)used[e.key]=true;
  for(auto it=views.begin();it!=views.end();)it=used.count(it->first)?std::next(it):views.erase(it);
  if(s.empty())return refuse(Status::Empty,r.clamped?"sector height limit reached":"nothing to change");
  describe(s,views,r);
  r.status=commit(io,views,s,r,refresh);r.purged=purgedCount;
  r.why=r.status==Status::Ok?"ok":r.status==Status::Conflict?"sector changed":r.status==Status::Failed?"write failed, restored":r.status==Status::RefreshRefused?"refresh preflight refused, heights restored":"write/verify failed";
  if(r.status==Status::Ok){
   redoStack.clear();undoStack.emplace_back(std::move(s),group?group:++serial);
   size_t groups=0;unsigned last=0;
   for(auto&entry:undoStack)if(entry.group!=last){last=entry.group;++groups;}
   while(groups>HistoryLimit||undoStack.size()>HistorySegmentLimit){
    lostHistory=true;auto first=undoStack.front().group;
    auto stop=std::find_if(undoStack.begin(),undoStack.end(),[&](const History&e){return e.group!=first;});
    undoStack.erase(undoStack.begin(),stop);--groups;
   }
  }
  return r;
 }

public:
 // Absolute replay: input comes from a validated profile tile, not a delta.
 // The validator checks the complete original sector fingerprint and codes.
 // All shared copies (including untouched neighbours) are checked before
 // writes; unchanged copies are never spuriously added to the write set.
 template<class Io> Result replay(Io&io,const Stroke&requested,const ViewGuard&verify,const Refresh&refresh={},bool allowPair=false){
  Result r;purgedCount=0;
  auto finish=[&](Status status,const char*why){r.status=status;r.why=why;r.purged=purgedCount;return r;};
  if(lockedFlag)return finish(Status::Locked,"editor locked");
  if(!verify||requested.empty()||requested.size()>400)return finish(Status::Refused,"invalid replay tile");
  const bool pair=allowPair&&compact_replay_pair(requested);
  Views views;Stroke s;std::map<std::pair<int,uint32_t>,Edit> desired;
  std::map<std::pair<int,int>,bool> coordinates;
  int tileX=-1,tileY=-1;
  for(const auto&e:requested){
   if(e.key<0||e.key>=Side*Side||e.index>=at::Words||(e.from&MaterialMask)||(e.to&MaterialMask)||e.from==e.to)
    return finish(Status::Refused,"invalid saved vertex");
   if(!desired.emplace(std::make_pair(e.key,e.index),e).second)return finish(Status::Refused,"duplicate saved vertex");
   const int x=(e.key/Side)*Side+int(e.index/Grid),y=(e.key%Side)*Side+int(e.index%Grid);
   if(tileX<0){tileX=x/8;tileY=y/8;}
   if(!pair&&(x/8!=tileX||y/8!=tileY))return finish(Status::Refused,"replay tile spans too far");
   coordinates[{x,y}]=true;
  }
  std::map<int,bool> checked;
  for(auto&kv:coordinates){
   Vertex v{};const int x=kv.first.first,y=kv.first.second;
   if(const char*why=vertex(io,views,x,y,v,true))return finish(Status::Refused,why);
   double lo=1e30,hi=-1e30;
   for(unsigned i=0;i<v.n;i++){
    const auto&c=v.copies[i];const auto&nd=c.v->n;
    if(!checked.count(c.key)){if(!verify(c.key,*c.v))return finish(Status::Conflict,"saved sector fingerprint or height mismatch");checked[c.key]=true;}
    const uint32_t old=c.v->w[c.index];uint32_t value=old;
    const auto it=desired.find({c.key,c.index});
    if(it!=desired.end()){
     const auto&e=it->second;const auto code=old&~MaterialMask;
     if(code!=e.from&&code!=e.to)return finish(Status::Conflict,"saved code mismatch");
     value=e.to|(old&MaterialMask);
     if(value!=old)s.push_back({c.key,c.index,old,value});
    }
    const double h=word_height(value,nd);lo=std::min(lo,h);hi=std::max(hi,h);
   }
   if(v.n>1&&hi-lo>std::min(at::MaxVerifiedSeam,std::max(.055,2*v.step+.005))+1e-6)
    return finish(Status::Conflict,"saved seam mismatch");
  }
  if(s.empty())return finish(Status::Empty,"already restored");
  // Verify ALL read-only neighbours as well, then retain only changed ones.
  auto now=std::make_unique<View>();
  for(auto&kv:views)if(!io.snapshot(kv.first,*now)||now->node!=kv.second->node||
    !at::same_node(now->n,kv.second->n)||now->w!=kv.second->w)
   return finish(Status::Conflict,"replay neighbourhood changed");
  std::map<int,bool> used;for(auto&e:s)used[e.key]=true;
  for(auto it=views.begin();it!=views.end();)it=used.count(it->first)?std::next(it):views.erase(it);
  describe(s,views,r);
  if(pair&&r.max[2]-r.min[2]>12.f)return finish(Status::Refused,"paired restore vertical span");
  const auto status=commit(io,views,s,r,refresh);
  return finish(status,status==Status::Ok?"restored":status==Status::RefreshRefused?"replay native preflight refused":status==Status::Failed?"replay write failed, restored":status==Status::Conflict?"replay conflict":"replay locked");
 }

private:
 template<class Io> Result step_history(Io&io,std::vector<History>&source,std::vector<History>&target,bool reverse,const Refresh&refresh,unsigned expected=0){
  Result r;purgedCount=0;
  auto done=[&](Status s,const char*why){r.status=s;r.why=why;r.purged=purgedCount;return r;};
  if(lockedFlag)return done(Status::Locked,"editor locked");
  Views views;
  // Loading can purge entries, so restart until the top stroke is stable.
  for(;;){
   if(source.empty())return done(Status::Empty,"history empty");
   if(expected&&source.back().group!=expected)return done(Status::Refused,"history identity changed");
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
 template<class Io> Result undo(Io&io,const Refresh&refresh={},unsigned expected=0){return step_history(io,undoStack,redoStack,true,refresh,expected); }
 template<class Io> Result redo(Io&io,const Refresh&refresh={},unsigned expected=0){return step_history(io,redoStack,undoStack,false,refresh,expected); }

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
 bool finish(){
  auto now=std::make_unique<View>();
  for(auto&kv:views)if(!kv.second||!io.snapshot(kv.first,*now)||now->node!=kv.second->node||
   !at::same_node(now->n,kv.second->n)||now->w!=kv.second->w)return false;
  return !views.empty();
 }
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
