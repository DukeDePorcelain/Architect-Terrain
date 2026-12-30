#pragma once
#include <cstdint>
#include <cmath>
struct Sample { float height; unsigned slot[3], weight[3]; };
inline bool valid_grid(int side,unsigned size,unsigned lod){return side>0 && lod<=8 && (side>>lod)>0 && size==unsigned((side>>lod)+1);}
inline bool decode_height(uint32_t raw,float base,float step,float& h){h=base+float(raw>>20)*step;return std::isfinite(base)&&std::isfinite(step)&&step>=0&&std::isfinite(h)&&std::abs(h)<10000;}
inline bool decode_sample(uint32_t raw,float base,float step,Sample& s){
 s.height=base+float(raw>>20)*step;
 s.slot[0]=raw&15; s.slot[1]=(raw>>4)&15; s.slot[2]=(raw>>8)&15;
 s.weight[1]=(raw>>12)&15; s.weight[2]=(raw>>16)&15;
 if(s.weight[1]+s.weight[2]>15)return false;
 s.weight[0]=15-s.weight[1]-s.weight[2];
 return std::isfinite(base)&&std::isfinite(step)&&step>=0&&std::isfinite(s.height)&&std::abs(s.height)<10000;
}
