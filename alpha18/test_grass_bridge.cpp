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

#include "grass_core.hpp"
struct Layout{uintptr_t terrain=0;};
static Layout layout{1};
static bool same(const Layout&a,const Layout&b){return a.terrain==b.terrain;}
struct Runtime{uintptr_t base=0;bool current(Layout&l){l=layout;return l.terrain!=0;}};
namespace merged_sync {
static std::atomic<bool> maskSupported{true};
static std::atomic<unsigned> worldSerial{0},maskRefused{0};
static std::vector<grass::Wire> active;
static unsigned commits=0;
static bool set_masks(Layout,const std::vector<grass::Wire>&r){active=r;++commits;return true;}
}
#include "grass_bridge_win.hpp"
static int& gv(int f){return variables.at(grass_bridge::names[f])->val;}
static int serial=0;
static void gtick(uint64_t ms){clockNow=ms*3;grass_bridge::main_tick();}
static void submit(int epoch,int rev,int count,int offset,const std::vector<grass::Wire>&rows,uint64_t t){
 using namespace grass_bridge;
 gv(ReqEpoch)=epoch;gv(Revision)=rev;gv(Total)=count;gv(Offset)=offset;
 for(size_t i=0;i<rows.size();i++)for(int j=0;j<7;j++)gv(Data+int(i)*7+j)=rows[i][j];
 gv(Serial)=++serial;gv(Checksum)=grass::checksum(epoch,serial,rev,count,offset,rows);gtick(t);
}
int main(){
 words[0x1020]=0x2000;words[0x20a8]=0x3000;words[0x3000]=b+0x3dce830;
 for(auto p:std::array<std::pair<uintptr_t,uintptr_t>,5>{{{VSystem+79*8,0x9ae640},{0x3dce830+3*8,0xb9baa4},{0x3dce830+23*8,0x9df788},{0x3a7e638+2*8,0x1a723b0},{0x3a7e638+3*8,0x1a73610}}})words[b+p.first]=b+p.second;
 construction_bridge::init(b);construction_bridge::find_fn=find_mock;construction_bridge::register_fn=reg_mock;
 grass_bridge::init(b);CHECK(grass_bridge::wanted());
 using namespace grass_bridge;
 gtick(100);int e=gv(Epoch);CHECK(e>0&&variables.size()==Count&&!construction_bridge::wanted());
 grass::Wire w{1,10000,10000,10000,2000,2000,0};
 submit(e,1,5,0,{w,w,w,w},130);CHECK(gv(Ack)==serial&&gv(Result)==1&&gv(Next)==4&&merged_sync::commits==0);
 submit(e,1,5,4,{w},160);CHECK(gv(Result)==2&&gv(Ack)==serial&&merged_sync::commits==1&&merged_sync::active.size()==5);
 auto s=serial;gtick(190);CHECK(gv(Ack)==s&&merged_sync::commits==1);
 // New empty snapshot restores all. Malformed partial never commits.
 submit(e,2,0,0,{},220);CHECK(gv(Result)==2&&merged_sync::active.empty());
 auto bad=w;bad[4]=-1;submit(e,3,1,0,{bad},250);CHECK(gv(Result)==-1&&merged_sync::commits==2);
 layout.terrain=2;gtick(280);int e2=gv(Epoch);CHECK(e2!=e);
 submit(e,4,1,0,{w},310);CHECK(merged_sync::commits==2);
 submit(e2,1,1,0,{w},340);CHECK(gv(Result)==2&&merged_sync::commits==3);
 // Exact coordinates observed in Rev3, negative yaw and full checksum.
 grass::Wire observed{1,2188039,2095931,110798,3017,6304,-1571};
 submit(e2,2,1,0,{observed},370);CHECK(gv(Result)==2&&merged_sync::active[0]==observed);
 gv(Revision)=3;gv(Serial)=++serial;gv(Data+1)=observed[1]+1; // stale hash
 gtick(400);CHECK(gv(Result)==-2&&merged_sync::active[0]==observed);
 submit(e2,4,1,0,{observed},430);CHECK(gv(Result)==2&&rxResult==2&&rxTotal==1);
 ++merged_sync::worldSerial;gtick(460);CHECK(gv(Epoch)!=e2);
 layout.terrain=0;gtick(490);CHECK(gv(Epoch)==0);
 variables.at(names[Data])->vt=123;gtick(520);CHECK(!wanted());
 std::puts("PASS: actual independent CVar snapshot bridge, batch ACK, atomic commit, duplicate, invalid batch, world/reset epoch, stale epoch, object identity, checksum mismatch/retry");
}
