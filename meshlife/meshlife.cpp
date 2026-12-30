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
#include "frame_anchors.hpp"
#include "frame_core.hpp"
#include "trace_core.hpp"
static_assert(sizeof(void*)==8,"x64 only");
static_assert(std::atomic<uint64_t>::is_always_lock_free,"lock-free events required");
#include "life_anchors.hpp"
#include "life_core.hpp"
using Release=int32_t(*)(void*);
using Delete=void*(*)(void*,uint32_t);
using Render=void(*)(void*,uint32_t,uint32_t,void*);
static std::atomic<Release> releaseOriginal{nullptr};
static std::atomic<Delete> deleteOriginal{nullptr};
static std::atomic<Render> renderOriginal{nullptr};
static HMODULE self=nullptr;
static uintptr_t base=0;
static std::atomic<bool> active{false};
static std::atomic<uint64_t> calls{0};
static std::atomic<uint32_t> renderTid{0};
static life::Buffer<65536> events;
static uint64_t stamp() noexcept {LARGE_INTEGER q{};return QueryPerformanceCounter(&q)?uint64_t(q.QuadPart):0;}
struct World {uintptr_t system=0,terrain=0,root=0,dispatcher=0;uint32_t tid=0;};
static World seed{};
static int targetX=-1,targetY=-1;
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
struct Target {uintptr_t node=0,owner=0,mesh=0,job=0;};
static bool target_sample(Target& t){
 if(targetX<0||targetY<0)return false;
 Runtime rt{base};Layout l{};Node n{};
 if(!rt.current(l)||l.terrain!=seed.terrain||l.root!=seed.root||
 !rt.locate(l,targetX,targetY,t.node,n)||!get(t.node+0xe0,t.owner)||!get(t.node+0xa0,t.job))return false;
 if(t.owner&& !get(t.owner+0x830,t.mesh))return false;
 return true;
}
static void target_snapshot(life::Event&e){
 Target a{},b{};
 if(!target_sample(a)||!target_sample(b)||a.node!=b.node||a.owner!=b.owner||a.mesh!=b.mesh||a.job!=b.job)return;
 e.targetValid=true;e.targetNode=a.node;e.targetOwner=a.owner;e.targetMesh=a.mesh;e.targetJob=a.job;
}
static life::Event make(life::Kind k,uint64_t id,uintptr_t instance,uintptr_t caller,uint64_t begin) noexcept{
 life::Event e{};e.begin=begin;e.end=stamp();e.id=id;e.kind=k;e.self=instance;
 e.caller=caller>=base&&caller-base<0x5b2b000?caller-base:0;
 e.tid=GetCurrentThreadId();e.main=seed.tid;e.render=renderTid.load(std::memory_order_relaxed);return e;
}
static void frame_event(life::Kind k,uint64_t id,uintptr_t p,uintptr_t ret,uint64_t t){
 if(!active.load(std::memory_order_acquire))return;
 renderTid.store(render_thread(),std::memory_order_relaxed);
 auto e=make(k,id,p,ret,t);frame::Event q{};q.tid=e.tid;
 e.queues=queue_headers(q);e.waiting=q.waiting;e.running=q.running;e.bucketsValid=buckets(e.buckets);if(e.caller==frame::RenderReturn&&e.tid==seed.tid)target_snapshot(e);
 events.put(e);
}
static FP_NOINLINE int32_t on_release(void*p){
 const auto ret=reinterpret_cast<uintptr_t>(FP_RETURN_ADDRESS()), ptr=reinterpret_cast<uintptr_t>(p);
 auto fn=releaseOriginal.load(std::memory_order_acquire);
 if(!active.load(std::memory_order_acquire))return fn(p);
 const auto t=stamp();const int32_t result=fn(p);
 // p may already be destroyed by another thread. Never dereference it.
 if(result==0&&active.load(std::memory_order_acquire))
  events.put(make(life::Kind::ReleaseZero,calls.fetch_add(1,std::memory_order_relaxed)+1,ptr,ret,t));
 return result;
}
static FP_NOINLINE void* on_delete(void*p,uint32_t flags){
 const auto ret=reinterpret_cast<uintptr_t>(FP_RETURN_ADDRESS()),ptr=reinterpret_cast<uintptr_t>(p);
 auto fn=deleteOriginal.load(std::memory_order_acquire);
 if(!active.load(std::memory_order_acquire))return fn(p,flags);
 auto t=stamp(),id=calls.fetch_add(1,std::memory_order_relaxed)+1;
 auto e=make(life::Kind::DeleteEnter,id,ptr,ret,t);e.flags=flags;events.put(e);
 auto result=fn(p,flags);
 if(active.load(std::memory_order_acquire)){e=make(life::Kind::DeleteLeave,id,ptr,ret,t);e.flags=flags;events.put(e);}
 return result;
}
static FP_NOINLINE void on_render(void*p,uint32_t a,uint32_t b,void*c){
 const auto ret=reinterpret_cast<uintptr_t>(FP_RETURN_ADDRESS()),ptr=reinterpret_cast<uintptr_t>(p);
 auto fn=renderOriginal.load(std::memory_order_acquire);
 if(!active.load(std::memory_order_acquire)){fn(p,a,b,c);return;}
 auto id=calls.fetch_add(1,std::memory_order_relaxed)+1,t=stamp();
 frame_event(life::Kind::FrameEnter,id,ptr,ret,t);fn(p,a,b,c);
 frame_event(life::Kind::FrameLeave,id,ptr,ret,t);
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
 unsigned count[5]{}, deferred=0, onRender=0, unknown=0, busy=0, valid=0, missing=0, bucketNonempty=0;
 for(size_t i=0;i<n;++i){
  life::Event e{};if(!events.get(i,e)){++missing;continue;}
  ++count[unsigned(e.kind)];
  bool isDelete=e.kind==life::Kind::DeleteEnter&&life::deferred(e.caller);
  deferred+=isDelete;onRender+=isDelete&&life::known_thread(e.tid,e.render);unknown+=isDelete&&!e.render;
  valid+=e.queues;busy+=e.queues&&(e.waiting||e.running);bucketNonempty+=e.bucketsValid&&e.buckets;
  fprintf(f,"EVENT %zu kind=%u id=%llu begin=%llu end=%llu self=%p callerRVA=%llx tid=%u main=%u render=%u queues=%d waiting=%u running=%u bucketsValid=%d buckets=%02x flags=%u targetValid=%d targetNode=%p targetOwner=%p targetMesh=%p targetJob=%p\n",
  i,unsigned(e.kind),(unsigned long long)e.id,(unsigned long long)e.begin,(unsigned long long)e.end,(void*)e.self,(unsigned long long)e.caller,
  e.tid,e.main,e.render,int(e.queues),e.waiting,e.running,int(e.bucketsValid),unsigned(e.buckets),e.flags,int(e.targetValid),(void*)e.targetNode,(void*)e.targetOwner,(void*)e.targetMesh,(void*)e.targetJob);
 }
 fprintf(f,"SUMMARY frameEnter=%u frameLeave=%u releaseZero=%u deleteEnter=%u deleteLeave=%u deferred=%u deferredOnRender=%u deferredUnknownThread=%u queueValid=%u busy=%u bucketNonempty=%u dropped=%llu uncommitted=%u\n",
 count[0],count[1],count[2],count[3],count[4],deferred,onRender,unknown,valid,busy,bucketNonempty,(unsigned long long)(total-n),missing);
 fprintf(f,"GATE BLOCKED; NO FORCE SYNC; NO RESET; NO HEIGHT WRITES; no GPU fence or target-terrain ownership proven\n");
}
static DWORD WINAPI run(void*){
 HMODULE pin=nullptr;
 if(!GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS|GET_MODULE_HANDLE_EX_FLAG_PIN,reinterpret_cast<LPCWSTR>(self),&pin))return 0;
 wchar_t path[MAX_PATH]{};DWORD len=GetModuleFileNameW(self,path,MAX_PATH);
 if(!len||len>=MAX_PATH)return 0;
 auto slash=wcsrchr(path,L'\\');if(!slash||wcscpy_s(slash+1,MAX_PATH-(slash+1-path),L"ArchitectTerrainMeshLife.log"))return 0;
 FILE*f=nullptr;if(_wfopen_s(&f,path,L"w")||!f)return 0;
 fprintf(f,"Architect Terrain Alpha 10F | mesh lifetime diagnostic vtable callbacks | no world writes | reset disabled\n");fflush(f);
 for(int i=0;i<120&&!base;i++){base=(uintptr_t)GetModuleHandleW(L"WHGame.dll");if(!base)Sleep(1000);}
 if(!base||!verify_build(f,base)||!mesh_check(f,base)||!plan_check(f,base)||!phase_check(f,base)||!frame_check(f,base)||!life_check(f,base)){
  fprintf(f,"STOP unsupported or already hooked build\n");fclose(f);return 0;}
 fprintf(f,"READY Ctrl+Alt+Backspace start one 20s session; Ctrl+Alt+L stop; no F6; no height edits\n");fflush(f);
 bool armed=false;
 while(GetModuleHandleW(L"WHGame.dll")==reinterpret_cast<HMODULE>(base)){
  bool down=chord(VK_BACK);if(!down)armed=true;
  if(focus()&&armed&&down){
   armed=false;
   World end{};
   if(world(seed)&&live_instances()&&world(end)&&same_world(seed,end)&&frame_check(f,base)&&life_check(f,base))break;
   fprintf(f,"REFUSE world not running, instance mismatch or hook conflict; retry when loaded\n");fflush(f);
  }
  Sleep(50);
 }
 if(GetModuleHandleW(L"WHGame.dll")!=reinterpret_cast<HMODULE>(base)){fclose(f);return 0;}
 releaseOriginal.store(reinterpret_cast<Release>(base+life::ReleaseFn),std::memory_order_release);
 deleteOriginal.store(reinterpret_cast<Delete>(base+life::DeleteFn),std::memory_order_release);
 renderOriginal.store(reinterpret_cast<Render>(base+frame::RenderFn),std::memory_order_release);
 Hook a{base+life::MeshVT+16,base+life::ReleaseFn,reinterpret_cast<uintptr_t>(&on_release)};
 Hook d{base+life::MeshVT,base+life::DeleteFn,reinterpret_cast<uintptr_t>(&on_delete)};
 Hook r{base+frame::RenderSlot,base+frame::RenderFn,reinterpret_cast<uintptr_t>(&on_render)};
 bool targeted=choose_target();fprintf(f,"TARGET camera sector valid=%d sx=%d sy=%d (fixed for session)\n",int(targeted),targetX,targetY);
 if(change(r,true,f)&&change(d,true,f)&&change(a,true,f)){
  LARGE_INTEGER freq{};QueryPerformanceFrequency(&freq);fprintf(f,"QPC frequency=%llu\n",(unsigned long long)freq.QuadPart);
  fprintf(f,"RECORD begin engineMain=%u observer=%lu terrain=%p dispatcher=%p\n",seed.tid,(unsigned long)GetCurrentThreadId(),(void*)seed.terrain,(void*)seed.dispatcher);fflush(f);
  active.store(true,std::memory_order_release);
  auto t=GetTickCount64();const char*why="TIMEOUT";
  while(GetTickCount64()-t<20000){
   if(chord('L')){why="CANCEL";break;}
   if(!focus()){why="FOCUS_LOST";break;}
   World w{};if(!world(w)||!same_world(seed,w)){why="WORLD_CHANGED";break;}
   if(events.next.load(std::memory_order_relaxed)>=events.slots.size()){why="BUFFER_FULL";break;}
   Sleep(50);
  }
  active.store(false,std::memory_order_release);fprintf(f,"RECORD END %s\n",why);
 }else fprintf(f,"REFUSE hook install incomplete\n");
 bool aa=restore(a,f),dd=restore(d,f),rr=restore(r,f);
 fprintf(f,"RESTORE release=%s delete=%s frame=%s; module pinned until process exit\n",aa?"PASS":"FAIL",dd?"PASS":"FAIL",rr?"PASS":"FAIL");
 if(!aa||!dd||!rr)fprintf(f,"RESTART REQUIRED: restoration conflict or protection failure\n");
 // Delayed dispatch can still forward safely. Slots are never reused; incomplete events omitted.
 Sleep(100);report(f);fclose(f);return 0;
}
BOOL WINAPI DllMain(HINSTANCE dll,DWORD reason,LPVOID){
 if(reason==DLL_PROCESS_ATTACH){self=dll;HANDLE h=CreateThread(nullptr,0,run,nullptr,0,nullptr);if(h)CloseHandle(h);}
 return TRUE;
}
