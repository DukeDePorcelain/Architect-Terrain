#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <cstdio>
#include <cwchar>
#include "phase_anchors.hpp"
#include "phase_core.hpp"
#include "lab_core.hpp"
#include "plan_core.hpp"
#include "trace_core.hpp"
static_assert(sizeof(void*)==8 && sizeof(ATPoint)==32,"x64");
static_assert(phase::gate({})==phase::Gate::NoFrameCallback,"Phase gate must be closed");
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
// Read counters only for a job still in the active vector. Double-read all
// pointers and values, then revalidate world/queues. ABA remains possible.
static bool read_job(uintptr_t node,phase::Job&out){
 if(!plan::safe_ptr(node,plan::Stride))return false;
 phase::Job a{},b{};
 auto once=[&](phase::Job&j){
  j.node=node;
  return get(node+0xa0,j.job)&&plan::safe_ptr(j.job,16)&&
   get(j.job,j.a)&&get(j.job+8,j.b)&&plan::safe_ptr(j.a,0x14)&&plan::safe_ptr(j.b,0x14)&&
   get(j.a+0x10,j.first)&&get(j.b+0x10,j.second);
 };
 if(!once(a)||!once(b)||!phase::same(a,b))return false;
 out=a;return true;
}
struct LocalIO {
 lab::Words words;
 bool matches(const lab::Words&w){return words==w;}
 bool put(size_t index,uint32_t oldWord,uint32_t newWord){if(index>=words.size()||words[index]!=oldWord)return false;words[index]=newWord;return true;}
 void write_warning(){}
};
static void dry_run(Runtime&rt,Api&api,const ATPoint&p,const Layout&start,FILE*f){
 lab::Area a{};
 if(auto reason=lab::area_for(p.x,p.y,a)){fprintf(f,"DRY RUN REFUSE %s\n",reason);return;}
 uintptr_t ptr=0,ptr2=0;Node n{},n2{};Layout end{};
 lab::Words raw{},second{};
 if(!rt.locate(start,a.sx,a.sy,ptr,n)||!node_shape(n,start)||n.lod!=0||n.size!=65||
    !rt.copy(n.samples,raw.data(),raw.size())||!rt.copy(n.samples,second.data(),second.size())||
    raw!=second||!rt.locate(start,a.sx,a.sy,ptr2,n2)||ptr!=ptr2||!at::same_node(n,n2)||
    !rt.current(end)||!same(start,end)||!compare_node(n,start,a.sx,a.sy,raw.data()).pass(n.step)){
  fprintf(f,"DRY RUN REFUSE sector verification\n");return;
 }
 ATPoint fresh{};if(api.cursor(&fresh)!=AT_OK||!std::isfinite(fresh.x)||!std::isfinite(fresh.y)||
    std::hypot(fresh.x-p.x,fresh.y-p.y)>.25){fprintf(f,"DRY RUN REFUSE cursor moved\n");return;}
 lab::Plan edit{};if(auto reason=lab::make_plan(a,n,raw,edit)){fprintf(f,"DRY RUN REFUSE %s\n",reason);return;}
 LocalIO local{raw};lab::Transaction txn(edit);
 auto before=trace::hash(raw);
 bool applied=txn.apply(local)==lab::Result::Applied&&local.words==edit.after;
 bool restored=txn.restore(local)==lab::Result::Restored&&local.words==raw;
 fprintf(f,"DRY RUN COPY ONLY apply=%s rollback=%s samples=%zu lift=%.3f before=%016llx restored=%016llx\n",
  applied?"PASS":"FAIL",restored?"PASS":"FAIL",edit.edits.size(),edit.lift,
  (unsigned long long)before,(unsigned long long)trace::hash(local.words));
}
static bool focus(DWORD*tid=nullptr){
 DWORD pid=0;HWND win=GetForegroundWindow();DWORD t=win?GetWindowThreadProcessId(win,&pid):0;
 if(tid)*tid=t;
 return t&&pid==GetCurrentProcessId();
}
static bool chord(int k){return (GetAsyncKeyState(VK_CONTROL)&0x8000)&&(GetAsyncKeyState(VK_MENU)&0x8000)&&
 !(GetAsyncKeyState(VK_SHIFT)&0x8000)&&(GetAsyncKeyState(k)&0x8000);}
