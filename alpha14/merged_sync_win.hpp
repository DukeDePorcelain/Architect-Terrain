#pragma once
#include "merged_core.hpp"
#include <atomic>
#include <tuple>
// Merged vegetation: native stream parser completes before state 5 is published.
// Never mutate an active group's instance buffer, force a cvar, or call a destructor.
namespace merged_sync {
using namespace merged_core;
constexpr uintptr_t ManagerGlobal=0x54950d0, ManagerVT=0x3c239c0, NodeVT=0x40293e0;
constexpr uintptr_t StreamVT=0x4029630, StreamRva=0x76e678, UnloadRva=0x34ee204;
constexpr size_t MaxGroups=128,MaxInstances=65536,MaxList=262144,MaxSectors=512;
using Callback=void(*)(void*,void*,uint32_t);
using Unload=bool(*)(void*);
static uintptr_t base=0;
static Callback original=nullptr;
static std::atomic<bool> installed{false};
static std::mutex mutex;
static Layout world{};
static std::map<int,std::shared_ptr<const brush::SectorHeights>> sectors;
struct Work {uint64_t rev=0,until=0;float low=0,high=0;};
static std::map<int,Work> cells;
struct Stamp {uintptr_t groups=0;int key=-1;float z=0;uint64_t rev=0;};
static std::map<uintptr_t,Stamp> parsed,requested;
static uint64_t revision=0,lastTick=0;
static std::atomic<bool> pending{false},journalActive{false};
struct Counters {
 std::atomic<unsigned> published{0}, candidates{0}, unloaded{0}, busy{0}, refused{0},
  callbacks{0}, shifted{0}, offGround{0}, crossCell{0}, stale{0}, badBuffer{0}, expired{0}, reset{0};
};
static Counters counts;
static bool anchors(uintptr_t b){
 return
 match(b+0x4e6669,"488bcee85b8bf4ff84c07408488bd6e80f1afcff")&&
 match(b+0x4a814f,"488d9390c00000488b0dcb37480441b00189442428488b01ff5018")&&
 match(b+0x4a81ea,"488b8308c000004963f548897424304a8b3c3048")&&
 match(b+0x21f28a2,"83fd057508488bcfe855b92f01")&&
 match(b+0x34ee204,"48895c240848896c24104889742418574883ec208b416c488bd983f805750b33d2e8564ffafc84c0750732c0e932010000")&&
 match(b+0x34ee235,"488bd3e85fc9ffff41b10133d2458ac1488bcbe8ef4efafc41b101ba01000000458ac1488bcbe8dc4efafc")&&
 match(b+0x1ddb720,"48896c2418564883ec20488b02488bf2488be94c8b48104d85c90f84aa0000004584c0")&&
 match(b+0x493180,"40534883ec204c8d8970020000488bd984d27443488b0d8d87490441b001498bd1488b01ff50")&&
 match(b+0x76e678,"48895c240848896c241048897424185741544155415641574883ec40488bfa488bf14585c00f85a40100")&&
 match(b+0x76e7fe,"488b0f488b01ff50184c8bc0488bcde8faf65800")&&
 match(b+0xcfdf9b,"4883c60cf644186c010f858d000000488b0c3b4c8bc2410fb745004c2bda41ba020000006689040a488b0c3b410fb745026689440a02488b0c3b410fb745046689440a0443")&&
 match(b+0x43ac78,"488bd7c7476c05000000e82d000000")&&
 match(b+0x34da2e2,"f30f1006f30f5c878c0000008b5354488b0b4803d2f30f101d5941bc00f30f1015cdf0bb00f30f59c3f30f59c2f30f2cc0668904d1f30f104604f30f5c8790000000f30f59c3f30f59c2f30f2cc0668944d102f30f104e08f30f5c8f94000000f30f59cbf30f59caf30f2cc1f30f100d02edbb006689")&&
 match(b+0x34da64f,"83e31ff3410f59c148c1e305e8b2d2c5fef30f2cc0410f28c20f540531ebbb0083e01ff3410f59c14803d8e893d2c5fef30f2cc083e001488d0458488d0c40498d3cce4c8b47084c3b47107447498b18488d4d")&&
 match(b+0xb9d33f,"8b416c488bd983f8030f85cc000000c7416c04000000");
}
static bool node_read(uintptr_t p,Box&box,int&key,uint32_t&state,uintptr_t&groups,uint32_t&n){
 uintptr_t vt=0,sub=0;
 return p>=0x10000&&p<=UINTPTR_MAX-0x2e0&&!(p&7)&&get(p,vt)&&vt==base+NodeVT&&
 get(p+0x58,sub)&&sub==base+StreamVT&&get(p+0x8c,box)&&cell(box,key)&&get(p+0x6c,state)&&
 get(p+0xf0,groups)&&get(p+0xf8,n)&&n&&n<=MaxGroups&&groups>=0x10000&&!(groups&7)&&groups<=UINTPTR_MAX-n*0x80;
}
static bool manager_idle(uintptr_t mgr){
 uintptr_t job=0;uint64_t running=1;
 const auto field=mgr+0xc090;
 if(!get(field,job)||!job||!get(job+0x10,running))return false;
 if(!running)return true;
 // The immediately following native main-manager phase performs this exact
 // WaitForJob call with r8b=1. Use its own verified job-manager vtable.
 uintptr_t jm=0,vt=0,fn=0;
 if(!get(base+0x492b928,jm)||!jm||!get(jm,vt)||vt!=base+0x3dbd2c0||
    !get(vt+0x18,fn)||fn!=base+0x1ddb720)return false;
 reinterpret_cast<void(*)(void*,void*,bool)>(fn)(reinterpret_cast<void*>(jm),reinterpret_cast<void*>(field),true);
 return get(field,job)&&job&&get(job+0x10,running)&&!running;
}
static bool job_idle(uintptr_t holder){
 uintptr_t job=0;uint32_t active=1;return get(holder,job)&&job>=0x10000&&job<=UINTPTR_MAX-0x14&&get(job+0x10,active)&&!active;
}
struct Group {uintptr_t data=0,geom=0;uint32_t count=0,capacity=0;unsigned char flags=0;};
static bool group_read(uintptr_t p,Group&g){
 return get(p,g.data)&&get(p+0x18,g.geom)&&get(p+0x54,g.count)&&get(p+0x58,g.capacity)&&
  get(p+0x6c,g.flags)&&g.count<=g.capacity&&g.capacity<=MaxInstances&&
  (!g.count||(g.data>=0x10000&&!(g.data&15)&&g.data<=UINTPTR_MAX-size_t(g.count)*16));
}
static bool native_groups_ready(uintptr_t groups,uint32_t n){
 // Native unload discards instance storage. Never issue it for groups whose data
 // the native stream parser is documented by its code to skip (flag bit 0).
 size_t count=0;
 for(uint32_t i=0;i<n;++i){Group g{};if(!group_read(groups+i*0x80,g)||(g.flags&1))return false;
  count+=g.count;if(count>MaxInstances)return false;
  if(g.geom&&(!job_idle(g.geom+0xd0)))return false;
 }
 return count!=0;
}
static bool live_sector(Runtime&rt,const Layout&l,int key,const brush::SectorHeights&s){
 Layout live{};uintptr_t p=0,p2=0;Node n{},n2{};
 if(!rt.current(live)||!same(l,live)||!rt.locate(l,key/64,key%64,p,n)||n.size!=65||n.lod!=0||
    n.base!=s.base||n.step!=s.step||!node_shape(n,l))return false;
 auto a=std::make_unique<brush::Words>(),b=std::make_unique<brush::Words>();
 return rt.copy(n.samples,a->data(),at::Words)&&rt.copy(n.samples,b->data(),at::Words)&&*a==*b&&
  brush::same_heights(*a,s.expected)&&rt.locate(l,key/64,key%64,p2,n2)&&p==p2&&at::same_node(n,n2)&&
  rt.current(live)&&same(l,live);
}
static void reset_locked(){
 world={};sectors.clear();cells.clear();parsed.clear();requested.clear();pending=false;journalActive=false;++counts.reset;
}
static void reset(){std::lock_guard<std::mutex> l(mutex);if(world.terrain)reset_locked();}
static bool wanted(){return pending.load(std::memory_order_relaxed);}
static void publish(const brush::Editor&ed,const brush::Result&r,const Layout&l){
 if(!installed||r.status!=brush::Status::Ok)return;
 std::lock_guard<std::mutex> lock(mutex);
 if(world.terrain&&!same(world,l))reset_locked();
 world=l;
 for(int k:r.sectors){if(!sectors.count(k)&&sectors.size()>=MaxSectors){++counts.refused;continue;}
  auto s=std::make_shared<brush::SectorHeights>();if(ed.sector_heights(k,*s))sectors[k]=std::move(s);
 }
 const uint64_t rev=++revision,until=GetTickCount64()+15000;
 for(int x=std::max(0,int(std::floor((r.min[0]-1)/16)));x<=std::min(255,int(std::floor((r.max[0]+1)/16)));++x)
 for(int y=std::max(0,int(std::floor((r.min[1]-1)/16)));y<=std::min(255,int(std::floor((r.max[1]+1)/16)));++y){
  const int k=x*Cells+y;if(!sectors.count(sector(k)))continue;
  auto&c=cells[k];const bool have=c.rev&&c.until>=GetTickCount64();
  c={rev,until,have?std::min(c.low,r.min[2]):r.min[2],have?std::max(c.high,r.max[2]):r.max[2]};
 }
 // Pointer stamps are observations only, never dereferenced without fresh list validation.
 if(parsed.size()>8192)parsed.clear();
 if(requested.size()>8192)requested.clear();
 journalActive=true;pending=true;++counts.published;
}
static bool stamped(const std::map<uintptr_t,Stamp>&table,uintptr_t p,uintptr_t groups,int key,float z,uint64_t rev){
 auto it=table.find(p);return it!=table.end()&&it->second.groups==groups&&it->second.key==key&&it->second.z==z&&it->second.rev==rev;
}
static void after_parse(uintptr_t p,const Box*before=nullptr,uintptr_t groupBefore=0,uint32_t countBefore=0){
 Box b{};int key=-1;uint32_t st=0,n=0;uintptr_t groups=0;
 if(!node_read(p,b,key,st,groups,n)||st!=4)return;
 if(before&&(std::memcmp(before,&b,sizeof b)||groupBefore!=groups||countBefore!=n)){++counts.stale;return;}
 std::lock_guard<std::mutex> lock(mutex);
 const auto it=cells.find(key);const auto sec=sectors.find(sector(key));
 if(!world.terrain||it==cells.end()||sec==sectors.end())return;
 ++counts.callbacks;
 const auto rev=it->second.rev;
 if(parsed.size()>8192)parsed.clear();
 // Always stamp attempted revision: a refusal must not generate an infinite reload loop.
 parsed[p]={groups,key,b.lo[2],rev};
 Runtime rt{};rt.base=base;const auto&s=*sec->second;
 if(!live_sector(rt,world,sector(key),s)){++counts.stale;return;}
 // All groups preflighted before editing, with owned freshly decoded buffers.
 struct Batch {uintptr_t group,addr;std::vector<Packed> data;std::vector<std::pair<size_t,uint16_t>> edits;};
 std::vector<Batch> batches;
 size_t total=0;unsigned ground=0,cross=0;
 for(uint32_t i=0;i<n;i++){
  Group g{};if(!group_read(groups+i*0x80,g)){++counts.badBuffer;return;}
  if((g.flags&1)||!g.count)continue;
  total+=g.count;
  if(total>MaxInstances||!writable(g.data,size_t(g.count)*16)||
    intersects(g.data,size_t(g.count)*16,p,0x2e0)||intersects(g.data,size_t(g.count)*16,groups,n*0x80)){
   ++counts.badBuffer;return;
  }
  for(const auto&prev:batches)if(intersects(g.data,size_t(g.count)*16,prev.addr,prev.data.size()*16)){
   ++counts.badBuffer;return;
  }
  Batch batch{groups+i*0x80,g.data,std::vector<Packed>(g.count),{}};
  if(!read(g.data,batch.data.data(),g.count*16)){++counts.badBuffer;return;}
  for(size_t j=0;j<batch.data.size();j++){
   uint16_t z=0;auto mode=shift(batch.data[j],b,s,key,z);
   if(mode==Shift::Moved)batch.edits.emplace_back(j,z);
   else if(mode==Shift::OutsideCell)++cross;
   else if(mode==Shift::NotGround)++ground;
  }
  batches.push_back(std::move(batch));
 }
 Box b2{};int key2=-1;uint32_t st2=0,n2=0;uintptr_t groups2=0;
 if(!node_read(p,b2,key2,st2,groups2,n2)||st2!=4||key2!=key||groups2!=groups||n2!=n||
    std::memcmp(&b,&b2,sizeof b)||!live_sector(rt,world,sector(key),s)){
  ++counts.stale;return;
 }
 // Check ownership and exact data after planning, before any write.
 for(const auto&batch:batches){
  std::vector<Packed> again(batch.data.size());
  Group g{};if(!group_read(batch.group,g)||g.data!=batch.addr||g.count!=again.size()||(g.flags&1)||
     !writable(batch.addr,again.size()*16)||!read(batch.addr,again.data(),again.size()*16)||
     std::memcmp(again.data(),batch.data.data(),again.size()*16)){++counts.badBuffer;return;}
 }
 // Original parser has returned; the stream callback has not returned to engine,
 // so state 5 / listener publication has not yet happened. Only uint16 Z is written.
 unsigned moved=0;
 for(const auto&batch:batches)for(auto [index,z]:batch.edits){
  auto* dst=reinterpret_cast<uint16_t*>(batch.addr+index*16+4);
  *dst=z;++moved;
 }
 counts.shifted+=moved;counts.offGround+=ground;counts.crossCell+=cross;
}
static void stream(void* self,void* streamRef,uint32_t err){
 const auto p=reinterpret_cast<uintptr_t>(self);
 uintptr_t streamObject=0,groups=0;uint32_t state=0,n=0;Box before{};int key=-1;
 const bool eligible=journalActive.load(std::memory_order_relaxed)&&p>=0x10058&&err==0&&get(reinterpret_cast<uintptr_t>(streamRef),streamObject)&&streamObject&&
  node_read(p-0x58,before,key,state,groups,n)&&state==4;
 original(self,streamRef,err); // owns streamRef; never inspect it after original
 if(eligible&&journalActive.load(std::memory_order_relaxed))try{after_parse(p-0x58,&before,groups,n);}catch(...){++counts.refused;}
}
static bool install(FILE*f,uintptr_t b){
 uintptr_t cb=0,finish=0;
 if(!anchors(b)||!get(b+StreamVT+2*8,cb)||cb!=b+StreamRva||
    !get(b+StreamVT+3*8,finish)||finish!=b+0x43ac18){fprintf(f,"MERGED anchors/slot FAIL; native grass unchanged\n");return false;}
 base=b;original=reinterpret_cast<Callback>(cb);
 auto slot=reinterpret_cast<void* volatile*>(b+StreamVT+16);DWORD old=0,tmp=0;
 if(!VirtualProtect(const_cast<void**>(slot),8,PAGE_READWRITE,&old))return false;
 auto previous=InterlockedCompareExchangePointer(slot,reinterpret_cast<void*>(&stream),reinterpret_cast<void*>(cb));
 const bool protection=VirtualProtect(const_cast<void**>(slot),8,old,&tmp)!=0;
 installed=previous==reinterpret_cast<void*>(cb)&&protection;
 fprintf(f,"MERGED stream hook=%s (local native unload + pre-publication Z correction)\n",installed?"PASS":"FAIL");
 return installed;
}
static void tick(uintptr_t cv){
 if(!installed||!wanted())return;
 const auto now=GetTickCount64();if(now-lastTick<100)return;lastTick=now;
 uintptr_t mgr=0,vt=0;int merged=0;
 Runtime rt{};rt.base=base;Layout live{};
 if(!rt.current(live))return;
 std::map<int,Work> due;
 {
  std::unique_lock<std::mutex> lock(mutex,std::try_to_lock);if(!lock)return;
  if(!same(world,live)){reset_locked();return;}
  // Expiry only affects forced native refresh. Revision remains for natural future streams.
  for(auto&kv:cells)if(kv.second.until){
   if(kv.second.until<now){kv.second.until=0;++counts.expired;}
   else due.emplace(kv);
  }
  if(due.empty()){pending=false;return;}
 }
 if(!get(cv+0x770,merged)||merged<=0||!get(base+ManagerGlobal,mgr)||!mgr||
    !get(mgr,vt)||vt!=base+ManagerVT||!manager_idle(mgr)){++counts.busy;return;}
 proc_sync::Vector v{},v2{};size_t n=0;
 if(!get(mgr+0xc008,v)||!proc_sync::count(v,MaxList,n)||!n)return;
 std::vector<uintptr_t> list(n);
 if(!read(v.begin,list.data(),n*8)||!get(mgr+0xc008,v2)||!proc_sync::same(v,v2)||!job_idle(mgr+0xc090))return;
 // Native hash buckets (16m; x/y mod 32, vertical parity), with full
 // cell AABB and manager active-list membership checks against hash collisions.
 std::set<uintptr_t> local;
 for(const auto&kv:due)for(int z=0;z<2;z++){
  const int key=kv.first,hash=((key/Cells)&31)*64+((key%Cells)&31)*2+z;
  const uintptr_t field=mgr+8+size_t(hash)*24;
  proc_sync::Vector a{},b{};size_t m=0;
  if(!get(field,a)||!proc_sync::count(a,512,m)||!m)continue;
  std::vector<uintptr_t> bucket(m);
  if(!read(a.begin,bucket.data(),m*8)||!get(field,b)||!proc_sync::same(a,b))continue;
  local.insert(bucket.begin(),bucket.end());
  if(local.size()>2048){++counts.refused;return;}
 }
 unsigned nativeCalls=0;
 for(auto p:local){
  if(nativeCalls>=2)break; // bounded per frame, no load burst
  Box b{};int key=-1;uint32_t state=0,nGroups=0;uintptr_t groups=0;
  if(!node_read(p,b,key,state,groups,nGroups))continue;
  auto it=due.find(key);if(it==due.end()||b.hi[2]<it->second.low-2||b.lo[2]>it->second.high+2)continue;
  const auto rev=it->second.rev;
  if(state!=5)continue;
  {
   std::unique_lock<std::mutex> lock(mutex,std::try_to_lock);if(!lock)return;
   if(stamped(parsed,p,groups,key,b.lo[2],rev)||stamped(requested,p,groups,key,b.lo[2],rev))continue;
  }
  ++counts.candidates;
  if(!native_groups_ready(groups,nGroups)){++counts.refused;continue;}
  // Native manager loop immediately follows our verified main render site;
  // same idle fences as manager/unloader, plus exact list membership recheck.
  Box b2{};int k2=-1;uint32_t s2=0,n2=0;uintptr_t g2=0,current=0,entry=0;
  const auto pos=std::find(list.begin(),list.end(),p);
  if(pos==list.end()||!get(v.begin+size_t(pos-list.begin())*8,entry)||entry!=p||
    !get(base+ManagerGlobal,current)||current!=mgr||!job_idle(mgr+0xc090)||
    !get(mgr+0xc008,v2)||!proc_sync::same(v,v2)||
    !node_read(p,b2,k2,s2,g2,n2)||s2!=5||k2!=key||g2!=groups||n2!=nGroups||
    std::memcmp(&b,&b2,sizeof b)||!job_idle(p+0x270)||!job_idle(p+0x278)||!job_idle(p+0x280)){
   ++counts.busy;continue;
  }
  // No plugin mutex across native code: callbacks may run during native waits.
  ++nativeCalls;
  if(reinterpret_cast<Unload>(base+UnloadRva)(reinterpret_cast<void*>(p))){
   ++counts.unloaded;std::lock_guard<std::mutex> lock(mutex);requested[p]={groups,key,b.lo[2],rev};
  }else ++counts.busy;
 }
}
static void report(FILE*f){
 const unsigned published=counts.published.exchange(0), candidates=counts.candidates.exchange(0),
 unloaded=counts.unloaded.exchange(0),busy=counts.busy.exchange(0), refused=counts.refused.exchange(0),
 callbacks=counts.callbacks.exchange(0),shifted=counts.shifted.exchange(0),off=counts.offGround.exchange(0),
 cross=counts.crossCell.exchange(0),stale=counts.stale.exchange(0),bad=counts.badBuffer.exchange(0),
 expired=counts.expired.exchange(0),resets=counts.reset.exchange(0);
 if(published||candidates||unloaded||callbacks||shifted||refused||stale||bad||expired||resets)
  fprintf(f,"MERGED published=%u candidates=%u unloaded=%u busy=%u refused=%u callbacks=%u shifted=%u offGround=%u crossCell=%u stale=%u badBuffer=%u expired=%u reset=%u\n",
   published,candidates,unloaded,busy,refused,callbacks,shifted,off,cross,stale,bad,expired,resets);
}
}
