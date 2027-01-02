#include "height_core.hpp"
#include <atomic>
#include <map>
#include <string>
#include <memory>
#include <cstring>
#include <utility>
#include <cstdio>
#include <cstdlib>
#define CHECK(v) do{if(!(v)){std::fprintf(stderr,"FAIL line %d: %s\n",__LINE__,#v);std::abort();}}while(0)
using LONG=int;
static uint64_t clockNow=100;
static uintptr_t VSystem=0x3dc1888;
static constexpr uintptr_t b=0x180000000ull;
static std::map<uintptr_t,uintptr_t> words;
struct FakeVar{uintptr_t vt=b+0x3a7e638;unsigned char pad[0x40]{};int val=0;};
static_assert(offsetof(FakeVar,val)==0x48);
static std::map<std::string,std::unique_ptr<FakeVar>> variables;
static bool badAnchor=false;
static bool match(uintptr_t,const char*){return !badAnchor;}
static bool writable(uintptr_t p,size_t n){for(auto& it:variables)if(p==uintptr_t(&it.second->val)&&n==4)return true;return false;}
template<class T>static bool get(uintptr_t p,T&v){
 auto w=words.find(p);if(w!=words.end()){v=static_cast<T>(w->second);return true;}
 for(auto& it:variables){auto q=uintptr_t(it.second.get());if(p==q){v=static_cast<T>(it.second->vt);return true;}if(p==q+0x48){v=static_cast<T>(it.second->val);return true;}}
 return false;
}
static uint64_t GetTickCount64(){return clockNow;}
static LONG InterlockedExchange(volatile LONG*p,LONG v){LONG old=*p;*p=v;return old;}
static bool system_read(uintptr_t,uintptr_t&sys,int&state){sys=0x1000;state=13;return true;}
namespace freecam {
static std::atomic<bool> active{true};
static std::atomic<uint64_t> lastApplied{100};
static bool lease(){return active;}
}
#include "construction_win.hpp"
static uintptr_t find_mock(uintptr_t,const char*n){auto it=variables.find(n);return it==variables.end()?0:uintptr_t(it->second.get());}
static uintptr_t reg_mock(uintptr_t,const char*n,int v,int,const char*,void*){auto p=std::make_unique<FakeVar>();p->val=v;auto q=uintptr_t(p.get());CHECK(variables.emplace(n,std::move(p)).second);return q;}
static int& val(construction::Field f){return variables.at(construction::names[f])->val;}
static void tick(uint64_t ms){clockNow=ms;freecam::lastApplied=ms;construction_bridge::main_tick();}
int main(){
 using namespace construction;
 using namespace construction_bridge;
 words[0x1020]=0x2000;words[0x20a8]=0x3000;words[0x3000]=b+0x3dce830;
 for(auto p:std::array<std::pair<uintptr_t,uintptr_t>,5>{{{VSystem+79*8,0x9ae640},{0x3dce830+3*8,0xb9baa4},{0x3dce830+23*8,0x9df788},{0x3a7e638+2*8,0x1a723b0},{0x3a7e638+3*8,0x1a73610}}})words[b+p.first]=b+p.second;
 init(b);CHECK(status().supported);find_fn=find_mock;register_fn=reg_mock;
 CHECK(begin(100));Target t{};t.valid=true;t.x=251000;t.action=3;update(t,100);tick(100);
 CHECK(variables.size()==Count&&val(Active)==1&&val(Session)==1&&val(X)==251000&&val(ActionId)==3);
 val(Ready)=1;val(Ack)=0;tick(150);CHECK(status().ready);CHECK(status().protocol==0&&!command(GroupCopy,0,t,151));
 CHECK(command(Place,0,t,152));Target t2=t;t2.x=270000;update(t2,170);tick(200);
 CHECK(val(Seq)==1&&val(Op)==Place&&val(X)==251000&&val(ActionId)==3);
 val(Ack)=1;val(Result)=1;val(Reason)=0;val(Receipt)=73;val(PreviewState)=2;val(AimUid)=4;val(PreviewReason)=5;val(PreviewBuildSerial)=12;val(PreviewCpuMs)=17;tick(250);CHECK(!status().busy&&status().result==1&&val(X)==270000&&status().completed.receipt==73&&status().preview==2&&status().aimUid==4&&status().previewReason==5&&status().previewBuildSerial==12&&status().previewCpuMs==17);
 freecam::active=false;tick(300);CHECK(val(Active)==0&&!wanted());
 freecam::active=true;CHECK(begin(350));update(t,350);tick(350);CHECK(val(Session)==2&&val(Active)==1);
 val(Ready)=2;val(Ack)=0;val(Protocol)=SceneProtocol;tick(400);CHECK(status().ready&&status().protocol==SceneProtocol);
 CHECK(command(GroupCopy,0,t,401));update(t,450);tick(450);CHECK(val(Op)==GroupCopy);val(Ack)=1;val(Result)=1;update(t,500);tick(500);CHECK(!status().busy);
 CHECK(command(Delete,0,t,501));update(t,550);tick(550); // still pending
 update(t,810);tick(810);CHECK(status().busy);update(t,2800);tick(2800);CHECK(val(Active)==0&&status().fault);
 stop();CHECK(begin(2850));update(t,2850);tick(2850);CHECK(val(Session)==3);
 // foreign lifetime/vtable mismatch must not invoke/write through it
 variables.at(names[X])->vt=123;tick(2900);CHECK(status().fault&&!status().supported);
 std::puts("PASS: actual CVar bridge with fake console, registration, ACK, frozen target, capture expiry, timeout, vtable refusal");
}
