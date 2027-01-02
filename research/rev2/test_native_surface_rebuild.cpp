// Run ONLY through verify_dll.py with the exact known WHGame.dll. No game loaded.
#include "../../alpha18/surface_rebuild_preflight.hpp"
#include <sys/mman.h>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <iterator>
#define CHECK(x) do { if(!(x)){std::fprintf(stderr,"FAIL %d: %s\n",__LINE__,#x);std::abort();} } while(0)
using namespace material;
using namespace material_rebuild;
template<class A,class T> void put(A& a,size_t i,T t){CHECK(i+sizeof(t)<=a.size());std::memcpy(a.data()+i,&t,sizeof(t));}
struct Record {uintptr_t material;uintptr_t mesh[3];};
static_assert(sizeof(Record)==32);
struct Mesh {uintptr_t* vtable;uintptr_t* slot;unsigned calls;};
static void __attribute__((ms_abi)) release(Mesh*m){CHECK(*m->slot==0);++m->calls;}
int main(int argc,char**argv){
 CHECK(argc==2);std::ifstream f(argv[1],std::ios::binary);
 std::vector<unsigned char> d((std::istreambuf_iterator<char>(f)),{});CHECK(d.size()==89176064);
 constexpr size_t length=0xf6d000;
 auto*p=static_cast<unsigned char*>(mmap(nullptr,length,PROT_READ|PROT_WRITE,MAP_PRIVATE|MAP_ANONYMOUS,-1,0));CHECK(p!=MAP_FAILED);
 auto copy=[&](size_t a,size_t b){std::memcpy(p+a,d.data()+a-0x1000+0x400,b-a);};
 copy(0x486814,0x48686c);copy(0xf6c7dc,0xf6c921);copy(0x740fa0,0x7410e3);
 CHECK(mprotect(p,length,PROT_READ|PROT_EXEC)==0);
 // Only the non-recursive, null-e0, null-r8 branch is used here. Every
 // virtual Release target is our own mock. No external engine services.
 std::array<unsigned char,0x188> node{};Record rec[2]={{0x1234,{}},{0x5678,{}}};
 uintptr_t vt[3]={0,0,reinterpret_cast<uintptr_t>(&release)};Mesh meshes[6]{};
 for(int i=0;i<6;i++){meshes[i]={vt,&rec[i/3].mesh[i%3],0};rec[i/3].mesh[i%3]=reinterpret_cast<uintptr_t>(&meshes[i]);}
 put(node,0xa8,rec+0);put(node,0xb0,rec+2);put(node,0xb8,rec+2);
 auto saved=node;
 using Invalidate=void(__attribute__((ms_abi)) *)(void*,uint8_t,void*);
 auto inv=reinterpret_cast<Invalidate>(p+0x740fa0);
 inv(node.data(),0,nullptr);CHECK(node==saved);CHECK(rec[0].material==0x1234&&rec[1].material==0x5678);
 for(auto&m:meshes){CHECK(m.calls==1&&*m.slot==0);}inv(node.data(),0,nullptr);
 for(auto&m:meshes)CHECK(m.calls==1);
 std::puts("PASS: native 0x740fa0 releases six mesh pointers exactly once; material record identities and vector bounds unchanged.");
 Snapshot s;
 for(int key:{0,1,64,65}) { auto& sec=s.sectors[key];sec.palette.fill(Undefined);sec.palette[0]=uint8_t(4+key%19);sec.palette[1]=7;sec.palette[2]=31;sec.palette[15]=Hole;sec.words.fill(0xabc00000);sec.words[4*65+4]=0xabc00111;sec.words[5*65+5]=0xabc34210; }
 // Distinct local palettes: query uses the neighbouring leaf at the positive seam.
 std::array<unsigned char,0x100> terrain{};std::array<unsigned char,16> grid{};std::array<uintptr_t,4096> nodes{};
 std::array<std::array<unsigned char,0x188>,4> leaf{};
 put(terrain,0xe0,uint32_t(4096));put(terrain,0x60,uint32_t(6));put(terrain,0x10,grid.data());put(grid,0,nodes.data());put(grid,8,uint32_t(64));
 auto bind=[&](){int j=0;for(auto&[key,sec]:s.sectors){auto&n=leaf[j++];nodes[key]=reinterpret_cast<uintptr_t>(n.data());put(n,0xc8,sec.words.data());put(n,0xd8,sec.palette.data());put(n,0xd0,uint16_t(65));}};bind();
 using Query=void*(__attribute__((ms_abi)) *)(void*,void*,int,int);auto query=reinterpret_cast<Query>(p+0xf6c7dc);
 auto compare=[&](){Ids native,model;unsigned count=0;for(int x=0;x<=64;x++)for(int y=0;y<=64;y++){
  uint8_t bytes[10]={0,0,0,0,0,0,0,0,0xaa,0x55};CHECK(query(terrain.data(),bytes,x,y)==bytes);CHECK(bytes[8]==0xaa&&bytes[9]==0x55&&bytes[3]==0&&bytes[7]==0);
  Cell c{};CHECK(cell(x,y,c));auto& sec=s.sectors.at(c.key);auto b=decode(sec.words[c.index]);
  for(int i=0;i<3;i++){CHECK(bytes[i+4]==b.weights[i]);CHECK(bytes[i]==(b.weights[i]?sec.palette[b.slots[i]]:0));if(bytes[i+4])native.set(bytes[i]);}++count;
 }CHECK(count==4225);CHECK(usage(s.sectors,0,model));CHECK(native==model);return native;};
 auto ids=compare();s.records[0]=std::vector<Ids>(7,ids);Plan plan1;
 CHECK(plan([&](int k,Sector&out){auto it=s.sectors.find(k);if(it==s.sectors.end())return false;out=it->second;return true;},20,20,5,0.5,7,plan1)==PlanStatus::Ok);
 CHECK(preflight(s,plan1).status==Status::Eligible);auto before=s.sectors;CHECK(apply_plan(s.sectors,plan1));bind();CHECK(compare()==ids);
 for(auto&e:plan1.edits){CHECK((s.sectors[e.key].words[e.index]&HeightMask)==(before[e.key].words[e.index]&HeightMask));}
 std::puts("PASS: native 0xf6c7dc vs conservative inventory model: 8450 cells before/after synthetic brush, all weights and IDs, inclusive cross-sector boundary; height bits intact.");
 munmap(p,length);
}
