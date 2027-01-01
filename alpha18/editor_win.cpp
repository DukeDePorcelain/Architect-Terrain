// Architect Terrain Alpha17: free camera and brush editor on top of the confirmed Alpha13
// mechanism (checked 4-byte height writes + native local mesh invalidation on
// the main render pass). Cursor picking reuses the Alpha8 camera read and ray.
#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <cstdio>
#include <cstdint>
#include <cmath>
#include <cwchar>
#include <cstring>
#include <mutex>
#include <set>
#include <utility>
#ifdef _MSC_VER
#include <intrin.h>
#define AT_RETURN_ADDRESS() _ReturnAddress()
#else
#define AT_RETURN_ADDRESS() __builtin_return_address(0)
#endif
#include "runtime_win.hpp"
#include "brush_core.hpp"
#include "overlay.hpp"
#include "profile_io.hpp"
static_assert(sizeof(void*)==8,"Windows x64 only");
static HMODULE self=nullptr;

// ---------------------------------------------------------------- memory access
static bool writable(uintptr_t p,size_t bytes){
 if(p<0x10000||(p&3))return false;
 MEMORY_BASIC_INFORMATION m{},stack{};int local=0;
 if(!VirtualQuery(reinterpret_cast<void*>(p),&m,sizeof m)||!VirtualQuery(&local,&stack,sizeof stack))return false;
 const uintptr_t start=(uintptr_t)m.BaseAddress;
 return m.State==MEM_COMMIT&&m.Type==MEM_PRIVATE&&m.Protect==PAGE_READWRITE&&
  m.AllocationBase!=stack.AllocationBase&&p>=start&&p-start<=m.RegionSize&&bytes<=m.RegionSize-(p-start);
}
// One instance per operation, bound to the layout seen at its start.
struct GameIo {
 Runtime&rt;Layout l{};std::set<int> uniqueChecked;
 const Layout&layout()const{return l;}
 bool live(){Layout q{};return rt.current(q)&&same(q,l);}
 bool locate(int key,uintptr_t&p,Node&n){
  if(!live()||!rt.locate(l,key/64,key%64,p,n))return false;
  if(n.lod!=0||n.size!=65||!node_shape(n,l)||n.step>.2f||!writable(n.samples,at::Words*4))return false;
  return !intersects(n.samples,at::Words*4,p,0x100)&&!intersects(n.samples,at::Words*4,l.nodes,4096*8)&&
         !intersects(n.samples,at::Words*4,l.terrain,0x100)&&!intersects(n.samples,at::Words*4,l.grid,0x10);
 }
 bool snapshot(int key,brush::View&out){
  uintptr_t p=0,p2=0;Node n{},n2{};
  if(!locate(key,p,n))return false;
  auto again=std::make_unique<brush::Words>();
  if(!rt.copy(n.samples,out.w.data(),at::Words)||!rt.copy(n.samples,again->data(),at::Words)||*again!=out.w)return false;
  if(!locate(key,p2,n2)||p2!=p||!at::same_node(n,n2))return false;
  out.node=p;out.n=n;return true;
 }
 // Same guard as Alpha13: no other registered node may share this buffer.
 bool unique(int key,const brush::View&v){
  if(uniqueChecked.count(key))return true;
  std::array<uintptr_t,4096> a{},b{};
  if(!read(l.nodes,a.data(),sizeof a)||a[key]!=v.node)return false;
  unsigned seen=0;
  for(auto p:a){
   if(!p)continue;
   if(p==v.node){++seen;continue;}
   if(intersects(v.n.samples,at::Words*4,p,0x100))return false;
   uintptr_t samples=0;uint16_t size=0;
   if(!get(p+0xc8,samples)||!get(p+0xd0,size))return false;
   if(samples&&(size<2||size>257||intersects(v.n.samples,at::Words*4,samples,size_t(size)*size*4)))return false;
  }
  if(seen!=1||!read(l.nodes,b.data(),sizeof b)||a!=b)return false;
  uniqueChecked.insert(key);return true;
 }
 bool put(int key,const brush::View&v,size_t index,uint32_t expected,uint32_t value){
  uintptr_t p=0;Node n{};
  if(index>=at::Words||!locate(key,p,n)||p!=v.node||!at::same_node(n,v.n)||!unique(key,v))return false;
  const uintptr_t address=n.samples+index*4;uint32_t previous=0;
  if(!get(address,previous)||previous!=expected)return false;
  // Exactly one aligned uint32; no protection changes, no engine calls.
  SIZE_T written=0;
  return WriteProcessMemory(GetCurrentProcess(),reinterpret_cast<void*>(address),&value,sizeof value,&written)&&written==sizeof value;
 }
};
#include "proc_sync_win.hpp"
#include "merged_sync_win.hpp"
static bool empty_queues(uintptr_t terrain){
 uintptr_t d=0;std::array<uintptr_t,6> a{},b{};
 return get(terrain+0x238,d)&&d&&read(d+0x10,a.data(),sizeof a)&&
  a[0]==a[1]&&a[3]==a[4]&&a[1]<=a[2]&&a[4]<=a[5]&&
  read(d+0x10,b.data(),sizeof b)&&a==b;
}
static bool camera_read(uintptr_t base,at::Camera&c){
 uintptr_t s=0,s2=0;int st=-1,st2=-1;float a[23]{},b[23]{};
 if(!system_read(base,s,st)||st!=13||!read(s+0x288,a,sizeof a)||!read(s+0x288,b,sizeof b)||
    memcmp(a,b,sizeof a)||!system_read(base,s2,st2)||s!=s2||st2!=13)return false;
 c.pos={a[3],a[7],a[11]};c.right={a[0],a[4],a[8]};c.forward={a[1],a[5],a[9]};c.up={a[2],a[6],a[10]};
 if(!std::isfinite(a[21])||a[21]<=.001f)return false;
 c.tanX=std::abs(double(a[20])/a[21]);c.tanY=std::abs(double(a[22])/a[21]);
 return at::camera_ok(c);
}

#include "flight_win.hpp"
#include "construction_win.hpp"
#include "grass_bridge_win.hpp"

