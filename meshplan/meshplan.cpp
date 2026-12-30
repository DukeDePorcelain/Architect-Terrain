#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <cstdio>
#include <cwchar>
#include "plan_anchors.hpp"
#include "plan_core.hpp"
#include "trace_core.hpp"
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
static bool read_node(uintptr_t p,plan::Node&n){
 if(!plan::safe_ptr(p,plan::Stride))return false;
 n.p=p;float bbox[7]{};
 if(!get(p,n.vt)||!get(p+0x80,n.child)||!get(p+0x8b,n.level)||
 !get(p+0x8c,n.x)||!get(p+0x8e,n.y)||!get(p+0xa0,n.job)||!get(p+0xe0,n.owner)||
 !read(p+0x12c,bbox,sizeof bbox))return false;
 for(int i=0;i<3;i++){n.box.min[i]=bbox[i];n.box.max[i]=bbox[i+3];}
 n.box.max[2]+=bbox[6];
 return !n.owner||(plan::safe_ptr(n.owner,0x838)&&get(n.owner+0x830,n.mesh));
}
struct Queues {uintptr_t d=0;trace::VecHeader header[2]{};std::vector<uintptr_t> items[2];};
static bool same_queues(const Queues&a,const Queues&b){
 return a.d==b.d&&trace::same_vec(a.header[0],b.header[0])&&trace::same_vec(a.header[1],b.header[1])&&a.items[0]==b.items[0]&&a.items[1]==b.items[1];
}
static bool read_queues(const Layout&l,Queues&q){
 if(!get(l.terrain+0x238,q.d)||!plan::safe_ptr(q.d,0x40))return false;
 for(int i=0;i<2;i++){
  size_t n=0;if(!get(q.d+0x10+0x18*i,q.header[i])||!trace::count(q.header[i],n))return false;
  q.items[i].resize(n);
  if(n&&!read(q.header[i].begin,q.items[i].data(),n*sizeof(uintptr_t)))return false;
 }
 for(int i=0;i<2;i++){trace::VecHeader h{};if(!get(q.d+0x10+0x18*i,h)||!trace::same_vec(q.header[i],h))return false;}
 uintptr_t d2=0;return get(l.terrain+0x238,d2)&&d2==q.d;
}
struct Obs {Layout l{};plan::Walk footprint{};Queues q{};};
static bool capture(Runtime&rt,const plan::Box&area,Obs&o,FILE*f){
 uintptr_t vt=0;
 if(!rt.current(o.l)||!get(o.l.terrain,vt)||vt!=rt.base+0x4031b50){fprintf(f,"REFUSE world/terrain vtable\n");return false;}
 auto leaf=[&](const plan::Node&n){
  if(n.x%64||n.y%64||n.x>=4096||n.y>=4096)return false;
  uintptr_t p=0;Node leafNode{};
  return rt.locate(o.l,n.x/64,n.y/64,p,leafNode)&&p==n.p&&leafNode.sectorShift==0;
 };
 if(!read_queues(o.l,o.q)){fprintf(f,"REFUSE queue headers unstable\n");return false;}
 auto status=plan::walk(o.l.root,area,rt.base+0x3b023a0,read_node,leaf,o.footprint);
 if(status!=plan::Status::OK){fprintf(f,"REFUSE tree %s visited-snapshot discarded\n",plan::name(status));return false;}
 Layout end{};Queues q{};
 if(!rt.current(end)||!same(o.l,end)||!read_queues(end,q)||!same_queues(o.q,q)){
  fprintf(f,"REFUSE world/queues changed during capture\n");return false;
 }
 return true;
}
static bool member(const std::vector<uintptr_t>&v,uintptr_t p){return std::find(v.begin(),v.end(),p)!=v.end();}
static void sample(Runtime&rt,Api&api,FILE*f){
 ATPoint p{};
 if(api.cursor(&p)!=AT_OK||!std::isfinite(p.distance)||p.distance<7||p.distance>30||
 !std::isfinite(p.z)||!at::inside(p.x,p.y)){
  fprintf(f,"REFUSE point: aim at verified ground 7-30m (Alpha8 ring)\n");return;
 }
 // Proposed 5m footprint centered at floor(cursor) with 1m guard on all four
 // edges for normal/mesh border sampling. Wide Z only within this XY area; never null box.
 float x=float(std::floor(p.x)),y=float(std::floor(p.y));
 plan::Box area{{x-3,y-3,-10000},{x+4,y+4,10000}};
 if(area.min[0]<0||area.min[1]<0||area.max[0]>4096||area.max[1]>4096){
  fprintf(f,"REFUSE map boundary\n");return;
 }
 fprintf(f,"PLAN point=%.3f %.3f %.3f box=%.2f %.2f %.2f / %.2f %.2f %.2f\n",p.x,p.y,p.z,
  area.min[0],area.min[1],area.min[2],area.max[0],area.max[1],area.max[2]);
 Obs a{},b{};
 if(!capture(rt,area,a,f)||!capture(rt,area,b,f)||!same(a.l,b.l)||
 !plan::same(a.footprint,b.footprint)||!same_queues(a.q,b.q)){
  fprintf(f,"SNAPSHOT UNSTABLE - nothing executed\n");return;
 }
 unsigned jobs=0,meshes=0,queued=0;
 fprintf(f,"WORLD terrain=%p root=%p dispatcher=%p waiting=%zu active=%zu\n",
 (void*)a.l.terrain,(void*)a.l.root,(void*)a.q.d,a.q.items[0].size(),a.q.items[1].size());
 for(auto&n:a.footprint.affected){
  bool w=member(a.q.items[0],n.p),run=member(a.q.items[1],n.p);jobs+=n.job!=0;meshes+=n.mesh!=0;queued+=w||run;
  fprintf(f,"NODE %p level=%u origin=%u,%u bbox=%.3f %.3f %.3f / %.3f %.3f %.3f children=%p job=%p owner=%p mesh=%p waiting=%d active=%d\n",
   (void*)n.p,unsigned(n.level),unsigned(n.x),unsigned(n.y),n.box.min[0],n.box.min[1],n.box.min[2],n.box.max[0],n.box.max[1],n.box.max[2],
   (void*)n.child,(void*)n.job,(void*)n.owner,(void*)n.mesh,int(w),int(run));
 }
 fprintf(f,"PLAN SNAPSHOT PASS affected=%zu leaves=%u visited=%zu meshPresent=%u busyNodes=%u queuedAffected=%u globalQueueEmpty=%d\n",
 a.footprint.affected.size(),a.footprint.leaves,a.footprint.visited.size(),meshes,jobs,queued,int(a.q.items[0].empty()&&a.q.items[1].empty()));
 fprintf(f,"NO CALL: sampling cannot prove safe phase or exclude ABA; no engine calls, no writes\n");
}
static DWORD WINAPI run(void*){
 HMODULE pin=nullptr;if(!GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS|GET_MODULE_HANDLE_EX_FLAG_PIN,reinterpret_cast<LPCWSTR>(self),&pin))return 0;
 wchar_t path[MAX_PATH]{};DWORD len=GetModuleFileNameW(self,path,MAX_PATH);
 if(!len||len>=MAX_PATH)return 0;
 auto slash=wcsrchr(path,L'\\');
 if(!slash||wcscpy_s(slash+1,MAX_PATH-(slash+1-path),L"ArchitectTerrainMeshPlan.log"))return 0;
 FILE*f=nullptr;if(_wfopen_s(&f,path,L"w")||!f)return 0;
 fprintf(f,"Architect Terrain Mesh Plan Alpha 10C Rev2 | read-only | no native engine calls, no hooks\n");fflush(f);
 Runtime rt{};Api api{};
 for(int i=0;i<120&&!rt.base;i++){rt.base=(uintptr_t)GetModuleHandleW(L"WHGame.dll");if(!rt.base)Sleep(1000);}
 if(!rt.base||!verify_build(f,rt.base)||!mesh_check(f,rt.base)||!plan_check(f,rt.base)){
  fprintf(f,"STOP unsupported build\n");fclose(f);return 0;}
 bool connected=false;for(int i=0;i<120;i++){if(api.init()){connected=true;break;}if(api.mod)break;Sleep(1000);}
 if(!connected){fprintf(f,"STOP Height API v2 missing\n");fclose(f);return 0;}
 fprintf(f,"READY Ctrl+Alt+M = one read-only mesh footprint snapshot; no hill created\n");fflush(f);
 bool prev=false,armed=false;
 while((uintptr_t)GetModuleHandleW(L"WHGame.dll")==rt.base){
  DWORD pid=0;HWND win=GetForegroundWindow();if(win)GetWindowThreadProcessId(win,&pid);
  bool focus=pid==GetCurrentProcessId();
  bool down=(GetAsyncKeyState(VK_CONTROL)&0x8000)&&(GetAsyncKeyState(VK_MENU)&0x8000)&&
    !(GetAsyncKeyState(VK_SHIFT)&0x8000)&&(GetAsyncKeyState('M')&0x8000);
  if(!down)armed=true;
  if(focus&&armed&&down&&!prev){armed=false;fprintf(f,"SNAPSHOT request tick=%llu\n",(unsigned long long)GetTickCount64());try{sample(rt,api,f);}catch(...){fprintf(f,"REFUSE diagnostic allocation/exception - nothing executed\n");}fflush(f);}
  prev=down;Sleep(50);
 }
 fprintf(f,"STOP module changed\n");fclose(f);return 0;
}
BOOL WINAPI DllMain(HINSTANCE dll,DWORD reason,LPVOID){
 if(reason==DLL_PROCESS_ATTACH){self=dll;DisableThreadLibraryCalls(dll);HANDLE h=CreateThread(nullptr,0,run,nullptr,0,nullptr);if(h)CloseHandle(h);}
 return TRUE;
}
