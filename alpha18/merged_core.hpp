#pragma once
#include "brush_core.hpp"
#include <cstddef>
namespace merged_core {
constexpr double CellSide=16., Units=65535./CellSide;
constexpr int Cells=256;
struct Box {float lo[3],hi[3];};
struct Packed {uint16_t x,y,z;uint8_t rest[10];};
static_assert(sizeof(Packed)==16 && offsetof(Packed,z)==4);
inline bool cell(const Box&b,int&key){
 for(int i=0;i<3;i++){
  if(!std::isfinite(b.lo[i])||!std::isfinite(b.hi[i])||std::abs(b.hi[i]-b.lo[i]-16)>.01||
     std::abs(b.lo[i]/16-std::round(b.lo[i]/16))>.001)return false;
 }
 if(b.lo[0]<0||b.lo[1]<0||b.lo[0]>=4096||b.lo[1]>=4096||std::abs(b.lo[2])>10000)return false;
 key=int(std::lround(b.lo[0]/16))*Cells+int(std::lround(b.lo[1]/16));return true;
}
inline int sector(int cellKey){return (cellKey/Cells/4)*64+(cellKey%Cells/4);}
inline double sample(const brush::Words&w,double base,double step,double x,double y){
 x=std::clamp(x,0.,64.);y=std::clamp(y,0.,64.);
 const int i=std::min(int(x),63),j=std::min(int(y),63);
 const auto h=[&](int a,int b){return base+(w[a*65+b]>>20)*step;};
 return at::height({h(i,j),h(i+1,j),h(i,j+1),h(i+1,j+1)},x-i,y-j);
}
enum class Shift { Unchanged, Moved, NotGround, OutsideCell };
inline Shift shift(const Packed&p,const Box&b,const brush::SectorHeights&s,int key,uint16_t&z){
 z=p.z;const int sk=sector(key);
 const double x=b.lo[0]+p.x/Units-(sk/64)*64,y=b.lo[1]+p.y/Units-(sk%64)*64;
 const double old=sample(s.baseline,s.base,s.step,x,y),now=sample(s.expected,s.base,s.step,x,y);
 const double dz=now-old;
 if(!std::isfinite(dz)||std::abs(dz)<.00012)return Shift::Unchanged;
 // Only ground-rooted instances. Keep bridges, cliff/roof vegetation etc.
 const double groundOffset=b.lo[2]+p.z/Units-old;
 if(!std::isfinite(groundOffset)||std::abs(groundOffset)>1.25)return Shift::NotGround;
 const long long next=std::llround(p.z+dz*Units);
 // No wrap or clamping: migration to another vertical cell isn't implemented.
 if(next<0||next>65535)return Shift::OutsideCell;
 z=uint16_t(next);return z==p.z?Shift::Unchanged:Shift::Moved;
}
}
