#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <intrin.h>
#include <cstdio>
#include <cstring>
#include <cwchar>
#include <limits>
#include "probe_core.hpp"
#include "build_anchors.hpp"
#ifndef _MSC_VER
#error This diagnostic requires MSVC x64 intrinsics and ABI.
#endif
static_assert(sizeof(void*)==8,"x64");
static_assert(!probe::rebuild_allowed(),"no rebuild path");
using Submit=void(*)(void*,void*);
using Render=void(*)(void*,uint32_t,uint32_t,void*);
using BBox=void(*)(void*,const void*,const void*);
static std::atomic<Submit> submitOriginal{nullptr};
static std::atomic<Render> renderOriginal{nullptr};
static std::atomic<BBox> bboxOriginal{nullptr};
using Wait=bool(*)(void*,void*,bool);
using Release=int32_t(*)(void*);
using Delete=void*(*)(void*,uint32_t);
static std::atomic<Wait> waitOriginal{nullptr};
static std::atomic<Release> releaseOriginal{nullptr};
static std::atomic<Delete> deleteOriginal{nullptr};
static probe::Registry<> tracked;
static HMODULE self=nullptr;
static uintptr_t base=0;
static constexpr uintptr_t ImageSize=0x5b2b000, JobVT=0x3dbd2c0, RenderVT=0x3dfb0f8, MeshVT=0x3a51de8, NodeVT=0x3b023a0;
static constexpr uintptr_t JobFn=0x3d766c, RenderFn=0xa62e24, BBoxFn=0x521c00, WaitFn=0x1ddb720, ReleaseFn=0x793428, DeleteFn=0x57f6b4;
static probe::Capture<> events;
static std::atomic<bool> active{false};
static std::atomic<uint64_t> nextId{0}, frameAt{0}, startMs{0};
static std::atomic<unsigned> rejectCount{0}, callbacks{0}, openSubmits{0};
static bool read(uintptr_t p,void*out,size_t n) noexcept {
 SIZE_T got=0;
 return p>=0x10000&&n&&p<=(std::numeric_limits<uintptr_t>::max)()-n&&
 ReadProcessMemory(GetCurrentProcess(),reinterpret_cast<const void*>(p),out,n,&got)&&got==n;
}
template<class T> static bool get(uintptr_t p,T&v) noexcept {return read(p,&v,sizeof v);}
static uintptr_t relative(uintptr_t p) noexcept {return p>=base&&p-base<ImageSize?p-base:0;}
static bool match(uintptr_t p,const char* hex) noexcept {
 unsigned char data[128];size_t n=std::strlen(hex)/2;
 if(n>sizeof data||!read(p,data,n))return false;
 auto val=[](char c){return c>='0'&&c<='9'?c-'0':c-'a'+10;};
 for(size_t i=0;i<n;++i)if(data[i]!=val(hex[2*i])*16+val(hex[2*i+1]))return false;
 return true;
}
static bool slot(uintptr_t vt,unsigned index,uintptr_t fn) noexcept {
 uintptr_t p=0;return get(base+vt+index*8,p)&&p==base+fn;
}
static bool instance(uintptr_t p,uintptr_t vt) noexcept {
 uintptr_t v=0;return p&&get(p,v)&&v==base+vt;
}
static bool rtti(uintptr_t vt,uintptr_t col,uint32_t td,const char* name) noexcept {
 uintptr_t p=0;uint32_t v[6]{};char actual[64]{};
 size_t n=std::strlen(name)+1;
 return n<=sizeof actual&&get(base+vt-8,p)&&p==base+col&&read(p,v,sizeof v)&&
 v[0]==1&&v[1]==0&&v[3]==td&&v[5]==col&&read(base+td+16,actual,n)&&!std::memcmp(actual,name,n);
}
static bool pe(IMAGE_DOS_HEADER& d,IMAGE_NT_HEADERS64& nt) noexcept {
 return get(base,d)&&d.e_magic==IMAGE_DOS_SIGNATURE&&d.e_lfanew>=64&&d.e_lfanew<=4096&&
 get(base+d.e_lfanew,nt)&&nt.Signature==IMAGE_NT_SIGNATURE&&nt.FileHeader.Machine==IMAGE_FILE_MACHINE_AMD64&&
 nt.OptionalHeader.Magic==IMAGE_NT_OPTIONAL_HDR64_MAGIC&&nt.FileHeader.SizeOfOptionalHeader==sizeof(IMAGE_OPTIONAL_HEADER64)&&
 nt.FileHeader.NumberOfSections<=32&&nt.FileHeader.TimeDateStamp==0x699c44d3&&nt.OptionalHeader.SizeOfImage==ImageSize;
}
static bool verify(FILE*f) {
 IMAGE_DOS_HEADER d{};IMAGE_NT_HEADERS64 nt{};
 if(!pe(d,nt))return false;
 bool ok=true;
 for(auto&a:anchors){bool v=match(base+a.rva,a.hex);std::fprintf(f,"ANCHOR %s %s\n",a.name,v?"PASS":"FAIL");ok&=v;}
 ok&=rtti(JobVT,0x4183f58,0x4a40f58,".?AVCJobManager@JobManager@@")&&slot(JobVT,2,JobFn)&&slot(JobVT,3,WaitFn);
 ok&=rtti(RenderVT,0x419dd00,0x4a50ec8,".?AVCD3D9Renderer@@")&&slot(RenderVT,165,RenderFn);
 ok&=rtti(MeshVT,0x4172bf8,0x4a4b9f0,".?AVCRenderMesh@@")&&slot(MeshVT,36,BBoxFn)&&slot(MeshVT,2,ReleaseFn)&&slot(MeshVT,0,DeleteFn);
 ok&=rtti(NodeVT,0x40c6420,0x501b520,".?AUCTerrainNode@@")&&slot(NodeVT,3,0x35567dc);
 ok&=rtti(0x4031b50,0x45e5180,0x501b250,".?AVCTerrain@@")&&slot(0x4031b50,19,0xc75958);
 ok&=slot(0x3dc1888,196,0x8672d0);
 std::fprintf(f,"RTTI and original vtable slots %s\n",ok?"PASS":"FAIL");return ok;
}
struct World {uintptr_t system=0,terrain=0,root=0,dispatcher=0,manager=0,renderer=0;uint32_t tid=0;};
static World seed{};
static bool same(const World&a,const World&b) noexcept {
 return a.system==b.system&&a.terrain==b.terrain&&a.root==b.root&&a.dispatcher==b.dispatcher&&
 a.manager==b.manager&&a.renderer==b.renderer&&a.tid==b.tid;
}
static bool world(World&w) noexcept {
 int state=-1;
 return get(base+0x492b9a8,w.tid)&&w.tid&&get(base+0x492b8c0,w.system)&&instance(w.system,0x3dc1888)&&
 get(w.system+0x2ae0,state)&&state==13&&get(base+0x54950a0,w.terrain)&&instance(w.terrain,0x4031b50)&&
 get(w.terrain+0x28,w.root)&&instance(w.root,NodeVT)&&get(w.terrain+0x238,w.dispatcher)&&w.dispatcher&&
 get(base+0x492b928,w.manager)&&instance(w.manager,JobVT)&&get(base+0x5495108,w.renderer)&&instance(w.renderer,RenderVT);
}
static uint32_t native_render_tid() noexcept {
 uintptr_t a=0,b=0,a2=0,b2=0;uint32_t t=0,t2=0;
 if(get(base+0x547bad0,a)&&a&&get(a+0xf8,b)&&b&&get(b+0xf0,t)&&
 get(base+0x547bad0,a2)&&a2==a&&get(a2+0xf8,b2)&&b2==b&&get(b2+0xf0,t2)&&t2==t)return t;
 return 0;
}
static bool world_same() noexcept {World a{};return world(a)&&same(seed,a);}
static bool recording() noexcept {
 if(!active.load(std::memory_order_acquire))return false;
 if(probe::expired(GetTickCount64(),startMs.load(std::memory_order_relaxed))){
  active.store(false,std::memory_order_release);return false;
 }
 return true;
}
struct Inflight {Inflight(){callbacks.fetch_add(1,std::memory_order_relaxed);}~Inflight(){callbacks.fetch_sub(1,std::memory_order_release);}};
static uint64_t stamp() noexcept {LARGE_INTEGER t{};return QueryPerformanceCounter(&t)?static_cast<uint64_t>(t.QuadPart):0;}
static probe::Event event(probe::Kind k,uintptr_t ret) noexcept {
 probe::Event e{};e.kind=k;e.time=GetTickCount64();e.qpc=stamp();e.tid=GetCurrentThreadId();e.caller=ret;
 e.id=nextId.fetch_add(1,std::memory_order_relaxed)+1;return e;
}
static void reject(probe::Event e,unsigned reason) noexcept {
 e.kind=probe::Kind::Rejected;e.reason=reason;
 // Limit rejection records independently; count all rejected target calls.
 if(rejectCount.fetch_add(1,std::memory_order_relaxed)<32&&recording())events.put(e);
}
// Incoming descriptor exists only during this native call. No pointer is saved
// for dereferencing after forwarding; return record contains copied values.
static bool descriptor(probe::Event& e,uintptr_t desc,uintptr_t retSlot) noexcept {
 uintptr_t d[6]{},q=0,vt=0,temp2=0,stackNode=0;probe::Box b{};
 if(!read(desc,d,sizeof d))return false;
 const auto offset=e.stage==1?0u:8u;
 const auto callback=e.stage==1?0x9f301c:0x9f3088;
 const auto type=e.stage==1?0x3a68f58:0x3a68f30;
 if(d[0]<0x10000+offset||d[1]!=base+callback||d[2]!=base+type||d[3]!=desc+0x28||d[5]<0x10000)return false;
 e.node=d[5];e.temp=d[0]-offset;
 // Exact AddJob stack layout: +0x1c0 from intercepted return slot is
 // AddJob return; +0x30 is AddJob's copied node argument.
 if(!get(retSlot+0x1c0,q))return false;
 e.parent=relative(q);
 if(e.parent!=0x9f2a8c&&e.parent!=0x9f2be2)return false;
 // QueueJob keeps its dispatcher in RDI; SyncAllJobs in RBX. AddJob
 // saves RDI at entry RSP-0x18 and RBX at entry RSP+0x18.
 if(!get(retSlot+(e.parent==0x9f2a8c?0x1a8:0x1d8),e.dispatcher)||e.dispatcher!=seed.dispatcher)return false;
 if(!get(retSlot+0x30,stackNode)||stackNode!=e.node)return false;
 if(e.parent==0x9f2a8c&&get(retSlot+0x1f0,q))e.grand=relative(q);
 if(!instance(e.node,NodeVT)||!get(e.node+0xa0,temp2)||temp2!=e.temp)return false;
 if(!get(e.node+0x12c,b)||!get(e.node,vt)||vt!=base+NodeVT||!get(e.node+0xa0,q)||q!=e.temp)return false;
 e.box=b;e.boxValid=probe::valid(b);
 return e.boxValid!=0;
}
static __declspec(noinline) void on_submit(void*p,void*d){
 auto fn=submitOriginal.load(std::memory_order_acquire);
 if(!active.load(std::memory_order_acquire)){fn(p,d);return;}
 const auto site=relative(reinterpret_cast<uintptr_t>(_ReturnAddress()));
 const auto stage=probe::stage(site);
 if(!stage||!recording()){fn(p,d);return;}
 Inflight scope;
 auto e=event(probe::Kind::Enter,site);e.stage=uint8_t(stage);e.object=reinterpret_cast<uintptr_t>(p);
 if(e.object!=seed.manager||!world_same()){reject(e,1);fn(p,d);return;}
 if(!descriptor(e,reinterpret_cast<uintptr_t>(d),reinterpret_cast<uintptr_t>(_AddressOfReturnAddress()))){reject(e,2);fn(p,d);return;}
 openSubmits.fetch_add(1,std::memory_order_relaxed);
 e.time=GetTickCount64();e.qpc=stamp();
 const auto pos=recording()?events.normal.reserve(2):probe::NormalCapacity;
 const bool saved=pos<probe::NormalCapacity;
 if(saved)events.normal.commit(pos,e);
 fn(p,d);
 if(saved&&recording()){
  e.kind=probe::Kind::Leave;e.time=GetTickCount64();e.qpc=stamp();events.normal.commit(pos+1,e);
 }
 openSubmits.fetch_sub(1,std::memory_order_relaxed);
}
static void queues(probe::Event&e) noexcept {
 if(!world_same())return;
 probe::Vec a[2]{},b[2]{};uint32_t n[2]{};
 const auto q=seed.dispatcher+0x10;
 if(!read(q,a,sizeof a)||!probe::count(a[0],n[0])||!probe::count(a[1],n[1]))return;
 std::array<uintptr_t,probe::QueueSample> items{},items2{};
 bool ok=n[1]<=probe::QueueSample;
 if(ok&&n[1])ok=read(a[1].begin,items.data(),n[1]*8)&&read(a[1].begin,items2.data(),n[1]*8)&&items==items2;
 if(!read(q,b,sizeof b)||!probe::same(a[0],b[0])||!probe::same(a[1],b[1])||!world_same())return;
 e.dispatcher=seed.dispatcher;e.queueValid=1;e.waiting=n[0];e.running=n[1];
 if(ok){e.listValid=1;e.nodeCount=n[1];e.nodes=items;} // addresses only; never dereference vector elements.
}
static __declspec(noinline) void on_render(void*p,uint32_t a,uint32_t b,void*c){
 auto fn=renderOriginal.load(std::memory_order_acquire);
 auto ret=relative(reinterpret_cast<uintptr_t>(_ReturnAddress()));
 if(!active.load(std::memory_order_acquire)||ret!=0x4e6669||GetCurrentThreadId()!=seed.tid||!recording()){fn(p,a,b,c);return;}
 Inflight scope;
 fn(p,a,b,c);
 if(!recording()||reinterpret_cast<uintptr_t>(p)!=seed.renderer)return;
 auto now=GetTickCount64(), old=frameAt.load(std::memory_order_relaxed);
 if(now<old||(!openSubmits.load(std::memory_order_relaxed)&&now-old<probe::SampleMs)||!frameAt.compare_exchange_strong(old,now,std::memory_order_relaxed))return;
 auto e=event(probe::Kind::Frame,ret);e.object=reinterpret_cast<uintptr_t>(p);
 uint8_t pass[0x2e]{};
 if(read(reinterpret_cast<uintptr_t>(c),pass,sizeof pass)){e.passValid=1;e.general=!pass[1]&&!pass[2]&&!pass[0x2d];}
 queues(e);e.qpcEnd=stamp();if(recording())events.put(e);
}
// These offsets are stack-frame SAVE locations, not guessed object offsets.
// Finalize is reached from SyncAllJobs with its native locks held. Validate
// both return sites, dispatcher, node RTTI, temp and owner on each capture.
static bool final_context(probe::Event&e,uintptr_t h,uintptr_t delta) noexcept {
 uintptr_t ret=0,t=0;
 if(GetCurrentThreadId()!=seed.tid||!world_same()||
 !get(h+delta,ret)||relative(ret)!=0x9f2c56||
 !get(h+delta-8,e.dispatcher)||e.dispatcher!=seed.dispatcher||
 !get(h+delta-0x30,e.node)||!get(h+delta-0x38,e.temp)||
 !instance(e.node,NodeVT)||!e.temp||!get(e.node+0xa0,t)||t!=e.temp||
 !get(e.node+0x12c,e.box)||!probe::valid(e.box))return false;
 e.parent=0x9f2c56;e.boxValid=1;e.context=1;
 return true;
}
static bool build_context(probe::Event&e,uintptr_t h) noexcept {
 uintptr_t rr=0,node=0,o=0;
 if(!get(h+0x130,rr)||relative(rr)!=0x5215a7||!final_context(e,h,0x1f0)||
 !get(h+0x118,node)||node!=e.node||!get(node+0xe0,o)||o<0x10000||
 o>(std::numeric_limits<uintptr_t>::max)()-0x830)return false;
 e.grand=0x5215a7;e.owner=o+0x830;
 return get(e.owner,e.ownerMesh);
}
static void states(probe::Event&e) noexcept {
 e.statesValid=0;e.state0=e.state1=0;e.raw0=e.raw1=0;
 uintptr_t t=0,a[2]{},b[2]{};uint64_t r[2]{};
 // Only inside an engine-owned finalize call, never in the timer.
 if(!e.context||!get(e.node+0xa0,t)||t!=e.temp||!read(t,a,sizeof a)||
 !a[0]||!a[1]||!get(a[0]+0x10,r[0])||!get(a[1]+0x10,r[1])||
 !read(t,b,sizeof b)||a[0]!=b[0]||a[1]!=b[1]||!get(e.node+0xa0,t)||t!=e.temp)return;
 e.state0=a[0];e.state1=a[1];e.raw0=r[0];e.raw1=r[1];e.statesValid=1;
}
static __declspec(noinline) bool on_wait(void*p,void*d,bool flag){
 auto fn=waitOriginal.load(std::memory_order_acquire);
 auto site=relative(reinterpret_cast<uintptr_t>(_ReturnAddress()));
 if(!active.load(std::memory_order_acquire)||(site!=0x5214f2&&site!=0x52150d)||!recording())return fn(p,d,flag);
 Inflight scope;auto e=event(probe::Kind::WaitEnter,site);
 e.object=reinterpret_cast<uintptr_t>(p);e.stage=site==0x5214f2?1:2;e.flags=flag?1:0;
 if(e.object!=seed.manager||!flag||!final_context(e,reinterpret_cast<uintptr_t>(_AddressOfReturnAddress()),0xc0)||
 reinterpret_cast<uintptr_t>(d)!=e.temp+(e.stage-1)*8){reject(e,10);return fn(p,d,flag);}
 states(e);queues(e);e.qpc=stamp();
 const auto pos=recording()?events.normal.reserve(2):probe::NormalCapacity;
 const bool saved=pos<probe::NormalCapacity;
 if(saved)events.normal.commit(pos,e);
 const bool result=fn(p,d,flag);
 if(saved&&recording()){
  e.kind=probe::Kind::WaitLeave;e.result=result?1:0;e.time=GetTickCount64();e.qpc=stamp();
  // Native wait owns the descriptor until its caller resumes; recapture
  // only via still-matching native frame, never retain a dereferenceable state.
  auto old0=e.state0,old1=e.state1;states(e);
  if(e.state0!=old0||e.state1!=old1)e.statesValid=0;
  e.queueValid=e.listValid=0;queues(e);if(recording())events.normal.commit(pos+1,e);
 }
 return result;
}
static __declspec(noinline) void on_bbox(void*p,const void*mn,const void*mx){
 auto fn=bboxOriginal.load(std::memory_order_acquire);
 auto ret=relative(reinterpret_cast<uintptr_t>(_ReturnAddress()));
 if(!active.load(std::memory_order_acquire)||ret!=0x523f10||!recording()){fn(p,mn,mx);return;}
 Inflight scope;auto e=event(probe::Kind::BBox,ret);e.object=reinterpret_cast<uintptr_t>(p);
 if(!build_context(e,reinterpret_cast<uintptr_t>(_AddressOfReturnAddress()))||
 e.ownerMesh!=e.object||!instance(e.object,MeshVT)){reject(e,11);fn(p,mn,mx);return;}
 // Node bounds identify sector; mesh bounds are independent and not vertex data.
 probe::Box mesh{};e.flags=read(reinterpret_cast<uintptr_t>(mn),&mesh.x0,12)&&
 read(reinterpret_cast<uintptr_t>(mx),&mesh.x1,12)&&probe::valid(mesh);
 if(auto stats=tracked.locate(e.object,true))++stats->publications;
 states(e);queues(e);e.qpc=stamp();
 fn(p,mn,mx);
 e.qpcEnd=stamp();uintptr_t current=0;
 e.result=get(e.owner,current)&&current==e.object?1:0;
 if(recording())events.put(e);
}
static __declspec(noinline) int32_t on_release(void*p){
 auto fn=releaseOriginal.load(std::memory_order_acquire);auto addr=reinterpret_cast<uintptr_t>(p);
 if(!active.load(std::memory_order_acquire))return fn(p);
 auto site=relative(reinterpret_cast<uintptr_t>(_ReturnAddress()));
 if(site!=0x521bf2&&!tracked.has(addr))return fn(p);
 if(!recording())return fn(p);
 Inflight scope;if(!recording())return fn(p);
 auto e=event(probe::Kind::ReleaseEnter,site);e.object=addr;
 if(site==0x521bf2){
  auto h=reinterpret_cast<uintptr_t>(_AddressOfReturnAddress());uintptr_t rr=0;
  if(get(h+0x30,rr)&&relative(rr)==0x523ee6){
   if(!build_context(e,h+0x30)||e.ownerMesh!=addr||!instance(addr,MeshVT)){reject(e,12);return fn(p);}
   tracked.add(addr);states(e);queues(e);
  }
 }
 auto stats=tracked.locate(addr);
 if(!stats)return fn(p);
 const bool contextual=e.context==1&&e.ownerMesh==addr&&e.owner!=0;
 stats->release_start(contextual,e.tid!=seed.tid,site);
 e.qpc=stamp();
 auto result=fn(p);
 // Positive incidental calls are counted but not logged. Keep contextual
 // transfers, zero and negative returns as complete timestamped pairs.
 if(stats->release_end(contextual,result)){
  auto leave=e;leave.kind=probe::Kind::ReleaseLeave;leave.result=result;
  leave.qpc=stamp();leave.time=GetTickCount64();events.pair(e,leave);
 }
 return result; // No object/owner memory access after Release.
}
static __declspec(noinline) void* on_delete(void*p,uint32_t flags){
 auto fn=deleteOriginal.load(std::memory_order_acquire);auto addr=reinterpret_cast<uintptr_t>(p);
 if(!active.load(std::memory_order_acquire)||!recording())return fn(p,flags);
 auto stats=tracked.locate(addr);
 if(!stats)return fn(p,flags);
 Inflight scope;if(!recording())return fn(p,flags);
 auto e=event(probe::Kind::DeleteEnter,relative(reinterpret_cast<uintptr_t>(_ReturnAddress())));
 e.object=addr;e.flags=flags;++stats->deleteEnter;
 if(flags&1)++stats->deleteFree;
 if(e.tid!=seed.tid)++stats->nonMainDelete;
 auto result=fn(p,flags);
 ++stats->deleteReturn;
 auto leave=e;leave.kind=probe::Kind::DeleteLeave;
 leave.qpc=stamp();leave.time=GetTickCount64();events.pair(e,leave);
 return result; // Never read freed storage; flags only describe native request.
}
struct Hook {uintptr_t slot=0,original=0,replacement=0;bool installed=false,dirtyProtection=false;};
static bool section_ok(uintptr_t slot){
 IMAGE_DOS_HEADER d{};IMAGE_NT_HEADERS64 nt{};
 if(!pe(d,nt))return false;
 auto sections=base+d.e_lfanew+sizeof(DWORD)+sizeof(IMAGE_FILE_HEADER)+nt.FileHeader.SizeOfOptionalHeader;
 for(unsigned i=0;i<nt.FileHeader.NumberOfSections;++i){
  IMAGE_SECTION_HEADER s{};if(!get(sections+i*sizeof(s),s))return false;
  if(slot>=base+s.VirtualAddress&&slot+8<=base+s.VirtualAddress+s.Misc.VirtualSize)
   return !memcmp(s.Name,".rdata",6)&&!(s.Characteristics&IMAGE_SCN_MEM_WRITE);
 }
 return false;
}
static bool change(Hook&h,bool install,FILE*f){
 if(GetModuleHandleW(L"WHGame.dll")!=reinterpret_cast<HMODULE>(base))return false;
 MEMORY_BASIC_INFORMATION m{};
 if((h.slot&7)||!section_ok(h.slot)||!VirtualQuery(reinterpret_cast<void*>(h.slot),&m,sizeof m)||
 m.AllocationBase!=reinterpret_cast<void*>(base)||m.Type!=MEM_IMAGE||m.State!=MEM_COMMIT||
 (m.Protect!=PAGE_READONLY&&!( !install&&h.dirtyProtection&&m.Protect==PAGE_READWRITE)))return false;
 uintptr_t old=0;const uintptr_t expected=install?h.original:h.replacement,desired=install?h.replacement:h.original;
 if(!get(h.slot,old)||old!=expected){
  fprintf(f,"HOOK CONFLICT slot=%p expected=%p got=%p; not overwritten\n",(void*)h.slot,(void*)expected,(void*)old);
  if(!install&&h.dirtyProtection){DWORD saved=0;if(VirtualProtect((void*)h.slot,8,PAGE_READONLY,&saved))h.dirtyProtection=false;}
  return false;
 }
 DWORD protect=0;
 if(!VirtualProtect((void*)h.slot,8,PAGE_READWRITE,&protect))return false;
 if(protect!=m.Protect){
  DWORD ignored=0;bool reverted=VirtualProtect((void*)h.slot,8,protect,&ignored)!=0;
  fprintf(f,"HOOK protection changed concurrently; CAS not attempted; reverted=%d\n",int(reverted));
  if(!reverted)h.dirtyProtection=true;
  return false;
 }
 auto prior=InterlockedCompareExchangePointer(reinterpret_cast<void* volatile*>(h.slot),
  reinterpret_cast<void*>(desired),reinterpret_cast<void*>(expected));
 bool swapped=reinterpret_cast<uintptr_t>(prior)==expected;
 if(swapped)h.installed=install;
 DWORD ignored=0;bool protectedAgain=VirtualProtect((void*)h.slot,8,PAGE_READONLY,&ignored)!=0;
 h.dirtyProtection=!protectedAgain;
 fprintf(f,"HOOK %s slot=%p CAS=%s protection=%s\n",install?"INSTALL":"RESTORE",(void*)h.slot,swapped?"PASS":"FAIL",protectedAgain?"PASS":"FAIL");
 return swapped&&protectedAgain;
}
static bool restore(Hook&h,FILE*f){
 if(h.installed)return change(h,false,f);
 if(h.dirtyProtection){
  MEMORY_BASIC_INFORMATION m{};
  if(GetModuleHandleW(L"WHGame.dll")!=reinterpret_cast<HMODULE>(base)||!section_ok(h.slot)||
    !VirtualQuery((void*)h.slot,&m,sizeof m)||m.AllocationBase!=(void*)base||m.State!=MEM_COMMIT||
    m.Type!=MEM_IMAGE||m.Protect!=PAGE_READWRITE)return false;
  DWORD old=0;bool ok=VirtualProtect((void*)h.slot,8,PAGE_READONLY,&old)!=0;h.dirtyProtection=!ok;return ok;
 }
 return true;
}
static bool focus(){DWORD p=0;auto w=GetForegroundWindow();return w&&GetWindowThreadProcessId(w,&p)&&p==GetCurrentProcessId();}
static bool chord(int k){return (GetAsyncKeyState(VK_CONTROL)&0x8000)&&(GetAsyncKeyState(VK_MENU)&0x8000)&&
 !(GetAsyncKeyState(VK_SHIFT)&0x8000)&&(GetAsyncKeyState(k)&0x8000);}
