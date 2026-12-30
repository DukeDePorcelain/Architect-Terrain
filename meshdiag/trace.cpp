#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <cstdio>
#include <cwchar>
#include "trace_core.hpp"
#include "mesh_anchors.hpp"
#include "hud_win.hpp"
static_assert(sizeof(void*)==8 && sizeof(ATPoint)==32,"x64");
static HMODULE self=nullptr;
struct Api {
 HMODULE mod=nullptr;using Version=uint32_t(*)();using Cursor=uint32_t(*)(ATPoint*);
 Version version=nullptr;Cursor cursor=nullptr;
 template<class T> bool bind(T&out,const char*n){
  auto p=GetProcAddress(mod,n);MEMORY_BASIC_INFORMATION m{};
  if(!p||!VirtualQuery(reinterpret_cast<const void*>(p),&m,sizeof m)||m.AllocationBase!=mod||m.Type!=MEM_IMAGE)return false;
  out=reinterpret_cast<T>(p);return true;
 }
 bool init(){
  if(!GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_PIN,L"ArchitectTerrain.asi",&mod))return false;
  return bind(version,"AT_GetApiVersion")&&bind(cursor,"AT_GetCursor")&&version()==AT_API_VERSION;
 }
};
struct Queues {uintptr_t dispatcher=0;size_t waiting=0,active=0;bool w=false,a=false;};
static bool equal(const Queues&a,const Queues&b){return a.dispatcher==b.dispatcher&&a.waiting==b.waiting&&a.active==b.active&&a.w==b.w&&a.a==b.a;}
static bool queues(const Layout& l,uintptr_t node,Queues&out){
 // Compare full lists twice; pointer values only, never inspect other entries.
 uintptr_t d=0,d2=0; if(!get(l.terrain+0x238,d)||!d||d>(std::numeric_limits<uintptr_t>::max)()-0x40)return false;
 trace::VecHeader a[2]{},b[2]{};size_t n[2]{};
 for(int i=0;i<2;++i)if(!get(d+0x10+0x18*i,a[i])||!trace::count(a[i],n[i]))return false;
 std::array<uintptr_t,trace::MaxQueue> first[2]{},second{};
 for(int i=0;i<2;i++){if(n[i]&&!read(a[i].begin,first[i].data(),n[i]*8))return false;}
 for(int i=0;i<2;i++){
  if(!get(d+0x10+0x18*i,b[i])||!trace::same_vec(a[i],b[i]))return false;
  if(n[i]&&!read(b[i].begin,second.data(),n[i]*8))return false;
  if(!std::equal(first[i].begin(),first[i].begin()+n[i],second.begin()))return false;
 }
 for(int i=0;i<2;i++)if(!get(d+0x10+0x18*i,b[i])||!trace::same_vec(a[i],b[i]))return false;
 if(!get(l.terrain+0x238,d2)||d!=d2)return false;
 out={d,n[0],n[1],std::find(first[0].begin(),first[0].begin()+n[0],node)!=first[0].begin()+n[0],std::find(first[1].begin(),first[1].begin()+n[1],node)!=first[1].begin()+n[1]};return true;
}
static bool fields(uintptr_t p,trace::Fields&f){
 if(p>(std::numeric_limits<uintptr_t>::max)()-0xe8)return false;
 if(!get(p+0xa0,f.job)||!get(p+0xe0,f.owner)||!get(p+0x30,f.aux)||!get(p+0x38,f.flag))return false;
 if(f.owner&&(f.owner>(std::numeric_limits<uintptr_t>::max)()-0x838||!get(f.owner+0x830,f.mesh)))return false;
 return true;
}
struct Obs {
 Layout l{};Node n{};uintptr_t node=0;trace::Fields f{};Queues q{};trace::Words raw{};
 bool fv=false,qv=false,hv=false;
};
static bool ident(const Obs&a,const Obs&b){return same(a.l,b.l)&&a.node==b.node&&at::same_node(a.n,b.n);}
static bool capture(Runtime&rt,trace::Area area,Obs&out){
 Obs a{},b{};if(!rt.current(a.l)||!rt.locate(a.l,area.sx,area.sy,a.node,a.n)||!a.node)return false;
 a.hv=a.n.lod==0&&a.n.size==65&&node_shape(a.n,a.l)&&a.n.step<=.2f&&rt.copy(a.n.samples,a.raw.data(),at::Words);
 a.fv=fields(a.node,a.f);a.qv=queues(a.l,a.node,a.q);
 if(!rt.current(b.l)||!rt.locate(b.l,area.sx,area.sy,b.node,b.n)||!ident(a,b))return false;
 if(a.hv&&(!rt.copy(b.n.samples,b.raw.data(),at::Words)||a.raw!=b.raw))a.hv=false;
 if(a.fv&&(!fields(b.node,b.f)||!trace::same_fields(a.f,b.f)))a.fv=false;
 Layout end{};Node n{};uintptr_t p=0;
 if(!rt.current(end)||!same(a.l,end)||!rt.locate(end,area.sx,area.sy,p,n)||p!=a.node||!at::same_node(a.n,n))return false;
 out=a;return true;
}
static bool cam(Runtime&rt,at::Vec&pos){
 uintptr_t s=0,s2=0;int st=-1,st2=-1;float a[23]{},b[23]{};
 if(!system_read(rt.base,s,st)||st!=13||!read(s+0x288,a,sizeof a)||!read(s+0x288,b,sizeof b)||
 memcmp(a,b,sizeof a)||!system_read(rt.base,s2,st2)||s!=s2||st2!=13||
 !std::isfinite(a[21])||a[21]<=.001f)return false;
 at::Camera c{{a[3],a[7],a[11]},{a[0],a[4],a[8]},{a[1],a[5],a[9]},{a[2],a[6],a[10]},
  std::abs(double(a[20])/a[21]),std::abs(double(a[22])/a[21])};
 if(!at::camera_ok(c))return false;pos=c.pos;return true;
}
static bool chord(int k){return (GetAsyncKeyState(VK_CONTROL)&0x8000)&&(GetAsyncKeyState(VK_SHIFT)&0x8000)&&
 !(GetAsyncKeyState(VK_MENU)&0x8000)&&(GetAsyncKeyState(k)&0x8000);}
