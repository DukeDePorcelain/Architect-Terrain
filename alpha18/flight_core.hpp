#pragma once
#include "height_core.hpp"
#include <cstdint>
#include <array>
namespace flight {
constexpr double Pi=3.14159265358979323846;
constexpr std::array<double,7> Speeds{{1,2,4,8,12,20,32}};
constexpr double RangeXY=128., RangeZ=80.;
struct Keys {bool forward=false,back=false,left=false,right=false,up=false,down=false,boost=false,painting=false;};
struct Pose {
 at::Vec pos{},origin{};double yaw=0,pitch=0;int speed=2;
 bool begin(const at::Camera& c){
  if(!at::camera_ok(c)||!at::inside(c.pos.x,c.pos.y)||std::abs(c.pos.z)>2048)return false;
  pos=origin=c.pos;yaw=std::atan2(c.forward.x,c.forward.y);
  pitch=std::clamp(std::asin(std::clamp(c.forward.z,-1.,1.)),-1.553343,1.553343);return true;
 }
 at::Camera camera(double tx,double ty)const{
  const double s=std::sin(yaw),c=std::cos(yaw),p=std::sin(pitch),q=std::cos(pitch);
  return {pos,{c,-s,0},{s*q,c*q,p},{-s*p,-c*p,q},tx,ty};
 }
 void step(Keys k,double dx,double dy,double dt){
  if(!std::isfinite(dx)||!std::isfinite(dy)||!std::isfinite(dt))return;
  yaw=std::remainder(yaw+std::clamp(dx,-800.,800.)*.0025,2*Pi);
  pitch=std::clamp(pitch-std::clamp(dy,-800.,800.)*.0025,-1.553343,1.553343);
  auto c=camera(1,1);
  // Horizontal flight; pitch changes aim, Q/E move vertically.
  at::Vec d={std::sin(yaw),std::cos(yaw),0};
  d=d*double(int(k.forward)-int(k.back))+c.right*double(int(k.right)-int(k.left))+at::Vec{0,0,double(int(k.up)-int(k.down))};
  const double rate=Speeds[std::clamp(speed,0,6)]*(k.boost?2.:1.);
  if(at::normalize(d))pos=pos+d*((k.painting?std::min(rate,4.):rate)*std::clamp(dt,0.,.05));
  auto delta=pos-origin;double r=std::hypot(delta.x,delta.y);
  if(r>RangeXY){pos.x=origin.x+delta.x*RangeXY/r;pos.y=origin.y+delta.y*RangeXY/r;}
  pos.x=std::clamp(pos.x,.05,4095.95);pos.y=std::clamp(pos.y,.05,4095.95);
  pos.z=std::clamp(pos.z,origin.z-RangeZ,origin.z+RangeZ);
 }
 void change_speed(int delta){speed=std::clamp(speed+std::clamp(delta,-6,6),0,6);}
};
inline bool parse_camera(const float* a,at::Camera&c){
 c.pos={a[3],a[7],a[11]};c.right={a[0],a[4],a[8]};c.forward={a[1],a[5],a[9]};c.up={a[2],a[6],a[10]};
 if(!std::isfinite(a[21])||a[21]<=.001f)return false;
 c.tanX=std::abs(double(a[20])/a[21]);c.tanY=std::abs(double(a[22])/a[21]);return at::camera_ok(c);
}
inline bool lens_ok(const float* a){
 // Camera native frustum consumes fov(+30), near(+54), far(+6c)
 // and the projection vertices (+50..+70); reject malformed lens.
 if(!std::isfinite(a[12])||a[12]<.05f||a[12]>3.10f)return false;
 for(int i=20;i<29;i++)if(!std::isfinite(a[i])||std::abs(a[i])>1000000.f)return false;
 return a[21]>.001f&&a[27]>a[21]&&a[24]>.001f;
}
inline std::array<float,12> matrix(const at::Camera& c){
 return {{float(c.right.x),float(c.forward.x),float(c.up.x),float(c.pos.x),
 float(c.right.y),float(c.forward.y),float(c.up.y),float(c.pos.y),
 float(c.right.z),float(c.forward.z),float(c.up.z),float(c.pos.z)}};
}
inline bool same_pose(const at::Camera&a,const at::Camera&b){
 auto d=a.pos-b.pos;return at::dot(d,d)<.04&&at::dot(a.forward,b.forward)>.999&&at::dot(a.up,b.up)>.999;
}
// All native ordinary input events are consumed, including forced ordinary
// events. Native device connect/disconnect and other system events pass through.
inline bool ordinary_event(uint32_t key){return key<0x2000u&&key!=0xffffffffu;}
inline bool pressed(uint32_t state){return (state&1u)!=0;}
struct StampGate {
 bool released=false,held=false,fault=false;uint64_t next=0;
 void reset(){released=false;held=false;fault=false;next=0;}
 void failed(){fault=true;}
 bool tick(bool button,bool eligible,uint64_t now){
  if(!eligible){reset();return false;}
  if(!button){released=true;held=false;fault=false;next=0;return false;}
  if(!released||fault)return false;
  if(!held){held=true;next=now+350;return true;}
  if(now<next)return false;
  next=now+350;return true; // bounded, no catch-up burst
 }
};
inline at::Vec cursor_ray(const at::Camera& c,double x,double y){auto d=c.forward+c.right*((2*x-1)*c.tanX)+c.up*((1-2*y)*c.tanY);at::normalize(d);return d;}
struct PanelPoint {
 double x=.5,y=.5;
 void move(double dx,double dy,int w=1280,int h=720){if(std::isfinite(dx)&&std::isfinite(dy)&&w>0&&h>0){x=std::clamp(x+dx/w,0.,.9999);y=std::clamp(y+dy/h,0.,.9999);}}
 int tool()const{return std::clamp(int(x*3),0,2)+3*std::clamp(int(y*2),0,1);}
};
}
