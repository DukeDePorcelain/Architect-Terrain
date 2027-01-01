// Exercise compiled production parse callback against owned fixture buffers,
// without calling WHGame or emulating the rest of the game.
#include "brush_core.hpp"
#include "proc_sync.hpp"
#include <atomic>
#include <mutex>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <memory>
#include <string>
#include <set>
#include <map>
#include <vector>
#define CHECK(v) do{if(!(v)){std::fprintf(stderr,"FAIL line %d: %s\n",__LINE__,#v);std::abort();}}while(0)
using DWORD=unsigned long;
constexpr int PAGE_READWRITE=4;
static bool VirtualProtect(void*,size_t,DWORD,DWORD*){return false;}
static void* InterlockedCompareExchangePointer(void* volatile*,void*,void*){return nullptr;}
static unsigned GetEnvironmentVariableW(const wchar_t*,wchar_t*,unsigned){return 0;}
static uint64_t GetTickCount64(){return 1000;}
static constexpr uintptr_t B=0x180000000ull;
static std::map<uintptr_t,uintptr_t> globals;
static std::vector<std::pair<uintptr_t,size_t>> allocations;
static bool writable(uintptr_t p,size_t n){
 for(auto [a,len]:allocations)if(p>=a&&p-a<=len&&n<=len-(p-a))return true;
 return false;
}
static bool read(uintptr_t p,void*dest,size_t n){
 auto it=globals.find(p);if(it!=globals.end()&&n<=8){std::memcpy(dest,&it->second,n);return true;}
 if(!writable(p,n))return false;
 std::memcpy(dest,reinterpret_cast<void*>(p),n);return true;
}
template<class T>static bool get(uintptr_t p,T&v){return read(p,&v,sizeof v);}
static bool match(uintptr_t,const char*){return true;}
static Layout liveLayout{};
static Node terrainNode{};
struct Runtime{
 uintptr_t base=0;
 bool current(Layout&l){l=liveLayout;return l.terrain!=0;}
 bool locate(const Layout&,int,int,uintptr_t&p,Node&n){p=0x10000;n=terrainNode;return true;}
 bool copy(uintptr_t p,uint32_t*out,size_t count){return count==at::Words&&read(p,out,count*4);}
};
#include "merged_sync_win.hpp"
template<size_t N>struct alignas(16) Buffer{
 unsigned char b[N]{};
 Buffer(){allocations.emplace_back(ptr(),N);}
 uintptr_t ptr(){return reinterpret_cast<uintptr_t>(b);}
 template<class T>void put(size_t off,T v){CHECK(off+sizeof v<=N);std::memcpy(b+off,&v,sizeof v);}
};
int main(){
 using namespace merged_core;
 Buffer<0x2e0> node;Buffer<0x100> headers;Buffer<0x20> data,other;
 Buffer<0x300> mgr;Buffer<832> table;Buffer<0x200> mesh1,mesh2;
 Buffer<128> path1,path2;
 const char* a="objects/natural/vegetation/grass/grass_groups/grass_a.cgf";
 const char* b="objects/natural/vegetation/trees/oak.cgf";
 std::memcpy(path1.b,a,std::strlen(a)+1);std::memcpy(path2.b,b,std::strlen(b)+1);
 mesh1.put(0,B+0x3a2e888);mesh2.put(0,B+0x3a2e888);mesh1.put(0xa0,path1.ptr());mesh2.put(0xa0,path2.ptr());
 table.put(0,mesh1.ptr());table.put(416,mesh2.ptr());mgr.put(0,B+0x40293c0);mgr.put(0x10,table.ptr());mgr.put(0x18,table.ptr()+832);
 globals[B+0x54950d8]=mgr.ptr();
 node.put(0,B+merged_sync::NodeVT);node.put(0x58,B+merged_sync::StreamVT);node.put(0x6c,uint32_t(4));
 Box box{{16,16,0},{32,32,16}};node.put(0x8c,box);node.put(0xf0,headers.ptr());node.put(0xf8,uint32_t(2));
 for(int i=0;i<2;++i){
  auto o=i*0x80;headers.put(o,i?other.ptr():data.ptr());headers.put(o+0x4c,i);
  headers.put(o+0x54,uint32_t(2));headers.put(o+0x58,uint32_t(2));
 }
 Packed p{};p.x=uint16_t(4*Units);p.y=uint16_t(4*Units);p.z=uint16_t(10*Units);for(auto&c:p.rest)c=64;
 Packed off=p;off.z=uint16_t(15*Units);
 data.put(0,p);data.put(16,off);other.put(0,p);other.put(16,p);
 Buffer<at::Words*4> samples;
 brush::Words flat{};flat.fill(200u<<20);std::memcpy(samples.b,flat.data(),sizeof flat);
 liveLayout.terrain=1;liveLayout.shift=6;liveLayout.unit=1;liveLayout.width=64;
 terrainNode.samples=samples.ptr();terrainNode.size=65;terrainNode.base=0;terrainNode.step=.05f;
 merged_sync::base=B;merged_sync::installed=true;merged_sync::maskSupported=true;
 grass::Wire floor{grass::Building,20000,20000,10000,2000,2000,0};
 CHECK(merged_sync::set_masks(liveLayout,{floor}));
 merged_sync::after_parse(node.ptr());
 CHECK(data.b[12]==0&&data.b[14]==0&&data.b[13]==64);
 CHECK(data.b[16+12]==64&&data.b[16+14]==64);
 CHECK(other.b[12]==64&&other.b[14]==64);
 CHECK(merged_sync::maskHidden==1&&merged_sync::maskGroups==1);
 // Fresh stream, after deletion: original bytes come back from engine.
 CHECK(merged_sync::set_masks(liveLayout,{}));data.put(0,p);data.put(16,off);
 merged_sync::after_parse(node.ptr());CHECK(data.b[12]==64&&data.b[14]==64);
 // Manual mask then restore patch; no effect on a house on the same spot.
 grass::Wire paint{grass::Hide,20000,20000,10000,2000,2000,0},restore=paint;restore[0]=grass::Restore;
 CHECK(merged_sync::set_masks(liveLayout,{paint,restore}));merged_sync::after_parse(node.ptr());CHECK(data.b[12]==64);
 CHECK(merged_sync::set_masks(liveLayout,{floor,paint,restore}));merged_sync::after_parse(node.ptr());CHECK(data.b[12]==0);
 // Failed object type check must not suppress unknown vegetation.
 data.put(0,p);mesh1.put(0,uintptr_t(123));merged_sync::after_parse(node.ptr());CHECK(data.b[12]==64);
 mesh1.put(0,B+0x3a2e888);mesh1.put(0x130,uintptr_t(16));merged_sync::after_parse(node.ptr());CHECK(data.b[12]==64);
 mesh1.put(0x130,uintptr_t(0));mesh1.put(0x178,uint32_t(0x20));merged_sync::after_parse(node.ptr());CHECK(data.b[12]==64);
 // Terrain edits and mask edits must coexist in the same decoded buffer.
 mesh1.put(0x178,uint32_t(0));auto journal=std::make_shared<brush::SectorHeights>();
 journal->base=0;journal->step=.05f;journal->baseline=flat;journal->expected.fill(220u<<20);
 std::memcpy(samples.b,journal->expected.data(),sizeof flat);
 merged_sync::sectors[0]=journal;
 data.put(0,p);data.put(16,off);other.put(0,p);other.put(16,p);
 merged_sync::after_parse(node.ptr());
 Packed lifted{};std::memcpy(&lifted,data.b,16);
 CHECK(lifted.z>p.z&&data.b[12]==0);
 CHECK(merged_sync::set_masks(liveLayout,{}));data.put(0,p);data.put(16,off);other.put(0,p);other.put(16,p);
 merged_sync::after_parse(node.ptr());Packed restored{};std::memcpy(&restored,data.b,16);
 CHECK(restored.z==lifted.z&&data.b[12]==64&&data.b[14]==64);
 // Cross a real 16m vertical boundary. No wrap, no modification of the
 // neighboring tree; fresh reload at original terrain restores grass.
 journal->baseline.fill(300u<<20);journal->expected.fill(360u<<20);
 std::memcpy(samples.b,journal->expected.data(),sizeof flat);
 Packed top=p;top.z=uint16_t(std::lround(15*Units));
 data.put(0,top);data.put(16,off);other.put(0,top);other.put(16,top);
 const auto oldCross=merged_sync::crossHidden.load();
 merged_sync::after_parse(node.ptr());
 CHECK(data.b[12]==0&&data.b[14]==0&&other.b[12]==64&&merged_sync::crossHidden>oldCross);
 Packed crossed{};std::memcpy(&crossed,data.b,16);CHECK(crossed.z==top.z);
 journal->expected=journal->baseline;std::memcpy(samples.b,journal->expected.data(),sizeof flat);
 data.put(0,top);data.put(16,top);other.put(0,top);other.put(16,top);
 merged_sync::after_parse(node.ptr());CHECK(data.b[12]==64&&data.b[14]==64);
 std::puts("PASS: production pre-publication parser, exact two scale bytes, ground filter, tree rejection, snapshot deletion restoration, overlapping manual/house masks, vtable refusal, crossCell hide/restore");
}
