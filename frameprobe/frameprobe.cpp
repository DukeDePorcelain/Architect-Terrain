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
using Action=uint8_t(*)(void*,uintptr_t,uintptr_t,uint32_t);
using Render=void(*)(void*,uint32_t,uint32_t,void*);
static std::atomic<Action> actionOriginal{nullptr};
static std::atomic<Render> renderOriginal{nullptr};
static HMODULE self=nullptr;
static uintptr_t base=0;
static std::atomic<bool> active{false};
static std::atomic<uint64_t> calls{0};
static frame::Buffer<32768> events;
static thread_local uint64_t currentAction=0;
struct World {uintptr_t system=0,terrain=0,root=0,dispatcher=0;uint32_t tid=0;};
static World seed{};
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
static void emit(frame::Boundary kind,uint64_t id,void*instance,void*ret) noexcept{
 if(!active.load(std::memory_order_acquire))return;
 frame::Event e{};e.tick=GetTickCount64();e.call=id;e.action=currentAction;
 e.kind=kind;e.instance=reinterpret_cast<uintptr_t>(instance);
 const auto r=reinterpret_cast<uintptr_t>(ret);
 e.caller=r>=base&&r-base<0x5b2b000?r-base:0;
 e.tid=GetCurrentThreadId();get(base+frame::MainTid,e.mainTid);
 e.nativePath=(kind==frame::Boundary::RenderEnter||kind==frame::Boundary::RenderLeave)&&e.caller==frame::RenderReturn;
 e.snapshot=queue_headers(e);events.put(e);
}
static FP_NOINLINE uint8_t on_action(void*p,uintptr_t a,uintptr_t b,uint32_t c){
 void*ret=FP_RETURN_ADDRESS();auto fn=actionOriginal.load(std::memory_order_acquire);
 if(!active.load(std::memory_order_acquire))return fn(p,a,b,c);
 auto old=currentAction;auto id=calls.fetch_add(1,std::memory_order_relaxed)+1;
 currentAction=id;emit(frame::Boundary::ActionEnter,id,p,ret);
 auto value=fn(p,a,b,c);
 emit(frame::Boundary::ActionLeave,id,p,ret);currentAction=old;return value;
}
static FP_NOINLINE void on_render(void*p,uint32_t a,uint32_t b,void*c){
 void*ret=FP_RETURN_ADDRESS();auto fn=renderOriginal.load(std::memory_order_acquire);
 if(!active.load(std::memory_order_acquire)){fn(p,a,b,c);return;}
 auto id=calls.fetch_add(1,std::memory_order_relaxed)+1;
 emit(frame::Boundary::RenderEnter,id,p,ret);fn(p,a,b,c);emit(frame::Boundary::RenderLeave,id,p,ret);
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
 size_t n=size_t((std::min)(total,uint64_t(events.slots.size())));unsigned count[4]{},main=0,path=0,valid=0,busy=0,nested=0,missing=0;
 for(size_t i=0;i<n;++i){
  frame::Event e{};if(!events.get(i,e)){++missing;continue;}
  ++count[unsigned(e.kind)];bool mt=e.tid&&e.tid==e.mainTid;main+=mt;path+=e.nativePath;
  valid+=e.snapshot;busy+=e.snapshot&&(e.waiting||e.running);nested+=e.nativePath&&e.action!=0;
  fprintf(f,"EVENT %zu tick=%llu kind=%u call=%llu action=%llu tid=%u main=%u callerRVA=%llx nativePath=%d snapshot=%d waiting=%u active=%u terrain=%p root=%p dispatcher=%p self=%p\n",
   i,(unsigned long long)e.tick,unsigned(e.kind),(unsigned long long)e.call,(unsigned long long)e.action,
   e.tid,e.mainTid,(unsigned long long)e.caller,int(e.nativePath),int(e.snapshot),e.waiting,e.running,
   (void*)e.terrain,(void*)e.root,(void*)e.dispatcher,(void*)e.instance);
 }
 fprintf(f,"SUMMARY actionEnter=%u actionLeave=%u renderEnter=%u renderLeave=%u engineMain=%u nativePath=%u nested=%u snapshotValid=%u busy=%u dropped=%llu uncommitted=%u\n",
  count[0],count[1],count[2],count[3],main,path,nested,valid,busy,(unsigned long long)(total-n),missing);
 fprintf(f,"GATE BLOCKED; callbacks and non-force sync do not own worker/render resources; NO RESET CALLS, NO TERRAIN WRITES\n");
}
static DWORD WINAPI run(void*){
 HMODULE pin=nullptr;
 if(!GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS|GET_MODULE_HANDLE_EX_FLAG_PIN,reinterpret_cast<LPCWSTR>(self),&pin))return 0;
 wchar_t path[MAX_PATH]{};DWORD len=GetModuleFileNameW(self,path,MAX_PATH);
 if(!len||len>=MAX_PATH)return 0;
 auto slash=wcsrchr(path,L'\\');if(!slash||wcscpy_s(slash+1,MAX_PATH-(slash+1-path),L"ArchitectTerrainFrameProbe.log"))return 0;
 FILE*f=nullptr;if(_wfopen_s(&f,path,L"w")||!f)return 0;
 fprintf(f,"Architect Terrain Alpha 10E Rev2 | diagnostic vtable callbacks | no world writes | reset disabled\n");fflush(f);
 for(int i=0;i<120&&!base;i++){base=(uintptr_t)GetModuleHandleW(L"WHGame.dll");if(!base)Sleep(1000);}
 if(!base||!verify_build(f,base)||!mesh_check(f,base)||!plan_check(f,base)||!phase_check(f,base)||!frame_check(f,base)){
  fprintf(f,"STOP unsupported or already hooked build\n");fclose(f);return 0;}
 fprintf(f,"READY Ctrl+Alt+Backspace start one 20s session; Ctrl+Alt+L stop; no F6; no height edits\n");fflush(f);
 bool armed=false;
 while(GetModuleHandleW(L"WHGame.dll")==reinterpret_cast<HMODULE>(base)){
  bool down=chord(VK_BACK);if(!down)armed=true;
  if(focus()&&armed&&down){
   armed=false;
   World end{};
   if(world(seed)&&live_instances()&&world(end)&&same_world(seed,end)&&frame_check(f,base))break;
   fprintf(f,"REFUSE world not running, instance mismatch or hook conflict; retry when loaded\n");fflush(f);
  }
  Sleep(50);
 }
 if(GetModuleHandleW(L"WHGame.dll")!=reinterpret_cast<HMODULE>(base)){fclose(f);return 0;}
 actionOriginal.store(reinterpret_cast<Action>(base+frame::ActionFn),std::memory_order_release);
 renderOriginal.store(reinterpret_cast<Render>(base+frame::RenderFn),std::memory_order_release);
 Hook a{base+frame::ActionSlot,base+frame::ActionFn,reinterpret_cast<uintptr_t>(&on_action)};
 Hook r{base+frame::RenderSlot,base+frame::RenderFn,reinterpret_cast<uintptr_t>(&on_render)};
 if(change(a,true,f)&&change(r,true,f)){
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
 bool rr=restore(r,f),aa=restore(a,f);
 fprintf(f,"RESTORE action=%s render=%s; module pinned until process exit\n",aa?"PASS":"FAIL",rr?"PASS":"FAIL");
 if(!aa||!rr)fprintf(f,"RESTART REQUIRED: restoration conflict or protection failure\n");
 // Delayed dispatch can still forward safely. Slots are never reused; incomplete events omitted.
 Sleep(100);report(f);fclose(f);return 0;
}
BOOL WINAPI DllMain(HINSTANCE dll,DWORD reason,LPVOID){
 if(reason==DLL_PROCESS_ATTACH){self=dll;HANDLE h=CreateThread(nullptr,0,run,nullptr,0,nullptr);if(h)CloseHandle(h);}
 return TRUE;
}
