#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#ifdef _MSC_VER
#include <intrin.h>
#define FP_RETURN_ADDRESS() _ReturnAddress()
#define FP_NOINLINE __declspec(noinline)
#else
#define FP_RETURN_ADDRESS() __builtin_return_address(0)
#define FP_NOINLINE __attribute__((noinline))
#endif
#include <cstdio>
#include <cwchar>
#include <cstdlib>
#include "frame_anchors.hpp"
#include "frame_core.hpp"
#include "trace_core.hpp"
static_assert(sizeof(void*)==8,"x64 only");
static_assert(std::atomic<uint64_t>::is_always_lock_free,"lock-free events required");
#include "life_anchors.hpp"
#include "life_core.hpp"
#include "core_anchors.hpp"
#include "terrain_gate.hpp"
#include "brush_core.hpp"
#include "status_win.hpp"
using Release=int32_t(*)(void*);
using Delete=void*(*)(void*,uint32_t);
using BBox=void(*)(void*,const void*,const void*);
using Render=void(*)(void*,uint32_t,uint32_t,void*);
static std::atomic<Release> releaseOriginal{nullptr};
static std::atomic<Delete> deleteOriginal{nullptr};
static std::atomic<BBox> bboxOriginal{nullptr};
static std::atomic<Render> renderOriginal{nullptr};
static HMODULE self=nullptr;
static uintptr_t base=0;
static std::atomic<bool> active{false};
static std::atomic<uint64_t> calls{0};
static std::atomic<uint32_t> renderTid{0};
static life::Buffer<32768> events;
static core::AddressHistory<256> baseAddresses;
static core::AddressHistory<1024> detailAddresses;
static std::atomic<uint64_t> releaseTotals[5]{},deleteTotal{0},deleteDeferred{0},buildTotal{0};
static uint64_t nativeFrames=0, lastSampleMs=0;
static std::atomic<uint64_t> frameTotal{0}, scanWindows{0}, scanAdvances{0};
static std::mutex hudMutex;
static HudState hudState{};
static unload::Sample previousScan{};
static bool previousWindow=false;

static unsigned release_group(uintptr_t r){
 switch(r){case 0x396b2e:return 0;case 0x509e87:return 1;case 0x3c8b65:return 2;case 0x521bf2:return 3;default:return 4;}
}
static uintptr_t relative(uintptr_t r){return r>=base&&r-base<0x5b2b000?r-base:0;}

