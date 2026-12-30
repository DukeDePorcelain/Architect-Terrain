#pragma once
#include "snapshot.hpp"
#include <limits>
namespace trace {
using Words=std::array<uint32_t,at::Words>;
struct Area {int sx=0,sy=0,x=0,y=0;};
inline bool select(double x,double y,Area&a){
 if(!at::inside(x,y))return false;
 Area t{int(x)/64,int(y)/64,int(x)%64-2,int(y)%64-2};
 if(t.x<2||t.y<2||t.x+5>62||t.y+5>62)return false;
 for(int i=0;i<6;i++)for(int j=0;j<6;j++)
  if((t.x+i)%ref_spacing==0&&(t.y+j)%ref_spacing==0)return false;
 a=t;return true;
}
struct VecHeader {uintptr_t begin=0,end=0,cap=0;};
inline bool same_vec(const VecHeader&a,const VecHeader&b){return a.begin==b.begin&&a.end==b.end&&a.cap==b.cap;}
constexpr size_t MaxQueue=8192;
inline bool count(const VecHeader& v,size_t& n){
 n=0;if(!v.begin)return !v.end&&!v.cap;
 if(v.begin<0x10000||v.end<v.begin||v.cap<v.end||((v.begin|v.end|v.cap)&7)||
    (v.cap-v.begin)/8>MaxQueue)return false;
 n=(v.end-v.begin)/8;return true;
}
inline uint64_t hash(const Words&w){uint64_t h=14695981039346656037ull;for(uint32_t x:w)for(int i=0;i<4;i++){h^=(x>>(8*i))&255u;h*=1099511628211ull;}return h;}
struct Delta {unsigned changed=0,inside=0,outside=0,low=0;int lo=0,hi=0;bool lift=false;};
inline Delta compare(const Words&a,const Words&b,const Area& area,float step){
 Delta d{};int lo=4096,hi=-4096;
 for(size_t i=0;i<a.size();i++)if(a[i]!=b[i]){
   ++d.changed;int x=int(i/65),y=int(i%65);
   if(x>=area.x&&x<=area.x+5&&y>=area.y&&y<=area.y+5)++d.inside;else ++d.outside;
   if((a[i]^b[i])&0xfffff)++d.low;
   int v=int(b[i]>>20)-int(a[i]>>20);lo=(std::min)(lo,v);hi=(std::max)(hi,v);
 }
 if(d.changed){d.lo=lo;d.hi=hi;}
 d.lift=d.changed==36&&d.inside==36&&!d.low&&lo==hi&&lo>0&&std::abs(lo*double(step)-.5)<=.005;
 return d;
}
struct Fields {uintptr_t job=0,owner=0,mesh=0,aux=0;uint32_t flag=0;};
inline bool same_fields(const Fields&a,const Fields&b){return a.job==b.job&&a.owner==b.owner&&a.mesh==b.mesh&&a.aux==b.aux&&a.flag==b.flag;}
}
