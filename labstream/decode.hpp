#pragma once
#include <cstdint>
#include <cmath>
#include <algorithm>
#include <cstddef>
struct Sample { float height; unsigned slot[3], weight[3]; };
inline bool valid_grid(int side,unsigned size,unsigned lod){
 return side>0 && side<=256 && (side&(side-1))==0 && lod<=8 && (side>>lod)>0 && size==unsigned((side>>lod)+1);
}
inline bool decode_height(uint32_t raw,float base,float step,float& h){
 if(!std::isfinite(base)||!std::isfinite(step)||step<=0||step>100) return false;
 h=base+float(raw>>20)*step;
 return std::isfinite(h)&&std::abs(h)<10000;
}
// Only a hypothesis for material weights; never mapped to global material IDs.
inline bool decode_sample(uint32_t raw,float base,float step,Sample& s){
 if(!decode_height(raw,base,step,s.height))return false;
 s.slot[0]=raw&15; s.slot[1]=(raw>>4)&15; s.slot[2]=(raw>>8)&15;
 s.weight[1]=(raw>>12)&15; s.weight[2]=(raw>>16)&15;
 if(s.weight[1]+s.weight[2]>15)return false;
 s.weight[0]=15-s.weight[1]-s.weight[2];return true;
}
inline bool index_at(int wx,int wy,int ox,int oy,int stride,unsigned size,size_t& idx){
 if(stride<=0||size<2||wx<ox||wy<oy)return false;
 int dx=wx-ox,dy=wy-oy;
 if(dx%stride||dy%stride||unsigned(dx/stride)>=size||unsigned(dy/stride)>=size)return false;
 idx=size_t(dx/stride)*size+dy/stride;return true;
}
struct Quality {
 unsigned n=0; double sumsq=0,maxerr=0,lo=1e9,hi=-1e9;
 void add(float got,float expected){double e=std::abs(double(got)-expected);++n;sumsq+=e*e;maxerr=(std::max)(maxerr,e);lo=(std::min)(lo,double(expected));hi=(std::max)(hi,double(expected));}
 bool pass(float scale)const{double tol=(std::min)(.20,double(scale)+.056);return n>=9&&hi-lo>=1.0&&maxerr<=tol&&std::sqrt(sumsq/n)<=tol*.75;}
};
inline uint32_t code_hash(const uint32_t* p){uint32_t h=0;for(int i=0;i<8;i++)h=h*16777619u+(p[i]>>20);return h;}
inline bool intersects(uintptr_t a,size_t n,uintptr_t b,size_t m){return n&&m&&(a<=b?b-a<n:a-b<m);}
