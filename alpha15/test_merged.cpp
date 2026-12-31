#include "merged_core.hpp"
#include <cstdio>
#include <cstdlib>
#include <cstring>
#define CHECK(x) do{if(!(x)){std::fprintf(stderr,"FAIL line %d: %s\n",__LINE__,#x);std::exit(1);}}while(0)
using namespace merged_core;
int main(){
 Box b{{2048,1920,96},{2064,1936,112}};int key=-1;
 CHECK(cell(b,key)&&key==128*256+120&&sector(key)==32*64+30);
 Box bad=b;bad.hi[0]=2065;CHECK(!cell(bad,key));bad=b;bad.lo[1]=NAN;CHECK(!cell(bad,key));CHECK(cell(b,key));
 brush::SectorHeights s{};s.base=100;s.step=.05f;
 for(size_t i=0;i<s.baseline.size();++i)s.baseline[i]=(40u<<20)|uint32_t(i);
 s.expected=s.baseline;
 auto idx=[](int x,int y){return x*65+y;};
 auto set=[&](int x,int y,int c){s.expected[idx(x,y)]=(uint32_t(c)<<20)|(s.baseline[idx(x,y)]&brush::MaterialMask);};
 Packed p{};p.x=uint16_t(std::lround(5.25*Units));p.y=uint16_t(std::lround(6.25*Units));
 p.z=uint16_t(std::lround(6.1*Units));std::memset(p.rest,0xaa,sizeof p.rest);
 Packed original=p;uint16_t z=0;
 CHECK(shift(p,b,s,key,z)==Shift::Unchanged&&z==p.z);
 set(5,6,60);set(6,6,60);set(5,7,60);set(6,7,60);
 CHECK(shift(p,b,s,key,z)==Shift::Moved);CHECK(std::abs((int(z)-p.z)/Units-1)<.001);
 const auto raised=z;
 // The source is re-decoded from disk each time; identical journals are absolute, not accumulated.
 CHECK(shift(p,b,s,key,z)==Shift::Moved&&z==raised);
 CHECK(std::memcmp(&p,&original,16)==0);
 set(5,6,20);set(6,6,20);set(5,7,20);set(6,7,20);
 CHECK(shift(p,b,s,key,z)==Shift::Moved&&std::abs((int(z)-p.z)/Units+1)<.001);
 s.expected=s.baseline;CHECK(shift(p,b,s,key,z)==Shift::Unchanged&&z==original.z);
 // Locality and triangular interpolation, exactly matching terrain reader.
 set(5,6,60);
 CHECK(std::abs(sample(s.expected,s.base,s.step,5.25,6.25)-102.5)<.0001);
 CHECK(std::abs(sample(s.expected,s.base,s.step,5.75,6.75)-102)<.0001);
 Packed far=p;far.x=uint16_t(12*Units);CHECK(shift(far,b,s,key,z)==Shift::Unchanged);
 Packed roof=p;roof.z=uint16_t(10*Units);CHECK(shift(roof,b,s,key,z)==Shift::NotGround);
 Box top=b;CHECK(cell(top,key));s.base=108;
 Packed edge=p;edge.z=uint16_t(std::lround(14*Units));
 set(5,6,100);set(6,6,100);set(5,7,100);set(6,7,100);
 CHECK(shift(edge,top,s,key,z)==Shift::OutsideCell&&z==edge.z);
 // Bounds / seam: last cell in sector decodes x/y==64 using the final quad.
 s.base=100;Box seam{{2096,1968,96},{2112,1984,112}};CHECK(cell(seam,key)&&sector(key)==32*64+30);
 Packed corner{};corner.x=corner.y=65535;corner.z=p.z;set(64,64,60);
 CHECK(shift(corner,seam,s,key,z)==Shift::Moved&&std::abs((int(z)-corner.z)/Units-1)<.001);
 CHECK(std::isfinite(sample(s.expected,s.base,s.step,64,64)));
 std::puts("PASS merged: packed XYZ, native triangular height, absolute up/down/undo, locality, ground filter, cell border and overflow");
}