// ----------------------------------------------- confirmed invalidation (Alpha13)
namespace refresh {
using Render=void(*)(void*,uint32_t,uint32_t,void*);
struct Sphere { float x,y,z,ground,radius; };
static_assert(sizeof(Sphere)==20);
using Invalidate=void(*)(void*,const Sphere*);
enum class Action { Stroke, Undo, Redo, Replay };
struct Job { brush::Editor*editor=nullptr;GameIo*io=nullptr;Action action=Action::Stroke;
 int cx=0,cy=0,radius=0;brush::Tool tool{};
 const brush::Stroke* patch=nullptr;brush::ViewGuard replayGuard{};
 HWND captureWindow=nullptr;bool mouseHeld=false;uint64_t deadline=0;at::Camera aimCamera{}; };
struct Outcome { brush::Result result{}; Sphere sphere{}; vegetation::Stats veg{};
 bool invoked=false; };
static uintptr_t base=0;
static Render original=nullptr;
static std::mutex guard;
static Job job{};
static Outcome outcome{};
static bool armed=false,completed=false,vegetationEnabled=false;
static unsigned calls=0,site_hits=0;
static const char* why="no frame callback";
static Sphere sphere_for(const brush::Result&r){
 const float x=(r.min[0]+r.max[0])*.5f,y=(r.min[1]+r.max[1])*.5f,z=(r.min[2]+r.max[2])*.5f;
 const float hx=(r.max[0]-r.min[0])*.5f+1,hy=(r.max[1]-r.min[1])*.5f+1,hz=(r.max[2]-r.min[2])*.5f+1;
 return {x,y,z,z,std::max(5.f,std::sqrt(hx*hx+hy*hy+hz*hz))};
}
static __declspec(noinline) void frame(void* p,uint32_t a,uint32_t b,void* c){
 const auto site=reinterpret_cast<uintptr_t>(AT_RETURN_ADDRESS());
 original(p,a,b,c);
 std::unique_lock<std::mutex> lock(guard,std::try_to_lock);
 if(!lock||(!armed&&!merged_sync::wanted()&&!construction_bridge::wanted()&&!grass_bridge::wanted()))return;
 if(armed)++calls;
 if(site!=base+0x4e6669){why="other call site";return;}
 if(armed)++site_hits;
 DWORD tid=0;uintptr_t renderer=0;unsigned char pass[0x2e]{};
 if(!get(base+0x492b9a8,tid)||tid!=GetCurrentThreadId()){why="not main thread";return;}
 if(!get(base+0x5495108,renderer)||renderer!=reinterpret_cast<uintptr_t>(p)){why="renderer mismatch";return;}
 if(!read(reinterpret_cast<uintptr_t>(c),pass,sizeof pass)||pass[1]||pass[2]||pass[0x2d]){why="secondary render pass";return;}
 construction_bridge::main_tick();
 try{grass_bridge::main_tick();}catch(...){++merged_sync::maskRefused;}
 if(!armed&&!merged_sync::wanted())return;
 uintptr_t cvar=0;int value=0;
 if(!get(base+0x5495118,cvar)||!cvar||!get(cvar+0x370,value)){why="cvar unreadable";return;}
 // This is the verified call immediately before the native merged-mesh manager.
 // Even with no brush request, finish bounded, asynchronous refreshes.
 const auto syncVegetation=[&](){try{merged_sync::tick(cvar);}catch(...){++merged_sync::counts.refused;}};
 if(!armed){syncVegetation();return;}
 const uintptr_t terrain=job.io->l.terrain;
 if(!job.io->live()){why="world changed";return;}
 if(job.captureWindow&&(GetForegroundWindow()!=job.captureWindow||!freecam::active||!freecam::lease()||
    GetTickCount64()-freecam::lastApplied.load()>=500||freecam::panel.load()||
    (job.mouseHeld&&!freecam::leftButton.load()&&!freecam::key(VK_LBUTTON)))){why="mouse capture expired";armed=false;completed=true;outcome.result.status=brush::Status::Refused;outcome.result.why=why;return;}
 if(job.mouseHeld){
  at::Camera actual{};
  const auto expiry=job.deadline;
  if(GetTickCount64()>expiry||!camera_read(base,actual)||
     at::dot(actual.pos-job.aimCamera.pos,actual.pos-job.aimCamera.pos)>1.0||
     at::dot(actual.forward,job.aimCamera.forward)<.997){
   why="mouse target expired";armed=false;completed=true;outcome.result.status=brush::Status::Refused;outcome.result.why=why;return;
  }
 }
 if(!empty_queues(terrain)){why="mesh queues busy";syncVegetation();return;}
 // Consume before any write. The UI worker never edits terrain.
 armed=false;
 const brush::Refresh applyNative=[&](const brush::Result&r){
  const Sphere sphere=sphere_for(r);
  uintptr_t again=0;int flagBefore=0;
  if(!std::isfinite(sphere.radius)||sphere.radius>64||!job.io->live()||!empty_queues(terrain)||
     !get(base+0x5495118,again)||again!=cvar||!get(cvar+0x370,flagBefore)||flagBefore!=value){
   why="native preflight refused after writes";return false;
  }
  // Confirmed native deform wrapper; no retry after invocation.
  uintptr_t owner[4]={0,0,0,terrain};
  auto flag=reinterpret_cast<volatile int*>(cvar+0x370);
  if(!value)*flag=1;
  reinterpret_cast<Invalidate>(base+0x35411d0)(owner,&sphere);
  if(!value)*flag=0;
  outcome.sphere=sphere;outcome.invoked=true;why="returned";
  // A vegetation refusal must NOT roll back a successful native mesh request.
  outcome.veg=vegetation::request(*job.io,cvar,r,vegetationEnabled);
  return true;
 };
 if(job.action==Action::Undo)outcome.result=job.editor->undo(*job.io,applyNative);
 else if(job.action==Action::Redo)outcome.result=job.editor->redo(*job.io,applyNative);
 else if(job.action==Action::Replay&&job.patch)outcome.result=job.editor->replay(*job.io,*job.patch,job.replayGuard,applyNative);
 else outcome.result=job.editor->apply(*job.io,job.cx,job.cy,job.radius,job.tool,applyNative);
 if(outcome.invoked&&outcome.result.status==brush::Status::Ok)try{
  merged_sync::publish(*job.editor,outcome.result,job.io->l);
 }catch(...){++merged_sync::counts.refused;}
 if(!outcome.invoked&&outcome.result.status!=brush::Status::RefreshRefused)why=outcome.result.why;
 completed=true;
 // Publish first, then service the latest revision in this same render pass.
 syncVegetation();
}
static bool install(FILE*f,uintptr_t b){
 if(!match(b+0x740fa0,"488bc44889580848896810488970184889782041564883ec4033db498bf8448af2488bf1")||
 !match(b+0x35411d0,"488bc448895808488970104889781855488d68a14881ecf00000000f2970e8488bda0f29")||
 !match(b+0x3541212,"488b05ff3ef501440f2974247083b87003000000")||
 !match(b+0x3541453,"4533c033d2e843fb1ffd")||
 !match(b+0x354540e,"e8bdbdffff")||
 !match(b+0x4e6649,"488b0db8eafa044c8bce448b056e7a43048b156c7a4304488b01ff9028050000")){fprintf(f,"HOOK refused: code anchor mismatch\n");return false;}
 auto slot=reinterpret_cast<void* volatile*>(b+0x3dfb0f8+165*8);
 uintptr_t value=0;
 if(!get(reinterpret_cast<uintptr_t>(slot),value)||value!=b+0xa62e24){
  fprintf(f,"HOOK refused: renderer slot already changed (remove Alpha13 / other experiment ASI)\n");return false;}
 base=b;original=reinterpret_cast<Render>(value);
 vegetationEnabled=vegetation::anchors(b);
 fprintf(f,"VEG anchors=%s (procedural regeneration only)\n",vegetationEnabled?"PASS":"FAIL");
 DWORD old=0,ignored=0;
 if(!VirtualProtect(const_cast<void**>(slot),sizeof(void*),PAGE_READWRITE,&old))return false;
 auto prev=InterlockedCompareExchangePointer(slot,reinterpret_cast<void*>(&frame),reinterpret_cast<void*>(value));
 bool restored=VirtualProtect(const_cast<void**>(slot),sizeof(void*),old,&ignored)!=0;
 const bool ok=prev==reinterpret_cast<void*>(value)&&restored;
 if(ok)merged_sync::install(f,b); // optional path, never disables verified terrain editing
 return ok;
}
static Outcome run(FILE*f,const Job&next){
 {std::lock_guard<std::mutex> lock(guard);job=next;outcome={};armed=true;completed=false;calls=site_hits=0;why="no frame callback";}
 const auto end=next.mouseHeld?next.deadline:GetTickCount64()+3000;
 do {Sleep(10);std::lock_guard<std::mutex> lock(guard);if(completed)break;}while(GetTickCount64()<end);
 std::lock_guard<std::mutex> lock(guard);armed=false;job={};
 if(!completed){outcome.result.status=brush::Status::Refused;outcome.result.why=why;}
 fprintf(f,"EXECUTOR done=%d native=%d reason=%s callbacks=%u siteHits=%u sphere=%.2f,%.2f,%.2f r=%.1f\n",
  int(completed),int(outcome.invoked),why,calls,site_hits,outcome.sphere.x,outcome.sphere.y,outcome.sphere.z,outcome.sphere.radius);
 if(outcome.invoked){
  const auto&v=outcome.veg;
  fprintf(f,"VEG proc=%d merged=%d vegetation=%d decals=%d textureDelay=%d active=%u overlap=%u ready=%u marked=%u objects=%u skipped=%u reason=%s\n",
   v.proc,v.merged,v.vegetation,v.decals,v.textureDelay,v.active,v.overlap,v.ready,v.marked,v.objects,v.skipped,v.why);
 }
 return std::move(outcome);
}
}

