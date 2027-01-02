#include "../alpha18/surface_material.hpp"
#include <sys/mman.h>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <iterator>
#include <vector>
int main(int argc,char**argv){
#if !defined(__x86_64__)
 (void)argc;(void)argv;return 77;
#else
 if(argc!=2)return 2;
 std::ifstream f(argv[1],std::ios::binary);
 std::vector<unsigned char> d((std::istreambuf_iterator<char>(f)),{});
 constexpr size_t off=0x486814-0x1000+0x400,n=0x141;
 constexpr char expected[]="8a0141b80f0000004122c04c8bca88028a01c0e8048842018a41014122c08842028a4101c0e8040fb6d0418851048a41024122c00fb6c8418bc02bc1418849052bc2780c413bc0440f4cc045884103c34533c0ebf6cccccc4883ec288b81e00000004533c9ffc84c8bd985d2440f49ca413bc1440f4cc84533d24585c0450f49d04c8b4110413bc2440f4cd04c3b41180f84a70000008b4960418bc1d3f8410faf4008418a4b604863d04963c248d3f84803d0498b00488b0cd04885c9747e4c8b81c80000004d85c074724c8b99d80000004d85db746633c06689442430884424326689442433884424350fb781d00000000fb689d200000041d3f941d3fa488d4c24388d50fe4423ca4423d2440fafc84503ca438b148881e2ffff0f0089542438488d542430e8d4feffff0fb644243083e00f428a04184883c428c3b07febf7";
 if(d.size()!=89176064)return 3;
 for(size_t i=0;i<n;++i){char hex[3]={expected[i*2],expected[i*2+1],0};if(d[off+i]!=std::strtoul(hex,nullptr,16))return 4;}
 void*p=mmap(nullptr,4096,PROT_READ|PROT_WRITE,MAP_PRIVATE|MAP_ANONYMOUS,-1,0);if(p==MAP_FAILED)return 5;
 std::memcpy(p,d.data()+off,n);if(mprotect(p,4096,PROT_READ|PROT_EXEC))return 6;
 // Leaf function with no calls, no RIP-relative loads. Windows ABI on Linux x86-64.
 using Fn=void(__attribute__((ms_abi)) *)(const uint32_t*,uint8_t*);
 auto fn=reinterpret_cast<Fn>(p);
 for(uint32_t value=0;value<=material::Mask;++value){
  uint32_t w=value|0xabc00000u;uint8_t a[8]={0,0,0,0,0,0,0x55,0xaa};fn(&w,a);
  auto b=material::decode(w);
  if(std::memcmp(a,b.slots.data(),3)||std::memcmp(a+3,b.weights.data(),3)||a[6]!=0x55||a[7]!=0xaa){std::fprintf(stderr,"Mismatch %x\n",value);return 7;}
 }
 std::puts("PASS: original WHGame.dll x86-64 decoder RVA 0x486814 executed offline, all 1,048,576 packed values identical, output bounds intact.");
 // Query 0x48686c only calls the copied decoder (relative displacement).
 // Two adjacent terrain nodes with different slot mappings, native grid indexing.
 std::array<unsigned char,0x100> terrain{},node0{},node1{};
 std::array<unsigned char,16> grid{};
 std::array<uintptr_t,4096> nodes{};
 material::Words w0{},w1{};material::Palette pal0{},pal1{};
 pal0.fill(127);pal1.fill(127);pal0[0]=4;pal0[1]=7;pal1[0]=19;pal1[1]=22;pal0[15]=pal1[15]=128;
 auto place=[](auto&array,size_t off,auto v){std::memcpy(array.data()+off,&v,sizeof v);};
 place(terrain,0xe0,uint32_t(4096));place(terrain,0x60,uint32_t(6));place(terrain,0x10,reinterpret_cast<uintptr_t>(grid.data()));
 place(grid,0,reinterpret_cast<uintptr_t>(nodes.data()));place(grid,8,uint32_t(64));
 nodes[0]=reinterpret_cast<uintptr_t>(node0.data());nodes[64]=reinterpret_cast<uintptr_t>(node1.data());
 place(node0,0xc8,reinterpret_cast<uintptr_t>(w0.data()));place(node1,0xc8,reinterpret_cast<uintptr_t>(w1.data()));
 place(node0,0xd8,reinterpret_cast<uintptr_t>(pal0.data()));place(node1,0xd8,reinterpret_cast<uintptr_t>(pal1.data()));
 place(node0,0xd0,uint16_t(65));place(node1,0xd0,uint16_t(65));
 for(int i=0;i<65;i++)for(int j=0;j<65;j++){w0[i*65+j]=uint32_t((i+j)%2);w1[i*65+j]=uint32_t((i+j+1)%2);}
 using Query=uint8_t(__attribute__((ms_abi)) *)(const void*,int,int);
 auto query=reinterpret_cast<Query>(static_cast<unsigned char*>(p)+(0x48686c-0x486814));
 for(int x=0;x<128;x++)for(int y=0;y<64;y++){
  material::Cell c{};if(!material::cell(x,y,c))return 8;auto&pal=c.key==0?pal0:pal1;auto&words=c.key==0?w0:w1;
  material::Blend b{};if(material::resolve(words[c.index],pal,b)!=material::Decode::Ok||query(terrain.data(),x,y)!=b.primary)return 9;
 }
 if(query(terrain.data(),128,2)!=127||query(terrain.data(),-50,0)!=4)return 10;
 w0[10*65+10]=15;if(query(terrain.data(),10,10)!=128)return 11;
 std::puts("PASS: original native surface query RVA 0x48686c, 8192 cells across two different local palettes, boundary, missing node, clamp and hole.");
 munmap(p,4096);return 0;
#endif
}