static const char* kind(probe::Kind k){
 switch(k){case probe::Kind::Enter:return "SUBMIT_ENTER";case probe::Kind::Leave:return "SUBMIT_RETURN";
 case probe::Kind::Frame:return "FRAME_SAMPLE";case probe::Kind::BBox:return "NATIVE_BBOX";
 case probe::Kind::WaitEnter:return "WAIT_ENTER";case probe::Kind::WaitLeave:return "WAIT_RETURN";
 case probe::Kind::ReleaseEnter:return "RELEASE_ENTER";case probe::Kind::ReleaseLeave:return "RELEASE_RETURN";
 case probe::Kind::DeleteEnter:return "DELETE_ENTER";case probe::Kind::DeleteLeave:return "DELETE_RETURN";default:return "REJECTED";}
}
// The observer thread alone owns this bitmap and the FILE. No callback
// performs I/O. Periodic bounded draining leaves evidence if the game stops.
static std::array<bool,probe::Capacity> printed{};
static void emit(FILE*f,unsigned i,const probe::Event&e){
  std::fprintf(f,"EVENT n=%u time=%llu qpc=%llu qpcEnd=%llu id=%llu type=%s tid=%u main=%u stage=%u site=%llx parent=%llx grand=%llx node=%p temp=%p object=%p dispatcher=%p reason=%u boxValid=%u box=%.3f,%.3f,%.3f,%.3f,%.3f,%.3f queueValid=%u waiting=%u running=%u passValid=%u general=%u listValid=%u context=%u owner=%p ownerMesh=%p statesValid=%u state0=%p state1=%p raw0=%llu raw1=%llu result=%d flags=%u nodes=",
    i,static_cast<unsigned long long>(e.time),static_cast<unsigned long long>(e.qpc),static_cast<unsigned long long>(e.qpcEnd),static_cast<unsigned long long>(e.id),kind(e.kind),e.tid,seed.tid,unsigned(e.stage),
    static_cast<unsigned long long>(e.caller),static_cast<unsigned long long>(e.parent),static_cast<unsigned long long>(e.grand),
    reinterpret_cast<void*>(e.node),reinterpret_cast<void*>(e.temp),reinterpret_cast<void*>(e.object),reinterpret_cast<void*>(e.dispatcher),e.reason,unsigned(e.boxValid),
    e.box.x0,e.box.y0,e.box.z0,e.box.x1,e.box.y1,e.box.z1,unsigned(e.queueValid),e.waiting,e.running,unsigned(e.passValid),unsigned(e.general),unsigned(e.listValid),e.context,(void*)e.owner,(void*)e.ownerMesh,e.statesValid,
    (void*)e.state0,(void*)e.state1,(unsigned long long)e.raw0,(unsigned long long)e.raw1,e.result,e.flags);
  if(e.listValid)for(unsigned j=0;j<e.nodeCount&&j<probe::QueueSample;++j)std::fprintf(f,"%s%p",j?",":"",reinterpret_cast<void*>(e.nodes[j]));
  std::fprintf(f,"\n");
}
static void drain(FILE*f){
 for(unsigned i=0;i<probe::Capacity;++i){
  if(printed[i])continue;
  probe::Event e{};if(!events.get(i,e))continue;
  emit(f,i,e);printed[i]=true;
 }
 std::fflush(f);
}
static void report(FILE*f){
 const unsigned normalN=events.normal.next.load(std::memory_order_acquire),lifeN=events.life.next.load(std::memory_order_acquire);
 unsigned total=normalN+lifeN, committed=0, enter=0, leave=0, other=0, frames=0,bbox=0;
 for(unsigned i=0;i<probe::Capacity;++i){
  if(i<probe::NormalCapacity?i>=normalN:i-probe::NormalCapacity>=lifeN)continue;
  probe::Event e{};if(!events.get(i,e))continue;++committed;
  if(e.kind==probe::Kind::Enter){++enter;if(e.tid!=seed.tid)++other;}
  if(e.kind==probe::Kind::Leave)++leave;
  if(e.kind==probe::Kind::Frame)++frames;if(e.kind==probe::Kind::BBox)++bbox;
  if(!printed[i]){emit(f,i,e);printed[i]=true;}
 }
 std::fprintf(f,"SUMMARY reserved=%u committed=%u incomplete=%u dropped=%u rejected=%u submitEnter=%u submitReturn=%u nonMain=%u frames=%u bbox=%u inflight=%u registryOverflow=%u\n",
 total,committed,total-committed,events.dropped(),rejectCount.load(),enter,leave,other,frames,bbox,callbacks.load(),tracked.overflow.load());
 std::fprintf(f,"LANES normalReserved=%u normalDropped=%u lifeReserved=%u lifeDropped=%u\n",
 normalN,events.normal.dropped.load(),lifeN,events.life.dropped.load());
 uint64_t counts[13]{};unsigned addresses=0;
 for(auto& x:tracked.entries){
  const auto addr=x.addr.load(std::memory_order_acquire);if(!addr)continue;++addresses;
  const uint64_t a[]={x.publications.load(),x.releaseEnter.load(),x.releaseReturn.load(),x.positive.load(),
  x.zero.load(),x.negative.load(),x.contextual.load(),x.suppressed.load(),x.deleteEnter.load(),x.deleteReturn.load(),
  x.deleteFree.load(),x.nonMainRelease.load(),x.nonMainDelete.load(),x.hot396b2e.load(),x.hot793a1b.load()};
  static_assert(sizeof(a)/sizeof(a[0])==15,"counter schema");
  std::fprintf(f,"MESH_STATS addr=%p",(void*)addr);
  const char* names[]={"pub","releaseEnter","releaseReturn","positive","zero","negative","contextual","suppressed",
  "deleteEnter","deleteReturn","deleteFreeRequested","nonMainRelease","nonMainDelete","hot396b2e","hot793a1b"};
  for(unsigned j=0;j<15;++j){std::fprintf(f," %s=%llu",names[j],(unsigned long long)a[j]);if(j<13)counts[j]+=a[j];}
  std::fprintf(f,"\n");
 }
 std::fprintf(f,"LIFE_TOTAL addresses=%u pub=%llu releaseEnter=%llu releaseReturn=%llu positive=%llu zero=%llu negative=%llu contextual=%llu suppressed=%llu deleteEnter=%llu deleteReturn=%llu deleteFreeRequested=%llu nonMainRelease=%llu nonMainDelete=%llu\n",
 addresses,(unsigned long long)counts[0],(unsigned long long)counts[1],(unsigned long long)counts[2],
 (unsigned long long)counts[3],(unsigned long long)counts[4],(unsigned long long)counts[5],(unsigned long long)counts[6],
 (unsigned long long)counts[7],(unsigned long long)counts[8],(unsigned long long)counts[9],(unsigned long long)counts[10],
 (unsigned long long)counts[11],(unsigned long long)counts[12]);
 std::fprintf(f,"VERDICT %s; CPU_OWNER_AND_LIFETIME_OBSERVATIONS_REQUIRE_ANALYSIS; WORKER_EXECUTION_THREAD_UNVERIFIED; GPU_UNVERIFIED; REBUILD_BLOCKED\n",
 other?"NON_MAIN_SUBMISSION_OBSERVED":enter?"SUBMISSION_OBSERVED_NOT_PROOF":"NO_SUBMISSION_OBSERVED_NOT_PROOF");
 std::fflush(f);
}
static DWORD WINAPI run(void*){
 HMODULE pin=nullptr;
 if(!GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS|GET_MODULE_HANDLE_EX_FLAG_PIN,reinterpret_cast<LPCWSTR>(self),&pin))return 0;
 wchar_t path[MAX_PATH]{};
 DWORD len=GetModuleFileNameW(self,path,MAX_PATH);if(!len||len>=MAX_PATH)return 0;
 auto sep=std::wcsrchr(path,L'\\');if(!sep||wcscpy_s(sep+1,MAX_PATH-(sep+1-path),L"ArchitectTerrainLifecycleRev5.log"))return 0;
 FILE*f=nullptr;if(_wfopen_s(&f,path,L"w")||!f)return 0;
 std::fprintf(f,"ALPHA12 REV5 Lifecycle Observer | 60s | normal 8192 life 2048 | address stats | NO CDB | REBUILD_BLOCKED\n");std::fflush(f);
 for(unsigned i=0;i<120&&!base;++i){base=reinterpret_cast<uintptr_t>(GetModuleHandleW(L"WHGame.dll"));if(!base)Sleep(1000);}
 if(!base||!verify(f)){std::fprintf(f,"STOP unsupported build or conflicting hook\n");std::fclose(f);return 0;}
 std::fprintf(f,"READY Ctrl+Alt+Backspace start after load; Ctrl+Alt+L stop; one session per process\n");std::fflush(f);
 bool armed=false,ready=false;unsigned attempts=0;
 while(GetModuleHandleW(L"WHGame.dll")==reinterpret_cast<HMODULE>(base)){
  bool down=chord(VK_BACK);if(!down)armed=true;
  if(armed&&down&&focus()){
   armed=false;World a{},b{};++attempts;
   if(world(a)&&world(b)&&same(a,b)&&verify(f)){seed=a;ready=true;break;}
   std::fprintf(f,"REFUSE world not running / originals conflict; retry in loaded world\n");std::fflush(f);if(attempts>=8)break;
  }
  Sleep(75);
 }
 if(!ready){std::fclose(f);return 0;}
 submitOriginal.store(reinterpret_cast<Submit>(base+JobFn),std::memory_order_release);
 renderOriginal.store(reinterpret_cast<Render>(base+RenderFn),std::memory_order_release);
 bboxOriginal.store(reinterpret_cast<BBox>(base+BBoxFn),std::memory_order_release);
 waitOriginal.store(reinterpret_cast<Wait>(base+WaitFn),std::memory_order_release);
 releaseOriginal.store(reinterpret_cast<Release>(base+ReleaseFn),std::memory_order_release);
 deleteOriginal.store(reinterpret_cast<Delete>(base+DeleteFn),std::memory_order_release);
 Hook wait{base+JobVT+3*8,base+WaitFn,reinterpret_cast<uintptr_t>(&on_wait)};
 Hook release{base+MeshVT+2*8,base+ReleaseFn,reinterpret_cast<uintptr_t>(&on_release)};
 Hook deletion{base+MeshVT,base+DeleteFn,reinterpret_cast<uintptr_t>(&on_delete)};
 Hook job{base+JobVT+2*8,base+JobFn,reinterpret_cast<uintptr_t>(&on_submit)};
 Hook render{base+RenderVT+165*8,base+RenderFn,reinterpret_cast<uintptr_t>(&on_render)};
 Hook bbox{base+MeshVT+36*8,base+BBoxFn,reinterpret_cast<uintptr_t>(&on_bbox)};
 if(change(render,true,f)&&change(bbox,true,f)&&change(job,true,f)&&change(wait,true,f)&&change(release,true,f)&&change(deletion,true,f)&&world_same()){
  const auto t=GetTickCount64();startMs.store(t,std::memory_order_relaxed);
  LARGE_INTEGER frequency{};QueryPerformanceFrequency(&frequency);
  std::fprintf(f,"QPC frequency=%llu\n",static_cast<unsigned long long>(frequency.QuadPart));
  std::fprintf(f,"NATIVE_RENDER_TID_SNAPSHOT tid=%u (0=unknown)\n",native_render_tid());
  std::fprintf(f,"BEGIN tick=%llu main=%u manager=%p terrain=%p root=%p dispatcher=%p\n",
   static_cast<unsigned long long>(t),seed.tid,(void*)seed.manager,(void*)seed.terrain,(void*)seed.root,(void*)seed.dispatcher);
  std::fflush(f);active.store(true,std::memory_order_release);MessageBeep(MB_OK);
  const char*why="TIMEOUT";uint64_t lost=0,nextDrain=t+2000;
  while(active.load(std::memory_order_acquire)){
   auto now=GetTickCount64();
   if(probe::expired(now,t))break;

   if(focus()&&chord('L')){why="CANCEL";break;}
   if(!focus()){if(!lost)lost=now;if(now-lost>=3000){why="FOCUS_LOST";break;}}else lost=0;
   if(!world_same()){why="WORLD_CHANGED";break;}
   if(now>=nextDrain){drain(f);nextDrain=now+2000;}
   Sleep(50);
  }

  active.store(false,std::memory_order_release);std::fprintf(f,"END reason=%s\n",why);
  std::fprintf(f,"CAPTURE elapsedMs=%llu\n",(unsigned long long)(GetTickCount64()-t));
 }else std::fprintf(f,"REFUSE incomplete hook install or world changed\n");
 active.store(false,std::memory_order_release);
 std::fprintf(f,"STOP_CAPTURE qpc=%llu\n",(unsigned long long)stamp());
 bool d=restore(deletion,f),r=restore(release,f),w=restore(wait,f);
 bool a=restore(job,f),b=restore(bbox,f),c=restore(render,f);
 auto check=[&](Hook&h,const char*name){
  uintptr_t ptr=0;MEMORY_BASIC_INFORMATION m{};
  bool ok=get(h.slot,ptr)&&ptr==h.original&&VirtualQuery((void*)h.slot,&m,sizeof m)&&m.Protect==PAGE_READONLY;
  std::fprintf(f,"RESTORE_CHECK %s %s\n",name,ok?"PASS":"FAIL");return ok;
 };
 d=check(deletion,"delete")&&d;r=check(release,"release")&&r;w=check(wait,"wait")&&w;
 a=check(job,"job")&&a;b=check(bbox,"bbox")&&b;c=check(render,"frame")&&c;
 std::fprintf(f,"RESTORE job=%s bbox=%s frame=%s wait=%s release=%s delete=%s\n",a?"PASS":"FAIL",b?"PASS":"FAIL",c?"PASS":"FAIL",w?"PASS":"FAIL",r?"PASS":"FAIL",d?"PASS":"FAIL");
 if(!a||!b||!c||!w||!r||!d)std::fprintf(f,"RESTART REQUIRED: restoration conflict/protection failure\n");
 // Inflight writers can finish without invalid memory. No buffers are freed or reused;
 // late commits missed by report are explicitly incomplete, not evidence.
 for(unsigned i=0;i<25&&callbacks.load(std::memory_order_acquire);++i)Sleep(10);
 report(f);std::fclose(f);MessageBeep(MB_ICONASTERISK);return 0;
}
BOOL WINAPI DllMain(HINSTANCE dll,DWORD reason,LPVOID){
 if(reason==DLL_PROCESS_ATTACH){self=dll;HANDLE h=CreateThread(nullptr,0,run,nullptr,0,nullptr);if(h)CloseHandle(h);}
 return TRUE;
}
