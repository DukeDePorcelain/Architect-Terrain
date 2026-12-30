#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <array>
#include <optional>
#include <cstdint>
#include <cstdio>
#include <cmath>
#include <cwchar>
#include <cstring>
#include "lab_core.hpp"
#include "runtime_win.hpp"
#include "hud_win.hpp"
#include "player_tail_win.hpp"
static_assert(sizeof(void*)==8 && sizeof(ATPoint)==32 && sizeof(ATXY)==16 && sizeof(uint32_t)==4,"Windows x64 ABI");
static HMODULE self=nullptr;
struct Api {
 HMODULE mod=nullptr;
 using Status=uint32_t(*)();
 using Cursor=uint32_t(*)(ATPoint*);
 using Heights=uint32_t(*)(const ATXY*,uint32_t,double*);
 Status version=nullptr,status=nullptr;Cursor cursor=nullptr;Heights heights=nullptr;
 template<class T> bool bind(T&out,const char*name){
  auto p=GetProcAddress(mod,name);MEMORY_BASIC_INFORMATION m{};
  if(!p||!VirtualQuery(reinterpret_cast<const void*>(p),&m,sizeof m)||m.AllocationBase!=mod||m.Type!=MEM_IMAGE)return false;
  out=reinterpret_cast<T>(p);return true;
 }
 bool init(){
  if(!GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_PIN,L"ArchitectTerrain.asi",&mod))return false;
  return bind(version,"AT_GetApiVersion")&&bind(status,"AT_GetStatus")&&bind(cursor,"AT_GetCursor")&&
         bind(heights,"AT_GetHeights")&&version()==AT_API_VERSION;
 }
 bool ready()const{return mod&&GetModuleHandleW(L"ArchitectTerrain.asi")==mod&&status&&status()==AT_OK;}
};
struct Memory {
 uintptr_t allocation=0,region=0;size_t bytes=0;
 bool operator==(const Memory&b)const{return allocation==b.allocation&&region==b.region&&bytes==b.bytes;}
};
static bool writable(uintptr_t p,size_t bytes,Memory&out){
 if(p<0x10000||(p&3)||!bytes||p>(std::numeric_limits<uintptr_t>::max)()-bytes)return false;
 MEMORY_BASIC_INFORMATION m{},stack{};int local=0;
 if(!VirtualQuery(reinterpret_cast<void*>(p),&m,sizeof m)||!VirtualQuery(&local,&stack,sizeof stack))return false;
 uintptr_t start=(uintptr_t)m.BaseAddress;
 if(m.State!=MEM_COMMIT||m.Type!=MEM_PRIVATE||m.Protect!=PAGE_READWRITE||
    m.AllocationBase==stack.AllocationBase||p<start||p-start>m.RegionSize||bytes>m.RegionSize-(p-start))return false;
 out={(uintptr_t)m.AllocationBase,start,m.RegionSize};return true;
}
struct Identity {Layout l{};Node n{};uintptr_t node=0;Memory memory{};};
static bool same_id(const Identity&a,const Identity&b){
 return same(a.l,b.l)&&a.node==b.node&&at::same_node(a.n,b.n)&&a.memory==b.memory;
}
struct Target {
 Runtime&rt;lab::Area area{};Identity id{};
 bool identity(Identity&out){
  Identity v{};if(!rt.current(v.l)||!rt.locate(v.l,area.sx,area.sy,v.node,v.n))return false;
  if(v.n.lod!=0||v.n.size!=65||!node_shape(v.n,v.l)||v.n.step>.2f||!writable(v.n.samples,at::Words*4,v.memory))return false;
  if(intersects(v.n.samples,at::Words*4,v.node,0x100)||
     intersects(v.n.samples,at::Words*4,v.l.nodes,4096*8)||
     intersects(v.n.samples,at::Words*4,v.l.terrain,0x100)||
     intersects(v.n.samples,at::Words*4,v.l.grid,0x10))return false;
  out=v;return true;
 }
 bool still(){Identity q{};return identity(q)&&same_id(id,q);}
 bool capture(lab::Words&out){
  lab::Words a{},b{};
  return still()&&rt.copy(id.n.samples,a.data(),a.size())&&still()&&
   rt.copy(id.n.samples,b.data(),b.size())&&still()&&a==b&&(out=a,true);
 }
 // Verify the live node table contains exactly one reference to this node
 // and no other registered height buffer overlapping the planned buffer.
 // No address-space scanner. Run only on explicit actions.
 bool unique(){
  if(!still())return false;
  std::array<uintptr_t,4096> a{},b{};
  if(!read(id.l.nodes,a.data(),sizeof a)||a[area.sx*64+area.sy]!=id.node)return false;
  unsigned seen=0;
  for(auto p:a){
   if(!p)continue;
   if(p==id.node){++seen;continue;}
   if(intersects(id.n.samples,at::Words*4,p,0x100))return false;
   uintptr_t samples=0;uint16_t size=0;
   if(!get(p+0xc8,samples)||!get(p+0xd0,size))return false;
   if(samples&&(size<2||size>257||intersects(id.n.samples,at::Words*4,samples,size_t(size)*size*4)))return false;
  }
  return seen==1&&read(id.l.nodes,b.data(),sizeof b)&&a==b&&still();
 }
};
struct IO {
 Target& target;FILE* log;
 bool matches(const lab::Words& expected){lab::Words current{};return target.capture(current)&&current==expected;}
 bool put(size_t index,uint32_t expected,uint32_t value){
  if(index>=at::Words||!target.still())return false;
  uintptr_t p=target.id.n.samples+index*4;uint32_t previous=0;
  if(!get(p,previous)||previous!=expected||!target.still())return false;
  // Exactly one aligned uint32; no protection changes, no engine calls.
  SIZE_T written=0;
  BOOL ok=WriteProcessMemory(GetCurrentProcess(),reinterpret_cast<void*>(p),&value,sizeof value,&written);
  return ok&&written==sizeof value;
 }
 void write_warning(){fprintf(log,"WRITE reported failure; checking exact journal\n");fflush(log);}
};
enum class Stage { Idle, Armed, Active, Done, Locked };
static bool chord(int k){return (GetAsyncKeyState(VK_CONTROL)&0x8000)&&(GetAsyncKeyState(VK_SHIFT)&0x8000)&&
 !(GetAsyncKeyState(VK_MENU)&0x8000)&&(GetAsyncKeyState(k)&0x8000);}
