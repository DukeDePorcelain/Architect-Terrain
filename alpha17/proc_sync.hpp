#pragma once
#include <cmath>
#include <cstdint>
#include <cstddef>
namespace proc_sync {
constexpr size_t MaxActive=1024, MaxTouched=16, MaxObjects=2048;
struct Vector { uintptr_t begin=0,end=0,cap=0; };
inline bool count(const Vector&v,size_t limit,size_t&out){
 out=0;
 if(!v.begin)return !v.end&&!v.cap;
 if(v.begin<0x10000||(v.begin&7)||(v.end&7)||(v.cap&7)||v.end<v.begin||v.cap<v.end)return false;
 if((v.cap-v.begin)/8>limit)return false;
 out=(v.end-v.begin)/8;return true;
}
inline bool same(const Vector&a,const Vector&b){return a.begin==b.begin&&a.end==b.end&&a.cap==b.cap;}
struct Bounds { float min[3],max[3],zExtra; };
inline bool valid(const Bounds&b){
 for(int i=0;i<3;i++)if(!std::isfinite(b.min[i])||!std::isfinite(b.max[i])||b.max[i]<b.min[i])return false;
 return std::isfinite(b.zExtra)&&b.min[0]>=-2&&b.min[1]>=-2&&b.max[0]<=4098&&b.max[1]<=4098;
}
inline bool intersects(const Bounds&b,const float lo[3],const float hi[3]){
 // Deliberately XY: both previous and new vegetation heights are relevant.
 return valid(b)&&b.max[0]>=lo[0]-1&&b.min[0]<=hi[0]+1&&b.max[1]>=lo[1]-1&&b.min[1]<=hi[1]+1;
}
inline bool bounded(const Bounds&b){return valid(b)&&b.max[0]-b.min[0]<=128&&b.max[1]-b.min[1]<=128;}
constexpr unsigned char readyBit=1;
}