static void sample(Runtime&rt,Api&api,FILE*f){
 ATPoint p{};
 if(api.cursor(&p)!=AT_OK||!std::isfinite(p.distance)||p.distance<7||p.distance>30||
 !std::isfinite(p.z)||!at::inside(p.x,p.y)){
  fprintf(f,"REFUSE point: aim at verified ground 7-30m (Alpha8 ring)\n");return;
 }
 float x=float(std::floor(p.x)),y=float(std::floor(p.y));
 plan::Box area{{x-3,y-3,-10000},{x+4,y+4,10000}};
 if(area.min[0]<0||area.min[1]<0||area.max[0]>4096||area.max[1]>4096){fprintf(f,"REFUSE map boundary\n");return;}
 Obs seed{};
 if(!capture(rt,area,seed,f)){fprintf(f,"REFUSE initial footprint\n");return;}
 DWORD windowTid=0;focus(&windowTid);
 fprintf(f,"WATCH begin tick=%llu point=%.3f %.3f %.3f terrain=%p root=%p dispatcher=%p leaves=%u observerTid=%lu windowTid=%lu (window thread is NOT proof of engine main thread)\n",
  (unsigned long long)GetTickCount64(),p.x,p.y,p.z,(void*)seed.l.terrain,(void*)seed.l.root,(void*)seed.q.d,
  seed.footprint.leaves,(unsigned long)GetCurrentThreadId(),(unsigned long)windowTid);
 fprintf(f,"GATE BLOCKED NO_FRAME_CALLBACK; no native calls, no hooks, no game writes\n");
 dry_run(rt,api,p,seed.l,f);fflush(f);
 phase::Statistics st{};bool had=false;Obs previous{};std::vector<phase::Job> previousJobs;
 auto start=GetTickCount64();const char*why="TIMEOUT";unsigned consecutive=0;
 while(GetTickCount64()-start<12000){
  if(chord('U')){why="CANCEL";break;}
  if(!focus()){why="FOCUS_LOST";break;}
  Layout l{};if(!rt.current(l)||!same(seed.l,l)){why="WORLD_CHANGED_OR_NOT_RUNNING";break;}
  Obs a{},b{};
  if(!capture(rt,area,a,f)||!same(seed.l,a.l)||a.q.d!=seed.q.d){
   st.add(false);if(++consecutive>=8){why="UNSTABLE";break;}Sleep(20);continue;
  }
  std::vector<phase::Job> jobs;
  bool valid=true,local=false,running=false;
  for(const auto&n:a.footprint.affected){
   const bool active=member(a.q.items[1],n.p);
   local|=n.job||active||member(a.q.items[0],n.p);
   if(active){
    phase::Job j{};if(!read_job(n.p,j)||j.job!=n.job){valid=false;break;}
    running|=j.first||j.second;jobs.push_back(j);
   }
  }
  // Other active jobs are useful evidence even if target is idle. Bound the
  // extra reads to 16 and verify dynamic node RTTI before reading its fields.
  for(const auto qnode:a.q.items[1]){
   if(!valid||jobs.size()>=16)break;
   if(std::any_of(jobs.begin(),jobs.end(),[&](const phase::Job&j){return j.node==qnode;}))continue;
   uintptr_t vt=0;phase::Job j{};
   if(!plan::safe_ptr(qnode,plan::Stride)||!get(qnode,vt)||vt!=rt.base+0x3b023a0||!read_job(qnode,j)){valid=false;break;}
   running|=j.first||j.second;jobs.push_back(j);
  }
  if(!valid||!capture(rt,area,b,f)||!same(a.l,b.l)||!same_queues(a.q,b.q)||!plan::same(a.footprint,b.footprint)){
   st.add(false);if(++consecutive>=8){why="UNSTABLE";break;}Sleep(20);continue;
  }
  // Recheck identity and counters after second capture.
  for(const auto&j:jobs){phase::Job j2{};if(!read_job(j.node,j2)||!phase::same(j,j2)){valid=false;break;}}
  if(!valid){st.add(false);if(++consecutive>=8){why="COUNTERS_UNSTABLE";break;}Sleep(20);continue;}
  consecutive=0;
  bool jobChange=jobs.size()!=previousJobs.size();
  if(!jobChange)for(size_t i=0;i<jobs.size();++i)if(!phase::same(jobs[i],previousJobs[i]))jobChange=true;
  bool changed=!had||!same_queues(a.q,previous.q)||!plan::same(a.footprint,previous.footprint)||jobChange;
  bool busy=!a.q.items[0].empty()||!a.q.items[1].empty();
  st.add(true,busy,local,!jobs.empty(),running,had&&changed);
  if(changed){
   fprintf(f,"OBS tick=%llu waiting=%zu active=%zu targetBusy=%d observedCounterNodes=%zu runningCounters=%d\n",
    (unsigned long long)GetTickCount64(),a.q.items[0].size(),a.q.items[1].size(),int(local),jobs.size(),int(running));
   for(auto&n:a.footprint.affected)fprintf(f,"NODE %p level=%u origin=%u,%u job=%p owner=%p mesh=%p\n",
    (void*)n.p,unsigned(n.level),unsigned(n.x),unsigned(n.y),(void*)n.job,(void*)n.owner,(void*)n.mesh);
   for(auto&j:jobs)fprintf(f,"COUNTERS node=%p job=%p first=%u second=%u\n",(void*)j.node,(void*)j.job,j.first,j.second);
   fflush(f);
  }
  previous=std::move(a);previousJobs=std::move(jobs);had=true;Sleep(20);
 }
 fprintf(f,"WATCH END reason=%s valid=%u rejected=%u globalBusy=%u targetBusy=%u counterSamples=%u counterBusy=%u transitions=%u\n",
  why,st.valid,st.rejected,st.busy,st.targetBusy,st.counters,st.counterBusy,st.transitions);
 fprintf(f,"GATE BLOCKED: no engine callback, worker fence, render fence or lifetime proof; no world edit to undo\n");fflush(f);
}
static DWORD WINAPI run(void*){
 HMODULE pin=nullptr;if(!GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS|GET_MODULE_HANDLE_EX_FLAG_PIN,reinterpret_cast<LPCWSTR>(self),&pin))return 0;
 wchar_t path[MAX_PATH]{};DWORD len=GetModuleFileNameW(self,path,MAX_PATH);
 if(!len||len>=MAX_PATH)return 0;
 auto slash=wcsrchr(path,L'\\');
 if(!slash||wcscpy_s(slash+1,MAX_PATH-(slash+1-path),L"ArchitectTerrainPhaseWatch.log"))return 0;
 FILE*f=nullptr;if(_wfopen_s(&f,path,L"w")||!f)return 0;
 fprintf(f,"Architect Terrain Alpha 10D Phase Watch | read-only | no native engine calls, no hooks\n");fflush(f);
 Runtime rt{};Api api{};
 for(int i=0;i<120&&!rt.base;i++){rt.base=(uintptr_t)GetModuleHandleW(L"WHGame.dll");if(!rt.base)Sleep(1000);}
 if(!rt.base||!verify_build(f,rt.base)||!mesh_check(f,rt.base)||!plan_check(f,rt.base)||!phase_check(f,rt.base)){
  fprintf(f,"STOP unsupported build\n");fclose(f);return 0;}
 fprintf(f,"IMAGE base=%p pid=%lu observerTid=%lu\n",(void*)rt.base,(unsigned long)GetCurrentProcessId(),(unsigned long)GetCurrentThreadId());
 bool connected=false;for(int i=0;i<120;i++){if(api.init()){connected=true;break;}if(api.mod)break;Sleep(1000);}
 if(!connected){fprintf(f,"STOP Height API v2 missing\n");fclose(f);return 0;}
 fprintf(f,"READY Ctrl+Alt+J = 12-second observation + copy-only rollback test; Ctrl+Alt+U cancel; no hill created\n");fflush(f);
 bool prev=false,armed=false;
 while((uintptr_t)GetModuleHandleW(L"WHGame.dll")==rt.base){
  bool focused=focus();bool down=chord('J');
  if(!down)armed=true;
  if(focused&&armed&&down&&!prev){armed=false;fprintf(f,"WATCH request tick=%llu\n",(unsigned long long)GetTickCount64());try{sample(rt,api,f);}catch(...){fprintf(f,"REFUSE diagnostic allocation/exception - nothing executed\n");}fflush(f);}
  prev=down;Sleep(50);
 }
 fprintf(f,"STOP module changed\n");fclose(f);return 0;
}
BOOL WINAPI DllMain(HINSTANCE dll,DWORD reason,LPVOID){
 if(reason==DLL_PROCESS_ATTACH){self=dll;DisableThreadLibraryCalls(dll);HANDLE h=CreateThread(nullptr,0,run,nullptr,0,nullptr);if(h)CloseHandle(h);}
 return TRUE;
}