static bool good_cursor(Api&api,ATPoint&p){
 return api.ready()&&api.cursor(&p)==AT_OK&&at::inside(p.x,p.y)&&std::isfinite(p.z)&&
        std::isfinite(p.distance)&&p.distance>=7&&p.distance<=30;
}
static bool probe(Api&api,const Target&t,const lab::Plan&plan,const lab::Words&raw,const char*tag,FILE*f){
 std::array<ATXY,9> points{};
 double x=plan.a.x,y=plan.a.y;
 points={ATXY{x+.5,y+.5},ATXY{x+4.5,y+.5},ATXY{x+.5,y+4.5},ATXY{x+4.5,y+4.5},ATXY{x+2.5,y+2.5},
         ATXY{x-1,y+2},ATXY{x+6,y+2},ATXY{x+2,y-1},ATXY{x+2,y+6}};
 double expected[9]{},actual[9]{};
 for(size_t i=0;i<points.size();++i){
  expected[i]=lab::sample_height(t.id.n,raw,points[i].x,points[i].y);
  points[i].x+=64*plan.a.sx;points[i].y+=64*plan.a.sy;
 }
 uint32_t s=api.ready()?api.heights(points.data(),uint32_t(points.size()),actual):uint32_t(AT_NOT_READY);
 bool ok=s==AT_OK;
 for(size_t i=0;i<points.size()&&s==AT_OK;i++){
  const double delta=actual[i]-expected[i];
  ok&=std::isfinite(delta)&&std::abs(delta)<=.005;
  fprintf(f,"PROBE %s i=%zu xy=%.2f,%.2f expected=%.4f api=%.4f diff=%.5f\n",tag,i,points[i].x,points[i].y,expected[i],actual[i],delta);
 }
 fprintf(f,"HEIGHT API %s status=%u result=%s\n",tag,unsigned(s),ok?"PASS":"FAIL");fflush(f);return ok;
}
static DWORD WINAPI run(void*){
 HMODULE pin=nullptr;if(!GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS|GET_MODULE_HANDLE_EX_FLAG_PIN,reinterpret_cast<LPCWSTR>(self),&pin))return 0;
 wchar_t path[MAX_PATH]{};DWORD len=GetModuleFileNameW(self,path,MAX_PATH);
 if(!len||len>=MAX_PATH)return 0;
 auto slash=wcsrchr(path,L'\\');if(!slash||wcscpy_s(slash+1,MAX_PATH-(slash+1-path),L"ArchitectTerrainLabStream.log"))return 0;
 FILE*f=nullptr;if(_wfopen_s(&f,path,L"w")||!f)return 0;
 fprintf(f,"Architect Terrain Lab 1.6.2 Alpha 9 Stream | ONE VOLATILE EXPERIMENT | 5x5m +0.50m\n");fflush(f);
 Runtime rt{};Api api{};
 for(int i=0;i<120&&!rt.base;++i){rt.base=(uintptr_t)GetModuleHandleW(L"WHGame.dll");if(!rt.base)Sleep(1000);}
 if(!rt.base||!verify_build(f,rt.base)){fprintf(f,"STOP unsupported game\n");fclose(f);return 0;}
 bool connected=false;for(int i=0;i<120;i++){if(api.init()){connected=true;break;}if(api.mod)break;Sleep(1000);}
 if(!connected){fprintf(f,"STOP Height API v2 unavailable\n");fclose(f);return 0;}
 fprintf(f,"ABI reader v2 PASS | exact PE and anchors PASS\n");fflush(f);
 Hud hud;if(!hud.init(self)){fprintf(f,"STOP HUD unavailable; no writes\n");fclose(f);return 0;}
 PlayerTail playerTail;playerTail.init();
 bool appliedEver=false;uint64_t nextTelemetry=0;streamprobe::Probe telemetry{};
 Stage stage=Stage::Idle;Target target{rt};lab::Plan plan{};
 std::optional<lab::Transaction> tx;uint64_t deadline=0,nextWatch=0;
 wchar_t msg[256]=L"Waiting for verified Height API";
 bool prev[3]{},released=false;ATPoint selected{};
 auto label=[&](const wchar_t*t){wcscpy_s(msg,256,t);};
 auto fail=[&](const char*why){fprintf(f,"REFUSE %s\n",why);fflush(f);swprintf_s(msg,256,L"REFUSED: %hs | F9 to select again",why);};
 auto lock=[&](const char*why){stage=Stage::Locked;fprintf(f,"LOCKED %s | no more writes; exit without saving\n",why);fflush(f);label(L"LOCKED - exit game without saving; no further writes");};
 for(;;){
  if((uintptr_t)GetModuleHandleW(L"WHGame.dll")!=rt.base){fprintf(f,"STOP WHGame changed; no further writes\n");break;}
  hud.pump();RECT rect{};bool focused=game_window(rect);
  bool keys[]={chord(VK_F9),chord(VK_F10),chord(VK_F11)};
  bool edge[3]{};if(!keys[0]&&!keys[1]&&!keys[2])released=true;
  for(int i=0;i<3;i++){edge[i]=focused&&released&&keys[i]&&!prev[i];prev[i]=keys[i];}
  const uint64_t now=GetTickCount64();
  playerTail.poll(now);
  if(stage==Stage::Idle&&api.ready()&&!wcscmp(msg,L"Waiting for verified Height API"))
    label(L"READY | Ctrl+Shift+F9 select | F10 apply | F11 undo");
  // Monitor even if the game is unfocused; do not write from the monitor.
  if((stage==Stage::Armed||stage==Stage::Active)&&now>=nextWatch){
   nextWatch=now+100;lab::Words current{};
   const auto& expected=stage==Stage::Armed?plan.before:tx->expected;
   if(!target.capture(current)||current!=expected){
    if(stage==Stage::Active)lock("world/node/buffer/content changed");
    else{stage=Stage::Idle;fail("selection invalidated");}
   }
  }
  if(appliedEver&&now>=nextTelemetry){
   nextTelemetry=now+2000;
   auto player=playerTail.fresh(now);double actual=NAN;
   uint32_t status=api.ready()?api.heights(&telemetry.xy,1,&actual):uint32_t(AT_NOT_READY);
   fprintf(f,"STREAM tick=%llu stage=%s xy=%.2f,%.2f original=%.4f expected_applied=%.4f status=%u",(unsigned long long)now,stage==Stage::Locked?"LOCKED":stage==Stage::Active?"APPLIED":"DONE",telemetry.xy.x,telemetry.xy.y,telemetry.original,telemetry.expected,unsigned(status));
   if(status==AT_OK&&std::isfinite(actual))fprintf(f," actual=%.4f",actual);else fprintf(f," actual=UNAVAILABLE");
   if(player.valid)fprintf(f," player=%.3f,%.3f,%.3f distanceXY=%.2f",player.x,player.y,player.z,streamprobe::distance(player,telemetry));else fprintf(f," PLAYER_UNAVAILABLE");
   fprintf(f,"\n");fflush(f);
  }
  if(stage==Stage::Armed&&now>deadline){stage=Stage::Idle;fail("selection expired");}
  bool visible=focused&&hud.show(rect,msg);if(!focused)hud.hide();
  int edges=int(edge[0])+int(edge[1])+int(edge[2]);
  if(edges)released=false;
  if(stage==Stage::Armed&&!focused){stage=Stage::Idle;fail("focus lost; select again");}
  if(edges!=1||(!visible&&!(edge[2]&&stage==Stage::Active))){Sleep(25);continue;}
  if(edge[0]&&(stage==Stage::Idle||stage==Stage::Armed)){
   stage=Stage::Idle;tx.reset();ATPoint p{};lab::Area a{};
   const char* why=nullptr;
   if(!good_cursor(api,p))why="aim at open terrain 7-30m away";
   else why=lab::area_for(p.x,p.y,a);
   if(why){fail(why);Sleep(25);continue;}
   target.area=a;lab::Words raw{};
   if(!target.identity(target.id)||!target.capture(raw)||!target.unique()){
    fail("node / writable memory / alias check");Sleep(25);continue;
   }
   auto q=compare_node(target.id.n,target.id.l,a.sx,a.sy,raw.data());
   if(q.n!=25||!q.pass(target.id.n.step)){fail("sector reference check");Sleep(25);continue;}
   why=lab::make_plan(a,target.id.n,raw,plan);
   if(why){fail(why);Sleep(25);continue;}
   double cursorZ=lab::sample_height(target.id.n,raw,p.x-a.sx*64,p.y-a.sy*64);
   if(!std::isfinite(cursorZ)||std::abs(p.z-cursorZ)>.01||
      !probe(api,target,plan,raw,"BEFORE",f)||!target.capture(raw)||raw!=plan.before){
    fail("independent API or snapshot check");Sleep(25);continue;
   }
   selected=p;deadline=GetTickCount64()+25000;stage=Stage::Armed;
   fprintf(f,"ARMED x=%d..%d y=%d..%d sector=%d,%d node=%p buffer=%p lod=%u size=%u base=%.5f step=%.5f lift=%.5f n=%u maxerr=%.4f\n",
     a.sx*64+a.x,a.sx*64+a.x+5,a.sy*64+a.y,a.sy*64+a.y+5,a.sx,a.sy,(void*)target.id.node,(void*)target.id.n.samples,
     unsigned(target.id.n.lod),unsigned(target.id.n.size),target.id.n.base,target.id.n.step,plan.lift,q.n,q.maxerr);
   fflush(f);
   swprintf_s(msg,256,L"ARMED X %d Y %d | keep aim still | Ctrl+Shift+F10 within 25s",a.sx*64+a.x+2,a.sy*64+a.y+2);
  }else if(edge[1]&&stage==Stage::Armed){
   ATPoint p{};lab::Area a{};lab::Words raw{};
   if(!good_cursor(api,p)||lab::area_for(p.x,p.y,a)||!lab::same_area(a,plan.a)||
      std::hypot(p.x-selected.x,p.y-selected.y)>.75||std::abs(p.z-selected.z)>.1||
      !target.unique()||!target.capture(raw)||raw!=plan.before||
      !probe(api,target,plan,raw,"PRE_APPLY",f)){
    stage=Stage::Idle;fail("aim or world changed");Sleep(25);continue;
   }
   // Journal is flushed before the first write. It is never replayed from disk.
   for(auto&e:plan.edits)fprintf(f,"JOURNAL index=%zu old=%08X new=%08X\n",e.index,unsigned(e.oldWord),unsigned(e.newWord));
   fprintf(f,"APPLY BEGIN\n");if(fflush(f)!=0){stage=Stage::Idle;fail("log flush failed");continue;}
   RECT again{};if(!game_window(again)||GetTickCount64()>deadline){stage=Stage::Idle;fail("focus or timeout");continue;}
   tx.emplace(plan);IO io{target,f};auto result=tx->apply(io);
   if(result==lab::Result::Applied){
    stage=Stage::Active;
    appliedEver=true;telemetry=streamprobe::center(plan,target.id.n);nextTelemetry=0;
    fprintf(f,"APPLY MEMORY PASS words=%u lift=%.5f\n",tx->count,plan.lift);fflush(f);
    if(!probe(api,target,plan,plan.after,"AFTER",f)){
      // A height API disagreement is a failed experiment, restore only an exact live journal.
      fprintf(f,"AFTER API mismatch; attempting checked rollback\n");fflush(f);
      if(target.unique()&&tx->restore(io)==lab::Result::Restored){stage=Stage::Done;label(L"API mismatch - memory restored. Restart to retry");fprintf(f,"ROLLBACK MEMORY PASS\n");}
      else lock("API mismatch; rollback unsafe");
    }else label(L"APPLIED +0.50 m | test terrain and walk | Ctrl+Shift+F11 undo");
   }else if(result==lab::Result::FailedRestored||result==lab::Result::Refused){
    stage=Stage::Done;fprintf(f,"APPLY FAILED result=%d no active journal\n",int(result));label(L"Apply refused/rolled back - restart to retry");
   }else lock("partial write or snapshot conflict");
   fflush(f);
  }else if(edge[2]&&stage==Stage::Active){
   IO io{target,f};
   fprintf(f,"ROLLBACK BEGIN\n");fflush(f);
   if(!target.unique()||tx->restore(io)!=lab::Result::Restored)lock("rollback identity or data mismatch");
   else{
    stage=Stage::Done;fprintf(f,"ROLLBACK MEMORY PASS words=36\n");
    bool ok=probe(api,target,plan,plan.before,"RESTORED",f);
    label(ok?L"RESTORED | Height API PASS | restart to run another test":L"Memory restored | API unavailable | exit without saving");
   }
   fflush(f);
  }else if(edge[2]&&stage==Stage::Armed){stage=Stage::Idle;label(L"CANCELLED | Ctrl+Shift+F9 select");fprintf(f,"CANCELLED no writes\n");fflush(f);}
  Sleep(25);
 }
 hud.hide();fflush(f);fclose(f);return 0;
}
BOOL WINAPI DllMain(HINSTANCE dll,DWORD reason,LPVOID){
 if(reason==DLL_PROCESS_ATTACH){
  self=dll;DisableThreadLibraryCalls(dll);HANDLE h=CreateThread(nullptr,0,run,nullptr,0,nullptr);if(h)CloseHandle(h);
 }
 return TRUE;
}
