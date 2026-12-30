// Portable mock of the scanner's address-space enumeration. Not a Windows ABI test.
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <memory>
#include <vector>
#include <cstddef>
using DWORD=uint32_t;
constexpr DWORD MEM_COMMIT=0x1000,MEM_PRIVATE=0x20000,MEM_IMAGE=0x1000000,
 PAGE_READONLY=2,PAGE_READWRITE=4,PAGE_WRITECOPY=8,PAGE_EXECUTE_READ=32,
 PAGE_EXECUTE_READWRITE=64,PAGE_EXECUTE_WRITECOPY=128,PAGE_GUARD=256;
struct MEMORY_BASIC_INFORMATION{void* BaseAddress;void* AllocationBase;size_t RegionSize;DWORD State,Type,Protect;};
struct SYSTEM_INFO{void* lpMinimumApplicationAddress;void* lpMaximumApplicationAddress;};
struct Region{uintptr_t p;size_t n;DWORD type,prot;bool allowed;};
static std::vector<Region> regions;
static uint64_t ticks=0;
static unsigned forbidden=0,reads=0;
static size_t VirtualQuery(const void* ptr,MEMORY_BASIC_INFORMATION*m,size_t){
 auto p=(uintptr_t)ptr;
 for(auto&r:regions)if(p>=r.p&&p-r.p<r.n){*m={(void*)r.p,(void*)r.p,r.n,MEM_COMMIT,r.type,r.prot};return sizeof(*m);}
 return 0;
}
static void GetSystemInfo(SYSTEM_INFO*s){s->lpMinimumApplicationAddress=(void*)regions.front().p;s->lpMaximumApplicationAddress=(void*)(regions.back().p+regions.back().n);}
static uint64_t GetTickCount64(){ticks+=600;return ticks;}
static bool read(uintptr_t p,void*out,size_t n){
 for(auto&r:regions)if(p>=r.p&&p-r.p<r.n&&n<=r.n-(p-r.p)){
   if(!r.allowed){++forbidden;return false;}
   ++reads;std::memset(out,0,n);return true;
 }
 ++forbidden;return false;
}
template<class T>static bool get(uintptr_t p,T&v){return read(p,&v,sizeof v);}
#include "probe.hpp"
#define CHECK(v) do { if(!(v)){std::fprintf(stderr,"FAIL line %d: %s\n",__LINE__,#v);return 1;} }while(0)
int main(){
 auto a=std::make_unique<Arena>();uintptr_t base=(uintptr_t)a.get(),p=base+sizeof(Arena);
 regions.push_back({base,sizeof(Arena),MEM_PRIVATE,PAGE_READWRITE,false});
 uintptr_t stack=p;regions.push_back({p,4096,MEM_PRIVATE,PAGE_READWRITE,false});p+=4096;
 regions.push_back({p,4096,MEM_IMAGE,PAGE_READONLY,false});p+=4096;
 regions.push_back({p,4096,MEM_PRIVATE,PAGE_READWRITE|PAGE_GUARD,false});p+=4096;
 regions.push_back({p,2*Chunk,MEM_PRIVATE,PAGE_READWRITE,true});
 CHECK(own_range(a.get(),stack,base,16));
 CHECK(own_range(a.get(),stack,stack+8,16));
 CHECK(!own_range(a.get(),stack,p,16));
 init_index(a.get());Layout l{};l.shift=6;l.unit=1;ScanState s{};
 FILE*f=std::tmpfile();CHECK(f);
 scan_slice(f,l,a.get(),stack,s);CHECK(s.cursor==stack&&reads==0&&s.passes==0);
 for(int i=0;i<8&&s.passes==0;++i)scan_slice(f,l,a.get(),stack,s);
 CHECK(s.passes==1&&s.cursor==base&&forbidden==0&&reads==2&&s.hits==0);
 std::fclose(f);std::puts("PASS: scanner slice cursor, own arena and stack, MEM_IMAGE, PAGE_GUARD, complete pass");
}
