#pragma once
#include "height_api.h"
#include <algorithm>
#include <array>
#include <cmath>
#include <limits>
namespace at {
struct Vec {double x=0,y=0,z=0;};
inline Vec operator+(Vec a,Vec b){return {a.x+b.x,a.y+b.y,a.z+b.z};}
inline Vec operator-(Vec a,Vec b){return {a.x-b.x,a.y-b.y,a.z-b.z};}
inline Vec operator*(Vec a,double t){return {a.x*t,a.y*t,a.z*t};}
inline double dot(Vec a,Vec b){return a.x*b.x+a.y*b.y+a.z*b.z;}
inline bool finite(Vec v){return std::isfinite(v.x)&&std::isfinite(v.y)&&std::isfinite(v.z);}
inline bool normalize(Vec &v){double n=std::sqrt(dot(v,v));if(!finite(v)||!std::isfinite(n)||n<1e-8)return false;v=v*(1/n);return true;}
struct Cell {double z00=0,z10=0,z01=0,z11=0;};
inline double height(const Cell&c,double x,double y){
 x=std::clamp(x,0.,1.);y=std::clamp(y,0.,1.);
 // 0x445486: x+y<1 selects first triangle; not bilinear interpolation.
 return x+y<=1 ? c.z00*(1-x-y)+c.z10*x+c.z01*y
               : c.z11*(x+y-1)+c.z10*(1-y)+c.z01*(1-x);
}
inline bool inside(double x,double y,int extent=4096){return std::isfinite(x)&&std::isfinite(y)&&x>=0&&y>=0&&x<extent&&y<extent;}
template<class Source> ATStatus height_at(Source&src,double x,double y,double&z){
 if(!inside(x,y,src.extent()))return AT_OUTSIDE;
 int ix=int(std::floor(x)),iy=int(std::floor(y));Cell c;
 auto s=src.cell(ix,iy,c);if(s!=AT_OK)return s;
 double v=height(c,x-ix,y-iy);if(!std::isfinite(v))return AT_UNVERIFIED;z=v;return AT_OK;
}
// Trosky 1m LOD0: the same cap is used by Batch when certifying shared vertices.
inline constexpr int TerrainSectorSide=64;
inline constexpr double MaxVerifiedSeam=.11;
// All-or-nothing read. Source::finish() revalidates the entire batch.
template<class Source> ATStatus heights_at(Source&src,const ATXY*points,uint32_t count,double*out){
 if(!points||!out||!count||count>AT_MAX_BATCH)return AT_BAD_ARGUMENT;
 std::array<double,AT_MAX_BATCH> result{};
 for(uint32_t i=0;i<count;++i){
  if(!std::isfinite(points[i].x)||!std::isfinite(points[i].y))return AT_BAD_ARGUMENT;
  auto st=height_at(src,points[i].x,points[i].y,result[i]);if(st!=AT_OK)return st;
 }
 auto st=src.finish();if(st!=AT_OK)return st;
 std::copy_n(result.data(),count,out);return AT_OK;
}
struct RayHit {Vec p;double distance=0;bool seamTransition=false;};
template<class Source> ATStatus raycast(Source&src,Vec o,Vec d,double limit,RayHit&out){
 if(!finite(o)||!normalize(d)||!std::isfinite(limit)||limit<=0||limit>200)return AT_BAD_ARGUMENT;
 if(!inside(o.x,o.y,src.extent()))return AT_OUTSIDE;
 int ix=int(std::floor(o.x)),iy=int(std::floor(o.y));
 if(d.x<0&&o.x==ix)--ix;
 if(d.y<0&&o.y==iy)--iy;
 const int sx=d.x>0?1:d.x<0?-1:0,sy=d.y>0?1:d.y<0?-1:0;
 const double inf=std::numeric_limits<double>::infinity(),eps=1e-8;
 const double dx=sx?std::abs(1/d.x):inf,dy=sy?std::abs(1/d.y):inf;
 double tx=sx?((ix+(sx>0?1:0))-o.x)/d.x:inf;
 double ty=sy?((iy+(sy>0?1:0))-o.y)/d.y:inf;
 double t=0,previousExit=0;bool crossedSector=false;
 for(unsigned step=0;step<600&&t<=limit;++step){
  if(ix<0||iy<0||ix>=src.extent()||iy>=src.extent())return AT_NO_HIT;
  Cell c;auto status=src.cell(ix,iy,c);if(status!=AT_OK)return status;
  const double end=std::min({tx,ty,limit});
  const double sum=d.x+d.y;
  double cut=std::abs(sum)>eps?(1-(o.x-ix+o.y-iy))/sum:inf;
  auto delta=[&](double k){Vec p=o+d*k;return p.z-height(c,p.x-ix,p.y-iy);};
  double f0=delta(t);
  if(!std::isfinite(f0))return AT_UNVERIFIED;
  if(f0< -eps){
   if(step==0)return AT_BELOW_SURFACE;
   // Both cells have already passed cell() validation (including shared
   // vertices in Batch). A positive-to-negative sign change at a real
   // sector boundary can cross the small, verified quantization step.
   // Return the boundary intersection ON THE RAY, never an averaged Z.
   // Never accept the same jump inside a sector or an oversized seam.
   if(crossedSector&&previousExit>0&&previousExit-f0<=MaxVerifiedSeam+eps){
    out={o+d*t,t,true};return AT_OK;
   }
   return AT_SEAM;
  }
  if(std::abs(f0)<=eps){out={o+d*t,t};return AT_OK;}
  double a=t;
  double stops[2]={cut>t+eps&&cut<end-eps?cut:end,end};
  for(double b:stops){
    double f1=delta(b);
    if(!std::isfinite(f1))return AT_UNVERIFIED;
    if(f1<=0){double h=a+(b-a)*f0/(f0-f1);Vec p=o+d*h;
      // Keep position on the normalized ray and verify the residual rather than snapping Z.
      if(!finite(p)||std::abs(p.z-height(c,p.x-ix,p.y-iy))>1e-7)return AT_UNVERIFIED;
      out={p,h};return AT_OK;}
    a=b;f0=f1;
  }
  if(end>=limit)return AT_NO_HIT;
  int oldX=ix,oldY=iy;
  if(tx<=end+eps){ix+=sx;tx+=dx;}
  if(ty<=end+eps){iy+=sy;ty+=dy;}
  crossedSector=ix>=0&&iy>=0&&(oldX/TerrainSectorSide!=ix/TerrainSectorSide||oldY/TerrainSectorSide!=iy/TerrainSectorSide);
  previousExit=f0;
  t=end;
 }
 return AT_BUDGET;
}
struct Camera {Vec pos,right,forward,up;double tanX=0,tanY=0;};
inline bool camera_ok(Camera c){
 if(!finite(c.pos)||!finite(c.right)||!finite(c.forward)||!finite(c.up)||
 !std::isfinite(c.tanX)||!std::isfinite(c.tanY)||c.tanX<.1||c.tanX>5||c.tanY<.1||c.tanY>5)return false;
 return std::abs(dot(c.right,c.right)-1)<.025&&std::abs(dot(c.forward,c.forward)-1)<.025&&std::abs(dot(c.up,c.up)-1)<.025&&
 std::abs(dot(c.right,c.forward))<.025&&std::abs(dot(c.right,c.up))<.025&&std::abs(dot(c.forward,c.up))<.025;
}
struct Screen {double x=0,y=0;};
inline bool project(const Camera&c,Vec world,Screen&out){
 auto d=world-c.pos;double depth=dot(d,c.forward);
 if(!finite(d)||depth<=.05)return false;
 double x=dot(d,c.right)/(depth*c.tanX),y=dot(d,c.up)/(depth*c.tanY);
 if(!std::isfinite(x)||!std::isfinite(y)||std::abs(x)>1||std::abs(y)>1)return false;
 out={(x+1)*.5,(1-y)*.5};return true;
}
constexpr unsigned RingPoints=64;
template<class Source> ATStatus brush(Source&src,Vec center,double radius,std::array<Vec,RingPoints>&ring){
 if(!std::isfinite(radius)||radius<1||radius>30)return AT_BAD_ARGUMENT;
 for(unsigned i=0;i<RingPoints;i++){
  double a=6.283185307179586*i/RingPoints,x=center.x+std::cos(a)*radius,y=center.y+std::sin(a)*radius,z=0;
  auto s=height_at(src,x,y,z);if(s!=AT_OK)return s;
  ring[i]={x,y,z+.08};
 }
 return AT_OK;
}
}