static uint64_t stamp() noexcept {LARGE_INTEGER q{};return QueryPerformanceCounter(&q)?uint64_t(q.QuadPart):0;}
struct World {uintptr_t system=0,terrain=0,root=0,dispatcher=0;uint32_t tid=0;};
static World seed{};
static int targetX=-1,targetY=-1;
static double previewRadius=3,previewStrength=.5;
static bool previewConfig=true;
static bool world(World&w){
 int state=-1;
 return get(base+frame::MainTid,w.tid)&&w.tid&&system_read(base,w.system,state)&&state==13&&
 get(base+0x54950a0,w.terrain)&&w.terrain&&get(w.terrain+0x28,w.root)&&w.root&&
 get(w.terrain+0x238,w.dispatcher)&&w.dispatcher;
}
static bool same_world(const World&a,const World&b){
 return a.system==b.system&&a.terrain==b.terrain&&a.root==b.root&&a.dispatcher==b.dispatcher&&a.tid==b.tid;
}
static bool queue_headers(frame::Event&e){
 World a{},b{};trace::VecHeader h[2]{},h2[2]{};size_t n[2]{};
 if(!world(a)||!same_world(a,seed)||e.tid!=a.tid)return false;
 for(unsigned i=0;i<2;++i)
  if(!get(a.dispatcher+0x10+i*0x18,h[i])||!trace::count(h[i],n[i]))return false;
 for(unsigned i=0;i<2;++i)
  if(!get(a.dispatcher+0x10+i*0x18,h2[i])||!trace::same_vec(h[i],h2[i]))return false;
 if(!world(b)||!same_world(a,b))return false;
 e.terrain=a.terrain;e.root=a.root;e.dispatcher=a.dispatcher;
 e.waiting=uint32_t(n[0]);e.running=uint32_t(n[1]);return true;
}
static uint32_t render_thread(){
 uintptr_t r=0,c=0,r2=0,c2=0;uint32_t tid=0,tid2=0;
 if(!get(base+life::InternalRenderer,r)||!r||!get(r+0xf8,c)||!c||
 !get(c+0xf0,tid)||!tid||!get(c+0xf0,tid2)||tid!=tid2||
 !get(r+0xf8,c2)||c!=c2||!get(base+life::InternalRenderer,r2)||r!=r2)return 0;
 return tid;
}
struct Links {uintptr_t next,prev;};
static bool buckets(uint8_t&mask){
 Links x[4]{},y[4]{};
 for(unsigned i=0;i<4;i++)if(!get(base+life::Buckets+i*16,x[i]))return false;
 for(unsigned i=0;i<4;i++)if(!get(base+life::Buckets+i*16,y[i]))return false;
 if(memcmp(x,y,sizeof x))return false;
 mask=0;
 for(unsigned i=0;i<4;i++){
  auto head=base+life::Buckets+i*16;
  if(!x[i].next||!x[i].prev||(x[i].next==head)!=(x[i].prev==head))return false;
  if(x[i].next!=head)mask|=uint8_t(1u<<i);
 }
 return true;
}
static bool choose_target(){
 Runtime rt{base};Layout l{};float a[23]{},b[23]{};
 if(!rt.current(l)||l.terrain!=seed.terrain||
 !read(l.system+0x288,a,sizeof a)||!read(l.system+0x288,b,sizeof b)||memcmp(a,b,sizeof a))return false;
 float x=a[3],y=a[7];
 if(!std::isfinite(x)||!std::isfinite(y)||x<0||y<0||x>=4096||y>=4096)return false;
 targetX=int(x/64);targetY=int(y/64);return true;
}
constexpr unsigned MaxSurfaces=128;
struct Surface {uintptr_t material,mesh[3];};
static_assert(sizeof(Surface)==32,"surface ABI");
struct Target {
 uintptr_t node=0,owner=0,mesh=0,job=0,first=0,last=0;
 uint32_t lastUsed=0,count=0;
 std::array<Surface,MaxSurfaces> list{};
};
static bool target_sample(Target& t){
 if(targetX<0||targetY<0)return false;
 Runtime rt{base};Layout l{};Node n{};
 if(!rt.current(l)||l.terrain!=seed.terrain||l.root!=seed.root||
 !rt.locate(l,targetX,targetY,t.node,n)||!get(t.node+0xe0,t.owner)||!get(t.node+0xa0,t.job)||
 !get(t.node+0x90,t.lastUsed)||!get(t.node+0xa8,t.first)||!get(t.node+0xb0,t.last))return false;
 if(t.owner&&!get(t.owner+0x830,t.mesh))return false;
 if(t.first>t.last||((!t.first)!=(!t.last))||(t.last-t.first)%sizeof(Surface)||
 (t.last-t.first)/sizeof(Surface)>MaxSurfaces)return false;
 t.count=uint32_t((t.last-t.first)/sizeof(Surface));
 if(t.count&&!read(t.first,t.list.data(),t.count*sizeof(Surface)))return false;
 return true;
}
static bool target_equal(Target const&a,Target const&b){
 return a.node==b.node&&a.owner==b.owner&&a.mesh==b.mesh&&a.job==b.job&&a.lastUsed==b.lastUsed&&
 a.first==b.first&&a.last==b.last&&a.count==b.count&&!memcmp(a.list.data(),b.list.data(),a.count*sizeof(Surface));
}
static void target_snapshot(life::Event&e){
 Target a{},b{};
 if(!target_sample(a)||!target_sample(b)||!target_equal(a,b))return;
 e.targetValid=true;e.targetNode=a.node;e.targetOwner=a.owner;e.targetMesh=a.mesh;e.targetJob=a.job;
 e.lastUsed=a.lastUsed;e.surfaces=a.count;e.hasMesh=a.mesh!=0;
 baseAddresses.add(a.mesh);
 uint64_t hash=14695981039346656037ull;
 for(unsigned i=0;i<a.count;++i)for(auto p:a.list[i].mesh){detailAddresses.add(p);e.hasMesh|=p!=0;hash=(hash^uint64_t(p))*1099511628211ull;}
 e.surfaceHash=hash;
 std::array<float,7> box{},box2{};
 if(read(a.node+0x12c,box.data(),sizeof box)&&read(a.node+0x12c,box2.data(),sizeof box2)&&box==box2)
  e.unloadInfo.boxValid=unload::bounds(box,targetX,targetY,e.unloadInfo.bounds);
 float cam[12]{},second[12]{};
 if(read(seed.system+0x288,cam,sizeof cam)&&read(seed.system+0x288,second,sizeof second)&&!memcmp(cam,second,sizeof cam)&&
 std::isfinite(cam[3])&&std::isfinite(cam[7])){
  e.unloadInfo.system={cam[3],cam[7],cam[11]};e.unloadInfo.systemValid=unload::finite_pos(e.unloadInfo.system);
  double x=cam[3]-(targetX*64+32),y=cam[7]-(targetY*64+32);
  if(std::abs(x)<10000&&std::abs(y)<10000)e.cameraDistance=float(std::hypot(x,y));
 }
}
// Scanner cursor is a boundary observation, never a proof of a particular node call.
static unload::Sample scan_state(){
 unload::Sample v{};unload::Cursor c{},d{};uint8_t l=0,l2=0,show=0,show2=0;
 uintptr_t engine=0,engine2=0;
 if(get(base+0x491e0ec,c)&&get(seed.root+0x8b,l)&&get(base+0x491e0ec,d)&&
    get(seed.root+0x8b,l2)&&l==l2&&unload::eq(c,d)&&unload::valid(c,l)){
  v.scanValid=true;v.cursor=c;v.maxLevel=l;
  auto w=unload::window(c,l,targetX,targetY);v.window=w.contains;v.expected=w.end;
 }
 if(get(base+0x5495100,engine)&&engine&&get(engine+0x3b8,show)&&get(engine+0x3b8,show2)&&
    get(base+0x5495100,engine2)&&engine==engine2&&show==show2)v.surface=show?1:0;
 return v;
}
static void pass_snapshot(unload::Sample&v,uintptr_t pass){
 std::array<unsigned char,0x30> a{},b{};uintptr_t cam=0;float c[12]{},d[12]{};
 if(!read(pass,a.data(),a.size())||!read(pass,b.data(),b.size())||a!=b)return;
 memcpy(&cam,a.data()+0x18,8);memcpy(&v.zoom,a.data()+8,4);
 if(!cam||!read(cam,c,sizeof c)||!read(cam,d,sizeof d)||memcmp(c,d,sizeof c)||
    !read(pass,b.data(),b.size())||a!=b)return;
 v.pass={c[3],c[7],c[11]};
 v.general=!a[1]&&!a[2]&&!a[0x2d];
 v.passValid=unload::finite_pos(v.pass)&&std::isfinite(v.zoom)&&v.zoom>0&&v.zoom<1000.f;
}
static bool timer_snapshot(int32_t& now){
 uintptr_t t=0,t2=0,vt=0,vt2=0,fn=0;int64_t tick=0,tick2=0;
 if(!get(base+0x492b880,t)||!t||!get(t,vt)||vt!=base+0x3a6c250||
    !get(vt+24,fn)||fn!=base+0x509eb0||!get(t+0x10,tick)||!get(t+0x10,tick2)||tick!=tick2||
    !get(t,vt2)||vt!=vt2||!get(base+0x492b880,t2)||t!=t2)return false;
 return unload::timer_seconds(tick,1e-5f,now);
}
static void evaluate(life::Event& e,uintptr_t pass,unload::Sample v){
 auto b=e.unloadInfo;v.bounds=b.bounds;v.boxValid=b.boxValid;v.system=b.system;v.systemValid=b.systemValid;
 pass_snapshot(v,pass);
 if(v.passValid&&v.boxValid){v.rawDist=unload::distance(v.pass,v.bounds);v.scaled=v.rawDist*v.zoom;}
 if(e.targetValid&&e.lastUsed<=0x7fffffffu&&timer_snapshot(v.now))v.age=unload::age(v.now,int32_t(e.lastUsed));
 bool hasMesh=e.hasMesh;
 v.why=e.targetValid?unload::reason(v.passValid,v.general,v.surface,v.age,v.scaled,hasMesh):unload::Unknown;
 e.unloadInfo=v;
}
// CPU preview on copied height data. No live writer; all four modes + journal use private memory.
static bool config_double(const wchar_t*path,const wchar_t*key,const wchar_t*def,double lo,double hi,double&out){
 wchar_t buf[64]{};auto n=GetPrivateProfileStringW(L"Preview",key,def,buf,64,path);
 if(!n||n>=63)return false;wchar_t*end=nullptr;double x=std::wcstod(buf,&end);
 if(end==buf||*end||!std::isfinite(x)||x<lo||x>hi)return false;out=x;return true;
}
static void preview(FILE*f){
 if(!previewConfig){fprintf(f,"PREVIEW SKIP invalid radius/strength config\n");return;}
 fprintf(f,"PREVIEW config radius=%.3f strength=%.3f metres per stamp; center of fixed sector\n",previewRadius,previewStrength);
 Runtime rt{base};Layout a{},b{};Node n{},n2{};uintptr_t p=0,p2=0;
 brush::Image image{},second{};
 if(!rt.current(a)||a.terrain!=seed.terrain||!rt.locate(a,targetX,targetY,p,n)||n.lod!=0||
 n.size!=65||!node_shape(n,a)||!rt.copy(n.samples,image.data(),image.size())||
 !compare_node(n,a,targetX,targetY,image.data()).pass(n.step)||!rt.current(b)||!same(a,b)||
 !rt.locate(b,targetX,targetY,p2,n2)||p2!=p||!at::same_node(n,n2)||
 !rt.copy(n2.samples,second.data(),second.size())||image!=second||
 !rt.locate(b,targetX,targetY,p2,n2)||p2!=p||!at::same_node(n,n2)||!rt.current(b)||!same(a,b)){
  fprintf(f,"PREVIEW SKIP unverified sector snapshot\n");return;
 }
 brush::Format fmt{n.base,n.step};brush::Key key{1,targetX,targetY,fmt};
 for(unsigned m=0;m<4;++m){
  brush::Params prm{brush::Mode(m),32,32,previewRadius,previewStrength,brush::z(image[brush::index(32,32)],fmt)};
  brush::Plan plan{};auto status=brush::plan(image,fmt,prm,plan);
  if(status!=brush::Status::Ok){fprintf(f,"PREVIEW mode=%u status=%u (no live writes)\n",m,unsigned(status));continue;}
  auto privateImage=image;brush::Journal journal(key);
  bool pass=journal.apply(key,plan,privateImage)==brush::Status::Ok&&journal.undo(key,privateImage)==brush::Status::Ok&&privateImage==image&&
  journal.redo(key,privateImage)==brush::Status::Ok&&privateImage==plan.after&&journal.undo(key,privateImage)==brush::Status::Ok&&privateImage==image;
  fprintf(f,"PREVIEW mode=%u changed=%u minDelta=%.4f maxDelta=%.4f undoRedo=%s (private copy only)\n",m,plan.changed,plan.minDelta,plan.maxDelta,pass?"PASS":"FAIL");
 }
}
static life::Event make(life::Kind k,uint64_t id,uintptr_t instance,uintptr_t caller,uint64_t begin) noexcept{
 life::Event e{};e.begin=begin;e.end=stamp();e.id=id;e.kind=k;e.self=instance;
 e.caller=relative(caller);
 e.tid=GetCurrentThreadId();e.main=seed.tid;e.render=renderTid.load(std::memory_order_relaxed);return e;
}
static unload::Sample frame_event(life::Kind k,uint64_t id,uintptr_t p,uintptr_t ret,uint64_t t,uintptr_t pass,unload::Sample scan){
 if(!active.load(std::memory_order_acquire))return {};
 renderTid.store(render_thread(),std::memory_order_relaxed);
 auto e=make(k,id,p,ret,t);frame::Event q{};q.tid=e.tid;
 e.queues=queue_headers(q);e.waiting=q.waiting;e.running=q.running;e.bucketsValid=buckets(e.buckets);
 if(e.caller==frame::RenderReturn&&e.tid==seed.tid)target_snapshot(e);
 evaluate(e,pass,scan);
 events.put(e);
 if(k==life::Kind::FrameLeave&&hudMutex.try_lock()){
  hudState={e.unloadInfo,GetTickCount64(),nativeFrames,targetX,targetY};hudMutex.unlock();
 }
 return e.unloadInfo;
}
static FP_NOINLINE int32_t on_release(void*p){
 const auto ret=reinterpret_cast<uintptr_t>(FP_RETURN_ADDRESS()), ptr=reinterpret_cast<uintptr_t>(p);
 auto fn=releaseOriginal.load(std::memory_order_acquire);
 if(!active.load(std::memory_order_acquire))return fn(p);
 bool primary=baseAddresses.contains(ptr),detail=detailAddresses.contains(ptr);
 const auto t=(primary||detail)?stamp():0;const int32_t result=fn(p);
 if(!active.load(std::memory_order_acquire))return result;
 unsigned group=release_group(relative(ret));
 if(result==0)releaseTotals[group].fetch_add(1,std::memory_order_relaxed);
 // Only retain events matched against observed target addresses. No object access after Release.
 if((primary||detail)&&(result==0||group==1||group==2||group==3)){
  auto e=make(result==0?life::Kind::ReleaseZero:life::Kind::ReleaseOther,calls.fetch_add(1,std::memory_order_relaxed)+1,ptr,ret,t);
  e.targetBaseMatch=primary;e.targetDetailMatch=detail;e.releaseResult=result;events.put(e);
 }
 return result;
}
static FP_NOINLINE void* on_delete(void*p,uint32_t flags){
 const auto ret=reinterpret_cast<uintptr_t>(FP_RETURN_ADDRESS()),ptr=reinterpret_cast<uintptr_t>(p);
 auto fn=deleteOriginal.load(std::memory_order_acquire);
 if(!active.load(std::memory_order_acquire))return fn(p,flags);
 deleteTotal.fetch_add(1,std::memory_order_relaxed);
 if(life::deferred(relative(ret)))deleteDeferred.fetch_add(1,std::memory_order_relaxed);
 bool primary=baseAddresses.contains(ptr),detail=detailAddresses.contains(ptr);
 if(!primary&&!detail)return fn(p,flags);
 auto t=stamp(),id=calls.fetch_add(1,std::memory_order_relaxed)+1;
 auto e=make(life::Kind::DeleteEnter,id,ptr,ret,t);e.flags=flags;e.targetBaseMatch=primary;e.targetDetailMatch=detail;events.put(e);
 auto result=fn(p,flags);
 if(active.load(std::memory_order_acquire)){e=make(life::Kind::DeleteLeave,id,ptr,ret,t);e.flags=flags;e.targetBaseMatch=primary;e.targetDetailMatch=detail;events.put(e);}
 return result;
}
// Observes a verified normal engine call after mesh transfer; never invokes SetBBox on its own.
static FP_NOINLINE void on_bbox(void*p,const void*mn,const void*mx){
 auto fn=bboxOriginal.load(std::memory_order_acquire);
 uintptr_t ret=reinterpret_cast<uintptr_t>(FP_RETURN_ADDRESS()),ptr=reinterpret_cast<uintptr_t>(p);
 if(!active.load(std::memory_order_acquire)||relative(ret)!=0x523f10){fn(p,mn,mx);return;}
 buildTotal.fetch_add(1,std::memory_order_relaxed);
 std::array<float,6> box{};bool valid=read(reinterpret_cast<uintptr_t>(mn),box.data(),12)&&read(reinterpret_cast<uintptr_t>(mx),box.data()+3,12);
 bool match=valid&&core::bbox_matches_sector(targetX,targetY,box);
 bool primary=baseAddresses.contains(ptr),detail=detailAddresses.contains(ptr);
 auto t=(match||primary||detail)?stamp():0;
 fn(p,mn,mx);
 if((match||primary||detail)&&active.load(std::memory_order_acquire)){
  auto e=make(life::Kind::BuildBBox,calls.fetch_add(1,std::memory_order_relaxed)+1,ptr,ret,t);
  e.bboxMatch=match;e.targetBaseMatch=primary;e.targetDetailMatch=detail;e.box=box;events.put(e);
 }
}
static FP_NOINLINE void on_render(void*p,uint32_t a,uint32_t b,void*c){
 const auto ret=reinterpret_cast<uintptr_t>(FP_RETURN_ADDRESS()),ptr=reinterpret_cast<uintptr_t>(p);
 auto fn=renderOriginal.load(std::memory_order_acquire);
 if(!active.load(std::memory_order_acquire)||relative(ret)!=frame::RenderReturn||GetCurrentThreadId()!=seed.tid){fn(p,a,b,c);return;}
 // Native-frame observation. Full snapshots only at 4 Hz or when the next
 // scanner window may contain our sector; retain the following boundary too.
 ++nativeFrames;frameTotal.fetch_add(1,std::memory_order_relaxed);
 auto pre=scan_state();
 pre.priorWindow=previousWindow;
 pre.priorAdvance=previousWindow&&previousScan.passValid&&previousScan.general&&previousScan.surface==1&&pre.scanValid&&unload::eq(pre.cursor,previousScan.expected);
 if(pre.priorAdvance)scanAdvances.fetch_add(1,std::memory_order_relaxed);
 auto now=GetTickCount64();
 bool sample=pre.window||previousWindow||now-lastSampleMs>=250;
 uint64_t id=0,t=stamp();
 if(sample){id=calls.fetch_add(1,std::memory_order_relaxed)+1;frame_event(life::Kind::FrameEnter,id,ptr,ret,t,reinterpret_cast<uintptr_t>(c),pre);}
 fn(p,a,b,c);
 if(!active.load(std::memory_order_acquire))return;
 auto post=scan_state();post.priorWindow=pre.priorWindow;post.priorAdvance=pre.priorAdvance;
 if(post.window)scanWindows.fetch_add(1,std::memory_order_relaxed);
 if(sample||post.window){
  if(!id)id=calls.fetch_add(1,std::memory_order_relaxed)+1;
  previousScan=frame_event(life::Kind::FrameLeave,id,ptr,ret,t,reinterpret_cast<uintptr_t>(c),post);
  lastSampleMs=now;
 }else previousScan=post;
 previousWindow=post.window;

}
struct Hook {uintptr_t slot=0,original=0,replacement=0;bool installed=false,dirtyProtection=false;};
static bool section_ok(uintptr_t slot){
 IMAGE_DOS_HEADER d{};IMAGE_NT_HEADERS64 nt{};
 if(!get(base,d)||!get(base+d.e_lfanew,nt))return false;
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
static bool live_instances(){
 uintptr_t a=0,r=0,v=0,s=0;
 return get(base+frame::Framework,a)&&a&&get(a,v)&&v==base+frame::ActionVT&&
 get(a+0x48,s)&&s==seed.system&&get(base+frame::Renderer,r)&&r&&get(r,v)&&v==base+frame::RenderVT;
}
static void report(FILE*f){
 uint64_t total=events.next.load(std::memory_order_acquire);
 size_t n=size_t((std::min)(total,uint64_t(events.slots.size())));
 unsigned count[7]{}, targetValid=0,baseChanges=0,ownerChanges=0,baseRelease=0,baseDelete=0, deferred=0, onRender=0, unknown=0, busy=0, valid=0, missing=0, bucketNonempty=0;
 uintptr_t previousMesh=0,previousOwner=0;bool previous=false;float maxDistance=-1;
 for(size_t i=0;i<n;++i){
  life::Event e{};if(!events.get(i,e)){++missing;continue;}
  ++count[unsigned(e.kind)];
  if(e.targetValid){++targetValid;if(previous){baseChanges+=e.targetMesh!=previousMesh;ownerChanges+=e.targetOwner!=previousOwner;}
  previous=true;previousMesh=e.targetMesh;previousOwner=e.targetOwner;maxDistance=(std::max)(maxDistance,e.cameraDistance);}
  baseRelease+=e.targetBaseMatch&&e.kind==life::Kind::ReleaseZero;
  baseDelete+=e.targetBaseMatch&&e.kind==life::Kind::DeleteEnter;
  bool isDelete=e.kind==life::Kind::DeleteEnter&&life::deferred(e.caller);
  deferred+=isDelete;onRender+=isDelete&&life::known_thread(e.tid,e.render);unknown+=isDelete&&!e.render;
  valid+=e.queues;busy+=e.queues&&(e.waiting||e.running);bucketNonempty+=e.bucketsValid&&e.buckets;
  fprintf(f,"EVENT %zu kind=%u id=%llu begin=%llu end=%llu self=%p callerRVA=%llx tid=%u main=%u render=%u queues=%d waiting=%u running=%u bucketsValid=%d buckets=%02x flags=%u targetValid=%d targetNode=%p targetOwner=%p targetMesh=%p targetJob=%p surfaces=%u surfaceHash=%llx lastUsed=%u cameraDistance=%.2f baseMatch=%d detailMatch=%d releaseResult=%d bboxMatch=%d box=%.2f,%.2f,%.2f,%.2f,%.2f,%.2f\n",
  i,unsigned(e.kind),(unsigned long long)e.id,(unsigned long long)e.begin,(unsigned long long)e.end,(void*)e.self,(unsigned long long)e.caller,
  e.tid,e.main,e.render,int(e.queues),e.waiting,e.running,int(e.bucketsValid),unsigned(e.buckets),e.flags,int(e.targetValid),(void*)e.targetNode,(void*)e.targetOwner,(void*)e.targetMesh,(void*)e.targetJob,e.surfaces,(unsigned long long)e.surfaceHash,e.lastUsed,e.cameraDistance,int(e.targetBaseMatch),int(e.targetDetailMatch),e.releaseResult,int(e.bboxMatch),e.box[0],e.box[1],e.box[2],e.box[3],e.box[4],e.box[5]);
  if(e.kind==life::Kind::FrameEnter||e.kind==life::Kind::FrameLeave){
   const auto&v=e.unloadInfo;
   fprintf(f,"UNLOAD id=%llu kind=%u passValid=%d general=%d surface=%d systemValid=%d boxValid=%d scanValid=%d pass=%.3f,%.3f,%.3f system=%.3f,%.3f,%.3f bbox=%.3f,%.3f,%.3f,%.3f,%.3f,%.3f zoom=%.6f raw=%.3f effective=%.3f now=%d age=%d cursor=%u,%u,%u maxLevel=%u window=%d next=%u,%u,%u priorWindow=%d priorAdvance=%d reason=%s\n",
    (unsigned long long)e.id,unsigned(e.kind),int(v.passValid),int(v.general),v.surface,int(v.systemValid),int(v.boxValid),int(v.scanValid),
    v.pass[0],v.pass[1],v.pass[2],v.system[0],v.system[1],v.system[2],v.bounds[0],v.bounds[1],v.bounds[2],v.bounds[3],v.bounds[4],v.bounds[5],v.zoom,v.rawDist,v.scaled,v.now,v.age,
    v.cursor.level,v.cursor.x,v.cursor.y,v.maxLevel,int(v.window),v.expected.level,v.expected.x,v.expected.y,int(v.priorWindow),int(v.priorAdvance),unload::label(v.why));
  }
 }
 fprintf(f,"SUMMARY frameEnter=%u frameLeave=%u releaseZero=%u deleteEnter=%u deleteLeave=%u deferred=%u deferredOnRender=%u deferredUnknownThread=%u queueValid=%u busy=%u bucketNonempty=%u dropped=%llu uncommitted=%u\n",
 count[0],count[1],count[2],count[3],count[4],deferred,onRender,unknown,valid,busy,bucketNonempty,(unsigned long long)(total-n),missing);
 fprintf(f,"FILTER globalZero generic=%llu unloadSurface=%llu smartAssign=%llu moveAssign=%llu other=%llu globalDelete=%llu globalDeferred=%llu nativeBuildBBox=%llu\n",
  (unsigned long long)releaseTotals[0].load(),(unsigned long long)releaseTotals[1].load(),(unsigned long long)releaseTotals[2].load(),(unsigned long long)releaseTotals[3].load(),(unsigned long long)releaseTotals[4].load(),(unsigned long long)deleteTotal.load(),(unsigned long long)deleteDeferred.load(),(unsigned long long)buildTotal.load());
 fprintf(f,"TARGET SUMMARY valid=%u baseAddresses=%zu detailAddresses=%zu historyOverflow=%d baseChanges=%u ownerChanges=%u baseReleaseZero=%u baseDeleteEnter=%u releaseOther=%u targetBuildBBox=%u maxCameraDistance=%.2f\n",
 targetValid,baseAddresses.size(),detailAddresses.size(),int(baseAddresses.overflow()||detailAddresses.overflow()),baseChanges,ownerChanges,baseRelease,baseDelete,count[5],count[6],maxDistance);
 fprintf(f,"SCAN nativeFrames=%llu predictedWindows=%llu candidateAdvances=%llu (not proof of node visit)\n",(unsigned long long)frameTotal.load(),(unsigned long long)scanWindows.load(),(unsigned long long)scanAdvances.load());
 fprintf(f,"STAGES build=PASS world=observed nativeFrame=%s target=%s releaseCandidates=%u destroyCandidates=%u recreateAddressTransitions=%u jobOwnership=UNKNOWN renderFence=UNKNOWN rollback=PRIVATE_ONLY\n",
 (count[0]&&count[1])?"OBSERVED":"MISSING",targetValid?"OBSERVED":"MISSING",baseRelease,baseDelete,baseChanges);
 core::Evidence evidence{true,true,(count[0]&&count[1])!=0,targetValid!=0,false,false,false,false,false,false};
 fprintf(f,"STRICT GATE stage=%u allowed=%d (target address correlation is not ownership)\n",unsigned(core::gate(evidence)),int(core::can_write(evidence)));
 fprintf(f,"GATE BLOCKED; NO FORCE SYNC; NO RESET; NO HEIGHT WRITES; no GPU fence or target-terrain ownership proven\n");
}
static DWORD WINAPI run(void*){
 HMODULE pin=nullptr;
 if(!GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS|GET_MODULE_HANDLE_EX_FLAG_PIN,reinterpret_cast<LPCWSTR>(self),&pin))return 0;
 wchar_t path[MAX_PATH]{};DWORD len=GetModuleFileNameW(self,path,MAX_PATH);
 if(!len||len>=MAX_PATH)return 0;
 auto slash=wcsrchr(path,L'\\');if(!slash||wcscpy_s(slash+1,MAX_PATH-(slash+1-path),L"ArchitectTerrainCoreRev2.log"))return 0;
 wchar_t config[MAX_PATH]{};if(!wcscpy_s(config,MAX_PATH,path)){
  auto sep=wcsrchr(config,L'\\');if(sep&&!wcscpy_s(sep+1,MAX_PATH-(sep+1-config),L"ArchitectTerrainCore.ini"))
   previewConfig=config_double(config,L"Radius",L"3",1,30,previewRadius)&&config_double(config,L"Strength",L"0.5",.0001,2,previewStrength);
 }
 FILE*f=nullptr;if(_wfopen_s(&f,path,L"w")||!f)return 0;
 fprintf(f,"Architect Terrain Alpha 11 Rev3 | targeted mesh lifetime diagnostic vtable callbacks | no world writes | reset disabled\n");fflush(f);
 for(int i=0;i<120&&!base;i++){base=(uintptr_t)GetModuleHandleW(L"WHGame.dll");if(!base)Sleep(1000);}
 if(!base||!verify_build(f,base)||!mesh_check(f,base)||!plan_check(f,base)||!phase_check(f,base)||!frame_check(f,base)||!life_check(f,base)||!core_check(f,base)){
  fprintf(f,"STOP unsupported or already hooked build\n");fclose(f);return 0;}
 fprintf(f,"READY Ctrl+Alt+Backspace start one 600s session; Ctrl+Alt+L stop; no F6; no height edits\n");fflush(f);
 bool armed=false;
 while(GetModuleHandleW(L"WHGame.dll")==reinterpret_cast<HMODULE>(base)){
  bool down=chord(VK_BACK);if(!down)armed=true;
  if(focus()&&armed&&down){
   armed=false;
   World end{};
   if(world(seed)&&live_instances()&&world(end)&&same_world(seed,end)&&frame_check(f,base)&&life_check(f,base)&&core_check(f,base))break;
   fprintf(f,"REFUSE world not running, instance mismatch or hook conflict; retry when loaded\n");fflush(f);
  }
  Sleep(50);
 }
 if(GetModuleHandleW(L"WHGame.dll")!=reinterpret_cast<HMODULE>(base)){fclose(f);return 0;}
 releaseOriginal.store(reinterpret_cast<Release>(base+life::ReleaseFn),std::memory_order_release);
 deleteOriginal.store(reinterpret_cast<Delete>(base+life::DeleteFn),std::memory_order_release);
 bboxOriginal.store(reinterpret_cast<BBox>(base+0x521c00),std::memory_order_release);
 renderOriginal.store(reinterpret_cast<Render>(base+frame::RenderFn),std::memory_order_release);
 Hook a{base+life::MeshVT+16,base+life::ReleaseFn,reinterpret_cast<uintptr_t>(&on_release)};
 Hook d{base+life::MeshVT,base+life::DeleteFn,reinterpret_cast<uintptr_t>(&on_delete)};
 Hook bb{base+life::MeshVT+0x120,base+0x521c00,reinterpret_cast<uintptr_t>(&on_bbox)};
 Hook r{base+frame::RenderSlot,base+frame::RenderFn,reinterpret_cast<uintptr_t>(&on_render)};
 HWND gameWindow=GetForegroundWindow();
 bool targeted=choose_target();fprintf(f,"TARGET camera sector valid=%d sx=%d sy=%d (fixed for session)\n",int(targeted),targetX,targetY);
 if(!targeted){fprintf(f,"STOP no target camera sector; restart in world\n");fclose(f);return 0;}
 life::Event initial{};target_snapshot(initial);
 if(!initial.targetValid){fprintf(f,"STOP target snapshot unstable; restart in open area\n");fclose(f);return 0;}
 preview(f);fflush(f);
 if(change(r,true,f)&&change(d,true,f)&&change(a,true,f)&&change(bb,true,f)){
  LARGE_INTEGER freq{};QueryPerformanceFrequency(&freq);fprintf(f,"QPC frequency=%llu\n",(unsigned long long)freq.QuadPart);
  fprintf(f,"RECORD begin engineMain=%u observer=%lu terrain=%p dispatcher=%p\n",seed.tid,(unsigned long)GetCurrentThreadId(),(void*)seed.terrain,(void*)seed.dispatcher);fflush(f);
  active.store(true,std::memory_order_release);
  auto t=GetTickCount64();const char*why="TIMEOUT";
  StatusWindow hud;bool hudOk=false; // Rev3: deliberately headless, isolate overlay/focus interaction.
  fprintf(f,"REV3 HEADLESS gameWindow=%p\n",(void*)gameWindow);
  MessageBeep(MB_OK);fprintf(f,"HUD %s\n",hudOk?"CREATED":"DISABLED (Rev3 headless)");fflush(f);
  uint64_t nextHud=0,nextLive=0,focusLostAt=0; bool lost=false;
  while(GetTickCount64()-t<600000){
   if(focus()&&chord('L')){why="CANCEL";break;}
   if(!focus()){
    auto now=GetTickCount64();
    if(!lost){lost=true;focusLostAt=now;DWORD pid=0;HWND fg=GetForegroundWindow();if(fg)GetWindowThreadProcessId(fg,&pid);fprintf(f,"FOCUS LOST foreground=%p pid=%lu\n",(void*)fg,(unsigned long)pid);fflush(f);}
    if(now-focusLostAt>=15000){why="FOCUS_LOST_15S";break;}
   }else if(lost){fprintf(f,"FOCUS RESTORED afterMs=%llu\n",(unsigned long long)(GetTickCount64()-focusLostAt));fflush(f);lost=false;}

   World w{};if(!world(w)||!same_world(seed,w)){why="WORLD_CHANGED";break;}
   if(events.next.load(std::memory_order_relaxed)>=events.slots.size()){why="BUFFER_FULL";break;}
   if(baseAddresses.overflow()||detailAddresses.overflow()){why="HISTORY_FULL";break;}
   auto ms=GetTickCount64();if(ms>=nextHud){
    HudState snapshot{};{std::lock_guard<std::mutex> g(hudMutex);snapshot=hudState;}
    snapshot.x=targetX;snapshot.y=targetY;if(hudOk)hud.update(snapshot,ms-t,gameWindow);nextHud=ms+250;
    if(ms>=nextLive){const auto&v=snapshot.info;
     fprintf(f,"LIVE elapsedMs=%llu fresh=%d raw=%.3f zoom=%.6f effective=%.3f age=%d reason=%s windows=%llu advances=%llu\n",
       (unsigned long long)(ms-t),int(snapshot.time&&ms>=snapshot.time&&ms-snapshot.time<=1500),v.rawDist,v.zoom,v.scaled,v.age,unload::label(v.why),
       (unsigned long long)scanWindows.load(),(unsigned long long)scanAdvances.load());
     fflush(f);nextLive=ms+10000;
    }
   }
   Sleep(50);
  }
  active.store(false,std::memory_order_release);MessageBeep(MB_ICONASTERISK);fprintf(f,"RECORD END %s\n",why);
 }else fprintf(f,"REFUSE hook install incomplete\n");
 bool bx=restore(bb,f),aa=restore(a,f),dd=restore(d,f),rr=restore(r,f);
 fprintf(f,"RESTORE release=%s delete=%s frame=%s bbox=%s; module pinned until process exit\n",aa?"PASS":"FAIL",dd?"PASS":"FAIL",rr?"PASS":"FAIL",bx?"PASS":"FAIL");
 if(!aa||!dd||!rr||!bx)fprintf(f,"RESTART REQUIRED: restoration conflict or protection failure\n");
 // Delayed dispatch can still forward safely. Slots are never reused; incomplete events omitted.
 Sleep(100);report(f);fclose(f);return 0;
}
BOOL WINAPI DllMain(HINSTANCE dll,DWORD reason,LPVOID){
 if(reason==DLL_PROCESS_ATTACH){self=dll;HANDLE h=CreateThread(nullptr,0,run,nullptr,0,nullptr);if(h)CloseHandle(h);}
 return TRUE;
}
