#pragma once
// Portable revision/refresh bookkeeping. Engine pointers are opaque identities;
// no dereference here. All calls are serialized by the journal mutex.
#include <algorithm>
#include <cstdint>
#include <map>
#include <cstddef>
namespace refresh_queue {
using Time=uint64_t;
constexpr Time Lifetime=20000, RetryFast=16, RetryStream=120, RetryInactive=250, RetryFailure=350;
constexpr unsigned MaxReloads=3;
constexpr size_t MaxTickets=8192;
struct Work {
 uint64_t rev=0;
 Time published=0,deadline=0,next=0;
 float low=0,high=0;
 bool dirty=false;
 Time burst=0;
};
enum class Scan { Complete, Deferred, Fast, Streaming, Inactive, Failed };
struct Queue {
 std::map<int,Work> cells;
 uint64_t revision=0;
 uint64_t begin(){return ++revision;}
 void publish(int key,uint64_t rev,Time now,float low,float high,Time settle=0){
  auto&c=cells[key];
  // Native vegetation cells keep their ORIGINAL vertical bounds. Retain the
  // full vertical extent across successive completed strokes as well as Undo.
  if(c.rev){low=std::min(low,c.low);high=std::max(high,c.high);}
  const Time first=c.dirty&&c.burst?c.burst:now;
  const Time due=settle?std::max(now,std::min(now+settle,first+500)):now;
  c={rev,now,now+Lifetime,due,low,high,true,first};
 }
 size_t pending()const{size_t count=0;for(auto&c:cells)count+=c.second.dirty;return count;}
 unsigned expire(Time now){
  unsigned n=0;for(auto&kv:cells)if(kv.second.dirty&&now>=kv.second.deadline){kv.second.dirty=false;++n;}return n;
 }
 std::map<int,Work> due(Time now)const{
  std::map<int,Work> out;for(auto&kv:cells)if(kv.second.dirty&&now>=kv.second.next&&now<kv.second.deadline)out.emplace(kv);return out;
 }
 // Same eligible set and round-robin ordering as due()+upper_bound,
 // but do not allocate/copy every dirty cell on every render callback.
 std::map<int,Work> due_bounded(Time now,int&cursor,size_t limit)const{
  std::map<int,Work> out;
  if(cells.empty()||!limit)return out;
  auto it=cells.upper_bound(cursor);
  for(size_t checked=0;checked<cells.size()&&out.size()<limit;++checked){
   if(it==cells.end())it=cells.begin();
   const auto&c=it->second;
   if(c.dirty&&now>=c.next&&now<c.deadline){cursor=it->first;out.emplace(*it);}
   ++it;
  }
  return out;
 }
 bool observe(int key,uint64_t rev,Time now,Scan result){
  auto it=cells.find(key);
  if(it==cells.end()||it->second.rev!=rev||!it->second.dirty)return false; // newer stroke wins
  auto&c=it->second;
  if(result==Scan::Complete||result==Scan::Deferred){c.dirty=false;return true;}
  c.next=now+(result==Scan::Fast?RetryFast:result==Scan::Streaming?RetryStream:result==Scan::Inactive?RetryInactive:RetryFailure);
  return false;
 }
 void clear(){cells.clear();} // monotonic revision, including world reset
};
struct Identity {
 uintptr_t node=0,groups=0;int key=-1;float z=0;uint32_t count=0;
 bool operator==(const Identity&o)const{return node==o.node&&groups==o.groups&&key==o.key&&z==o.z&&count==o.count;}
};
struct Ticket {
 Identity id{};uint64_t rev=0;
 Time next=0,started=0;
 unsigned attempts=0;
 bool done=false;
};
enum class Decision { Ready, Done, Delay, Exhausted, Full };
struct Book {
 std::map<uintptr_t,Ticket> items;
 Ticket* find(const Identity&id,uint64_t rev){
  auto it=items.find(id.node);return it!=items.end()&&it->second.id==id&&it->second.rev==rev?&it->second:nullptr;
 }
 Ticket* get(const Identity&id,uint64_t rev){
  if(auto*t=find(id,rev))return t;
  auto it=items.find(id.node);
  if(it!=items.end()){it->second={id,rev};return &it->second;}
  if(items.size()>=MaxTickets)return nullptr;
  return &items.emplace(id.node,Ticket{id,rev}).first->second;
 }
 Decision decision(const Identity&id,uint64_t rev,Time now){
  auto*t=get(id,rev);if(!t)return Decision::Full;
  if(t->done)return Decision::Done;
  if(t->attempts>=MaxReloads)return Decision::Exhausted;
  return now<t->next?Decision::Delay:Decision::Ready;
 }
 bool begin(const Identity&id,uint64_t rev,Time now){
  if(decision(id,rev,now)!=Decision::Ready)return false;
  auto*t=find(id,rev);++t->attempts;t->started=now;t->next=now+RetryFailure;return true;
 }
 void native_result(const Identity&id,uint64_t rev,Time now,bool ok){
  auto*t=find(id,rev);if(!t||t->done)return; // parser may have completed meanwhile
  if(!ok){if(t->attempts)--t->attempts;t->started=0;t->next=now+RetryFast;}
 }
 void parse_start(const Identity&id,uint64_t rev,Time now){
  if(auto*t=get(id,rev)){t->done=false;t->next=now+RetryFailure;}
 }
 Time parse_success(const Identity&id,uint64_t rev,Time now){
  auto*t=get(id,rev);if(!t)return 0;
  Time elapsed=t->started&&now>=t->started?now-t->started:0;
  t->done=true;t->next=0;t->started=0;t->attempts=0;return elapsed;
 }
 void prune(const Queue&q){
  for(auto it=items.begin();it!=items.end();){
   auto c=q.cells.find(it->second.id.key);
   if(c==q.cells.end()||c->second.rev!=it->second.rev||!c->second.dirty)it=items.erase(it);else ++it;
  }
 }
 void clear(){items.clear();}
};
}