static void log_obs(FILE*f,uint64_t t,const Obs&o,const Obs&baseline,const trace::Area&area,bool comparable,Runtime&rt){
 fprintf(f,"OBS t=%llu node=%p samples=%p gridSize=%u heightLOD=%u sectorShift=%u base=%.5f step=%.5f",
 (unsigned long long)t,(void*)o.node,(void*)o.n.samples,unsigned(o.n.size),unsigned(o.n.lod),unsigned(o.n.sectorShift),o.n.base,o.n.step);
 if(o.fv)fprintf(f," jobA0=%p renderOwnerE0=%p meshSlot830=%p aux30=%p raw38=%08x",(void*)o.f.job,(void*)o.f.owner,(void*)o.f.mesh,(void*)o.f.aux,o.f.flag);
 else fprintf(f," fields=UNSTABLE");
 if(o.qv)fprintf(f," dispatcher=%p waiting=%zu active=%zu targetWaiting=%d targetActive=%d",(void*)o.q.dispatcher,o.q.waiting,o.q.active,int(o.q.w),int(o.q.a));
 else fprintf(f," queues=UNSTABLE");
 if(o.hv)fprintf(f," hash=%016llx",(unsigned long long)trace::hash(o.raw));else fprintf(f," heights=UNAVAILABLE");
 if(comparable&&o.hv){
  auto d=trace::compare(baseline.raw,o.raw,area,o.n.step);
  fprintf(f," delta=%u inside=%u outside=%u lower20=%u codeDelta=%d..%d expectedLift=%d",d.changed,d.inside,d.outside,d.low,d.lo,d.hi,int(d.lift));
 }else fprintf(f," baseline=NOT_COMPARABLE");
 at::Vec v{};if(cam(rt,v))fprintf(f," camera=%.2f,%.2f,%.2f distanceXY=%.2f",v.x,v.y,v.z,std::hypot(v.x-(area.sx*64+area.x+2.5),v.y-(area.sy*64+area.y+2.5)));
 else fprintf(f," camera=UNAVAILABLE");
 fputc('\n',f);fflush(f);
}
static DWORD WINAPI run(void*){
 HMODULE pin=nullptr;if(!GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS|GET_MODULE_HANDLE_EX_FLAG_PIN,reinterpret_cast<LPCWSTR>(self),&pin))return 0;
 wchar_t path[MAX_PATH]{};DWORD len=GetModuleFileNameW(self,path,MAX_PATH);
 if(!len||len>=MAX_PATH)return 0;auto slash=wcsrchr(path,L'\\');
 if(!slash||wcscpy_s(slash+1,MAX_PATH-(slash+1-path),L"ArchitectTerrainTrace.log"))return 0;
 FILE*f=nullptr;if(_wfopen_s(&f,path,L"w")||!f)return 0;
 fprintf(f,"Architect Terrain Trace 1.6.2 Alpha 10B | READ ONLY | no engine calls, no hooks\n");fflush(f);
 Runtime rt{};Api api{};
 for(int i=0;i<120&&!rt.base;i++){rt.base=(uintptr_t)GetModuleHandleW(L"WHGame.dll");if(!rt.base)Sleep(1000);}
 if(!rt.base||!verify_build(f,rt.base)||!mesh_check(f,rt.base)){fprintf(f,"STOP unsupported build\n");fclose(f);return 0;}
 bool connected=false;for(int i=0;i<120;i++){if(api.init()){connected=true;break;}if(api.mod)break;Sleep(1000);}
 if(!connected){fprintf(f,"STOP Height API v2 missing\n");fclose(f);return 0;}
 Hud hud;if(!hud.init(self)){fprintf(f,"STOP HUD unavailable\n");fclose(f);return 0;}
 fprintf(f,"READY Ctrl+Shift+F8=start/stop; Ctrl+Shift+F7=mark; max session 15 min\n");fflush(f);
 bool active=false,comparable=false,prev8=false,prev7=false,seen=false,wasBad=false,released=false;
 uint64_t start=0,next=0,lastLog=0;unsigned markers=0;trace::Area area{};Obs baseline{},previous{};
 wchar_t label[256]=L"READY | Ctrl+Shift+F8 start | F7 mark";
 for(;;){
  if((uintptr_t)GetModuleHandleW(L"WHGame.dll")!=rt.base){fprintf(f,"STOP module changed\n");break;}
  hud.pump();RECT rect{};bool focused=game_window(rect);
  bool k8=chord(0x77),k7=chord(0x76);if(!k8&&!k7)released=true;
  bool e8=focused&&released&&k8&&!prev8&&!k7,e7=focused&&released&&k7&&!prev7&&!k8;prev8=k8;prev7=k7;if(e8||e7)released=false;
  uint64_t now=GetTickCount64();
  if(e8){
   if(active){fprintf(f,"END t=%llu manual\n",(unsigned long long)(now-start));active=false;wcscpy_s(label,256,L"STOPPED | F8 starts a new trace");}
   else{
    ATPoint p{};Obs o{};trace::Area a{};
    if(api.cursor(&p)!=AT_OK||!std::isfinite(p.distance)||p.distance<7||p.distance>30||!trace::select(p.x,p.y,a)||
      !capture(rt,a,o)||!o.hv||!compare_node(o.n,o.l,a.sx,a.sy,o.raw.data()).pass(o.n.step)){
      fprintf(f,"REFUSE aim at verified open ground 7-30m, away from sector edge/reference vertices\n");
      wcscpy_s(label,256,L"REFUSED | aim 7-30m at open terrain; try F8 again");
    }else{
      area=a;baseline=o;active=true;comparable=true;seen=false;wasBad=false;start=now;next=now;lastLog=now;markers=0;
      fprintf(f,"BEGIN sector=%d,%d area=%d..%d,%d..%d terrain=%p root=%p nodes=%p cameraHit=%.3f,%.3f,%.3f\n",a.sx,a.sy,a.sx*64+a.x,a.sx*64+a.x+5,a.sy*64+a.y,a.sy*64+a.y+5,(void*)o.l.terrain,(void*)o.l.root,(void*)o.l.nodes,p.x,p.y,p.z);
    }
   }fflush(f);
  }
  if(active&&e7){fprintf(f,"MARK t=%llu number=%u\n",(unsigned long long)(now-start),++markers);fflush(f);next=now;}
  if(active&&now-start>=900000){fprintf(f,"END timeout\n");fflush(f);active=false;wcscpy_s(label,256,L"STOPPED | 15 min limit");}
  if(active&&now>=next){
   next=now+50;Obs o{};
   if(!capture(rt,area,o)){
    if(!wasBad||now-lastLog>=1000){fprintf(f,"GAP t=%llu no consistent snapshot\n",(unsigned long long)(now-start));fflush(f);lastLog=now;}
    // Missing snapshot is not proof of reload. Log the gap; disable comparisons
    // on observed identity replacement. Same-address reuse inside a gap is undetectable.
    wasBad=true;wcscpy_s(label,256,L"TRACING | snapshot unavailable");
   }else if(!same(baseline.l,o.l)){
    fprintf(f,"END world identity changed; no further reads for this session\n");fflush(f);active=false;comparable=false;wcscpy_s(label,256,L"STOPPED | world changed; F8 new trace");
   }else{
    if(comparable&&!ident(baseline,o)){fprintf(f,"IDENTITY CHANGE t=%llu baseline disabled\n",(unsigned long long)(now-start));comparable=false;}
    bool changed=!seen||wasBad||!ident(previous,o)||previous.fv!=o.fv||previous.qv!=o.qv||previous.hv!=o.hv||
      (o.fv&&!trace::same_fields(previous.f,o.f))||(o.qv&&!equal(previous.q,o.q))||(o.hv&&previous.raw!=o.raw);
    if(changed||e7||now-lastLog>=1000){log_obs(f,now-start,o,baseline,area,comparable,rt);lastLog=now;}
    previous=o;seen=true;wasBad=false;
    swprintf_s(label,256,L"REC %d,%d | %llus | job %ls | mesh %ls | F7 mark / F8 stop",area.sx,area.sy,(unsigned long long)((now-start)/1000),o.fv?(o.f.job?L"on":L"off"):L"?",o.fv?(o.f.mesh?L"present":L"null"):L"?");
   }
  }
  if(focused)hud.show(rect,label);else hud.hide();Sleep(25);
 }
 hud.hide();fclose(f);return 0;
}
BOOL WINAPI DllMain(HINSTANCE dll,DWORD reason,LPVOID){
 if(reason==DLL_PROCESS_ATTACH){self=dll;DisableThreadLibraryCalls(dll);HANDLE h=CreateThread(nullptr,0,run,nullptr,0,nullptr);if(h)CloseHandle(h);}
 return TRUE;
}