// ------------------------------------------------------------------ UI / input
static bool down(int k){return (GetAsyncKeyState(k)&0x8000)!=0;}
static bool chord(int k){return down(VK_CONTROL)&&down(VK_SHIFT)&&!down(VK_MENU)&&down(k);}
enum Key { Toggle, Apply, Lower, Undo, Redo, RadiusUp, RadiusDown, StrengthUp, StrengthDown, ModeNext, PickLevel, PickSlope, PauseRestore, KeyCount };
static constexpr int KeyCode[KeyCount]={VK_F9,VK_F10,VK_F8,VK_F11,VK_F7,VK_PRIOR,VK_NEXT,VK_HOME,VK_END,VK_F6,VK_F5,VK_F4,VK_F3};
static constexpr double Strengths[]={.05,.1,.15,.25,.35,.5,.75,1.0};

static DWORD WINAPI run(void*){
 HMODULE pin=nullptr;if(!GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS|GET_MODULE_HANDLE_EX_FLAG_PIN,reinterpret_cast<LPCWSTR>(self),&pin))return 0;
 wchar_t path[MAX_PATH]{};DWORD len=GetModuleFileNameW(self,path,MAX_PATH);
 if(!len||len>=MAX_PATH)return 0;
 auto slash=wcsrchr(path,L'\\');if(!slash)return 0;
 const size_t remaining=MAX_PATH-(slash+1-path);
 const persistence::fs::path gameBin(std::wstring(path,slash-path));
 // Rev4's actual game log had zero accelerated waits. Keep that proven
 // nonblocking behaviour as the default. Explicit opt-in is experimental.
 if(wcscpy_s(slash+1,remaining,L"ArchitectTerrainAlpha16.enable_wait"))return 0;
 merged_sync::allowAcceleration=GetFileAttributesW(path)!=INVALID_FILE_ATTRIBUTES;
 if(wcscpy_s(slash+1,remaining,L"ArchitectTerrainAlpha16.no_wait"))return 0;
 if(GetFileAttributesW(path)!=INVALID_FILE_ATTRIBUTES)merged_sync::allowAcceleration=false;
 if(wcscpy_s(slash+1,remaining,L"ArchitectTerrainAlpha18Rev4.log"))return 0;
 FILE*f=nullptr;if(_wfopen_s(&f,path,L"w")||!f)return 0;
 fprintf(f,"Architect Terrain Alpha18 Rev4 | construction and flight editor | Alpha16 persistent terrain profiles\n");fflush(f);
 Runtime rt{};
 for(int i=0;i<120&&!rt.base;++i){rt.base=(uintptr_t)GetModuleHandleW(L"WHGame.dll");if(!rt.base)Sleep(1000);}
 if(!rt.base||!verify_build(f,rt.base)){fprintf(f,"STOP unsupported game\n");fclose(f);return 0;}
 persistence::Profile profile; persistence::Store store;std::string profileName;
 // The profile is selected only at process start; no cross-world live switch.
 if(!persistence::select_profile(gameBin/"ArchitectTerrainAlpha16.profile",profileName)||
    !store.open(gameBin/"ArchitectTerrainAlpha16Profiles",profileName,profile)){
  fprintf(f,"STOP profile unavailable, corrupt, unsafe path or locked; no terrain writes\n");fclose(f);return 0;
 }
 fprintf(f,"PROFILE name=%s generation=%llu sectors=%zu records=%zu\n",profileName.c_str(),
  (unsigned long long)profile.generation,profile.sectors.size(),profile.count());
 Overlay overlay;if(!overlay.init(self)){fprintf(f,"STOP overlay unavailable; no writes\n");fclose(f);return 0;}
 if(!refresh::install(f,rt.base)){fprintf(f,"STOP hook refused; no writes\n");fclose(f);return 0;}
 freecam::install(f,rt.base);
 construction_bridge::init(rt.base);
 grass_bridge::init(rt.base);
 fprintf(f,"GRASS bridge=%s\n",grass_bridge::wanted()?"PASS":"disabled");
 fprintf(f,"CONSTRUCTION console anchors=%s\n",construction_bridge::status().supported?"PASS":"FAIL");
 fprintf(f,"READY Rev4 Ctrl+Shift+F9 menu and flight, Tab panel, Esc exit\n");fflush(f);

 brush::Editor editor;brush::Controls controls;Layout prior{};bool had=false,enabled=false;
 persistence::Scheduler scheduler;bool dirty=false,profileFault=false,paused=false;
 uint64_t nextRestore=0,nextSave=0,nextScanReport=0;
 editor.set_edit_guard([&](int key,const brush::View&v){
  return !dirty&&!profileFault&&profile.verify(key,v,editor,true);
 });
 auto saveProfile=[&](){
  if(!dirty||profileFault)return;
  bool saved=false;try{saved=store.save(profile);}catch(...){saved=false;}
  if(saved){dirty=false;fprintf(f,"SAVE ok generation=%llu sectors=%zu records=%zu\n",
   (unsigned long long)profile.generation,profile.sectors.size(),profile.count());}
  else {fprintf(f,"SAVE failed; editing suspended; retry scheduled\n");nextSave=GetTickCount64()+2000;}
  fflush(f);
 };
 int radius=4,strength=3;
 bool openMenu=false,catalog=false,blockClick=true,grassRestore=false,pendingPick=false;
 int pickAction=0;
 bool building=false,buildChordWas=false,buildMouseWas=true;
 bool buildKeys[256]{}; uint64_t buildEvent=0;bool buildReadyWas=false,grassTool=false;
 static constexpr int buildSpecial[]={VK_BACK,VK_DELETE,VK_UP,VK_DOWN,VK_RETURN,VK_SPACE,VK_OEM_MINUS,VK_RBUTTON,VK_PRIOR,VK_NEXT};
 auto buildEachKey=[&](auto fn){for(int k='A';k<='Z';k++)fn(k);for(int k='0';k<='9';k++)fn(k);for(int k:buildSpecial)fn(k);};
 flight::StampGate stamp;bool flightChordWas=false,tabWas=false,escapeWas=false,paletteMouseWas=true;
 bool digitsWas[6]{},speedUpWas=false,speedDownWas=false;uint64_t flightStarted=0,nextFlightLog=0;unsigned mismatchFrames=0;
 bool wasDown[KeyCount]{};uint64_t repeatAt[KeyCount]{};bool needRelease=true;
 wchar_t message[240]=L"Ctrl+Shift+F9: brush mode";uint64_t messageUntil=UINT64_MAX;   // hint stays until first use
 auto say=[&](const wchar_t*t){wcscpy_s(message,240,t);messageUntil=GetTickCount64()+4000;};
 auto logCompletion=[&](const construction::Completion&ack){
  if(ack.event==buildEvent)return;
  buildEvent=ack.event;
  fprintf(f,"CONSTRUCTION ack session=%d seq=%d op=%d result=%d%s\n",ack.packet.session,ack.packet.seq,ack.packet.op,ack.result,ack.result==-2?" timeout":ack.result==-3?" canceled-unconfirmed":"");
 };
 int grassStatusWas=-2,grassAppliedWas=-1,grassLuaWas=-100,grassDesiredWas=-1;unsigned grassReceivedWas=0;
 for(;;){
  if((uintptr_t)GetModuleHandleW(L"WHGame.dll")!=rt.base){fprintf(f,"STOP WHGame changed\n");break;}
  overlay.pump();RECT rect{};HWND window=nullptr;const bool focused=overlay.target(rect,window);
  const uint64_t now=GetTickCount64();
  bool fire[KeyCount]{};
  // Never apply a held chord just because the game regained foreground.
  if(!focused){needRelease=true;freecam::stop();stamp.reset();paletteMouseWas=true;building=false;construction_bridge::stop();buildMouseWas=true;}
  freecam::pulse(focused?window:nullptr);
  if(focused&&needRelease){
   bool held=chord(VK_F12)||chord('B');for(int k:KeyCode)held=held||chord(k);
   if(!held)needRelease=false;
  }
  for(int i=0;i<KeyCount;i++){
   const bool isDown=focused&&!needRelease&&chord(KeyCode[i]);
   const bool repeats=i==Apply||i==Lower||i==RadiusUp||i==RadiusDown||i==StrengthUp||i==StrengthDown;
   if(isDown&&!wasDown[i]){fire[i]=true;repeatAt[i]=now+600;}
   else if(isDown&&repeats&&now>=repeatAt[i]){fire[i]=true;repeatAt[i]=now+(i==Apply||i==Lower?500:200);}
   wasDown[i]=isDown;
  }
  if(dirty&&!profileFault&&now>=nextSave)saveProfile();
  if(enabled&&fire[PauseRestore]){paused=!paused;fprintf(f,"RESTORE pause=%d\n",int(paused));say(paused?L"Profile restore paused (F3)":L"Profile restore resumed");}
  if(fire[Toggle]){enabled=!enabled;if(!enabled){freecam::stop();stamp.reset();}fprintf(f,"BRUSH MODE %d\n",int(enabled));say(enabled?L"Brush mode ON":L"Ctrl+Shift+F9: brush mode");}
  if(enabled&&fire[RadiusUp])radius=std::min(brush::MaxRadius,radius+1);
  if(enabled&&fire[RadiusDown])radius=std::max(brush::MinRadius,radius-1);
  if(enabled&&fire[StrengthUp])strength=std::min(int(sizeof Strengths/sizeof*Strengths)-1,strength+1);
  if(enabled&&fire[StrengthDown])strength=std::max(0,strength-1);

  GameIo io{rt,{},{}};
  const bool world=rt.current(io.l);
  if(world){
   if(had&&!same(prior,io.l)){freecam::stop();stamp.reset();merged_sync::reset();scheduler.reset();controls.reset();if(!editor.locked())editor.reset();fprintf(f,"WORLD changed: targets cleared\n");say(L"World reloaded - targets cleared");}
   prior=io.l;had=true;
  }else if(had){
   uintptr_t sys=0;int state=-1;
   if(system_read(rt.base,sys,state)&&state!=13){merged_sync::reset();scheduler.reset();controls.reset();if(!editor.locked())editor.reset();had=false;}
  }
  // Explicit flight mode; terrain-only editor remains available if native
  // camera/input anchors or live callback cannot be confirmed.
  const bool flightChord=focused&&!needRelease&&chord(VK_F12);
  const bool esc=focused&&down(VK_ESCAPE);
  if(esc||!focused||!world||!enabled){
   enabled=false;openMenu=catalog=pendingPick=grassTool=false;pickAction=0;blockClick=true;
  }else if(fire[Toggle]){
   stamp.reset();blockClick=true;
   if(freecam::start(window)){flightStarted=now;openMenu=true;}
   else say(L"Freecam unavailable");
  }
  if((flightChord&&!flightChordWas)&&enabled&&world&&!fire[Toggle]){
   if(freecam::requested){freecam::stop();stamp.reset();say(L"Flight off - game controls returned");fprintf(f,"FLIGHT stop user\n");}
   else if(freecam::start(window)){flightStarted=now;stamp.reset();paletteMouseWas=true;say(L"Flight starting - release mouse button");fprintf(f,"FLIGHT requested\n");}
   else say(L"Flight refused: camera not observed / TPV Camera / anchors");
  }
  flightChordWas=flightChord;
  if((esc&&!escapeWas)||!world||!enabled){if(freecam::requested){freecam::stop();stamp.reset();say(L"Flight off");}}
  escapeWas=esc;
  auto flying=freecam::status();
  if(openMenu&&flying.active){openMenu=false;freecam::panel=true;paletteMouseWas=true;flying=freecam::status();}
  if(flying.requested&&!flying.active&&now>=flightStarted+1500){
   freecam::stop();stamp.reset();say(L"Flight lost native camera callback - controls returned");fprintf(f,"FLIGHT timeout\n");flying=freecam::status();
  }
  const bool buildChord=focused&&!needRelease&&chord('B');
  if(buildChord&&!buildChordWas&&!catalog&&flying.active&&world&&enabled){
   catalog=pendingPick=false;pickAction=0;blockClick=true;if(building){grassTool=false;building=false;construction_bridge::stop();say(L"Terrain mode");}
   else if(!profileFault&&!dirty&&construction_bridge::begin(now)){grassTool=false;building=true;say(L"Construction: waiting for Lua bridge");}
   else say(L"Construction unavailable: console anchor/ownership refused");
   freecam::panel=false;stamp.reset();buildMouseWas=true;buildEachKey([&](int k){buildKeys[k]=down(k);});flying=freecam::status();
   fprintf(f,"CONSTRUCTION mode=%d\n",int(building));
  }
  buildChordWas=buildChord;
  if(building&&(!flying.active||!world||!focused||!enabled||profileFault||dirty)){building=grassTool=catalog=false;pickAction=0;blockClick=true;construction_bridge::stop();buildMouseWas=true;stamp.reset();}
  const bool tab=focused&&down(VK_TAB);
  if(flying.active&&tab&&!tabWas){freecam::panel=catalog||!freecam::panel.load();catalog=false;blockClick=true;paletteMouseWas=true;stamp.reset();flying=freecam::status();}
  tabWas=tab;
  const bool speedUp=focused&&down(VK_OEM_PLUS),speedDown=focused&&down(VK_OEM_MINUS);
  if(flying.active&&speedUp&&!speedUpWas)freecam::add_bounded(freecam::speedDelta,1,6);
  if(flying.active&&speedDown&&!speedDownWas)freecam::add_bounded(freecam::speedDelta,-1,6);
  speedUpWas=speedUp;speedDownWas=speedDown;
  // Direct tool shortcuts and the virtual mouse-controlled tool palette.
  const bool mouse=focused&&(down(VK_LBUTTON)||freecam::leftButton.load());
  int directTool=-1;
  for(int i=0;i<6;i++){
   bool held=focused&&down('1'+i);
   if(!building&&flying.active&&!flying.panel&&held&&!digitsWas[i]&&!down(VK_CONTROL)&&!down(VK_MENU))directTool=i;
   digitsWas[i]=held;
  }
  if(!mouse)blockClick=false;
  int menuOp=0,menuArg=0;
  if(flying.active&&flying.panel&&!catalog&&mouse&&!paletteMouseWas&&!blockClick){
   const int i=menu::hit(flying.pointer.x,flying.pointer.y);
   bool close=i==14;
   blockClick=true;stamp.reset();
   const auto state=construction_bridge::status();
   if(building&&state.busy){say(L"Waiting for confirmation");}
   else if(i>=0&&i<3){
    pendingPick=false;pickAction=0;
    if(i==0){if(building)construction_bridge::stop();building=grassTool=false;}
    else if(!profileFault&&!dirty&&(building||construction_bridge::begin(now))){
     building=true;grassTool=i==2;grassRestore=false;
     buildEachKey([&](int k){buildKeys[k]=down(k);});
    }else say(L"Construction unavailable");
   }else if((i==12||i==13)&&(!building||state.ready)){fire[i==12?Undo:Redo]=true;close=true;}
   else if(i>=3&&i<=11){
    pendingPick=false;
    if(!building){
     if(i<=8){directTool=i-3;close=true;}
     else if(i==11){pendingPick=true;close=true;}
     else radius=std::clamp(radius+(i==9?-1:1),int(brush::MinRadius),int(brush::MaxRadius));
    }else if(grassTool){
     if(i<=4){grassRestore=i==4;close=true;}
     else if(i==5)grassTool=false;
     else if(i<=7)radius=std::clamp(radius+(i==6?-1:1),int(brush::MinRadius),int(brush::MaxRadius));
     else radius=i==8?4:i==9?2:i==10?8:16;
    }else if(i==3&&state.ready){catalog=true;pickAction=0;}
    else if(state.ready){
     close=true;
     if(i==4||i==5||i==8){pickAction=i==5?1:i==8?2:0;if(i==4)menuOp=construction::Cancel;}
     else if(i==6||i==7){menuOp=construction::Rotate;menuArg=i==6?-1:1;}
     else if(i==9)menuOp=construction::Grid;
     else if(i==10)menuOp=construction::Line;
     else {menuOp=construction::Cancel;pickAction=0;}
    }
   }
   if(close){freecam::panel=false;flying=freecam::status();buildMouseWas=true;}
  }
  if(pendingPick&&!building&&flying.active&&!flying.panel&&mouse&&!blockClick){
   fire[controls.mode==brush::Mode::Slope?PickSlope:PickLevel]=true;
   pendingPick=false;blockClick=true;
  }
  paletteMouseWas=mouse;
  if(directTool>=0){controls.mode=static_cast<brush::Mode>(directTool);stamp.reset();
   fprintf(f,"MODE %s (flight palette)\n",brush::mode_name(controls.mode));}
  if(flying.requested&&now>=nextFlightLog){
   fprintf(f,"FLIGHT active=%d panel=%d site=%llx position=%.2f,%.2f,%.2f speed=%.1f blocked=%llu touch=%llu\n",
    int(flying.active),int(flying.panel),(unsigned long long)freecam::lastSite.load(),flying.expected.pos.x,flying.expected.pos.y,flying.expected.pos.z,
    flight::Speeds[flying.speed],(unsigned long long)freecam::blocked.load(),(unsigned long long)freecam::touches.load());
   nextFlightLog=now+2000;
  }
  // Automatic restoration also works while the brush HUD is disabled.
  // Never compete with a user command, run at most one local 8m tile per
  // interval, and use the exact same main-render-thread native executor.
  bool anyCommand=false;for(bool key:wasDown)anyCommand=anyCommand||key;
  anyCommand=anyCommand||building||(flying.requested&&!flying.active)||
   (flying.active&&(mouse||flying.panel||down('W')||down('A')||down('S')||down('D')||down('Q')||down('E')||directTool>=0));
  if(anyCommand)nextRestore=now+650;
  if(world&&focused&&!paused&&!dirty&&!profileFault&&!editor.locked()&&!anyCommand&&now>=nextRestore&&!profile.sectors.empty()){
   nextRestore=now+300;
   at::Camera camera{};
   if(camera_read(rt.base,camera)&&(!flying.active||flight::same_pose(camera,flying.expected))){
    auto patch=scheduler.next(io,editor,profile,camera.pos.x,camera.pos.y);
    if(now>=nextScanReport){
     fprintf(f,"RESTORE_SCAN checked=%u unavailable=%u mismatch=%u candidate=%zu\n",
      scheduler.checked,scheduler.unavailable,scheduler.mismatch,patch.size());nextScanReport=now+5000;
    }
    if(!patch.empty()){
     refresh::Job restore{&editor,&io,refresh::Action::Replay,0,0,0,{},&patch,
      [&](int key,const brush::View&v){return profile.verify(key,v,editor,false);}};
     const auto result=refresh::run(f,restore);const auto&r=result.result;
     fprintf(f,"RESTORE status=%d why=%s words=%u vertices=%u sectors=%zu purged=%u\n",
      int(r.status),r.why,r.words,r.vertices,r.sectors.size(),r.purged);
     if(r.status==brush::Status::Ok)say(L"Saved terrain restored");
     else if(r.status==brush::Status::Locked)say(L"RESTORE LOCKED - exit game");
     else if(r.status!=brush::Status::Empty)nextRestore=GetTickCount64()+1000;
     fflush(f);
    }
   }
  }
  OverlayFrame frame{};
  if(enabled&&focused&&world){
   // Cursor: camera ray against checked sector copies.
   at::Camera cam{};at::RayHit hit{};ATStatus st=AT_NOT_READY;bool aim=false;int cx=0,cy=0;double flat=0;
   brush::Surface<GameIo> surface(editor,io);
   const bool cameraOk=camera_read(rt.base,cam);
   const bool flightView=flying.active&&cameraOk&&flight::same_pose(cam,flying.expected);
   if(!flying.active||flightView)mismatchFrames=0;else ++mismatchFrames;
   if(flying.active&&!flightView&&mismatchFrames>=15&&now>=flightStarted+1500){freecam::stop();stamp.reset();say(L"Flight camera overwritten - disable other camera mods");fprintf(f,"FLIGHT lost camera ownership\n");}
   bool mouseStamp=false;
   if(blockClick||pendingPick||buildChord||building||!flying.active||flying.panel||profileFault||dirty||editor.locked()||directTool>=0)stamp.reset();
   else if(flightView)mouseStamp=stamp.tick(mouse,true,now); // skip transient camera-read races without losing a held stroke
   if(cameraOk&&!flying.panel)st=at::raycast(surface,cam.pos,cam.forward,100,hit);
   if(st==AT_OK){
    cx=int(std::lround(hit.p.x));cy=int(std::lround(hit.p.y));
    flat=std::hypot(cx-cam.pos.x,cy-cam.pos.y);aim=hit.distance>=3&&hit.distance<=60;
   }
   if(building){
    using namespace construction;
    const bool targetOk=flightView&&aim&&!hit.seamTransition&&surface.finish()&&io.live()&&
      std::hypot(hit.p.x-flying.natural.pos.x,hit.p.y-flying.natural.pos.y)>3.0;
    auto t=construction_bridge::make_target(cam,hit,targetOk,flying.panel);t.grass=grassTool;t.action=flying.panel&&!catalog?3:pickAction;
    construction_bridge::update(t,now);
    bool edge[256]{};
    buildEachKey([&](int k){bool held=focused&&down(k);edge[k]=held&&!buildKeys[k];buildKeys[k]=held;});
    auto cs=construction_bridge::status();
    logCompletion(cs.completed); // before any new send can replace the completion
    int op=None,arg=0;
    const bool mouseEdge=mouse&&!blockClick&&!buildMouseWas;
    buildMouseWas=mouse;
    if(flightView&&!buildChord&&!esc&&cs.ready&&!cs.busy){
     if(menuOp){op=menuOp;arg=menuArg;}
     else if(flying.panel&&!catalog){}
     else if(flying.panel){
      if(edge[VK_BACK])op=SearchBack;
      else if(edge[VK_DELETE])op=SearchClear;
      else if(edge[VK_UP]){op=SearchStep;arg=-1;}
      else if(edge[VK_DOWN]){op=SearchStep;arg=1;}
      else if(edge[VK_RETURN]||mouseEdge){op=SearchSelect;blockClick=true;}
      else if(!down(VK_CONTROL)&&!down(VK_MENU)){
       for(int k='A';k<='Z';k++)if(edge[k]){op=SearchChar;arg=k+32;break;}
       for(int k='0';k<='9'&&op==None;k++)if(edge[k]){op=SearchChar;arg=k;break;}
       if(edge[VK_SPACE]){op=SearchChar;arg=32;}
       if(edge[VK_OEM_MINUS]){op=SearchChar;arg=95;}
      }
     }else{
      if(fire[::Undo])op=construction::Undo;else if(fire[::Redo])op=construction::Redo;
      else if(edge[VK_RBUTTON]&&!grassTool){op=Cancel;pickAction=0;}
      else if(edge['H']){pickAction=0;grassRestore=false;grassTool=!grassTool;say(grassTool?L"Grass brush: LMB remove, RMB restore":L"Construction active");}
      else if(grassTool){
       if(mouseEdge&&targetOk){op=grassRestore?GrassRestore:GrassHide;arg=radius;}
       else if(edge[VK_RBUTTON]&&targetOk){op=GrassRestore;arg=radius;}
       else if(fire[::Apply]&&targetOk){op=GrassHide;arg=radius;}
       else if(fire[::Lower]&&targetOk){op=GrassRestore;arg=radius;}
      }
      else if(edge['N'])op=Next;else if(edge['J'])op=Prev;
      else if(edge['R']){op=Rotate;arg=1;}else if(edge['T']){op=Rotate;arg=-1;}
      else if(edge['G'])op=Grid;else if(edge['L'])op=Line;
      else if(edge['M'])op=Move;else if(edge[VK_DELETE]||edge['K'])op=Delete;
      else if(edge[VK_PRIOR]){op=Height;arg=1;}else if(edge[VK_NEXT]){op=Height;arg=-1;}
      else if(mouseEdge&&pickAction)op=pickAction==1?Move:Delete;
      else if(mouseEdge&&targetOk)op=Place;
     }
    }
    if(op!=None&&construction_bridge::command(op,arg,t,now)){
     if(op==SearchSelect){catalog=false;freecam::panel=false;blockClick=true;}
     if(op==Move||op==Delete)pickAction=0;
     if(op==Delete){freecam::panel=true;blockClick=true;paletteMouseWas=true;flying=freecam::status();}
     auto sent=construction_bridge::status();
     fprintf(f,"CONSTRUCTION queued session=%d seq=%d op=%d arg=%d target=%d,%d,%d\n",sent.session,sent.sequence,op,arg,t.x,t.y,t.z);
    }
    if(cs.ready!=buildReadyWas){buildReadyWas=cs.ready;fprintf(f,"CONSTRUCTION Lua ready=%d\n",int(cs.ready));}
    if(cs.fault)say(L"Construction bridge fault - toggle mode or restart; no retries");
    else if(!cs.ready)say(L"Waiting for Architect Lua / Mercenaries / known map");
    else if(cs.busy)say(L"Construction command pending");
    else if(now>messageUntil)say(L"Construction active | see in-game catalog");
    if(cameraOk&&!flying.panel&&targetOk&&(grassTool||pickAction)){
     frame.hit=true;
     for(unsigned i=0;i<at::RingPoints;i++){const double a=6.283185307179586*i/at::RingPoints;
      const double r=grassTool?radius:.35,x=hit.p.x+r*std::cos(a),y=hit.p.y+r*std::sin(a);double z=hit.p.z;
      if(!grassTool||at::height_at(surface,x,y,z)==AT_OK)frame.visible[i]=at::project(cam,{x,y,z+.08},frame.points[i]);}
    }
   }else{
   bool didEdit=false;
   const bool undo=fire[Undo],redo=fire[Redo],apply=fire[Apply]||mouseStamp,lower=fire[Lower];
   const bool select=fire[ModeNext],pick=fire[PickLevel],slope=fire[PickSlope];
   const int commands=int(select)+int(pick)+int(slope)+int(undo)+int(redo)+int(apply)+int(lower)+int(fire[PauseRestore]);
   if(!buildChord&&!fire[Toggle]&&!fire[PauseRestore]&&!flightChord&&!esc&&directTool<0&&commands==1&&(!flying.requested||flightView)&&!flying.panel){
    if(select){
     controls.cycle();swprintf_s(message,240,L"Selected %hs",brush::mode_name(controls.mode));messageUntil=GetTickCount64()+3000;
     fprintf(f,"MODE %s\n",brush::mode_name(controls.mode));
    }else if(pick||slope){
     if(!aim||hit.seamTransition||!surface.finish()||!io.live())say(L"Aim at verified terrain 3-60 m away to pick");
     else{
      const auto capture=pick?controls.pick(hit.p):controls.capture(hit.p);
      if(capture==brush::Capture::Rejected)say(L"Invalid target: slope endpoints must be 2-128 m apart");
      else if(capture==brush::Capture::Level){
       swprintf_s(message,240,L"FLATTEN: target %.2f m",*controls.level);messageUntil=GetTickCount64()+4000;
       fprintf(f,"PICK_LEVEL x=%.3f y=%.3f height=%.3f\n",hit.p.x,hit.p.y,hit.p.z);
      }else if(capture==brush::Capture::Start){
       say(L"SLOPE A set - aim at endpoint B, then F4");
       fprintf(f,"SLOPE_A x=%.3f y=%.3f z=%.3f\n",hit.p.x,hit.p.y,hit.p.z);
      }else{
       swprintf_s(message,240,L"SLOPE ready: %.1f m, grade %+.1f%%",controls.ramp.length(),100*controls.ramp.grade());
       messageUntil=GetTickCount64()+4000;
       fprintf(f,"SLOPE_B x=%.3f y=%.3f z=%.3f length=%.3f grade=%.4f\n",hit.p.x,hit.p.y,hit.p.z,controls.ramp.length(),controls.ramp.grade());
      }
     }
    }else{
     const auto tool=controls.tool(Strengths[strength],lower);
     const char*op=undo?"UNDO":redo?"REDO":brush::mode_name(tool.mode);
     bool attempted=false;
     refresh::Job next{&editor,&io,undo?refresh::Action::Undo:redo?refresh::Action::Redo:refresh::Action::Stroke,cx,cy,radius,tool};
     if(editor.locked())say(L"LOCKED - quit without saving");
     else if(profileFault||dirty)say(L"Profile save blocked - no further edits");
     else if(profile.count()+4096>persistence::MaxRecords&&!(tool.mode==brush::Mode::Reset&&!undo&&!redo))say(L"Profile capacity reached - select a new profile");
     else if(undo||redo)attempted=true;
     else if(!aim)say(L"Aim at terrain 3-60 m away");
     else if(flat<radius+.5||(flightView&&std::hypot(cx-flying.natural.pos.x,cy-flying.natural.pos.y)<radius+.5))say(L"Too close: brush would reach camera or player");
     else if(mouseStamp&&hit.seamTransition)say(L"Mouse brush: uncertain seam");
     else if(tool.mode==brush::Mode::Flatten&&!tool.level)say(L"F5: pick the desired level first");
     else if(tool.mode==brush::Mode::Slope&&!tool.ramp.ready())say(L"F4: pick slope endpoints A and B first");
     else attempted=true;
     if(flightView){next.captureWindow=window;next.mouseHeld=mouseStamp;if(mouseStamp){next.aimCamera=cam;next.deadline=GetTickCount64()+300;}}
     if(mouseStamp&&!attempted)stamp.failed();
     if(attempted){
      const auto result=refresh::run(f,next);const auto&r=result.result;
      fprintf(f,"%s status=%d why=%s centre=%d,%d radius=%d strength=%.2f words=%u vertices=%u sectors=%u clamped=%u purged=%u undo=%u redo=%u\n",
       op,int(r.status),r.why,cx,cy,radius,tool.strength,r.words,r.vertices,unsigned(r.sectors.size()),r.clamped,r.purged,
       unsigned(editor.undo_depth()),unsigned(editor.redo_depth()));
      if(mouseStamp&&r.status!=brush::Status::Ok&&r.status!=brush::Status::Empty){
       // A transient busy queue / changed aim is not a failed transaction.
       if(r.status!=brush::Status::Refused||
          (strcmp(r.why,"mesh queues busy")&&strcmp(r.why,"mouse target expired")&&strcmp(r.why,"mouse capture expired")&&strcmp(r.why,"no frame callback")))
        stamp.failed();
      }
      if(r.status==brush::Status::Ok){
       didEdit=true;
      bool captured=false;try{captured=profile.capture(editor,r);}catch(...){captured=false;}
      if(!captured){profileFault=true;fprintf(f,"SAVE capture failed; edit applied, profile unchanged; no further writes\n");}
      else {dirty=true;saveProfile();}
      swprintf_s(message,240,L"%hs: %u points%ls%ls%ls",op,r.vertices,r.clamped?L" | height limit reached":L"",
        r.purged?L" | history cleared":L"",profileFault?L" | PROFILE ERROR":dirty?L" | SAVE FAILED":L" | SAVED");
      messageUntil=GetTickCount64()+4000;
      }else{
       swprintf_s(message,240,L"%hs: %hs",op,r.why);messageUntil=GetTickCount64()+4000;
      }
      fflush(f);
     }
    }
   }
   if(aim&&!flying.panel&&(!flying.requested||flightView)){
    brush::Surface<GameIo> updatedSurface(editor,io);
    const double aspect=double(rect.right-rect.left)/double(rect.bottom-rect.top);
    frame.hit=std::abs((cam.tanX/cam.tanY)/aspect-1)<.15;
    for(unsigned i=0;i<at::RingPoints&&frame.hit;i++){
     const double a=6.283185307179586*i/at::RingPoints,x=cx+std::cos(a)*radius,y=cy+std::sin(a)*radius;double z=0;
     if(at::height_at(didEdit?updatedSurface:surface,x,y,z)==AT_OK)frame.visible[i]=at::project(cam,{x,y,z+.08},frame.points[i]);
    }
   }
   if(cameraOk&&controls.mode==brush::Mode::Slope&&
      std::abs((cam.tanX/cam.tanY)/(double(rect.right-rect.left)/double(rect.bottom-rect.top))-1)<.15){
    const std::optional<at::Vec> points[]={controls.ramp.a,controls.ramp.b};
    for(unsigned i=0;i<2;++i)if(points[i]){
     auto p=*points[i];p.z+=.12;frame.anchorVisible[i]=at::project(cam,p,frame.anchors[i]);
    }
   }
   if(GetTickCount64()>messageUntil){
    if(editor.locked())wcscpy_s(message,240,L"LOCKED - quit without saving");
    else if(profileFault||dirty)wcscpy_s(message,240,L"PROFILE SAVE ERROR - editing suspended");
    else if(aim)swprintf_s(message,240,flying.active?L"X %d Y %d | Z %.2f m | LMB paint | F11 undo | F7 redo":L"X %d Y %d | Z %.2f m | F10 apply  F8 lower  F11 undo  F7 redo",cx,cy,hit.p.z);
    else swprintf_s(message,240,L"No target (%d). Aim at terrain 3-60 m away",int(st));
   }
   } // terrain mode only
  }else if(enabled&&!world)wcscpy_s(message,240,L"World not ready");
  static constexpr COLORREF Colors[]={RGB(100,255,100),RGB(255,154,92),RGB(90,220,255),RGB(195,155,255),RGB(255,218,85),RGB(255,110,110)};
  frame.palette=flying.active&&flying.panel;frame.pointer=flying.pointer;
  frame.brushColor=building?(grassTool?RGB(80,230,130):RGB(250,203,104)):Colors[int(controls.mode)];
  frame.page=building?(grassTool?2:1):0;frame.catalog=catalog;
  frame.selected=building?(grassTool?(grassRestore?4:3):(pickAction==1?5:pickAction==2?8:4)):3+int(controls.mode);
  const auto statusNow=construction_bridge::status();
  const wchar_t* toolName=menu::label(frame.page,frame.selected);
  if(!flying.active)toolName=L"Нет связи с камерой";
  else if(catalog)toolName=L"Поиск • ↑ ↓ Enter";
  else if(pendingPick)toolName=controls.mode==brush::Mode::Slope?L"ЛКМ • точка уклона":L"ЛКМ • высота";
  else if(building&&statusNow.fault)toolName=L"Нет подтверждения";
  else if(building&&!statusNow.ready)toolName=L"Подключение…";
  else if(building&&statusNow.busy)toolName=L"Ожидание…";
  else if(profileFault||dirty)toolName=L"Профиль не сохранён";
  else if(building&&statusNow.result<0&&!pickAction)toolName=L"Команда отклонена";
  else if(grassTool&&grass_bridge::luaState.load()==1)toolName=L"Трава обновляется";
  else if(grassTool&&(grass_bridge::stateForHud.load()<0||grass_bridge::luaState.load()<0))toolName=L"Трава: повтор синхронизации";
  if(frame.palette){frame.hit=false;frame.anchorVisible[0]=frame.anchorVisible[1]=false;}
  if(frame.page==1)swprintf_s(frame.title,240,L"ARCHITECT    •    %ls     |     Tab  Меню     Esc  Выход",toolName);
  else swprintf_s(frame.title,240,L"ARCHITECT    •    %ls    •    %d м     |     Tab  Меню     Esc  Выход",toolName,radius);
  if(!building&&flying.active&&!frame.palette&&!pendingPick&&!dirty&&!profileFault)
   swprintf_s(frame.title,240,L"Рельеф   •   %ls   •   %d м   •   %.2f м     |     Tab  Меню     Esc  Выход",toolName,radius,Strengths[strength]);
  if(focused&&enabled)overlay.show(window,rect,frame,f);else overlay.hide();
  logCompletion(construction_bridge::status().completed);
  int gstate=grass_bridge::stateForHud.load(),gcount=grass_bridge::applied.load();
  if(gstate!=grassStatusWas||gcount!=grassAppliedWas){grassStatusWas=gstate;grassAppliedWas=gcount;
   fprintf(f,"GRASS bridge state=%d activeMasks=%d (1=accepted,0=waiting,-1=refused)\n",gstate,gcount);
  }
  const int lua=grass_bridge::luaState.load(),desired=grass_bridge::luaCount.load();
  const unsigned receipts=grass_bridge::received.load();
  if(lua!=grassLuaWas||desired!=grassDesiredWas||receipts!=grassReceivedWas){
   fprintf(f,"GRASS wire lua=%d desired=%d serial=%d revision=%d total=%d offset=%d native=%d receipts=%u pendingCells=%u\n",
    lua,desired,grass_bridge::rxSerial.load(),grass_bridge::rxRevision.load(),grass_bridge::rxTotal.load(),
    grass_bridge::rxOffset.load(),grass_bridge::rxResult.load(),receipts,merged_sync::pendingCells.load());
   grassLuaWas=lua;grassDesiredWas=desired;grassReceivedWas=receipts;
  }
  merged_sync::report(f);fflush(f);Sleep(enabled?40:120);
 }
 construction_bridge::stop();freecam::stop();if(dirty&&!profileFault)saveProfile();overlay.hide();fclose(f);return 0;
}
BOOL WINAPI DllMain(HINSTANCE dll,DWORD reason,LPVOID){
 if(reason==DLL_PROCESS_ATTACH){
  self=dll;DisableThreadLibraryCalls(dll);HANDLE h=CreateThread(nullptr,0,run,nullptr,0,nullptr);if(h)CloseHandle(h);
 }
 return TRUE;
}
