#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <cstdio>
#include <cstdint>
#include <cmath>
#include <cstring>
#include <cwchar>
#include <limits>
#include <new>
#include <mutex>
#include <atomic>
#include <array>
#include <chrono>
#define AT_BUILD
#include "bridge_win.hpp"
#include "snapshot.hpp"
#include "anchors.hpp"
static_assert(sizeof(void*)==8,"x64 only");
static HMODULE self;
static bool read(uintptr_t p,void* out,size_t n){
 SIZE_T got=0;return p>=0x10000&&n&&p<=(std::numeric_limits<uintptr_t>::max)()-n&&
 ReadProcessMemory(GetCurrentProcess(),reinterpret_cast<const void*>(p),out,n,&got)&&got==n;
}
template<class T> static bool get(uintptr_t p,T& v){return read(p,&v,sizeof v);}
static bool match(uintptr_t p,const char* hex){
 unsigned char b[128];size_t n=strlen(hex)/2;if(n>sizeof b||!read(p,b,n))return false;
 auto val=[](char c){return c>='0'&&c<='9'?c-'0':c-'a'+10;};
 for(size_t i=0;i<n;++i)if(b[i]!=unsigned(val(hex[2*i])*16+val(hex[2*i+1])))return false;
 return true;
}
static bool rip(uintptr_t b,uint32_t instruction,unsigned disp,unsigned len,uint32_t target){
 int32_t d=0;return get(b+instruction+disp,d)&&int64_t(instruction)+len+d==target;
}
static bool pe_check(FILE*f,uintptr_t b){
 IMAGE_DOS_HEADER dos{};IMAGE_NT_HEADERS64 nt{};
 if(!get(b,dos)||dos.e_magic!=IMAGE_DOS_SIGNATURE||dos.e_lfanew<64||dos.e_lfanew>4096||
 !get(b+dos.e_lfanew,nt)||nt.Signature!=IMAGE_NT_SIGNATURE||nt.FileHeader.Machine!=IMAGE_FILE_MACHINE_AMD64||
 nt.OptionalHeader.Magic!=IMAGE_NT_OPTIONAL_HDR64_MAGIC||nt.FileHeader.NumberOfSections>32||
 nt.FileHeader.SizeOfOptionalHeader!=sizeof(IMAGE_OPTIONAL_HEADER64)){fprintf(f,"PE header unsupported or unreadable\n");return false;}
 fprintf(f,"PE build timestamp=%08X expected=699C44D3 image=%08X expected=05B2B000\n",unsigned(nt.FileHeader.TimeDateStamp),unsigned(nt.OptionalHeader.SizeOfImage));
 if(nt.FileHeader.TimeDateStamp!=0x699c44d3||nt.OptionalHeader.SizeOfImage!=0x5b2b000)return false;
 uintptr_t sections=b+dos.e_lfanew+sizeof(DWORD)+sizeof(IMAGE_FILE_HEADER)+nt.FileHeader.SizeOfOptionalHeader;
 unsigned found=0;constexpr uint32_t checks[]={0x491e0e8,0x491e0fc,0x491e100,0x491e104,0x54950a0};
 for(unsigned i=0;i<nt.FileHeader.NumberOfSections;i++){
   IMAGE_SECTION_HEADER s{};if(!get(sections+i*sizeof(s),s))return false;
   for(uint32_t r:checks)if(r>=s.VirtualAddress&&uint64_t(r)+8<=uint64_t(s.VirtualAddress)+s.Misc.VirtualSize){
     bool good=!memcmp(s.Name,".data",5)&&(s.Characteristics&IMAGE_SCN_MEM_WRITE);
     fprintf(f,"PE GLOBAL RVA=%08X section=%.8s writable=%d\n",r,(char*)s.Name,good);if(good)++found;
   }
 }
 return found==sizeof(checks)/sizeof(checks[0]);
}
#include "overlay.hpp"
static constexpr uintptr_t RSystem=0x492b8c0, VSystem=0x3dc1888;
static bool system_read(uintptr_t base,uintptr_t&sys,int&state){
 uintptr_t vt=0,cameraFn=0,stateFn=0;
 return get(base+RSystem,sys)&&sys&&get(sys,vt)&&vt==base+VSystem&&
 get(vt+0x430,cameraFn)&&cameraFn==base+0x5d7a40&&get(vt+196*8,stateFn)&&stateFn==base+0x8672d0&&
 get(sys+0x2ae0,state)&&state>=0&&state<=13;
}
static bool layout_raw(uintptr_t base,Layout& l){
 return get(base+0x54950a0,l.terrain)&&l.terrain&&
 get(l.terrain+0x10,l.grid)&&l.grid&&get(l.grid,l.nodes)&&l.nodes&&
 get(l.grid+8,l.width)&&get(l.terrain+0x28,l.root)&&l.root&&
 get(l.terrain+0x60,l.shift)&&get(l.terrain+0xe0,l.units)&&
 get(base+0x491e100,l.unit)&&get(base+0x491e0e8,l.inv)&&
 get(base+0x491e0fc,l.sectorMetres)&&get(base+0x491e104,l.worldExtent);
}
struct Runtime {
 uintptr_t base=0;
 bool current(Layout&l){
   uintptr_t sys=0,sys2=0;int state=-1,state2=-1;
   bool ok=base&&(uintptr_t)GetModuleHandleW(L"WHGame.dll")==base&&system_read(base,sys,state)&&state==13&&
   layout_raw(base,l)&&at::geometry(l)&&system_read(base,sys2,state2)&&sys==sys2&&state2==13;
   if(ok)l.system=sys;
   return ok;
 }
 bool locate(const Layout& l,int x,int y,uintptr_t&p,Node&n){
   if(x<0||x>=64||y<0||y>=64)return false;
   return get(l.nodes+8ull*(64*x+y),p)&&p&&
     get(p+0xc0,n.base)&&get(p+0xc4,n.step)&&get(p+0xc8,n.samples)&&
     get(p+0xd0,n.size)&&get(p+0xd2,n.lod)&&get(p+0x8b,n.sectorShift);
 }
 bool copy(uintptr_t p,uint32_t*out,size_t count){return count==at::Words&&!(p&3)&&read(p,out,count*4);}
 bool camera(at::Camera&c){
  uintptr_t s=0,s2=0;int st=-1,st2=-1;float a[23]{},b[23]{};
  if(!system_read(base,s,st)||st!=13||!read(s+0x288,a,sizeof a)||!read(s+0x288,b,sizeof b)||
     memcmp(a,b,sizeof a)||!system_read(base,s2,st2)||s!=s2||st2!=13)return false;
  c.pos={a[3],a[7],a[11]};c.right={a[0],a[4],a[8]};c.forward={a[1],a[5],a[9]};c.up={a[2],a[6],a[10]};
  if(!std::isfinite(a[21])||a[21]<=.001f)return false;
  c.tanX=std::abs(double(a[20])/a[21]);c.tanY=std::abs(double(a[22])/a[21]);
  return at::camera_ok(c);
 }
};
static Runtime runtime;
static std::mutex guard;
static std::atomic<uint32_t> apiStatus{AT_NOT_READY};
static Layout verifiedLayout{};
static uint64_t verifiedAt=0;
static unsigned generation=0;
static bool ready(Layout&l){
 if(apiStatus.load()!=AT_OK)return false;
 if(GetTickCount64()-verifiedAt>5000||!runtime.current(l)||!same(l,verifiedLayout)){
  apiStatus.store(AT_NOT_READY);return false;
 }
 return true;
}
static const char* status_name(ATStatus s){
 switch(s){case AT_OK:return "OK";case AT_NOT_READY:return "NOT_READY";case AT_OUTSIDE:return "OUTSIDE";case AT_UNVERIFIED:return "UNVERIFIED";case AT_CHANGED:return "CHANGED";case AT_SEAM:return "SEAM";case AT_NO_HIT:return "NO_HIT";case AT_BELOW_SURFACE:return "BELOW_SURFACE";case AT_UNSUPPORTED:return "UNSUPPORTED_LOD";case AT_BUDGET:return "BUDGET";default:return "BAD_ARGUMENT";}
}
static ATStatus query_heights(const ATXY* points,uint32_t count,double*out){
 if(!points||!out||!count||count>AT_MAX_BATCH)return AT_BAD_ARGUMENT;
 std::array<ATXY,AT_MAX_BATCH> local{};
 std::copy_n(points,count,local.data());
 for(uint32_t i=0;i<count;++i){
  if(!std::isfinite(local[i].x)||!std::isfinite(local[i].y))return AT_BAD_ARGUMENT;
  if(!at::inside(local[i].x,local[i].y))return AT_OUTSIDE;
 }
 Layout l{};if(!ready(l))return AT_NOT_READY;
 at::Batch<Runtime> b(runtime,l);
 auto s=at::heights_at(b,local.data(),count,out);
 if(s==AT_CHANGED)apiStatus.store(AT_NOT_READY);
 return s;
}
static ATStatus query_height(double x,double y,double&out){
 ATXY p{x,y};return query_heights(&p,1,&out);
}
static ATStatus query_cursor(at::RayHit&hit,at::Camera&c,double radius,std::array<at::Vec,at::RingPoints>*ring,ATStatus&brushStatus,double*finishMs=nullptr){
 Layout l{};if(!ready(l))return AT_NOT_READY;
 if(!runtime.camera(c))return AT_NOT_READY;
 at::Batch<Runtime>b(runtime,l);at::RayHit local{};
 auto s=at::raycast(b,c.pos,c.forward,100,local);if(s!=AT_OK)return s;
 brushStatus=AT_OK;
 if(ring)brushStatus=at::brush(b,local.p,radius,*ring);
 auto finishStart=std::chrono::steady_clock::now();
 s=b.finish();
 if(finishMs)*finishMs=std::chrono::duration<double,std::milli>(std::chrono::steady_clock::now()-finishStart).count();
 if(s!=AT_OK){apiStatus.store(AT_NOT_READY);return s;}
 // Camera refers to the beginning of this short read-only batch; no engine object is retained.
 hit=local;return AT_OK;
}
extern "C" AT_API uint32_t AT_GetHeight(double x,double y,double*out_z){
 if(!out_z)return AT_BAD_ARGUMENT;
 try{std::lock_guard<std::mutex> g(guard);double z=0;auto s=query_height(x,y,z);if(s==AT_OK)*out_z=z;return s;}catch(...){return AT_NOT_READY;}
}
extern "C" AT_API uint32_t AT_GetCursor(ATPoint*out_point){
 if(!out_point)return AT_BAD_ARGUMENT;
 try{std::lock_guard<std::mutex>g(guard);at::RayHit h{};at::Camera c{};ATStatus dummy{};
 auto s=query_cursor(h,c,0,nullptr,dummy);if(s==AT_OK)*out_point={h.p.x,h.p.y,h.p.z,h.distance};return s;}catch(...){return AT_NOT_READY;}
}
extern "C" AT_API uint32_t AT_GetStatus(){try{std::lock_guard<std::mutex>g(guard);Layout l{};return ready(l)?AT_OK:AT_NOT_READY;}catch(...){return AT_NOT_READY;}}
extern "C" AT_API uint32_t AT_GetApiVersion(){return AT_API_VERSION;}
extern "C" AT_API uint32_t AT_GetHeights(const ATXY*points,uint32_t count,double*out_z){
 if(!points||!out_z||!count||count>AT_MAX_BATCH)return AT_BAD_ARGUMENT;
 try{std::lock_guard<std::mutex>g(guard);return query_heights(points,count,out_z);}catch(...){return AT_NOT_READY;}
}
static bool verify(FILE*f,Layout l){
 at::Batch<Runtime>b(runtime,l);
 constexpr int sectors[][2]={{0,0},{9,13},{16,23},{31,29},{37,41},{56,8},{60,60},{20,50}};
 for(auto&p:sectors)b.verify_sector(p[0],p[1]);
 auto status=b.finish();unsigned matches=b.unique();
 bool ok=status==AT_OK&&matches>=3;
 if(ok){verifiedLayout=l;verifiedAt=GetTickCount64();apiStatus.store(AT_OK);}
 else apiStatus.store(AT_NOT_READY);
 fprintf(f,"VERIFY anchors=%u/8 result=%s scanner=OFF generation=%u\n",matches,ok?"PASS":status_name(status==AT_OK?AT_UNVERIFIED:status),generation);fflush(f);
 return ok;
}
static void xy_tests(FILE*f){
 constexpr double pts[][2]={{2023.849,1864.196},{63.99,24.5},{64,24.5},{64.01,24.5},{64,64},{4095.9,4095.9},{4096,1},{-0.01,0}};
 for(auto&p:pts){double z=0;auto s=query_height(p[0],p[1],z);fprintf(f,"HEIGHT XY x=%.3f y=%.3f status=%s",p[0],p[1],status_name(s));if(s==AT_OK)fprintf(f," z=%.4f",z);fputc('\n',f);}
 fflush(f);
}
static bool camera_static_check(FILE*f,uintptr_t base){
 uintptr_t camera=0,state=0,running=0;char name[8]{};
 bool ok=match(base+0x393dd6,"488b0de37a5904488bfa488b01ff9030040000")&&rip(base,0x393dd6,3,7,0x492b8c0)&&
 match(base+0x5d7a40,"488d8188020000c3")&&match(base+0x8672d0,"8b81e02a0000c3")&&
 match(base+0x9b9d04,"4863c14883f80e730c488d0d2c426e03488b04c1c3")&&
 match(base+0x5393c8,"f30f59c1f30f114b54f30f59c2f30f1143500f28c7f30f59c1f30f108c2488000000f30f114b6cf30f59c2f30f59d1f30f114358")&&
 get(base+VSystem+0x430,camera)&&camera==base+0x5d7a40&&get(base+VSystem+196*8,state)&&state==base+0x8672d0&&
 get(base+0x409dfa8,running)&&running==base+0x40a1838&&read(running,name,8)&&!memcmp(name,"RUNNING",8);
 fprintf(f,"CAMERA / SYSTEM STATE static=%s (RUNNING=13)\n",ok?"PASS":"FAIL");return ok;
}
static bool chord(int key){return (GetAsyncKeyState(VK_CONTROL)&0x8000)&&(GetAsyncKeyState(VK_MENU)&0x8000)&&(GetAsyncKeyState(key)&0x8000);}
static DWORD WINAPI run(void*){
 HMODULE pin=nullptr;if(!GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS|GET_MODULE_HANDLE_EX_FLAG_PIN,reinterpret_cast<LPCWSTR>(self),&pin))return 0;
 wchar_t path[MAX_PATH];DWORD len=GetModuleFileNameW(self,path,MAX_PATH);if(!len||len>=MAX_PATH)return 0;
 auto slash=wcsrchr(path,L'\\');if(!slash)return 0;
 if(wcscpy_s(slash+1,MAX_PATH-(slash+1-path),L"ArchitectTerrain.log"))return 0;
 FILE*f=nullptr;if(_wfopen_s(&f,path,L"w")||!f)return 0;
 fprintf(f,"Architect Terrain 1.6.2 Alpha 8 | READ ONLY | SCANNER OFF | HEIGHT API v2\n");fflush(f);
 uintptr_t base=0;for(int i=0;i<120&&!base;++i){base=(uintptr_t)GetModuleHandleW(L"WHGame.dll");if(!base)Sleep(1000);}
 if(!base){fprintf(f,"STOP WHGame.dll missing\n");fclose(f);return 0;}
 bool ok=pe_check(f,base);
 for(auto&a:anchors){bool pass=match(base+a.rva,a.hex);fprintf(f,"ANCHOR %s %s\n",a.name,pass?"PASS":"FAIL");ok&=pass;}
 for(auto&a:required_extra){bool pass=match(base+a.rva,a.hex);fprintf(f,"ANCHOR %s %s\n",a.name,pass?"PASS":"FAIL");ok&=pass;}
 bool ripok=rip(base,0x3493ca1,3,7,0x54950a0)&&rip(base,0x3493cb2,1,5,0x44538c)&&rip(base,0x354122c,5,9,0x491e100)&&rip(base,0x4453ae,4,8,0x491e0e8)&&rip(base,0x445459,1,5,0x4a231c)&&rip(base,0x21dd29a,2,6,0x491e0fc);
 if(!ok||!ripok||!camera_static_check(f,base)){fprintf(f,"STOP unsupported binary\n");fclose(f);return 0;}
 {std::lock_guard<std::mutex> g(guard);runtime.base=base;}
 atbridge::Bridge bridge;bridge.init(f);
 Overlay overlay;bool overlayOk=overlay.init(self);fprintf(f,"OVERLAY init=%d (ULW_ALPHA; windowed/borderless only)\n",overlayOk);
 bool enabled=false,wasT=false,wasUp=false,wasDown=false,had=false;double radius=5;Layout prior{};
 uint64_t nextVerify=0,nextCursorLog=0;int previousState=-2;bool testsDone=false;
 uint64_t changed=0,seam=0,noHit=0,below=0,attempts=0,seamHits=0;
 double maxQueryMs=0,maxFinishMs=0;
 for(;;){
   if((uintptr_t)GetModuleHandleW(L"WHGame.dll")!=base){apiStatus.store(AT_NOT_READY);break;}
   overlay.pump();RECT rect{};HWND targetWindow=nullptr;bool focused=overlayOk&&overlay.target(rect,targetWindow);
   bool t=focused&&chord('T'),up=focused&&chord(VK_UP),down=focused&&chord(VK_DOWN);
   if(t&&!wasT){enabled=!enabled;fprintf(f,"PREVIEW enabled=%d\n",enabled);}
   if(up&&!wasUp){radius=std::min(30.,radius+1);fprintf(f,"RADIUS %.0f\n",radius);}
   if(down&&!wasDown){radius=std::max(1.,radius-1);fprintf(f,"RADIUS %.0f\n",radius);}
   wasT=t;wasUp=up;wasDown=down;
   try{
    OverlayFrame frame{};bool present=false;
    {
    std::lock_guard<std::mutex>g(guard);
    uintptr_t sys=0;int state=-1;if(!system_read(base,sys,state))state=-1;
    if(state!=previousState){fprintf(f,"SYSTEM STATE %d -> %d\n",previousState,state);previousState=state;}
    Layout l{};bool good=runtime.current(l);
    if(!good){
      if(had){fprintf(f,"GENERATION closed; height API invalidated\n");had=false;++generation;}
      apiStatus.store(AT_NOT_READY);testsDone=false;nextVerify=0;
    }else{
      if(!had||!same(l,prior)){
        ++generation;apiStatus.store(AT_NOT_READY);prior=l;had=true;nextVerify=0;testsDone=false;
        fprintf(f,"GENERATION %u opened terrain=%p grid=%p nodes=%p world=%d unit=%g\n",generation,(void*)l.terrain,(void*)l.grid,(void*)l.nodes,l.worldExtent,l.unit);
      }
      uint64_t now=GetTickCount64();
      if(now>=nextVerify){bool pass=verify(f,l);nextVerify=now+(pass?3000:1000);if(pass&&!testsDone){xy_tests(f);testsDone=true;}}
    }
    if(enabled&&focused&&good){
      at::RayHit hit{};at::Camera cam{};std::array<at::Vec,at::RingPoints>ring{};ATStatus bs=AT_NOT_READY;
      double finishMs=0;auto begin=std::chrono::steady_clock::now();
      auto s=query_cursor(hit,cam,radius,&ring,bs,&finishMs);
      double queryMs=std::chrono::duration<double,std::milli>(std::chrono::steady_clock::now()-begin).count();
      ++attempts;
      if(s==AT_OK&&hit.seamTransition)++seamHits;
      if(s==AT_CHANGED||bs==AT_CHANGED)++changed;
      if(s==AT_SEAM||bs==AT_SEAM)++seam;
      if(s==AT_NO_HIT)++noHit;
      if(s==AT_BELOW_SURFACE)++below;
      maxQueryMs=std::max(maxQueryMs,queryMs);maxFinishMs=std::max(maxFinishMs,finishMs);
      if(s==AT_OK){
       double aspect=double(rect.right-rect.left)/double(rect.bottom-rect.top);
       bool projection=std::abs((cam.tanX/cam.tanY)/aspect-1)<.15;
       frame.hit=bs==AT_OK&&projection;
       if(frame.hit)for(unsigned i=0;i<at::RingPoints;i++)frame.visible[i]=at::project(cam,ring[i],frame.points[i]);
       swprintf_s(frame.label,sizeof(frame.label)/sizeof(frame.label[0]),L"TERRAIN PREVIEW | X %.2f Y %.2f Z %.2f | R %.0f m | %ls",hit.p.x,hit.p.y,hit.p.z,radius,!projection?L"PROJECTION MISMATCH":bs==AT_OK?L"READ ONLY":L"BRUSH UNAVAILABLE");
      }else swprintf_s(frame.label,sizeof(frame.label)/sizeof(frame.label[0]),L"TERRAIN PREVIEW | %hs | R %.0f m | CTRL ALT T",status_name(s),radius);
      present=true;
      if(GetTickCount64()>=nextCursorLog){
        fprintf(f,"CURSOR status=%s brush=%s radius=%.0f cam=%.3f,%.3f,%.3f dir=%.4f,%.4f,%.4f",status_name(s),status_name(bs),radius,cam.pos.x,cam.pos.y,cam.pos.z,cam.forward.x,cam.forward.y,cam.forward.z);
        if(s==AT_OK)fprintf(f," hit=%.3f,%.3f,%.3f distance=%.3f projected=%d seam_transition=%d",hit.p.x,hit.p.y,hit.p.z,hit.distance,frame.hit,hit.seamTransition);
        fprintf(f," query_ms=%.3f finish_ms=%.3f\n",queryMs,finishMs);
        fprintf(f,"PREVIEW METRICS attempts=%llu changed=%llu seam=%llu seam_hits=%llu no_hit=%llu below=%llu max_query_ms=%.3f max_finish_ms=%.3f\n",(unsigned long long)attempts,(unsigned long long)changed,(unsigned long long)seam,(unsigned long long)seamHits,(unsigned long long)noHit,(unsigned long long)below,maxQueryMs,maxFinishMs);
        fflush(f);nextCursorLog=GetTickCount64()+1000;
      }
    }
    } // release guard before any window manager / compositor calls
    if(present&&apiStatus.load()==AT_OK)overlay.show(targetWindow,rect,frame,f);
    else overlay.hide();
   }catch(...){apiStatus.store(AT_NOT_READY);overlay.hide();fprintf(f,"READ ERROR exception; fail closed\n");fflush(f);Sleep(100);}
   bridge.poll(f);
   fflush(f);Sleep(enabled?65:150);
 }
 overlay.hide();fclose(f);return 0;
}
BOOL WINAPI DllMain(HINSTANCE h,DWORD reason,LPVOID){
 if(reason==DLL_PROCESS_ATTACH){self=h;DisableThreadLibraryCalls(h);HANDLE t=CreateThread(nullptr,0,run,nullptr,0,nullptr);if(t)CloseHandle(t);}
 return TRUE;
}
