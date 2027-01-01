// Portable adapter test of the actual Windows hook implementation.
// These functions model the OS/engine boundary only, not KCD2.
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <vector>
#include <array>
#include <algorithm>
#include <cmath>
#define CHECK(x) do{if(!(x)){std::fprintf(stderr,"FAIL line %d: %s\n",__LINE__,#x);std::abort();}}while(0)
#ifndef _MSC_VER
#define __declspec(x)
#endif
using HWND=void*;using DWORD=uint32_t;
constexpr int VK_CONTROL=17,VK_MENU=18,VK_SHIFT=16,VK_LBUTTON=1,VK_RBUTTON=2,VK_RIGHT=39,VK_LEFT=37,VK_UP=38,VK_DOWN=40;
constexpr int PAGE_READWRITE=4;
static uint64_t clockMs=1000;
static uintptr_t retSite=0;
#define AT_RETURN_ADDRESS() reinterpret_cast<void*>(retSite)
static HWND fg=reinterpret_cast<HWND>(0x1234);
static bool tpv=false,failProtect=false;
static DWORD tid=77;
static std::array<bool,256> keys{};
static uint64_t GetTickCount64(){return clockMs;}
static HWND GetForegroundWindow(){return fg;}
static void* GetModuleHandleW(const wchar_t*){return tpv?fg:nullptr;}
static DWORD GetCurrentThreadId(){return tid;}
static short GetAsyncKeyState(int k){return keys[k]?short(0x8000):0;}
static bool VirtualProtect(void*,size_t,DWORD,DWORD*o){*o=4;return !failProtect;}
static void* InterlockedCompareExchangePointer(void* volatile* p,void*a,void*b){void*old=*p;if(old==b)*p=a;return old;}
static constexpr uintptr_t VSystem=0x3dc1888;
static std::vector<uint8_t> image(0x4930000);
alignas(16) static std::array<uint8_t,0x4000> sys{};
alignas(16) static std::array<uint8_t,0x200> env{},input{},ev{};
static uintptr_t B=reinterpret_cast<uintptr_t>(image.data()),S=reinterpret_cast<uintptr_t>(sys.data()),I=reinterpret_cast<uintptr_t>(input.data());
static int engineState=13;
static bool range(uintptr_t p,size_t n,uintptr_t a,size_t z){return p>=a&&p-a<=z&&n<=z-(p-a);}
static bool read(uintptr_t p,void*out,size_t n){
 if(!range(p,n,B,image.size())&&!range(p,n,S,sys.size())&&!range(p,n,I,input.size())&&
 !range(p,n,reinterpret_cast<uintptr_t>(env.data()),env.size())&&!range(p,n,reinterpret_cast<uintptr_t>(ev.data()),ev.size()))return false;
 std::memcpy(out,reinterpret_cast<void*>(p),n);return true;
}
template<class T> static bool get(uintptr_t p,T&v){return read(p,&v,sizeof v);}
template<class T> static void poke(uintptr_t p,T v){std::memcpy(reinterpret_cast<void*>(p),&v,sizeof v);}
static bool match(uintptr_t p,const char*hex){
 for(size_t i=0;hex[i*2];++i){unsigned x=0;std::sscanf(hex+i*2,"%2x",&x);uint8_t b=0;if(!get(p+i,b)||b!=x)return false;}return true;
}
static void code(uintptr_t p,const char*hex){for(size_t i=0;hex[2*i];i++){unsigned x=0;std::sscanf(hex+2*i,"%2x",&x);poke<uint8_t>(p+i,uint8_t(x));}}
static bool system_read(uintptr_t b,uintptr_t&s,int&st){s=S;st=engineState;return b==B;}
static bool writable(uintptr_t p,size_t n){return range(p,n,S,sys.size());}
#include "flight_win.hpp"
static unsigned clears=0,recalcs=0,forwarded=0,touched=0,setters=0;
static void* native_set(void* s,const void* source){CHECK(s==sys.data());std::memcpy(sys.data()+0x288,source,29*sizeof(float));++setters;return sys.data()+0x288;}
static void native_clear(void* p){CHECK(p==input.data());++clears;}
static void native_recalc(void* p){CHECK(p==sys.data()+0x288);++recalcs;}
static void native_post(void*,const void*,bool){++forwarded;}
static void native_touch(void*,const void*,bool){++touched;}
static void event(uint32_t id,uint32_t state,float value,bool force=false){
 auto p=reinterpret_cast<uintptr_t>(ev.data());poke(p+0x10,id);poke(p+4,state);poke(p+0x18,value);
 freecam::post_event(input.data(),ev.data(),force);
}
int main(){
 using namespace freecam;
 // install refusal and rollback paths; static signatures independently tested on real DLL.
 for(auto&a:anchors)code(B+a.rva,a.hex);
 poke(B+CameraSlot,B+0x7f76a0);poke(B+PostSlot,B+0x862b78);poke(B+TouchSlot,B+0x38374f4);
 poke(B+VSystem+0x2d8,B+0x5a1490);poke(B+VInput+37*8,B+0x860b28);poke(B+VInput+38*8,B+0x860de0);
 poke(B+0x492b9a8,tid);poke(S+0x20,reinterpret_cast<uintptr_t>(env.data()));poke(reinterpret_cast<uintptr_t>(env.data())+0x40,I);
 poke(I,B+VInput);
 uint8_t first=0;CHECK(get(B+anchors[0].rva,first));poke<uint8_t>(B+anchors[0].rva,0);CHECK(!install(stdout,B));poke(B+anchors[0].rva,first);
 failProtect=true;CHECK(!install(stdout,B));failProtect=false;
 CHECK(install(stdout,B));
 originalSetter=native_set;originalPost=native_post;originalTouch=native_touch;clearDigital=native_clear;clearAnalog=native_clear;recalc=native_recalc;
 float source[29]{};at::Camera natural{{2000,1800,100},{1,0,0},{0,1,0},{0,0,1},1.2,.8};
 auto init=flight::matrix(natural);std::copy(init.begin(),init.end(),source);
 source[12]=1.1f;source[20]=-.12f;source[21]=.1f;source[22]=.08f;source[24]=1.;source[27]=500.;
 retSite=B+0x7f7518;
 CHECK(!start(fg));set_camera(sys.data(),source);CHECK(!active&&recalcs==0);
 tpv=true;CHECK(!start(fg));tpv=false;
 CHECK(start(fg));++clockMs;set_camera(sys.data(),source);CHECK(active&&clears==2&&recalcs==1);
 pulse(fg);CHECK(gate(input.data()));event(0x11,1,1,true);event(0x110,1,1);event(0x20,1,1);
 CHECK(blocked==3&&forwarded==0);
 event(0x2001,1,1);CHECK(forwarded==1);
 touch_event(input.data(),ev.data(),false);CHECK(touches==1&&touched==0);
 event(0x100,1,1);CHECK(leftButton);event(0x100,2,0);CHECK(!leftButton);
 keys[VK_RBUTTON]=true;clockMs+=20;set_camera(sys.data(),source);
 event(0x10a,8,50);event(0x10b,8,-20);event(0x108,1,1);
 keys['W']=true;clockMs+=40;set_camera(sys.data(),source);keys['W']=false;
 auto s=status();CHECK(s.active&&s.speed==3&&s.expected.pos.y>1800&&s.expected.forward.x>0);
 CHECK(s.natural.pos.y==1800&&source[7]==1800); // source camera never written
 float actual[29];std::memcpy(actual,sys.data()+0x288,sizeof actual);at::Camera rendered{};
 CHECK(flight::parse_camera(actual,rendered)&&flight::same_pose(rendered,s.expected));
 keys[VK_RBUTTON]=false;clockMs+=20;set_camera(sys.data(),source);panel=true;event(0x10a,8,100);event(0x108,1,1);clockMs+=20;set_camera(sys.data(),source);auto p=status();CHECK(p.pointer.x>s.pointer.x&&flight::same_pose(s.expected,p.expected)&&brushDelta==1);
 // focus loss: native messages go through instantly, then next camera callback clears input.
 fg=nullptr;CHECK(!gate(input.data()));event(0x20,1,1);CHECK(forwarded==2);
 set_camera(sys.data(),source);CHECK(!active&&clears==4);stop();
 // No stolen input on stale callback and no stale session after focus regain.
 fg=reinterpret_cast<HWND>(0x1234);clockMs+=50;set_camera(sys.data(),source);
 CHECK(start(fg,true));set_camera(sys.data(),source);CHECK(active&&clears==6&&flight::same_pose(status().expected,p.expected));
 clockMs+=600;CHECK(!gate(input.data()));event(0x20,1,1);CHECK(forwarded==3);
 stop();set_camera(sys.data(),source);CHECK(!active&&clears==8);
 // Foreign return site and thread do not touch camera; unsupported state refuses.
 CHECK(start(fg));retSite=B+0x777777;set_camera(sys.data(),source);CHECK(!active);
 retSite=B+0x7f7518;tid=99;set_camera(sys.data(),source);CHECK(!active);tid=77;
 engineState=12;set_camera(sys.data(),source);CHECK(!active);engineState=13;
 stop();set_camera(sys.data(),source);
 CHECK(setters>=10&&recalcs>=4);
 CHECK(start(fg));poke(B+CameraSlot,B+0x7f76a0);pulse(fg);CHECK(!requested&&!active);
 std::puts("PASS actual hook glue against fake engine: anchor refusal, atomic install, setter identity, no source writes, ordinary and forced input suppression, focus/lease release, palette, unsupported state");
}
