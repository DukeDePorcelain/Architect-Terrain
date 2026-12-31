#pragma once
#include <atomic>
#include <array>
#include <cstddef>
#include <cstdint>
#include <cmath>
#include <type_traits>
namespace probe {
constexpr unsigned NormalCapacity=8192, LifeCapacity=2048, Capacity=NormalCapacity+LifeCapacity, QueueSample=16;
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
 unsigned reserve(unsigned count) noexcept {
  unsigned i=next.load(std::memory_order_relaxed);
  while(count<=N-i&&!next.compare_exchange_weak(i,i+count,std::memory_order_relaxed)){}
  if(count>N-i){dropped.fetch_add(count,std::memory_order_relaxed);return N;}
  return i;
 }
 void commit(unsigned i,const Event&e) noexcept {
  if(i>=N)return;
  slots[i].event=e;slots[i].ready.store(true,std::memory_order_release);
 }
 bool put(const Event&e) noexcept {
  auto i=reserve(1);if(i==N)return false;commit(i,e);return true;
 }
 bool pair(const Event&a,const Event&b) noexcept {
  auto i=reserve(2);if(i==N)return false;commit(i,a);commit(i+1,b);return true;
 }
 bool get(unsigned i,Event& e) const noexcept {
  if(i>=N||!slots[i].ready.load(std::memory_order_acquire))return false;
  e=slots[i].event;return true;
 }
 bool full() const noexcept {return next.load(std::memory_order_relaxed)>=N;}
};
// Two append-only lanes: ordinary observations cannot consume lifecycle evidence.
// Both are bounded; reaching a limit counts omitted records, but never stops time.
template<unsigned N=NormalCapacity,unsigned L=LifeCapacity> struct Capture {
 Buffer<N> normal;
 Buffer<L> life;
 static bool critical(Kind k) noexcept {
  return k==Kind::ReleaseEnter||k==Kind::ReleaseLeave||k==Kind::DeleteEnter||k==Kind::DeleteLeave;
 }
 bool put(const Event&e) noexcept {return critical(e.kind)?life.put(e):normal.put(e);}
 bool pair(const Event&a,const Event&b) noexcept {
  return critical(a.kind)?life.pair(a,b):normal.pair(a,b);
 }
 unsigned reserved() const noexcept {return normal.next.load(std::memory_order_acquire)+life.next.load(std::memory_order_acquire);}
 unsigned dropped() const noexcept {return normal.dropped.load()+life.dropped.load();}
 bool get(unsigned i,Event&e) const noexcept {
  return i<N?normal.get(i,e):life.get(i-N,e);
 }
};
inline bool keep_release(bool context,int32_t result) noexcept {return context||result<=0;}
// Append-only integer address registry; statistics do not identify allocations.
// No pointers to game memory are retained for dereferencing.
struct AddressStats {
 std::atomic<uintptr_t> addr{0};
 std::atomic<uint64_t> publications{0},releaseEnter{0},releaseReturn{0},positive{0},zero{0},negative{0},
 contextual{0},suppressed{0},deleteEnter{0},deleteReturn{0},deleteFree{0},nonMainRelease{0},nonMainDelete{0},
 hot396b2e{0},hot793a1b{0};
 void release_start(bool context,bool nonmain,uintptr_t site) noexcept {
  ++releaseEnter;if(context)++contextual;if(nonmain)++nonMainRelease;
  if(site==0x396b2e)++hot396b2e;
  if(site==0x793a1b)++hot793a1b;
 }
 bool release_end(bool context,int32_t result) noexcept {
  ++releaseReturn;
  if(result>0)++positive;else if(result==0)++zero;else ++negative;
  bool keep=keep_release(context,result);if(!keep)++suppressed;
  return keep;
 }
};
template<unsigned N=4096> struct Registry {
 static_assert((N&(N-1))==0,"power of two");
 std::array<AddressStats,N> entries{};
 std::atomic<unsigned> overflow{0};
 static unsigned index(uintptr_t p) noexcept {return unsigned((p>>4)^(p>>15)^(p>>26))&(N-1);}
 AddressStats* locate(uintptr_t p,bool insert=false) noexcept {
  if(!p)return nullptr;
  for(unsigned k=0;k<32&&k<N;++k){
   auto& a=entries[(index(p)+k)&(N-1)];
   auto v=a.addr.load(std::memory_order_acquire);
   if(v==p)return &a;
   if(!v){
    if(!insert)return nullptr;
    if(a.addr.compare_exchange_strong(v,p,std::memory_order_acq_rel)||v==p)return &a;
   }
  }
  if(insert)++overflow;
  return nullptr;
 }
 bool add(uintptr_t p) noexcept {return locate(p,true)!=nullptr;}
 bool has(uintptr_t p) noexcept {return locate(p)!=nullptr;}
};
static_assert(std::atomic<uintptr_t>::is_always_lock_free,"address filter");
static_assert(std::atomic<unsigned>::is_always_lock_free,"lock-free reservation required");
static_assert(std::atomic<uint64_t>::is_always_lock_free,"counter atomics");
static_assert(sizeof(Capture<>)+sizeof(Registry<>)<5*1024*1024,"bounded capture memory");
}
