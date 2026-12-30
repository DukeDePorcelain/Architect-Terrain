#pragma once
#include <array>
#include <cmath>
#include <cstdint>
#include <algorithm>
namespace unload {
using Vec=std::array<float,3>;
using Box=std::array<float,6>;
enum Reason:int {Unknown, PassExcluded, SurfaceDisabled, Age, Distance, Eligible, NoMesh};
struct Cursor {uint32_t level=0,width=0,y=0,x=0;};
inline bool valid(Cursor c,unsigned maxLevel){
 return c.width==64&&maxLevel<=6&&c.level<=maxLevel&&c.x<(c.width>>c.level)&&c.y<(c.width>>c.level);
}
inline bool eq(Cursor a,Cursor b){return a.level==b.level&&a.width==b.width&&a.x==b.x&&a.y==b.y;}
inline Cursor step(Cursor c,unsigned maxLevel){
 auto w=c.width>>c.level;
 if(++c.y>=w){c.y=0;if(++c.x>=w){c.x=0;if(++c.level>maxLevel)c.level=0;}}return c;
}
struct Window {bool valid=false,contains=false;Cursor end{};};
inline Window window(Cursor c,unsigned level,int tx,int ty){
 if(!valid(c,level)||tx<0||tx>=64||ty<0||ty>=64)return {};
 Window w{true,false,c};
 for(int i=0;i<32;++i){w.end=step(w.end,level);if(w.end.level==0&&w.end.x==unsigned(tx)&&w.end.y==unsigned(ty))w.contains=true;}
 return w;
}
inline bool bounds(std::array<float,7> raw,int x,int y,Box& b){
 b={raw[0],raw[1],raw[2],raw[3],raw[4],raw[5]+raw[6]};
 for(auto v:b)if(!std::isfinite(v))return false;
 for(int i=0;i<3;i++)if(b[i]>b[i+3])return false;
 return std::abs(b[0]-x*64)<=1&&std::abs(b[1]-y*64)<=1&&std::abs(b[3]-(x+1)*64)<=1&&std::abs(b[4]-(y+1)*64)<=1;
}
inline float distance(Vec p,Box b){
 float sq=0;for(int i=0;i<3;i++){float d=p[i]<b[i]?b[i]-p[i]:p[i]>b[i+3]?p[i]-b[i+3]:0.f;sq+=d*d;}return std::sqrt(sq);
}
inline bool finite_pos(Vec p){for(auto x:p)if(!std::isfinite(x)||std::abs(x)>100000.f)return false;return true;}
inline bool timer_seconds(int64_t ticks,float scale,int32_t& sec){
 float v=float(ticks)*scale;if(!std::isfinite(v)||v<0||v>=2147483520.f)return false;sec=int32_t(v);return true;
}
inline int age(int32_t now,int32_t last){return now>=0&&last>=0?now-(std::min)(now,last):-1;}
inline Reason reason(bool passValid,bool general,int surface,int ageSec,float scaled,bool mesh){
 if(!passValid)return Unknown;if(!general)return PassExcluded;
 if(surface==0)return SurfaceDisabled;
 if(surface<0||ageSec<0||!std::isfinite(scaled)||scaled<0)return Unknown;
 if(ageSec<=16)return Age;if(scaled<=512.f)return Distance;
 return mesh?Eligible:NoMesh;
}
inline const char* label(Reason r){
 switch(r){case PassExcluded:return "PASS_EXCLUDED";case SurfaceDisabled:return "SURFACE_DISABLED";case Age:return "AGE_LE_16";case Distance:return "DIST_LE_512";case Eligible:return "ELIGIBLE_SNAPSHOT";case NoMesh:return "NO_MESH";default:return "UNKNOWN";}
}
struct Sample {
 Vec pass{},system{};Box bounds{};Cursor cursor{},expected{};
 float zoom=-1,rawDist=-1,scaled=-1;
 int32_t now=-1,age=-1;int surface=-1;unsigned maxLevel=0;
 bool passValid=false,systemValid=false,boxValid=false,scanValid=false,general=false,window=false,priorWindow=false,priorAdvance=false;
 Reason why=Unknown;
};
}
