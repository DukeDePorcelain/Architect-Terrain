#pragma once
#include "flight_core.hpp"
#include <atomic>
#include <mutex>
// Exact build only. CViewSystem's active-view setter (not a guessed renderer
// offset) is the camera boundary. No player transform, physics or save writes.
namespace freecam {
constexpr uintptr_t VInput=0x4077eb8;
constexpr uintptr_t CameraSlot=VSystem+0x428;
constexpr uintptr_t PostSlot=VInput+13*8,TouchSlot=VInput+14*8;
using Setter=void*(*)(void*,const void*);
using Post=void(*)(void*,const void*,bool);
using Clear=void(*)(void*);
using Recalc=void(*)(void*);
struct Anchor{uint32_t rva;const char* hex;};
static constexpr Anchor anchors[]={
 {0x7f76a0,"4881c188020000e934fac2ff"},
 {0x7f7508,"498b4e18488bd6488b01ff9028040000"},
 {0x7f6eb6,"488db7e8000000488bcf488bd6e8e4070000"},
 {0x669fc3,"f30f104d38f30f5d0d083ea303488b8e38050000e804ce1800"},
 {0x537e04,"488bc4555356574154415541564157488d68984881ec28010000f30f1009488bd9"},
 {0x669ff3,"488b3d0e182c04488b4e48488b07c745c000000000488b5840488b01ff90300400004c8d45c0488bcf488bd0ffd3"},
 {0x538ff2,"8983e8020000f30f1183ec020000f30f118bf0020000"},
 {0x5e9ae0,"488bc4534881ec20010000f30f104130488bd9f30f590595f6aa03"},
 {0x5a1490,"488b4120488b4040c3"},
 {0xda66bc,"488d05f5172d0349c7868001000000000000498906"},
 {0xda6670,"48895f40b001488b"},
 {0x862b78,"48895c2408574883ec30488bda488bf94584c0750d443881d80000000f8424010000"},
 {0x38374f4,"48895c2408574883ec30488bda488bf94584c07509443881d80000007451"},
 {0x860b28,"4881ec58010000488b058ac409044833c44889842440010000e852000000"},
 {0x860de0,"48895c2418488974242055574156488bec4883ec50488b"},
 {0x862760,"48895c2408574883ec50488bf966c74424480000488b898000000048"},
 {0x8627c4,"48895c2440488b01ff506848"},
 {0x13d6fbf,"41b80a010000c744242002000000488bcbe843180000"},
 {0x13d6ff2,"41b80b010000c744242002000000488bcbe810180000"}
};
static uintptr_t base=0;
static Setter originalSetter=nullptr;
static Clear clearDigital=nullptr,clearAnalog=nullptr;static Recalc recalc=nullptr;
static Post originalPost=nullptr,originalTouch=nullptr;
static std::atomic<bool> installed{false},requested{false},active{false},panel{false},cameraLook{false},resumePose{false},typing{false};
static std::atomic<uintptr_t> window{0},capturedInput{0};
static std::atomic<uint64_t> heartbeat{0},lastApplied{0},lastSetter{0},blocked{0},touches{0},generation{0};
static std::atomic<uintptr_t> lastSite{0};
static std::atomic<uint64_t> cameraSamples{0},cameraSpan{0},cameraMax{0};
static std::atomic<int> mx{0},my{0},speedDelta{0},brushDelta{0},strengthDelta{0},clientW{1280},clientH{720};
static std::atomic<bool> leftButton{false};
static std::mutex poseGuard;
static flight::Pose pose{};
static flight::PanelPoint pointer{};
static at::Camera expectedCamera{},playerCamera{};
static uint64_t previousFrame=0;
static uintptr_t ownerInput=0,ownerSystem=0;
static uint64_t ownerGeneration=0; // main-thread only
static bool engaged=false;
static uintptr_t savedSystem=0;
static bool wasLooking=false;
static bool key(int v){return (GetAsyncKeyState(v)&0x8000)!=0;}
static bool main_thread(){DWORD tid=0;return base&&get(base+0x492b9a8,tid)&&tid==GetCurrentThreadId();}
static void post_event(void*,const void*,bool);
static void touch_event(void*,const void*,bool);
static bool live_input(uintptr_t system,uintptr_t& input){
 uintptr_t env=0,vt=0,slot=0,clear=0,analog=0,post=0,touch=0;
 return get(system+0x20,env)&&env&&get(env+0x40,input)&&input&&get(input,vt)&&vt==base+VInput&&
  get(base+VSystem+0x2d8,slot)&&slot==base+0x5a1490&&
  get(vt+37*8,clear)&&clear==base+0x860b28&&get(vt+38*8,analog)&&analog==base+0x860de0&&
  get(base+PostSlot,post)&&post==reinterpret_cast<uintptr_t>(&post_event)&&
  get(base+TouchSlot,touch)&&touch==reinterpret_cast<uintptr_t>(&touch_event);
}
static bool lease(){
 const auto w=window.load();const auto h=heartbeat.load(),now=GetTickCount64();
 return requested.load()&&w&&reinterpret_cast<uintptr_t>(GetForegroundWindow())==w&&now>=h&&now-h<4500;
}
static bool gate(void* input){
 const auto n=GetTickCount64(),a=lastApplied.load();
 return active.load()&&reinterpret_cast<uintptr_t>(input)==capturedInput.load()&&lease()&&a&&n>=a&&n-a<500;
}
static void add_bounded(std::atomic<int>& a,int d,int cap){
 int old=a.load(std::memory_order_relaxed);
 do{const int v=std::clamp(old+d,-cap,cap);
 if(a.compare_exchange_weak(old,v,std::memory_order_relaxed))break;}while(true);
}
static void post_event(void* input,const void* event,bool force){
 if(gate(input)&&event){
  uint32_t id=0,state=0;float value=0;auto p=reinterpret_cast<uintptr_t>(event);
  if(get(p+0x10,id)&&flight::ordinary_event(id)){
   ++blocked;
   if(id==0x100&&get(p+4,state)){if(state&1u)leftButton=true;else if(state&2u)leftButton=false;}
   if((id==0x10a||id==0x10b)&&get(p+0x18,value)&&std::isfinite(value)&&std::abs(value)<10000){
    add_bounded(id==0x10a?mx:my,int(std::lround(std::clamp(value,-800.f,800.f)*64)),51200);
   }else if((id==0x108||id==0x109)&&get(p+4,state)&&flight::pressed(state)){
    add_bounded(key(VK_RBUTTON)?speedDelta:key(VK_SHIFT)?strengthDelta:brushDelta,id==0x108?1:-1,6);
   }
   return;
  }
 }
 originalPost(input,event,force);
}
static void touch_event(void* input,const void* event,bool force){
 if(gate(input)){++touches;return;}
 originalTouch(input,event,force);
}
static void clear_keys(uintptr_t input){
 clearDigital(reinterpret_cast<void*>(input));
 clearAnalog(reinterpret_cast<void*>(input));
}
static void deactivate(uintptr_t system){
 active=false;capturedInput=0;leftButton=false;mx=0;my=0;speedDelta=0;lastApplied=0;cameraLook=false;wasLooking=false;
 if(engaged){
  uintptr_t input=0;
  if(system==ownerSystem&&live_input(system,input)&&input==ownerInput)clear_keys(input);
 }
 engaged=false;ownerInput=ownerSystem=0;ownerGeneration=0;previousFrame=0;
}
static __declspec(noinline) void* set_camera(void* system,const void* source){
 const auto site=reinterpret_cast<uintptr_t>(AT_RETURN_ADDRESS());
 void* result=originalSetter(system,source);
 if(site!=base+0x7f7518||!main_thread())return result;
 lastSite=site-base;const auto sampleNow=GetTickCount64(),sampleBefore=lastSetter.exchange(sampleNow);
 if(sampleBefore&&sampleNow>sampleBefore&&sampleNow-sampleBefore<=2000){auto gap=sampleNow-sampleBefore;++cameraSamples;cameraSpan+=gap;
  auto largest=cameraMax.load();while(gap>largest&&!cameraMax.compare_exchange_weak(largest,gap)){}
 }
 uintptr_t sys=0,input=0;int state=-1;
 if(!system_read(base,sys,state)||sys!=reinterpret_cast<uintptr_t>(system))return result;
 if(!lease()||state!=13||!live_input(sys,input)||!writable(sys+0x288,0x300)){
  if(engaged)deactivate(sys);
  return result;
 }
 std::unique_lock<std::mutex> lock(poseGuard,std::try_to_lock);
 if(!lock)return result;
 float raw[29]{};at::Camera natural{};
 if(!read(sys+0x288,raw,sizeof raw)||!flight::parse_camera(raw,natural)||!flight::lens_ok(raw)){
  deactivate(sys);requested=false;return result;
 }
 // Native lens remains unchanged and native frustum is rebuilt after the
 // 3x4 world transform. CView (+e8) itself and Henry are never modified.
 const auto session=generation.load();
 if(!engaged||ownerInput!=input||ownerSystem!=sys||ownerGeneration!=session){
  deactivate(sys);
  const bool resume=resumePose.exchange(false)&&savedSystem==sys&&at::dot(pose.origin-natural.pos,pose.origin-natural.pos)<4.;
  if(!resume){if(!pose.begin(natural)){requested=false;return result;}pointer={};}
  savedSystem=sys;clear_keys(input);ownerInput=input;ownerSystem=sys;ownerGeneration=session;engaged=true;
 }
 const uint64_t now=GetTickCount64();
 const double dt=previousFrame&&now>=previousFrame?double(now-previousFrame)/1000:0.;
 previousFrame=now;playerCamera=natural;
 double dx=mx.exchange(0)/64.,dy=my.exchange(0)/64.;
 const bool look=key(VK_RBUTTON);cameraLook=look;
 if(look!=wasLooking){dx=dy=0;wasLooking=look;}
 pose.change_speed(speedDelta.exchange(0));
 if(!look)pointer.move(dx,dy,clientW.load(),clientH.load());
 const bool modifier=key(VK_CONTROL)||key(VK_MENU)||typing.load();
 flight::Keys keys{!modifier&&key('W'),!modifier&&key('S'),!modifier&&key('A'),!modifier&&key('D'),!modifier&&key('E'),!modifier&&key('Q'),key(VK_SHIFT),leftButton.load()||key(VK_LBUTTON)};
 pose.step(keys,look?dx:0,look?dy:0,dt);
 expectedCamera=pose.camera(natural.tanX,natural.tanY);
 if(!at::camera_ok(expectedCamera)){deactivate(sys);requested=false;return result;}
 if(!lease()||generation.load()!=session){deactivate(sys);return result;}
 auto matrix=flight::matrix(expectedCamera);
 memcpy(reinterpret_cast<void*>(sys+0x288),matrix.data(),sizeof matrix);
 recalc(reinterpret_cast<void*>(sys+0x288));
 lastApplied=now;capturedInput=input;active=true;
 return result;
}
// Vtable slots only, compare-exchange + restore original page protection.
// An install conflict leaves the legacy editor usable and no capture armed.
static bool replace(uintptr_t address,uintptr_t before,uintptr_t after){
 auto slot=reinterpret_cast<void* volatile*>(address);DWORD old=0,ignored=0;
 if(!VirtualProtect(const_cast<void**>(slot),sizeof(void*),PAGE_READWRITE,&old))return false;
 auto prev=InterlockedCompareExchangePointer(slot,reinterpret_cast<void*>(after),reinterpret_cast<void*>(before));
 if(!VirtualProtect(const_cast<void**>(slot),sizeof(void*),old,&ignored)){
  if(prev==reinterpret_cast<void*>(before))InterlockedCompareExchangePointer(slot,reinterpret_cast<void*>(before),reinterpret_cast<void*>(after));
  VirtualProtect(const_cast<void**>(slot),sizeof(void*),old,&ignored);return false;
 }
 return prev==reinterpret_cast<void*>(before);
}
static bool install(FILE*f,uintptr_t b){
 for(auto&a:anchors)if(!match(b+a.rva,a.hex)){fprintf(f,"FLIGHT refused anchor=%x\n",a.rva);return false;}
 struct Slot{uintptr_t at,from,to;};
 const Slot slots[]={{CameraSlot,0x7f76a0,reinterpret_cast<uintptr_t>(&set_camera)},
  {PostSlot,0x862b78,reinterpret_cast<uintptr_t>(&post_event)},
  {TouchSlot,0x38374f4,reinterpret_cast<uintptr_t>(&touch_event)}};
 uintptr_t v=0;
 for(auto&s:slots)if(!get(b+s.at,v)||v!=b+s.from){fprintf(f,"FLIGHT refused occupied slot=%llx\n",(unsigned long long)s.at);return false;}
 const uintptr_t abi[][2]={{VSystem+0x2d8,0x5a1490},{VInput+37*8,0x860b28},{VInput+38*8,0x860de0}};
 for(auto& pair:abi)
  if(!get(b+pair[0],v)||v!=b+pair[1]){fprintf(f,"FLIGHT refused input ABI\n");return false;}
 base=b;originalSetter=reinterpret_cast<Setter>(b+0x7f76a0);
 clearDigital=reinterpret_cast<Clear>(b+0x860b28);clearAnalog=reinterpret_cast<Clear>(b+0x860de0);recalc=reinterpret_cast<Recalc>(b+0x537e04);
 originalPost=reinterpret_cast<Post>(b+0x862b78);originalTouch=reinterpret_cast<Post>(b+0x38374f4);
 unsigned n=0;
 for(auto&s:slots){if(!replace(b+s.at,b+s.from,s.to))break;++n;}
 if(n!=3){
  while(n){--n;auto&s=slots[n];replace(b+s.at,s.to,b+s.from);}
  fprintf(f,"FLIGHT refused hook install\n");return false;
 }
 installed=true;fprintf(f,"FLIGHT anchors PASS; native setter and input event slots installed (inactive)\n");return true;
}
static bool start(HWND target,bool resume=false){
 auto n=GetTickCount64(),last=lastSetter.load();
 if(!installed||!target||!last||n<last||n-last>1000||GetModuleHandleW(L"KCD2_TPVCamera.asi"))return false;
 mx=0;my=0;speedDelta=0;brushDelta=0;strengthDelta=0;leftButton=false;panel=false;resumePose=resume;window=reinterpret_cast<uintptr_t>(target);heartbeat=n;++generation;requested=true;return true;
}
static void stop(){typing=false;requested=false;active=false;panel=false;cameraLook=false;leftButton=false;mx=0;my=0;speedDelta=0;brushDelta=0;strengthDelta=0;}
static void pulse(HWND target){
 if(!requested)return;
 uintptr_t cam=0,post=0,touch=0;
 if(reinterpret_cast<uintptr_t>(target)!=window.load()||
    !get(base+CameraSlot,cam)||cam!=reinterpret_cast<uintptr_t>(&set_camera)||
    !get(base+PostSlot,post)||post!=reinterpret_cast<uintptr_t>(&post_event)||
    !get(base+TouchSlot,touch)||touch!=reinterpret_cast<uintptr_t>(&touch_event))stop();
 else heartbeat=GetTickCount64();
}
struct Status{bool requested=false,active=false,panel=false;int speed=2;flight::PanelPoint pointer{};at::Camera natural{},expected{};};
static Status status(){
 Status s{};s.requested=requested.load();s.active=active.load()&&lease()&&GetTickCount64()-lastApplied.load()<500;
 s.panel=panel.load();std::lock_guard<std::mutex> l(poseGuard);s.speed=pose.speed;s.pointer=pointer;s.natural=playerCamera;s.expected=expectedCamera;return s;
}
}
