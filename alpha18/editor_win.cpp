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
#include "global_history.hpp"
#include "editor_settings.hpp"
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
#include "surface_material_win.hpp"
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
#include "catalog_input.hpp"
#include "restore_pacing.hpp"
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
 HWND captureWindow=nullptr;bool mouseHeld=false;uint64_t deadline=0;at::Camera aimCamera{};flight::PanelPoint aimPointer{};unsigned expectedGroup=0;bool restorePair=false,automaticRestore=false;HWND restoreWindow=nullptr; };
struct Outcome { brush::Result result{}; Sphere sphere{}; vegetation::Stats veg{};
 bool invoked=false;uint64_t nativeMs=0,procMs=0,publishMs=0,commitMs=0,elapsedMs=0; };
static uintptr_t base=0;
static Render original=nullptr;
static std::mutex guard;
static Job job{};
static Outcome outcome{};
static bool armed=false,completed=false,vegetationEnabled=false;
static unsigned calls=0,site_hits=0;
static std::atomic<uint64_t> vegetationTicks{0},vegetationTotalMs{0},vegetationMaxMs{0};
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
 if(!lock||(!armed&&!merged_sync::wanted()&&!construction_bridge::wanted()&&!grass_bridge::due()))return;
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
 const auto syncVegetation=[&](){
  if(!merged_sync::wanted())return;
  const auto started=GetTickCount64();
  try{merged_sync::tick(cvar);}catch(...){++merged_sync::counts.refused;}
  auto ms=GetTickCount64()-started;++vegetationTicks;vegetationTotalMs+=ms;
  auto old=vegetationMaxMs.load();while(old<ms&&!vegetationMaxMs.compare_exchange_weak(old,ms)){}
 };
 if(!armed){syncVegetation();return;}
 const uintptr_t terrain=job.io->l.terrain;
 if(!job.io->live()){why="world changed";return;}
 if(job.automaticRestore&&job.restoreWindow&&GetForegroundWindow()!=job.restoreWindow){why="restore focus changed";armed=false;completed=true;outcome.result.status=brush::Status::Refused;outcome.result.why=why;return;}
 if(job.captureWindow&&(GetForegroundWindow()!=job.captureWindow||!freecam::active||!freecam::lease()||
    GetTickCount64()-freecam::lastApplied.load()>=500||(job.mouseHeld&&(freecam::cameraLook.load()||freecam::key(VK_RBUTTON)))||
    (job.mouseHeld&&!freecam::leftButton.load()&&!freecam::key(VK_LBUTTON)))){why="mouse capture expired";armed=false;completed=true;outcome.result.status=brush::Status::Refused;outcome.result.why=why;return;}
 if(job.mouseHeld){
  at::Camera actual{};
  const auto expiry=job.deadline;const auto cursor=freecam::status().pointer;
  if(std::hypot(cursor.x-job.aimPointer.x,cursor.y-job.aimPointer.y)>.025||GetTickCount64()>expiry||!camera_read(base,actual)||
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
  const auto nativeStart=GetTickCount64();
  reinterpret_cast<Invalidate>(base+0x35411d0)(owner,&sphere);
  outcome.nativeMs=GetTickCount64()-nativeStart;
  if(!value)*flag=0;
  outcome.sphere=sphere;outcome.invoked=true;why="returned";
  // A vegetation refusal must NOT roll back a successful native mesh request.
  const auto procStart=GetTickCount64();
  outcome.veg=vegetation::request(*job.io,cvar,r,vegetationEnabled);
  outcome.procMs=GetTickCount64()-procStart;
  return true;
 };
 const auto commitStart=GetTickCount64();
 if(job.action==Action::Undo)outcome.result=job.editor->undo(*job.io,applyNative,job.expectedGroup);
 else if(job.action==Action::Redo)outcome.result=job.editor->redo(*job.io,applyNative,job.expectedGroup);
 else if(job.action==Action::Replay&&job.patch)outcome.result=job.editor->replay(*job.io,*job.patch,job.replayGuard,applyNative,job.restorePair);
 else outcome.result=job.editor->apply(*job.io,job.cx,job.cy,job.radius,job.tool,applyNative);
 outcome.commitMs=GetTickCount64()-commitStart;
 if(outcome.invoked&&outcome.result.status==brush::Status::Ok)try{
  const auto publishStart=GetTickCount64();
  merged_sync::publish(*job.editor,outcome.result,job.io->l,job.mouseHeld?450:150);
  outcome.publishMs=GetTickCount64()-publishStart;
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
 const auto started=GetTickCount64();
 {std::lock_guard<std::mutex> lock(guard);job=next;outcome={};armed=true;completed=false;calls=site_hits=0;why="no frame callback";}
 const auto end=next.mouseHeld?next.deadline:started+(next.automaticRestore?750:3000);
 do {Sleep(10);std::lock_guard<std::mutex> lock(guard);if(completed)break;
  if(next.captureWindow&&(GetForegroundWindow()!=next.captureWindow||freecam::key(VK_ESCAPE))){
   armed=false;completed=true;why="capture canceled by focus or Escape";outcome.result.status=brush::Status::Refused;outcome.result.why=why;break;
  }
 }while(GetTickCount64()<end);
 std::lock_guard<std::mutex> lock(guard);armed=false;job={};
 if(!completed){outcome.result.status=brush::Status::Refused;outcome.result.why=why;}
 fprintf(f,"EXECUTOR done=%d native=%d reason=%s callbacks=%u siteHits=%u sphere=%.2f,%.2f,%.2f r=%.1f\n",
  int(completed),int(outcome.invoked),why,calls,site_hits,outcome.sphere.x,outcome.sphere.y,outcome.sphere.z,outcome.sphere.radius);
 if(outcome.invoked){
  const auto&v=outcome.veg;
  fprintf(f,"VEG proc=%d merged=%d vegetation=%d decals=%d textureDelay=%d active=%u overlap=%u ready=%u marked=%u objects=%u skipped=%u reason=%s\n",
   v.proc,v.merged,v.vegetation,v.decals,v.textureDelay,v.active,v.overlap,v.ready,v.marked,v.objects,v.skipped,v.why);
 }
 outcome.elapsedMs=GetTickCount64()-started;
 fprintf(f,"EXECUTOR timing action=%s worker_ms=%llu commit_including_native_ms=%llu native_ms=%llu proc_ms=%llu publish_ms=%llu\n",
  next.action==Action::Replay?(next.automaticRestore?(next.restorePair?"RESTORE_PAIR":"RESTORE"):"SESSION_TILE"):next.action==Action::Undo?"UNDO":next.action==Action::Redo?"REDO":"BRUSH",
  (unsigned long long)outcome.elapsedMs,(unsigned long long)outcome.commitMs,(unsigned long long)outcome.nativeMs,(unsigned long long)outcome.procMs,(unsigned long long)outcome.publishMs);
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
 // Rev7 never enables the experimental render-job wait.
 merged_sync::allowAcceleration=false;
 if(wcscpy_s(slash+1,remaining,L"ArchitectTerrainAlpha19Scene.log"))return 0;
 FILE*f=nullptr;if(_wfopen_s(&f,path,L"w")||!f)return 0;
 fprintf(f,"Architect Alpha19 Scene Tools | read-only Surface API | group, scatter, segment paths\n");fflush(f);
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
 Overlay overlay,worldOverlay;if(!overlay.init(self)||!worldOverlay.init(self)){fprintf(f,"STOP overlay unavailable; no writes\n");fclose(f);return 0;}
 if(!refresh::install(f,rt.base)){fprintf(f,"STOP hook refused; no writes\n");fclose(f);return 0;}
 const bool materialSupported=material_live::anchors(rt.base);
 fprintf(f,"SURFACE anchors=%s liveWrites=0 textureRefresh=unverified\n",materialSupported?"PASS":"FAIL");
 freecam::install(f,rt.base);
 construction_bridge::init(rt.base);
 grass_bridge::init(rt.base);
 fprintf(f,"GRASS bridge=%s\n",grass_bridge::wanted()?"PASS":"disabled");
 fprintf(f,"CONSTRUCTION console anchors=%s\n",construction_bridge::status().supported?"PASS":"FAIL");
 fprintf(f,"READY Alpha19 Scene Tools Ctrl+Shift+F9 editor; RMB look; Tab menu; Ctrl+Z/Y/S; Esc exit\n");fflush(f);

 brush::Editor editor;brush::Controls controls;Layout prior{};bool had=false,enabled=false;
 persistence::Scheduler scheduler;
 persistence::Profile sessionBaseline;std::vector<brush::Stroke> cancelPatches;size_t cancelIndex=0;bool dirty=false,saveFailed=false,profileFault=false,paused=false;
 restore_pacing::Gate restoreGate;bool restorePairs=true;
 uint64_t nextSave=0,nextScanReport=0;
 editor.set_edit_guard([&](int key,const brush::View&v){
  return !saveFailed&&!profileFault&&profile.verify(key,v,editor,true);
 });
 auto saveProfile=[&](){
  if(!dirty||profileFault)return;
  bool saved=false;try{saved=store.save(profile);}catch(...){saved=false;}
  if(saved){dirty=false;saveFailed=false;fprintf(f,"SAVE ok generation=%llu sectors=%zu records=%zu\n",
   (unsigned long long)profile.generation,profile.sectors.size(),profile.count());}
  else {saveFailed=true;fprintf(f,"SAVE failed; editing suspended; retry scheduled\n");nextSave=GetTickCount64()+2000;}
  fflush(f);
 };
 const auto settingsPath=gameBin/"ArchitectTerrainAlpha18Rev6.settings";
 editor_settings::Values savedSettings{};
 persistence::Bytes settingsBytes;
 bool settingsWritable=persistence::kind(settingsPath)==persistence::PathKind::Missing;
 if(!settingsWritable&&persistence::read_bytes(settingsPath,settingsBytes,20))settingsWritable=editor_settings::decode(settingsBytes,savedSettings);
 if(!settingsWritable)fprintf(f,"SETTINGS ignored malformed or inaccessible file; defaults only\n");
 int radius=savedSettings.radius,strength=savedSettings.strength;
 controls.mode=static_cast<brush::Mode>(savedSettings.mode);
 {std::lock_guard<std::mutex> l(freecam::poseGuard);freecam::pose.speed=savedSettings.speed;}
 uint64_t nextSettings=0;
 construction::CatalogInput catalogInput;
 at::RayHit browseHit{};at::Camera browseCam{};ATStatus browseStatus=AT_NOT_READY;uint64_t browseTime=0;int browseWidth=0;bool browseCache=false;
 bool openMenu=false,catalog=false,blockClick=true,grassRestore=false,pendingPick=false;
 bool materialMode=false,materialPick=false,materialLocal=false,materialHavePalette=false;
 int materialSelected=-1,materialPage=0,materialStrength=100,materialRadius=5;
 material::Palette materialPalette{};
 material_live::Catalog materialCatalog;
 uint64_t nextMaterialCatalog=0;
 std::wstring materialStatus=L"Покрытия: только просмотр, без записи";
 auto materialIds=[&](){
  std::vector<int> ids;
  for(const auto&e:materialCatalog)
   if(!materialLocal||(materialHavePalette&&material::slot_for(materialPalette,e.id)>=0))ids.push_back(e.id);
  return ids;
 };
 auto selectMaterial=[&](int id){
  materialSelected=id;materialStatus=L"Предпросмотр: "+material_live::name(materialCatalog,id)+L" (ЛКМ по земле)";
 };
 auto clearMaterial=[&](){
  materialMode=materialPick=materialLocal=materialHavePalette=false;materialCatalog.clear();
  materialPage=0;materialSelected=-1;nextMaterialCatalog=0;materialStatus=L"Покрытия: только просмотр, без записи";
 };
 int pickAction=0;
 bool building=false,buildChordWas=false,buildMouseWas=true;
 bool suspended=false,resumeMenu=false,resumeBuild=false,strokeHeld=false;
 bool sessionBuild=false,cancelTerrain=false,cancelBuild=false,cancelSent=false,returnToTerrain=false;
 bool shortcutUndo=false,shortcutRedo=false,shortcutSave=false;
 unified::History timeline;
 bool sessionStarted=false,remotePending=false,remoteSent=false,remoteRedo=false,historyPartial=false,bridgeHistoryPause=false;
 unified::Entry remoteEntry{},partialEntry{};
 bool partialRedo=false;uint64_t remoteReadyUntil=0;
 unsigned historyGroup=0;bool groupRedo=false;
 int editEpoch=0;uint64_t confirmUntil=0,cancelReadyUntil=0,nextBridgeRetry=0,cancelRetryAt=0;
 uint64_t perfStart=GetTickCount64(),loopTotal=0,loopMax=0;unsigned loopCount=0;
 bool buildKeys[256]{}; uint64_t buildEvent=0,uiBuildEvent=0;bool buildReadyWas=false,grassTool=false;
 static constexpr int buildSpecial[]={VK_BACK,VK_DELETE,VK_UP,VK_DOWN,VK_RETURN,VK_SPACE,VK_OEM_MINUS,VK_RBUTTON,VK_PRIOR,VK_NEXT};
 auto buildEachKey=[&](auto fn){for(int k='A';k<='Z';k++)fn(k);for(int k='0';k<='9';k++)fn(k);for(int k:buildSpecial)fn(k);};
 flight::StampGate stamp;bool tabWas=false,escapeWas=false,paletteMouseWas=true;
 bool digitsWas[6]{},speedUpWas=false,speedDownWas=false;uint64_t flightStarted=0,nextFlightLog=0;unsigned mismatchFrames=0;
 bool wasDown[KeyCount]{};uint64_t repeatAt[KeyCount]{};bool needRelease=true;
 wchar_t message[240]=L"Ctrl+Shift+F9: brush mode";uint64_t messageUntil=UINT64_MAX;   // hint stays until first use
 auto say=[&](const wchar_t*t){wcscpy_s(message,240,t);messageUntil=GetTickCount64()+4000;};
 auto logCompletion=[&](const construction::Completion&ack){
  if(ack.event==buildEvent)return;
  buildEvent=ack.event;
  using namespace construction;
  fprintf(f,"CONSTRUCTION ack session=%d seq=%d op=%d result=%d reason=%d receipt=%d detail=%s%s\n",ack.packet.session,ack.packet.seq,ack.packet.op,ack.result,ack.reason,ack.receipt,reason_text(ack.reason),ack.result==-2?" timeout":ack.result==-3?" canceled-unconfirmed":"");
  const int op=ack.packet.op;
  if(op==construction::Undo||op==construction::Redo){
   if(remotePending&&remoteSent){
    if(ack.result==1&&ack.packet.arg==int(remoteEntry.id)&&op==(remoteRedo?construction::Redo:construction::Undo)&&ack.receipt==int(remoteEntry.id)&&timeline.finish(remoteRedo,remoteEntry))
     say(remoteRedo?L"Повторено строительство / трава":L"Отменено строительство / трава");
    else if(ack.result==1||ack.result==-2||ack.result==-3||ack.receipt>0||ack.reason==1){timeline.block();say(L"История не подтверждена — используйте отмену сессии");}
    else say(L"Отмена объекта отклонена — проверьте доступность объекта");
    remotePending=remoteSent=false;
   }else if(ack.result==1||ack.receipt>0)timeline.block();
  }else if(op==Place||op==Delete||op==GrassHide||op==GrassRestore){
   if(ack.result==1&&ack.receipt>0)timeline.record({unified::Domain::Scene,unsigned(ack.receipt)});
   else if(ack.result==-2||ack.result==-3||ack.receipt>0||(op==Delete&&ack.result==1)){timeline.block();say(L"Изменение не подтверждено — отмените сессию");}
  }
  fprintf(f,"HISTORY undo=%zu redo=%zu blocked=%d\n",timeline.undo_size(),timeline.redo_size(),int(timeline.blocked()));
 };
 auto resetWorldHistory=[&](){clearMaterial();timeline.clear();sessionStarted=false;sessionBuild=false;remotePending=remoteSent=historyPartial=bridgeHistoryPause=false;historyGroup=0;cancelTerrain=cancelBuild=cancelSent=false;};
 auto finishSession=[&](){editor.clear_history();timeline.clear();historyPartial=false;remotePending=remoteSent=false;historyGroup=0;say(L"Session rolled back");fprintf(f,"SESSION rollback complete epoch=%d\n",editEpoch);};
 int grassStatusWas=-2,grassAppliedWas=-1,grassLuaWas=-100,grassDesiredWas=-1,previewWas=-99,aimWas=-1,previewReasonWas=-99,previewBuildWas=0;unsigned grassReceivedWas=0;
 for(;;){
  if((uintptr_t)GetModuleHandleW(L"WHGame.dll")!=rt.base){fprintf(f,"STOP WHGame changed\n");break;}
  overlay.pump();RECT rect{};HWND window=nullptr;const bool focused=overlay.target(rect,window);
  const uint64_t now=GetTickCount64();
  bool fire[KeyCount]{};
  logCompletion(construction_bridge::status().completed);
  if(!building&&!remotePending&&!cancelBuild&&construction_bridge::wanted())construction_bridge::stop();
  // Never apply a held chord just because the game regained foreground.
  if(!focused){
   if(enabled&&!suspended){suspended=true;resumeMenu=freecam::panel.load()||openMenu;resumeBuild=building;saveProfile();fprintf(f,"FOCUS suspended menu=%d build=%d\n",int(resumeMenu),int(resumeBuild));}
   needRelease=true;freecam::stop();stamp.reset();editor.end_stroke();strokeHeld=false;paletteMouseWas=true;
   if(building||remotePending||cancelBuild){building=false;bridgeHistoryPause=false;construction_bridge::stop();logCompletion(construction_bridge::status().completed);if(remotePending){remotePending=remoteSent=false;}if(cancelBuild){cancelBuild=cancelSent=false;fprintf(f,"SESSION rollback interrupted by focus change; retry explicitly\n");}}buildMouseWas=true;
  }
  if(focused){freecam::clientW=int(rect.right-rect.left);freecam::clientH=int(rect.bottom-rect.top);}
  freecam::pulse(focused?window:nullptr);
  if(focused&&needRelease){
   bool held=down(VK_LBUTTON)||down(VK_RBUTTON)||down(VK_MENU)||down(VK_CONTROL)||down(VK_SHIFT)||down(VK_TAB)||down(VK_ESCAPE)||down('W')||down('A')||down('S')||down('D')||down('Q')||down('E');for(int k:KeyCode)held=held||down(k);
   if(!held)needRelease=false;
  }
  for(int i=0;i<KeyCount;i++){
   const bool isDown=focused&&!needRelease&&chord(KeyCode[i]);
   const bool repeats=i==Apply||i==Lower||i==RadiusUp||i==RadiusDown||i==StrengthUp||i==StrengthDown;
   if(isDown&&!wasDown[i]){fire[i]=true;repeatAt[i]=now+600;}
   else if(isDown&&repeats&&now>=repeatAt[i]){fire[i]=true;repeatAt[i]=now+(i==Apply||i==Lower?500:200);}
   wasDown[i]=isDown;
  }
  if(confirmUntil&&now>confirmUntil)confirmUntil=0;
  if(dirty&&!profileFault&&now>=nextSave)saveProfile();
  if(enabled&&!cancelTerrain&&!cancelBuild&&fire[PauseRestore]){paused=!paused;fprintf(f,"RESTORE pause=%d\n",int(paused));say(paused?L"Profile restore paused (F3)":L"Profile restore resumed");}
  if(fire[Toggle]&&!enabled&&!sessionStarted){
   if(dirty)saveProfile();bool checkpoint=false;
   if(!saveFailed&&!profileFault)try{checkpoint=store.checkpoint(profile);}catch(...){checkpoint=false;}
   if(!checkpoint){fire[Toggle]=false;say(L"Profile checkpoint refused - editor unavailable");fprintf(f,"SESSION checkpoint refused\n");}
  }
  if(fire[Toggle]){enabled=!enabled;
   if(enabled&&!sessionStarted){sessionStarted=true;sessionBaseline=profile;fprintf(f,"SESSION checkpoint generation=%llu records=%zu\n",(unsigned long long)profile.generation,profile.count());cancelPatches.clear();cancelIndex=0;editor.clear_history();timeline.clear();++editEpoch;if(editEpoch<=0||editEpoch>16000000)editEpoch=1;sessionBuild=false;cancelTerrain=cancelBuild=cancelSent=false;historyGroup=0;confirmUntil=0;}
   else saveProfile();if(!enabled){freecam::stop();stamp.reset();}fprintf(f,"BRUSH MODE %d\n",int(enabled));say(enabled?L"Brush mode ON":L"Ctrl+Shift+F9: brush mode");}
  if(enabled&&!cancelTerrain&&!cancelBuild&&fire[RadiusUp]){if(materialMode)materialRadius=std::min(brush::MaxRadius,materialRadius+1);else radius=std::min(brush::MaxRadius,radius+1);}
  if(enabled&&!cancelTerrain&&!cancelBuild&&fire[RadiusDown]){if(materialMode)materialRadius=std::max(brush::MinRadius,materialRadius-1);else radius=std::max(brush::MinRadius,radius-1);}
  if(enabled&&fire[StrengthUp]){if(materialMode)materialStrength=std::min(100,materialStrength+10);else strength=std::min(int(sizeof Strengths/sizeof*Strengths)-1,strength+1);}
  if(enabled&&fire[StrengthDown]){if(materialMode)materialStrength=std::max(10,materialStrength-10);else strength=std::max(0,strength-1);}

  GameIo io{rt,{},{}};
  const bool world=rt.current(io.l);
  if(world){
   if(had&&!same(prior,io.l)){construction_bridge::stop();logCompletion(construction_bridge::status().completed);resetWorldHistory();building=false;enabled=false;suspended=false;resumeBuild=false;cancelTerrain=cancelBuild=cancelSent=false;historyGroup=0;saveProfile();freecam::stop();stamp.reset();merged_sync::reset();scheduler.reset();restoreGate={};restorePairs=true;browseCache=false;controls.reset();if(!editor.locked())editor.reset();fprintf(f,"WORLD changed: targets cleared\n");say(L"World reloaded - targets cleared");}
   prior=io.l;had=true;
  }else if(had){
   uintptr_t sys=0;int state=-1;
   if(system_read(rt.base,sys,state)&&state!=13){construction_bridge::stop();logCompletion(construction_bridge::status().completed);resetWorldHistory();building=false;enabled=false;suspended=false;resumeBuild=false;saveProfile();merged_sync::reset();scheduler.reset();restoreGate={};restorePairs=true;browseCache=false;controls.reset();if(!editor.locked())editor.reset();had=false;}
  }
  // A transient terrain read must not silently close a same-world editor.
  // Stop real input and writes first; reacquire the checked world/camera.
  if(!world&&enabled&&had&&!suspended){
   suspended=true;resumeMenu=freecam::panel.load()||openMenu;resumeBuild=building;needRelease=true;saveProfile();
   freecam::stop();stamp.reset();editor.end_stroke();strokeHeld=false;
   if(building||remotePending||cancelBuild){building=false;bridgeHistoryPause=false;construction_bridge::stop();logCompletion(construction_bridge::status().completed);if(remotePending){remotePending=remoteSent=false;}if(cancelBuild)cancelBuild=cancelSent=false;}
   fprintf(f,"WORLD transient suspension\n");
  }
  const bool esc=focused&&down(VK_ESCAPE);
  if(esc||(!world&&!suspended)||!enabled){
   if(enabled){saveProfile();fprintf(f,"EDITOR exit pendingGrassCells=%u\n",merged_sync::pendingCells.load());}suspended=false;resumeBuild=false;cancelTerrain=cancelBuild=cancelSent=false;historyGroup=0;
   if(remotePending||building){bridgeHistoryPause=false;construction_bridge::stop();logCompletion(construction_bridge::status().completed);remotePending=remoteSent=false;}
   enabled=false;materialMode=materialPick=false;openMenu=catalog=pendingPick=grassTool=false;pickAction=0;blockClick=true;
  }else if(suspended&&world&&focused&&!needRelease){
   if(freecam::start(window,true)){suspended=false;openMenu=resumeMenu;flightStarted=now;blockClick=true;paletteMouseWas=true;fprintf(f,"FOCUS resumed\n");}
  }else if(fire[Toggle]){
   stamp.reset();blockClick=true;
   if(freecam::start(window)){flightStarted=now;openMenu=true;}
   else{enabled=false;say(L"Freecam unavailable");fprintf(f,"EDITOR refused: freecam unavailable\n");}
  }
  if((esc&&!escapeWas)||!world||!enabled){if(freecam::requested){freecam::stop();stamp.reset();say(L"Flight off");}}
  escapeWas=esc;
  auto flying=freecam::status();
  if(openMenu&&flying.active){openMenu=false;freecam::panel=true;paletteMouseWas=true;flying=freecam::status();}
  if(resumeBuild&&flying.active){resumeBuild=false;if(construction_bridge::begin(now,editEpoch)){building=true;sessionBuild=true;buildMouseWas=true;buildEachKey([&](int k){buildKeys[k]=down(k);});}else say(L"Construction reconnect refused");}
  if(flying.requested&&!flying.active&&now>=flightStarted+1500){
   freecam::stop();enabled=false;stamp.reset();say(L"Flight lost native camera callback - controls returned");fprintf(f,"FLIGHT timeout\n");flying=freecam::status();
  }
  const bool buildChord=focused&&!needRelease&&chord('B');
  if(buildChord&&!buildChordWas&&!catalog&&flying.active&&world&&enabled&&!cancelTerrain&&!cancelBuild&&!historyGroup&&!remotePending&&!construction_bridge::status().busy){
   materialMode=materialPick=false;catalog=pendingPick=false;pickAction=0;blockClick=true;if(building){grassTool=false;building=false;construction_bridge::stop();say(L"Terrain mode");}
   else if(!profileFault&&!saveFailed&&construction_bridge::begin(now,editEpoch)){grassTool=false;building=true;sessionBuild=true;say(L"Construction: waiting for Lua bridge");}
   else say(L"Construction unavailable: console anchor/ownership refused");
   stamp.reset();buildMouseWas=true;buildEachKey([&](int k){buildKeys[k]=down(k);});flying=freecam::status();
   fprintf(f,"CONSTRUCTION mode=%d\n",int(building));
  }
  buildChordWas=buildChord;
  if((building||remotePending)&&(!flying.active||!world||!focused||!enabled||profileFault||saveFailed)){building=grassTool=catalog=false;pickAction=0;blockClick=true;construction_bridge::stop();logCompletion(construction_bridge::status().completed);remotePending=remoteSent=false;buildMouseWas=true;stamp.reset();}
  if(building&&!historyGroup&&!remotePending&&!cancelBuild&&flying.active&&focused&&world&&enabled&&now>=nextBridgeRetry){
   const auto state=construction_bridge::status();
   if(bridgeHistoryPause||(!state.fault&&!state.busy&&!construction_bridge::wanted())){
    nextBridgeRetry=now+1000;bridgeHistoryPause=false;
    if(!construction_bridge::begin(now,editEpoch))say(L"Строительный мост недоступен");
   }
  }
    const bool tab=focused&&!needRelease&&!down(VK_MENU)&&!down(VK_CONTROL)&&down(VK_TAB);
  if(flying.active&&tab&&!tabWas&&!cancelTerrain&&!cancelBuild&&!historyGroup&&!remotePending){freecam::panel=catalog||!freecam::panel.load();catalog=false;blockClick=true;paletteMouseWas=true;stamp.reset();flying=freecam::status();}
  tabWas=tab;
  const bool speedUp=focused&&down(VK_OEM_PLUS),speedDown=focused&&down(VK_OEM_MINUS);
  if(flying.active&&!catalog&&speedUp&&!speedUpWas)freecam::add_bounded(freecam::speedDelta,1,6);
  if(flying.active&&!catalog&&speedDown&&!speedDownWas)freecam::add_bounded(freecam::speedDelta,-1,6);
  speedUpWas=speedUp;speedDownWas=speedDown;
  // Direct tool shortcuts and the virtual mouse-controlled tool palette.
  const bool looking=focused&&down(VK_RBUTTON);
  if(looking||!focused||!world||suspended)browseCache=false;
  const bool mouse=focused&&!needRelease&&!looking&&!down(VK_CONTROL)&&!down(VK_MENU)&&(down(VK_LBUTTON)||freecam::leftButton.load());
  const int w=int(rect.right-rect.left),h=int(rect.bottom-rect.top);
  const int menuPage=materialMode?3:building?(grassTool?2:1):0;
  if(materialMode&&world&&focused&&!suspended&&now>=nextMaterialCatalog&&materialCatalog.empty()){
   nextMaterialCatalog=now+1000;
   bool catalogReady=false;try{catalogReady=material_live::catalog(io,materialCatalog);}catch(...){materialCatalog.clear();}
   if(catalogReady){
    fprintf(f,"SURFACE catalog count=%zu\n",materialCatalog.size());
    for(const auto&e:materialCatalog)fprintf(f,"SURFACE type id=%u name=%s\n",unsigned(e.id),e.name.c_str());
    if(materialSelected<0){materialSelected=materialCatalog.front().id;if(!materialPick)selectMaterial(materialSelected);}
   }else materialStatus=L"Каталог пока недоступен — загрузите мир";
  }
  const bool overMenu=flying.panel&&!catalog&&menu::screen_panel(flying.pointer.x,flying.pointer.y,w,h,menuPage);
  const bool overUi=overMenu||catalog;
  freecam::typing=catalog;
  int catalogScroll=0;
  if(!catalog){catalogInput.clear();browseCache=false;}
  if(flying.active&&!catalog){
   const int rd=freecam::brushDelta.exchange(0),sd=freecam::strengthDelta.exchange(0);
   if(materialMode){materialRadius=std::clamp(materialRadius+rd,int(brush::MinRadius),int(brush::MaxRadius));materialStrength=std::clamp(materialStrength+sd*10,10,100);}
   else{radius=std::clamp(radius+rd,int(brush::MinRadius),int(brush::MaxRadius));strength=std::clamp(strength+sd,0,int(sizeof Strengths/sizeof*Strengths)-1);}
  }else{catalogScroll=catalog?-freecam::brushDelta.exchange(0):0;if(!catalog)freecam::brushDelta=0;freecam::strengthDelta=0;}
  const bool ctrl=focused&&!needRelease&&down(VK_CONTROL)&&!down(VK_MENU)&&!catalog;
  const bool uz=ctrl&&down('Z'),ry=ctrl&&down('Y'),ss=ctrl&&down('S');
  if(flying.active&&!cancelTerrain&&!cancelBuild&&!historyGroup&&!remotePending&&uz&&!shortcutUndo)fire[Undo]=true;
  if(flying.active&&!cancelTerrain&&!cancelBuild&&!historyGroup&&!remotePending&&ry&&!shortcutRedo)fire[Redo]=true;
  if(flying.active&&ss&&!shortcutSave){saveProfile();say(saveFailed?L"Save failed":construction_bridge::status().busy?L"Terrain saved; construction pending":L"Profile saved");}
  shortcutUndo=uz;shortcutRedo=ry;shortcutSave=ss;
  if(strokeHeld&&(!mouse||looking||overUi||materialMode||building||!flying.active||cancelTerrain||cancelBuild||historyGroup||remotePending)){editor.end_stroke();strokeHeld=false;saveProfile();}
  if(looking){stamp.reset();blockClick=true;}
  if(cancelTerrain||cancelBuild){blockClick=true;stamp.reset();}
  int directTool=-1;
  const bool materialClick=materialMode&&flying.active&&!overUi&&mouse&&!paletteMouseWas&&!blockClick&&!cancelTerrain&&!cancelBuild&&!historyGroup&&!remotePending;
  for(int i=0;i<6;i++){
   bool held=focused&&down('1'+i);
   if(flying.active&&!needRelease&&!catalog&&!looking&&!cancelTerrain&&!cancelBuild&&!historyGroup&&!remotePending&&held&&!digitsWas[i]&&!down(VK_CONTROL)&&!down(VK_MENU)){
    if(i==0&&!construction_bridge::status().busy){if(materialMode)blockClick=true;materialMode=materialPick=false;if(building)construction_bridge::stop();bridgeHistoryPause=false;building=grassTool=false;pickAction=0;stamp.reset();}
    else if(i==1&&!building&&!saveFailed&&!profileFault&&construction_bridge::begin(now,editEpoch)){materialMode=materialPick=false;building=true;sessionBuild=true;grassTool=false;buildMouseWas=true;pickAction=0;stamp.reset();buildEachKey([&](int k){buildKeys[k]=down(k);});}
   }
   digitsWas[i]=held;
  }
  if(!mouse&&!looking&&!down(VK_LBUTTON)&&!freecam::leftButton.load()&&!cancelTerrain&&!cancelBuild&&!historyGroup&&!remotePending)blockClick=false;
  int menuOp=0,menuArg=0;
  if(flying.active&&overMenu&&mouse&&!paletteMouseWas&&!blockClick&&!cancelTerrain&&!cancelBuild&&!historyGroup&&!remotePending){
   const int i=menu::screen_hit(flying.pointer.x,flying.pointer.y,w,h,menuPage);
   bool close=i==14;
   blockClick=true;stamp.reset();
   const auto state=construction_bridge::status();
   if(building&&state.busy){say(L"Waiting for confirmation");}
   else if(i==2){
    if(now>confirmUntil){confirmUntil=now+5000;say(L"Click Cancel all again within 5 seconds");}
    else if(editor.locked()||profileFault||saveFailed||!persistence::session_delta(profile,sessionBaseline,cancelPatches)){confirmUntil=0;say(L"Session rollback refused: invalid profile");}
    else {materialMode=materialPick=false;confirmUntil=0;cancelIndex=0;cancelRetryAt=0;cancelTerrain=true;cancelBuild=false;returnToTerrain=!building;historyGroup=0;timeline.block();editor.end_stroke();strokeHeld=false;saveProfile();if(building){construction_bridge::stop();building=false;}say(L"Rolling back this editing session");}
   }else if(i>=0&&i<2){
    pendingPick=false;pickAction=0;materialMode=materialPick=false;
    if(i==0){if(building)construction_bridge::stop();bridgeHistoryPause=false;building=grassTool=false;}
    else if(!profileFault&&!saveFailed&&(building||construction_bridge::begin(now,editEpoch))){
     building=true;sessionBuild=true;grassTool=false;grassRestore=false;
     buildEachKey([&](int k){buildKeys[k]=down(k);});
    }else say(L"Construction unavailable");
   }else if(i==12||i==13){fire[i==12?Undo:Redo]=true;}
   else if(menuPage==3){
    auto ids=materialIds();
    if(i>=3&&i<=8){const size_t index=size_t(materialPage)*6+size_t(i-3);
     if(index<ids.size()){materialPick=false;selectMaterial(ids[index]);}
    }else if(i==9)materialPage=std::max(0,materialPage-1);
    else if(i==10&&size_t(materialPage+1)*6<ids.size())++materialPage;
    else if(i==11){materialPick=true;materialStatus=L"Пипетка: ЛКМ по земле";}
    else if(i==15||i==16)materialRadius=std::clamp(materialRadius+(i==15?-1:1),int(brush::MinRadius),int(brush::MaxRadius));
    else if(i==17){materialLocal=!materialLocal;materialPage=0;materialStatus=materialLocal?L"Локальные покрытия последней точки":L"Все покрытия мира";}
    else if(i==18||i==19)materialStrength=std::clamp(materialStrength+(i==18?-10:10),10,100);
    else if(i==20){saveProfile();say(saveFailed?L"Save failed":L"Profile saved");}
   }
   else if(i==17&&!building){
    if(materialSupported){materialMode=true;materialPick=true;materialPage=0;materialStatus=L"Покрытия: пипетка, ЛКМ по земле";stamp.reset();}
    else say(L"Surface API: неподдерживаемая версия DLL");
   }
   else if(menuPage==1&&i>=18&&i<=23){
    if(!state.ready||state.protocol!=construction::SceneProtocol)say(L"Требуется совместимый Lua-мост");
    else if(i==18){pickAction=5;say(L"Закройте меню, ЛКМ по объектам группы");}
    else if(i==19||i==20)menuOp=i==19?construction::GroupCopy:construction::GroupMove;
    else if(i==21)menuOp=construction::ScatterCycle;
    else{menuOp=construction::ScatterRadius;menuArg=i==22?-1:1;}
   }
   else if(i>=15&&i<=17){
    if(!building){
     strength=std::clamp(strength+(i==15?-1:1),0,int(sizeof Strengths/sizeof*Strengths)-1);
    }else if(!grassTool&&state.ready){
     if(i==17)pickAction=4;
     else{menuOp=construction::Height;menuArg=i==15?-1:1;}
    }
   }else if(i>=3&&i<=11){
    pendingPick=false;
    if(!building){
     if(i<=8){directTool=i-3;}
     else if(i==11){pendingPick=true;}
     else radius=std::clamp(radius+(i==9?-1:1),int(brush::MinRadius),int(brush::MaxRadius));
    }else if(grassTool){
     if(i<=4){grassRestore=i==4;}
     else if(i==5)grassTool=false;
     else if(i<=7)radius=std::clamp(radius+(i==6?-1:1),int(brush::MinRadius),int(brush::MaxRadius));
     else radius=i==8?4:i==9?2:i==10?8:16;
    }else if(i==3&&state.ready){catalog=true;freecam::typing=true;pickAction=0;}
    else if(state.ready){
     if(i==4||i==5||i==8){pickAction=i==5?1:i==8?2:0;if(i==4)menuOp=construction::Cancel;}
     else if(i==6||i==7){menuOp=construction::Rotate;menuArg=i==6?-1:1;}
     else if(i==9)menuOp=construction::Grid;
     else if(i==10)menuOp=construction::Line;
     else {pickAction=3;menuOp=construction::Cancel;}
    }
   }
   if(close){freecam::panel=false;flying=freecam::status();buildMouseWas=true;}
  }
  // One chronological history, independent of the selected tab. Dispatch
  // to the owning executor and require the exact committed action receipt.
  if((fire[Undo]||fire[Redo])&&!cancelTerrain&&!cancelBuild&&!historyGroup&&!remotePending&&enabled&&flying.active){
   const bool redo=fire[Redo]&&!fire[Undo];auto entry=timeline.top(redo);
   editor.end_stroke();strokeHeld=false;stamp.reset();blockClick=true;
   if(timeline.blocked())say(L"История заблокирована — отмените сессию");
   else if(construction_bridge::status().busy)say(L"Дождитесь подтверждения операции");
   else if(historyPartial&&(!(entry==partialEntry)||redo!=partialRedo))say(L"Сначала завершите предыдущую отмену");
   else if(!entry.id)say(redo?L"Нечего повторять":L"Нечего отменять");
   else if(entry.domain==unified::Domain::Terrain){
    if((redo?editor.redo_group():editor.undo_group())!=entry.id){timeline.block();say(L"История участка недоступна — отмените сессию");}
    else{groupRedo=redo;historyGroup=entry.id;partialEntry=entry;partialRedo=redo;
     if(building){construction_bridge::stop();bridgeHistoryPause=true;}}
   }else if(building||construction_bridge::begin(now,editEpoch)){
    remotePending=true;remoteSent=false;remoteRedo=redo;remoteEntry=entry;remoteReadyUntil=now+4000;
   }else say(L"Строительный мост недоступен");
  }
  fire[Undo]=fire[Redo]=false;
  if(pendingPick&&!building&&flying.active&&!overUi&&mouse&&!blockClick){
   fire[controls.mode==brush::Mode::Slope?PickSlope:PickLevel]=true;
   pendingPick=false;blockClick=true;
  }
  paletteMouseWas=mouse;
  if(directTool>=0){editor.end_stroke();strokeHeld=false;controls.mode=static_cast<brush::Mode>(directTool);stamp.reset();
   fprintf(f,"MODE %s (flight palette)\n",brush::mode_name(controls.mode));}
  if(flying.requested&&now>=nextFlightLog){
   fprintf(f,"FLIGHT active=%d panel=%d site=%llx position=%.2f,%.2f,%.2f speed=%.1f blockedInputEvents=%llu touch=%llu\n",
    int(flying.active),int(flying.panel),(unsigned long long)freecam::lastSite.load(),flying.expected.pos.x,flying.expected.pos.y,flying.expected.pos.z,
    flight::Speeds[flying.speed],(unsigned long long)freecam::blocked.load(),(unsigned long long)freecam::touches.load());
   nextFlightLog=now+2000;
  }
  // Automatic restoration also works while the brush HUD is disabled.
  // Never compete with a user command, run at most one local 8m tile per
  // interval, and use the exact same main-render-thread native executor.
  bool anyCommand=false;for(bool key:wasDown)anyCommand=anyCommand||key;
  anyCommand=anyCommand||building||construction_bridge::status().busy||remotePending||cancelTerrain||cancelBuild||historyGroup||(flying.requested&&!flying.active)||
   (flying.active&&(mouse||looking||down('W')||down('A')||down('S')||down('D')||down('Q')||down('E')||directTool>=0));
  if(anyCommand)restoreGate.user(now);
  if(world&&focused&&!paused&&!dirty&&!profileFault&&!editor.locked()&&!anyCommand&&!profile.sectors.empty()&&restoreGate.ready(now,merged_sync::pendingCells.load())){
   restoreGate.scanned(now);
   at::Camera camera{};
   if(camera_read(rt.base,camera)&&(!flying.active||flight::same_pose(camera,flying.expected))){
    auto patch=scheduler.next(io,editor,profile,camera.pos.x,camera.pos.y,restorePairs);
    if(now>=nextScanReport){
     fprintf(f,"RESTORE_SCAN checked=%u unavailable=%u mismatch=%u candidate=%zu\n",
      scheduler.checked,scheduler.unavailable,scheduler.mismatch,patch.size());nextScanReport=now+5000;
    }
    if(!patch.empty()){
     refresh::Job restore{&editor,&io,refresh::Action::Replay,0,0,0,{},&patch,
      [&](int key,const brush::View&v){return profile.verify(key,v,editor,false);}};
     restore.restorePair=brush::compact_replay_pair(patch);restore.automaticRestore=true;restore.restoreWindow=window;
     const auto started=GetTickCount64();
     const auto result=refresh::run(f,restore);const auto&r=result.result;
     const auto finished=GetTickCount64();restoreGate.completed(finished,finished-started,merged_sync::pendingCells.load(),r.status==brush::Status::Ok||r.status==brush::Status::Empty);
     if(restore.restorePair&&r.status!=brush::Status::Ok&&r.status!=brush::Status::Empty){restorePairs=false;fprintf(f,"RESTORE paired fallback to single tiles\n");}
     fprintf(f,"RESTORE pacing pair=%d duration_ms=%llu pending=%u next_gap_ms=%llu postponed=%u\n",int(restore.restorePair),(unsigned long long)(finished-started),merged_sync::pendingCells.load(),(unsigned long long)(restoreGate.next-finished),restoreGate.postponed);
     fprintf(f,"RESTORE status=%d why=%s words=%u vertices=%u sectors=%zu purged=%u\n",
      int(r.status),r.why,r.words,r.vertices,r.sectors.size(),r.purged);
     if(r.status==brush::Status::Ok)say(L"Saved terrain restored");
     else if(r.status==brush::Status::Locked)say(L"RESTORE LOCKED - exit game");

     fflush(f);
    }
   }
  }
  OverlayFrame frame{};
  if(enabled&&focused&&world&&!suspended){
   // Cursor: camera ray against checked sector copies.
   at::Camera cam{};at::RayHit hit{};ATStatus st=AT_NOT_READY;bool aim=false;int cx=0,cy=0;double flat=0;
   brush::Surface<GameIo> surface(editor,io);
   const bool cameraOk=camera_read(rt.base,cam);
   const bool flightView=flying.active&&cameraOk&&flight::same_pose(cam,flying.expected);
   if(!flying.active||flightView)mismatchFrames=0;else ++mismatchFrames;
   if(flying.active&&!flightView&&mismatchFrames>=15&&now>=flightStarted+1500){freecam::stop();enabled=false;stamp.reset();say(L"Flight camera overwritten - disable other camera mods");fprintf(f,"FLIGHT lost camera ownership\n");}
   bool mouseStamp=false;
   if(materialMode||blockClick||pendingPick||buildChord||building||!flying.active||overUi||looking||profileFault||saveFailed||editor.locked()||directTool>=0||cancelTerrain||cancelBuild||historyGroup||remotePending||historyPartial||timeline.blocked())stamp.reset();
   else if(flightView)mouseStamp=stamp.tick(mouse,true,now); // skip transient camera-read races without losing a held stroke
   const double browseX=std::clamp(680.0/std::max(1,w),.72,.87);
   const auto chosenRay=flying.active?flight::cursor_ray(cam,catalog?browseX:flying.pointer.x,catalog?.64:flying.pointer.y):cam.forward;
   bool cachedBrowse=false;
   if(cameraOk&&(!overUi||catalog)&&!looking&&!cancelTerrain&&!cancelBuild&&!historyGroup&&!remotePending&&(!building||grassTool||pickAction==0)){
    if(catalog&&flightView&&browseCache&&now>=browseTime&&now-browseTime<160&&browseWidth==w&&flight::same_pose(cam,browseCam)){
     st=browseStatus;hit=browseHit;cachedBrowse=true; // nonphysical browse only, Lua checks ground again
    }else{
     st=at::raycast(surface,cam.pos,chosenRay,100,hit);
     if(catalog&&flightView){browseCache=surface.finish()&&io.live();browseTime=now;browseWidth=w;browseCam=cam;browseHit=hit;browseStatus=st;}
    }
   }
   if(st==AT_OK){
    cx=int(std::lround(hit.p.x));cy=int(std::lround(hit.p.y));
    flat=std::hypot(cx-cam.pos.x,cy-cam.pos.y);aim=hit.distance>=3&&hit.distance<=60;
   }
   if((building&&!historyGroup)||remotePending||cancelBuild){
    using namespace construction;
    const bool targetOk=flightView&&aim&&!hit.seamTransition&&(cachedBrowse||surface.finish())&&io.live()&&
      std::hypot(hit.p.x-flying.natural.pos.x,hit.p.y-flying.natural.pos.y)>3.0;
    auto rayCam=cam;rayCam.forward=chosenRay;
    auto t=construction_bridge::make_target(rayCam,hit,targetOk,catalog||overMenu||looking||remotePending||cancelBuild);t.grass=grassTool;t.catalog=catalog;t.action=remotePending||cancelBuild||(overMenu&&!catalog)?3:pickAction;t.epoch=editEpoch;
    construction_bridge::update(t,now);
    bool edge[256]{};
    buildEachKey([&](int k){bool held=focused&&down(k);edge[k]=held&&!buildKeys[k];buildKeys[k]=held;});
    auto cs=construction_bridge::status();
    const bool newAck=cs.completed.event!=uiBuildEvent;uiBuildEvent=cs.completed.event;
    if(newAck&&cs.completed.result==1&&cs.completed.packet.session==cs.session){
     if(cs.completed.packet.op==SearchSelect){catalog=false;catalogInput.clear();freecam::typing=false;blockClick=true;}
     if(cs.completed.packet.op==Move||cs.completed.packet.op==Duplicate||cs.completed.packet.op==GroupCopy||cs.completed.packet.op==GroupMove||cs.completed.packet.op==ScatterCycle||cs.completed.packet.op==ScatterRadius)pickAction=0;
    }
    logCompletion(cs.completed);
    // Remote history executed from Terrain uses a temporary hidden lane.
    if(!building&&!remotePending&&!cancelBuild)construction_bridge::stop();
    int op=None,arg=0;
    const bool mouseEdge=mouse&&!blockClick&&!buildMouseWas;
    buildMouseWas=mouse;
    if(catalog&&flightView&&!looking&&!esc&&!needRelease&&!cancelBuild&&!remotePending&&cs.ready&&!cs.fault){
     auto enqueue=[&](int op,int arg=0){if(!catalogInput.push(op,arg))say(L"Каталог: подождите подтверждения");};
     if(catalogScroll)enqueue(SearchStep,catalogScroll);
     if(edge[VK_BACK])enqueue(SearchBack);
     else if(edge[VK_DELETE])enqueue(SearchClear);
     else if(edge[VK_UP])enqueue(SearchStep,-1);
     else if(edge[VK_DOWN])enqueue(SearchStep,1);
     else if(edge[VK_PRIOR])enqueue(SearchCategory,-1);
     else if(edge[VK_NEXT])enqueue(SearchCategory,1);
     else if(edge[VK_RETURN]){enqueue(SearchSelect);blockClick=true;}
     else if(mouseEdge){auto item=catalog_click(int(flying.pointer.x*w),int(flying.pointer.y*h));if(item.op!=CatalogHighlight||(!cs.busy&&catalogInput.front().op==None))enqueue(item.op,item.arg);}
     else if(!down(VK_CONTROL)&&!down(VK_MENU)){
      for(int k='A';k<='Z';k++)if(edge[k])enqueue(SearchChar,k+32);
      for(int k='0';k<='9';k++)if(edge[k])enqueue(SearchChar,k);
      if(edge[VK_SPACE])enqueue(SearchChar,32);
      if(edge[VK_OEM_MINUS])enqueue(SearchChar,95);
     }
    }
    if(flightView&&!buildChord&&!esc&&cs.ready&&!cs.busy&&(building||remotePending||cancelBuild)){
     if(cancelBuild&&!cancelSent)op=CancelSession;
     else if(cancelBuild){}
     else if(remotePending){if(!remoteSent){op=remoteRedo?construction::Redo:construction::Undo;arg=int(remoteEntry.id);}}
     else if(timeline.blocked()||historyPartial){}
     else if(menuOp){op=menuOp;arg=menuArg;}
     else if(catalog){
      const auto item=catalogInput.front();op=item.op;arg=item.arg;
     }else if(!overMenu&&!looking){
      if(edge[VK_BACK]&&!grassTool){op=Cancel;pickAction=3;}
      else if(edge['H']){pickAction=0;grassRestore=false;grassTool=!grassTool;op=Cancel;say(grassTool?L"Grass brush: LMB remove, Shift+LMB restore, H exit":L"Construction active");}
      else if(grassTool){
       if(mouseEdge&&targetOk){op=(grassRestore||down(VK_SHIFT))?GrassRestore:GrassHide;arg=radius;}
       else if(fire[::Apply]&&targetOk){op=GrassHide;arg=radius;}
       else if(fire[::Lower]&&targetOk){op=GrassRestore;arg=radius;}
      }
      else if(edge['N'])op=Next;else if(edge['J'])op=Prev;
      else if(edge['R']){op=Rotate;arg=1;}else if(edge['T']){op=Rotate;arg=-1;}
      else if(edge['G'])op=Grid;else if(edge['L'])op=Line;
      else if(edge['M']){pickAction=1;}else if(edge[VK_DELETE]||edge['K']){pickAction=2;}else if(edge['C']){pickAction=4;}
      else if(edge[VK_PRIOR]){op=Height;arg=1;}else if(edge[VK_NEXT]){op=Height;arg=-1;}
      else if(mouseEdge&&(pickAction==1||pickAction==2||pickAction==4||pickAction==5)){if(cameraOk&&cs.aimUid>0){op=pickAction==1?Move:pickAction==2?Delete:pickAction==5?GroupToggle:Duplicate;arg=cs.aimUid;}else say(L"Наведите на свой объект до подсветки цели");}
      else if(mouseEdge&&targetOk&&pickAction==0){if(cs.preview==1)op=Place;else say(L"Предпросмотр ещё не готов");}
     }
    }
    if(op!=None&&construction_bridge::command(op,arg,t,now)){
     if(catalog&&op==catalogInput.front().op&&arg==catalogInput.front().arg)catalogInput.pop();
     if(op==SearchSelect)blockClick=true;
     if(op==CancelSession)cancelSent=true;
     if(op==construction::Undo||op==construction::Redo)remoteSent=true;
     if(op==Delete){blockClick=true;paletteMouseWas=true;}
     auto sent=construction_bridge::status();
     fprintf(f,"CONSTRUCTION queued session=%d seq=%d op=%d arg=%d target=%d,%d,%d\n",sent.session,sent.sequence,op,arg,t.x,t.y,t.z);
    }
    if(cancelBuild&&cancelSent&&cs.completed.packet.op==CancelSession&&cs.completed.packet.session==cs.session&&cs.completed.packet.seq==cs.sequence&&!cs.busy&&op!=CancelSession){
     cancelBuild=cancelSent=false;
     if(cs.completed.result==1){finishSession();}
     else say(L"Partial rollback: construction refused; retry");
     if(returnToTerrain){construction_bridge::stop();building=false;}
    }
    if(remotePending&&!remoteSent&&now>=remoteReadyUntil){remotePending=false;if(!building)construction_bridge::stop();say(L"История объектов: мост не готов");}
    if(cancelBuild&&!cancelSent&&now>=cancelReadyUntil){cancelBuild=false;say(L"Partial rollback: Lua not ready; retry");}
    if(cs.ready!=buildReadyWas){buildReadyWas=cs.ready;fprintf(f,"CONSTRUCTION Lua ready=%d\n",int(cs.ready));}
    if(cs.fault){if(remotePending&&!remoteSent){remotePending=false;if(!building)construction_bridge::stop();}if(cancelBuild){cancelBuild=cancelSent=false;say(L"Partial rollback: confirmation lost");}else say(L"Construction bridge fault - toggle mode or restart; no retries");}
    else if(!cs.ready)say(L"Waiting for Architect Lua / Mercenaries / known map");
    else if(cs.busy)say(L"Construction command pending");
    else if(now>messageUntil)say(L"Construction active | see in-game catalog");
    if(cameraOk&&!overUi&&!looking&&targetOk&&grassTool){
     frame.hit=true;
     for(unsigned i=0;i<at::RingPoints;i++){const double a=6.283185307179586*i/at::RingPoints;
      const double r=grassTool?radius:.35,x=hit.p.x+r*std::cos(a),y=hit.p.y+r*std::sin(a);double z=hit.p.z;
      if(!grassTool||at::height_at(surface,x,y,z)==AT_OK)frame.visible[i]=at::project(cam,{x,y,z+.08},frame.points[i]);}
    }
   }else{
   bool didEdit=false;
   if(materialMode&&materialClick&&flightView&&!fire[Toggle]&&!esc&&!historyGroup&&!remotePending&&!cancelTerrain&&!cancelBuild){
    try{if(!aim||hit.seamTransition||!surface.finish()||!io.live())materialStatus=L"Наведитесь на проверенную землю (3–60 м)";
    else{
     material::Blend blend{};material::Decode sampleStatus=material::Decode::Invalid;
     if(!material_live::sample(io,hit.p.x,hit.p.y,blend,materialPalette,sampleStatus)){
      materialStatus=L"Покрытие недоступно: сектор изменился";materialHavePalette=false;
     }else{
      materialHavePalette=true;
      if(materialLocal)materialPage=0;
      if(sampleStatus!=material::Decode::Ok)materialStatus=sampleStatus==material::Decode::Hole?L"Дыра в рельефе защищена":L"Неизвестный материал защищён";
      else{
       fprintf(f,"SURFACE sample x=%.3f y=%.3f primary=%u",hit.p.x,hit.p.y,unsigned(blend.primary));
       for(unsigned k=0;k<blend.size;k++)fprintf(f," layer=%u:%u/15",unsigned(blend.layers[k].id),unsigned(blend.layers[k].weight));
       fprintf(f,"\n");
       if(materialPick){
        selectMaterial(blend.primary);materialPick=false;
        auto ids=materialIds();auto it=std::find(ids.begin(),ids.end(),materialSelected);
        if(it!=ids.end())materialPage=int(it-ids.begin())/6;
        materialStatus=L"Взято: "+material_live::name(materialCatalog,blend.primary)+L" — только просмотр";
       }else{
        material::Plan plan;
        auto status=material::plan([&](int key,material::Sector&sector){return material_live::snapshot(io,key,sector);},
          hit.p.x,hit.p.y,materialRadius,materialStrength/100.0,materialSelected,plan);
        if(status==material::PlanStatus::Ok&&!io.live())status=material::PlanStatus::Unavailable;
        fprintf(f,"SURFACE preview id=%d radius=%d intensity=%d status=%s cells=%zu liveWrites=0\n",
         materialSelected,materialRadius,materialStrength,material::text(status),plan.edits.size());
        if(status==material::PlanStatus::Ok)materialStatus=L"План: "+std::to_wstring(plan.edits.size())+L" ячеек • запись отключена";
        else if(status==material::PlanStatus::Empty)materialStatus=L"Покрытие уже совпадает / вес слишком мал";
        else if(status==material::PlanStatus::Seam)materialStatus=L"Граница сектора защищена";
        else if(status==material::PlanStatus::PaletteMissing)materialStatus=L"Нет покрытия в локальной палитре";
        else if(status==material::PlanStatus::LayerLimit)materialStatus=L"Более трёх слоёв: план отклонён";
        else materialStatus=L"План отклонён: непроверенные данные";
       }
      }
     }
    }
    }catch(...){materialStatus=L"Ошибка чтения покрытия — запись не выполнялась";fprintf(f,"SURFACE preview exception liveWrites=0\n");}
    fflush(f);
   }
   if(cancelTerrain&&(saveFailed||profileFault||editor.locked())){cancelTerrain=false;say(L"Partial rollback: profile or editor locked");}
   if(cancelTerrain&&cancelIndex>=cancelPatches.size()){
    cancelTerrain=false;saveProfile();
    if(saveFailed||profileFault)say(L"Partial rollback: terrain save failed");
    else if(sessionBuild){if(construction_bridge::begin(now,editEpoch)){building=true;cancelBuild=true;cancelSent=false;cancelReadyUntil=now+4000;buildMouseWas=true;}else say(L"Partial rollback: construction unavailable");}
    else{finishSession();}
    saveProfile();
   }
   const bool undo=!cancelTerrain&&historyGroup&&!groupRedo,redo=!cancelTerrain&&historyGroup&&groupRedo,apply=!materialMode&&!cancelTerrain&&!cancelBuild&&!historyGroup&&!historyPartial&&!timeline.blocked()&&(fire[Apply]||mouseStamp),lower=!materialMode&&!cancelTerrain&&!cancelBuild&&!historyGroup&&!historyPartial&&!timeline.blocked()&&fire[Lower];
   const bool select=!materialMode&&!cancelTerrain&&fire[ModeNext],pick=!materialMode&&!cancelTerrain&&fire[PickLevel],slope=!materialMode&&!cancelTerrain&&fire[PickSlope];
   const int commands=int(select)+int(pick)+int(slope)+int(undo)+int(redo)+int(apply)+int(lower)+int(fire[PauseRestore])+int(cancelTerrain&&now>=cancelRetryAt);
   if(!cancelBuild&&!suspended&&!buildChord&&!fire[Toggle]&&!fire[PauseRestore]&&!esc&&directTool<0&&commands==1&&(!flying.requested||flightView)&&!looking&&(!overUi||undo||redo||cancelTerrain)){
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
     const char*op=cancelTerrain?"SESSION_TILE":undo?"UNDO":redo?"REDO":brush::mode_name(tool.mode);
     bool attempted=false;
     refresh::Job next{&editor,&io,undo?refresh::Action::Undo:redo?refresh::Action::Redo:refresh::Action::Stroke,cx,cy,radius,tool};next.expectedGroup=historyGroup;
     if(editor.locked())say(L"LOCKED - quit without saving");
     else if(profileFault||saveFailed)say(L"Profile save blocked - no further edits");
     else if(!cancelTerrain&&!undo&&!redo&&profile.count()+4096>persistence::MaxRecords&&tool.mode!=brush::Mode::Reset)say(L"Profile capacity reached - select a new profile");
     else if(cancelTerrain||undo||redo)attempted=true;
     else if(!aim)say(L"Aim at terrain 3-60 m away");
     else if(flat<radius+.5||(flightView&&std::hypot(cx-flying.natural.pos.x,cy-flying.natural.pos.y)<radius+.5))say(L"Too close: brush would reach camera or player");
     else if(mouseStamp&&hit.seamTransition)say(L"Mouse brush: uncertain seam");
     else if(tool.mode==brush::Mode::Flatten&&!tool.level)say(L"F5: pick the desired level first");
     else if(tool.mode==brush::Mode::Slope&&!tool.ramp.ready())say(L"F4: pick slope endpoints A and B first");
     else attempted=true;
     if(cancelTerrain){next.action=refresh::Action::Replay;next.patch=&cancelPatches[cancelIndex];
      next.replayGuard=[&](int key,const brush::View&v){
       if(!profile.verify(key,v,editor,true))return false;
       if(profile.sectors.count(key)||!sessionBaseline.sectors.count(key))return true;
       return sessionBaseline.verify(key,v,editor,false);
      };
     }
     if(flightView){next.captureWindow=window;next.mouseHeld=mouseStamp;if(mouseStamp){next.aimCamera=cam;next.aimPointer=flying.pointer;next.deadline=GetTickCount64()+300;}}
     if(mouseStamp&&!attempted)stamp.failed();
     if(attempted){
      if(!mouseStamp&&strokeHeld){editor.end_stroke();strokeHeld=false;}
      if(mouseStamp&&!strokeHeld){editor.begin_stroke();strokeHeld=true;}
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
       if(undo||redo)historyPartial=true;
       else if(!cancelTerrain){auto prev=timeline.top(false);unified::Entry e{unified::Domain::Terrain,editor.undo_group()};timeline.record(e);
        if(!(prev==e))fprintf(f,"HISTORY terrain group=%u undo=%zu redo=%zu\n",e.id,timeline.undo_size(),timeline.redo_size());
       }
      bool captured=false;try{captured=profile.capture(editor,r);}catch(...){captured=false;}
      if(!captured){profileFault=true;fprintf(f,"SAVE capture failed; edit applied, profile unchanged; no further writes\n");}
      else {if(!dirty)nextSave=GetTickCount64()+1000;dirty=true;if(!mouseStamp&&!cancelTerrain&&!historyGroup)saveProfile();}
      swprintf_s(message,240,L"%hs: %u points%ls%ls%ls",op,r.vertices,r.clamped?L" | height limit reached":L"",
        r.purged?L" | history cleared":L"",profileFault?L" | PROFILE ERROR":saveFailed?L" | SAVE FAILED":dirty?L" | SAVE PENDING":L" | SAVED");
      messageUntil=GetTickCount64()+4000;
      }else{
       swprintf_s(message,240,L"%hs: %hs",op,r.why);messageUntil=GetTickCount64()+4000;
      }
      if(cancelTerrain){
       if(r.status==brush::Status::Ok&&!profileFault){++cancelIndex;cancelRetryAt=0;}
       else{
        const bool wait=r.status==brush::Status::Refused&&(!strcmp(r.why,"sector unavailable or saved terrain not restored")||!strcmp(r.why,"mesh queues busy")||!strcmp(r.why,"no frame callback"));
        cancelTerrain=wait;cancelRetryAt=GetTickCount64()+1500;saveProfile();
        auto tile=persistence::tile_for(cancelPatches[cancelIndex][0].key,cancelPatches[cancelIndex][0].index);
        swprintf_s(message,240,wait?L"Отмена: подлетите к X%d Y%d (продолжится сама)":L"Partial rollback: move to X%d Y%d, retry",tile.first*8,tile.second*8);
        messageUntil=GetTickCount64()+10000;fprintf(f,"SESSION rollback %s tile=%d,%d reason=%s\n",wait?"waiting":"paused",tile.first*8,tile.second*8,r.why);
       }
      }
      if((undo||redo)&&r.status!=brush::Status::Ok){historyGroup=0;
       if(r.purged||r.status==brush::Status::Locked)timeline.block();
       else say(historyPartial?L"Часть мазка отменена — повторите ту же команду":L"История участка: переместитесь ближе и повторите");
      }
      if(historyGroup&&(groupRedo?editor.redo_group():editor.undo_group())!=historyGroup){
       if(!timeline.finish(groupRedo,{unified::Domain::Terrain,historyGroup}))timeline.block();
       fprintf(f,"HISTORY terrain %s group=%u undo=%zu redo=%zu\n",groupRedo?"redo":"undo",historyGroup,timeline.undo_size(),timeline.redo_size());
       historyGroup=0;historyPartial=false;saveProfile();
      }
      fflush(f);
     }
    }
   }
   if(aim&&!overUi&&!looking&&(!flying.requested||flightView)){
    brush::Surface<GameIo> updatedSurface(editor,io);
    const double aspect=double(rect.right-rect.left)/double(rect.bottom-rect.top);
    frame.hit=std::abs((cam.tanX/cam.tanY)/aspect-1)<.15;
    for(unsigned i=0;i<at::RingPoints&&frame.hit;i++){
     const double r=materialMode?materialRadius:radius;
     const double a=6.283185307179586*i/at::RingPoints,x=cx+std::cos(a)*r,y=cy+std::sin(a)*r;double z=0;
     if(at::height_at(didEdit?updatedSurface:surface,x,y,z)==AT_OK)frame.visible[i]=at::project(cam,{x,y,z+.08},frame.points[i]);
    }
   }
   if(!materialMode&&!building&&cameraOk&&controls.mode==brush::Mode::Slope&&
      std::abs((cam.tanX/cam.tanY)/(double(rect.right-rect.left)/double(rect.bottom-rect.top))-1)<.15){
    const std::optional<at::Vec> points[]={controls.ramp.a,controls.ramp.b};
    for(unsigned i=0;i<2;++i)if(points[i]){
     auto p=*points[i];p.z+=.12;frame.anchorVisible[i]=at::project(cam,p,frame.anchors[i]);
    }
   }
   if(GetTickCount64()>messageUntil){
    if(editor.locked())wcscpy_s(message,240,L"LOCKED - quit without saving");
    else if(profileFault||saveFailed)wcscpy_s(message,240,L"PROFILE SAVE ERROR - editing suspended");
    else if(aim)swprintf_s(message,240,flying.active?L"X %d Y %d | Z %.2f m | LMB paint | F11 undo | F7 redo":L"X %d Y %d | Z %.2f m | F10 apply  F8 lower  F11 undo  F7 redo",cx,cy,hit.p.z);
    else swprintf_s(message,240,L"No target (%d). Aim at terrain 3-60 m away",int(st));
   }
   } // terrain mode only
  }else if(enabled&&!world)wcscpy_s(message,240,L"World not ready");
  static constexpr COLORREF Colors[]={RGB(100,255,100),RGB(255,154,92),RGB(90,220,255),RGB(195,155,255),RGB(255,218,85),RGB(255,110,110)};
  frame.palette=flying.active&&flying.panel;frame.pointer=flying.pointer;frame.cursor=flying.active&&!looking;
  frame.brushColor=materialMode?RGB(56,206,230):building?(grassTool?RGB(80,230,130):RGB(250,203,104)):Colors[int(controls.mode)];
  frame.page=materialMode?3:building?(grassTool?2:1):0;frame.catalog=catalog;
  frame.selected=building?(grassTool?(grassRestore?4:3):(pickAction==1?5:pickAction==2?8:pickAction==3?11:pickAction==4?17:pickAction==5?18:4)):3+int(controls.mode);
  if(materialMode){
   frame.selected=materialPick?11:-1;auto ids=materialIds();
   for(int i=0;i<6;i++){
    const size_t index=size_t(materialPage)*6+size_t(i);
    if(index<ids.size()){
     const int id=ids[index];frame.surfaceLabels[i]=std::to_wstring(id)+L" "+material_live::name(materialCatalog,id);
     if(!materialPick&&id==materialSelected)frame.selected=i+3;
    }else frame.surfaceLabels[i]=L"—";
   }
  }
  const auto statusNow=construction_bridge::status();
  if(statusNow.preview!=previewWas||statusNow.aimUid!=aimWas||statusNow.previewReason!=previewReasonWas){previewWas=statusNow.preview;aimWas=statusNow.aimUid;previewReasonWas=statusNow.previewReason;fprintf(f,"CONSTRUCTION visual preview=%d aimUid=%d reason=%d detail=%s\n",previewWas,aimWas,previewReasonWas,construction::preview_reason(previewReasonWas));}
  if(statusNow.previewBuildSerial!=previewBuildWas){previewBuildWas=statusNow.previewBuildSerial;if(previewBuildWas>0)fprintf(f,"PREVIEW build serial=%d cpu_ms=%d (Lua clock; -1 unavailable; not FPS)\n",previewBuildWas,statusNow.previewCpuMs);}
  const wchar_t* toolName=menu::label(frame.page,frame.selected);
  if(!flying.active)toolName=L"Нет связи с камерой";
  else if(catalog)toolName=statusNow.preview==2?L"Каталог • колесо / ↑ ↓ • Enter":statusNow.previewReason==1?L"Каталог • наведите камеру на землю справа":L"Каталог • колесо / ↑ ↓ • Enter";
  else if(pendingPick)toolName=controls.mode==brush::Mode::Slope?L"ЛКМ • точка уклона":L"ЛКМ • высота";
  else if(building&&statusNow.fault)toolName=L"Нет подтверждения";
  else if(building&&!statusNow.ready)toolName=L"Подключение…";
  else if(building&&statusNow.busy)toolName=L"Ожидание…";
  else if(building&&!grassTool&&pickAction==0&&!catalog&&statusNow.preview<0)toolName=L"Наведите на землю для предпросмотра";
  else if(building&&!grassTool&&pickAction==0&&!catalog&&statusNow.preview==1)toolName=L"Предпросмотр готов • ЛКМ";
  else if(building&&pickAction==5)toolName=statusNow.aimUid>0?L"ЛКМ: добавить / убрать из группы":L"Наведите на объект группы";
  else if(building&&(pickAction==1||pickAction==2||pickAction==4))toolName=statusNow.aimUid>0?L"Цель найдена • ЛКМ":L"Наведите на свой объект";
  else if(profileFault||saveFailed)toolName=L"Профиль не сохранён";
  else if(building&&statusNow.result<0&&!pickAction)toolName=L"Команда отклонена";
  else if(grassTool&&grass_bridge::luaState.load()==1)toolName=L"Трава обновляется";
  else if(grassTool&&(grass_bridge::stateForHud.load()<0||grass_bridge::luaState.load()<0))toolName=L"Трава: повтор синхронизации";
  if(overUi||looking){frame.hit=false;frame.anchorVisible[0]=frame.anchorVisible[1]=false;}
  if(frame.page==1)swprintf_s(frame.title,240,L"Строительство  •  %ls  •  %.0f м/с  |  Tab / Esc",toolName,flight::Speeds[flying.speed]);
  else swprintf_s(frame.title,240,L"ARCHITECT  •  %ls  •  %d м  •  %.0f м/с  |  Tab / Esc",toolName,radius,flight::Speeds[flying.speed]);
  if(!materialMode&&!building&&flying.active&&!pendingPick&&!saveFailed&&!profileFault)
   swprintf_s(frame.title,240,L"Рельеф  •  %ls  •  %d м / %.2f м  •  %.0f м/с  |  Tab / Esc",toolName,radius,Strengths[strength],flight::Speeds[flying.speed]);
  if(!materialMode&&!building&&flying.active&&!pendingPick&&controls.mode==brush::Mode::Flatten&&!controls.level)
   swprintf_s(frame.title,240,L"Выровнять: сначала «Взять высоту»");
  if(!materialMode&&!building&&flying.active&&!pendingPick&&controls.mode==brush::Mode::Slope&&!controls.ramp.ready())
   swprintf_s(frame.title,240,controls.ramp.a?L"Уклон: «Взять высоту» для точки B":L"Уклон: «Взять высоту» для точки A");
  if(materialMode&&flying.active){
   swprintf_s(frame.title,240,L"Покрытия [БЕЗ ЗАПИСИ] • %d м / %d%% • %ls",materialRadius,materialStrength,materialStatus.c_str());
  }
  if(confirmUntil>=now&&confirmUntil)swprintf_s(frame.title,240,L"Повторите «Отменить всё» — только текущая сессия");
  else if(cancelTerrain&&cancelRetryAt>now)swprintf_s(frame.title,240,L"%ls",message);
  else if(cancelTerrain||cancelBuild)swprintf_s(frame.title,240,L"Отмена текущей сессии…");
  else if(remotePending||historyGroup)swprintf_s(frame.title,240,L"История: выполняется операция…");
  else if(timeline.blocked()&&now<messageUntil&&wcsstr(message,L"Partial rollback"))swprintf_s(frame.title,240,L"%ls",message);
  else if(timeline.blocked())swprintf_s(frame.title,240,L"История не подтверждена • Отменить всё");
  else if(historyPartial)swprintf_s(frame.title,240,L"Завершите %ls • Ctrl+%ls",partialRedo?L"повтор":L"отмену",partialRedo?L"Y":L"Z");
  else if(now<messageUntil&&(saveFailed||profileFault||wcsstr(message,L"Profile saved")||wcsstr(message,L"Terrain saved")||wcsstr(message,L"rollback")||wcsstr(message,L"rolled back")||wcsstr(message,L"FLATTEN: target")||wcsstr(message,L"SLOPE ready")||wcsstr(message,L"Нечего")||wcsstr(message,L"Отменено")||wcsstr(message,L"Повторено")||wcsstr(message,L"Предпросмотр")||wcsstr(message,L"отклонена")||wcsstr(message,L"История участка")))swprintf_s(frame.title,240,L"%ls",message);
  if(!timeline.blocked()&&!historyPartial&&!cancelTerrain&&!cancelBuild&&!remotePending&&!historyGroup&&!confirmUntil){
   const size_t n=wcslen(frame.title);if(n<190)swprintf_s(frame.title+n,240-n,L"  |  ↶%zu ↷%zu",timeline.undo_size(),timeline.redo_size());
  }
  if(focused&&enabled&&!suspended){
   // Independent compact DIBs avoid clearing/uploading a screen-sized
   // rectangle between the top-left HUD and a distant brush/cursor.
   OverlayFrame ui=frame;ui.hit=false;ui.anchorVisible[0]=ui.anchorVisible[1]=false;ui.cursor=frame.cursor&&overMenu;
   OverlayFrame worldFrame=frame;worldFrame.hud=false;worldFrame.palette=false;worldFrame.title[0]=0;worldFrame.cursor=frame.cursor&&!overMenu;
   overlay.show(window,rect,ui,f);worldOverlay.show(window,rect,worldFrame,f);
  }else{overlay.hide();worldOverlay.hide();}
  logCompletion(construction_bridge::status().completed);
  editor_settings::Values desiredSettings{radius,strength,flying.speed,int(controls.mode)};
  if(settingsWritable&&flying.active&&!mouse&&!looking&&!remotePending&&!historyGroup&&!cancelTerrain&&!cancelBuild&&now>=nextSettings&&!(desiredSettings==savedSettings)){
   nextSettings=now+2000;
   // Do not overwrite an externally edited settings file or an unsafe path.
   persistence::Bytes existing;auto kind=persistence::kind(settingsPath);
   bool sameSettings=kind==persistence::PathKind::Missing?settingsBytes.empty():persistence::read_bytes(settingsPath,existing,20)&&existing==settingsBytes;
   if(!sameSettings){settingsWritable=false;fprintf(f,"SETTINGS external change; not overwritten\n");}
   else {auto bytes=editor_settings::encode(desiredSettings);if(!bytes.empty()&&persistence::publish(settingsPath,bytes)){savedSettings=desiredSettings;settingsBytes=std::move(bytes);}}
  }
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
  merged_sync::report(f);
  auto elapsed=GetTickCount64()-now;loopTotal+=elapsed;loopMax=std::max(loopMax,elapsed);++loopCount;
  if(now-perfStart>=5000){const auto samples=freecam::cameraSamples.exchange(0);const auto span=freecam::cameraSpan.exchange(0);fprintf(f,"PERF ui_loops=%u avg_ms=%.2f max_ms=%llu pendingCells=%u dirty=%d camera_hz=%.2f camera_gap_max_ms=%llu\n",loopCount,double(loopTotal)/loopCount,(unsigned long long)loopMax,merged_sync::pendingCells.load(),int(dirty),span?1000.*samples/span:0.,(unsigned long long)freecam::cameraMax.exchange(0));const auto vegTicks=refresh::vegetationTicks.exchange(0),vegTotal=refresh::vegetationTotalMs.exchange(0),vegMax=refresh::vegetationMaxMs.exchange(0);
   fprintf(f,"PERF_VEGETATION tick_calls=%llu total_ms=%llu max_ms=%llu (not FPS; parser latency separate)\n",(unsigned long long)vegTicks,(unsigned long long)vegTotal,(unsigned long long)vegMax);
   perfStart=now;loopCount=0;loopTotal=loopMax=0;}
  fflush(f);Sleep(enabled&&focused?40:120);
 }
 construction_bridge::stop();freecam::stop();if(dirty&&!profileFault)saveProfile();fprintf(f,"EXIT pendingCells=%u grassDesired=%d grassApplied=%d dirty=%d\n",merged_sync::pendingCells.load(),grass_bridge::luaCount.load(),grass_bridge::applied.load(),int(dirty));overlay.hide();worldOverlay.hide();fclose(f);return 0;
}
BOOL WINAPI DllMain(HINSTANCE dll,DWORD reason,LPVOID){
 if(reason==DLL_PROCESS_ATTACH){
  self=dll;DisableThreadLibraryCalls(dll);HANDLE h=CreateThread(nullptr,0,run,nullptr,0,nullptr);if(h)CloseHandle(h);
 }
 return TRUE;
}
