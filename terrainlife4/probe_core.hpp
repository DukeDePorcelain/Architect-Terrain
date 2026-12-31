#pragma once
#include <atomic>
#include <array>
#include <cstddef>
#include <cstdint>
#include <cmath>
#include <type_traits>
namespace probe {
constexpr unsigned Capacity=2048, QueueSample=16;
constexpr uint64_t DurationMs=60000, SampleMs=250;
constexpr bool rebuild_allowed() noexcept { return false; }
enum class Kind:uint8_t {Enter,Leave,Frame,BBox,Rejected,WaitEnter,WaitLeave,ReleaseEnter,ReleaseLeave,DeleteEnter,DeleteLeave};
struct Vec {uintptr_t begin=0,end=0,cap=0;};
inline bool count(Vec v,uint32_t& n) noexcept {
 n=0;
 if(!v.begin)return !v.end&&!v.cap;
 if(v.begin<0x10000 || v.end<v.begin || v.cap<v.end ||
    ((v.begin|v.end|v.cap)&7) || (v.cap-v.begin)/8>8192)return false;
 n=uint32_t((v.end-v.begin)/8);return true;
}
inline bool same(Vec a,Vec b) noexcept {return a.begin==b.begin&&a.end==b.end&&a.cap==b.cap;}
struct Box {float x0=0,y0=0,z0=0,x1=0,y1=0,z1=0;};
inline bool valid(Box b) noexcept {
 return std::isfinite(b.x0)&&std::isfinite(b.y0)&&std::isfinite(b.z0)&&
 std::isfinite(b.x1)&&std::isfinite(b.y1)&&std::isfinite(b.z1)&&
 std::abs(b.x0)<100000&&std::abs(b.y0)<100000&&std::abs(b.x1)<100000&&
 std::abs(b.y1)<100000&&b.x1>b.x0&&b.y1>b.y0&&b.z1>=b.z0;
}
inline unsigned stage(uintptr_t caller) noexcept {return caller==0x9f2eda?1:caller==0x9f2f2e?2:0;}
inline bool expired(uint64_t now,uint64_t start) noexcept {return now>=start&&now-start>=DurationMs;}
struct Event {
 Kind kind=Kind::Rejected;
 uint8_t stage=0,boxValid=0,queueValid=0,passValid=0,general=0,listValid=0;
 uint32_t tid=0,waiting=0,running=0,nodeCount=0,reason=0;
 uint64_t time=0,qpc=0,qpcEnd=0,id=0;
 uintptr_t caller=0,parent=0,grand=0,node=0,temp=0,object=0,dispatcher=0;
 uintptr_t owner=0, ownerMesh=0, state0=0,state1=0;
 uint64_t raw0=0,raw1=0;
 uint32_t context=0, statesValid=0, flags=0; int32_t result=0;
 Box box{};
 std::array<uintptr_t,QueueSample> nodes{};
};
static_assert(std::is_trivially_copyable<Event>::value,"plain snapshots only");
template<unsigned N> struct Buffer {
 struct Slot {std::atomic<bool> ready{false};Event event{};};
 std::array<Slot,N> slots{};
 std::atomic<unsigned> next{0}, dropped{0};
 bool put(const Event&e) noexcept {
  unsigned i=next.load(std::memory_order_relaxed);
  while(i<N&&!next.compare_exchange_weak(i,i+1,std::memory_order_relaxed)){}
  if(i>=N){dropped.fetch_add(1,std::memory_order_relaxed);return false;}
  slots[i].event=e;slots[i].ready.store(true,std::memory_order_release);return true;
 }
 bool get(unsigned i,Event& e) const noexcept {
  if(i>=N||!slots[i].ready.load(std::memory_order_acquire))return false;
  e=slots[i].event;return true;
 }
 bool full() const noexcept {return next.load(std::memory_order_relaxed)>=N;}
};
// Append-only address filter: no dereference, no allocation, no generation claim.
template<unsigned N=1024> struct Registry {
 static_assert((N&(N-1))==0,"power of two");
 std::array<std::atomic<uintptr_t>,N> entries{};
 std::atomic<unsigned> overflow{0};
 Registry() noexcept {for(auto& x:entries)x.store(0,std::memory_order_relaxed);}
 static unsigned index(uintptr_t p) noexcept {return unsigned((p>>4)^(p>>15)^(p>>26))&(N-1);}
 bool add(uintptr_t p) noexcept {
  if(!p)return false;
  for(unsigned k=0;k<16&&k<N;++k){
   auto& a=entries[(index(p)+k)&(N-1)]; uintptr_t v=0;
   if(a.compare_exchange_strong(v,p,std::memory_order_acq_rel)||v==p)return true;
  }
  overflow.fetch_add(1,std::memory_order_relaxed);return false;
 }
 bool has(uintptr_t p) const noexcept {
  if(!p)return false;
  for(unsigned k=0;k<16&&k<N;++k){
   auto v=entries[(index(p)+k)&(N-1)].load(std::memory_order_acquire);
   if(v==p)return true;
   if(!v)return false;
  }return false;
 }
};
static_assert(std::atomic<uintptr_t>::is_always_lock_free,"address filter");
static_assert(std::atomic<unsigned>::is_always_lock_free,"lock-free reservation required");
static_assert(sizeof(Buffer<Capacity>)<1024*1024,"bounded memory");
}
