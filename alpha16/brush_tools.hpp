#pragma once
#include "height_core.hpp"
#include <optional>
namespace brush {
enum class Mode { Raise, Lower, Flatten, Smooth, Slope, Reset };
inline const char* mode_name(Mode m){
 switch(m){case Mode::Raise:return "RAISE";case Mode::Lower:return "LOWER";
 case Mode::Flatten:return "FLATTEN";case Mode::Smooth:return "SMOOTH";case Mode::Slope:return "SLOPE";case Mode::Reset:return "RESET";}
 return "UNKNOWN";
}
inline bool valid_mode(Mode m){return m>=Mode::Raise&&m<=Mode::Reset;}
inline Mode next_mode(Mode m){return valid_mode(m)&&m!=Mode::Reset?static_cast<Mode>(int(m)+1):Mode::Raise;}
inline bool valid_height(double z){return std::isfinite(z)&&std::abs(z)<=10000.;}
inline bool valid_anchor(at::Vec p){return at::inside(p.x,p.y)&&valid_height(p.z);}
constexpr double MinRampLength=2.,MaxRampLength=128.;
struct Ramp {
 std::optional<at::Vec> a,b;
 double length()const{return a&&b?std::hypot(b->x-a->x,b->y-a->y):0.;}
 bool ready()const{
  if(!a||!b||!valid_anchor(*a)||!valid_anchor(*b))return false;
  const auto l=length();return l>=MinRampLength&&l<=MaxRampLength;
 }
 double grade()const{return ready()?(b->z-a->z)/length():0.;}
 double height(double x,double y)const{
  if(!ready()||!std::isfinite(x)||!std::isfinite(y))return std::numeric_limits<double>::quiet_NaN();
  const double dx=b->x-a->x,dy=b->y-a->y;
  const double t=std::clamp(((x-a->x)*dx+(y-a->y)*dy)/(dx*dx+dy*dy),0.,1.);
  return a->z+(b->z-a->z)*t;
 }
};
struct Tool {
 Mode mode=Mode::Raise;double strength=.25;
 std::optional<double> level;
 Ramp ramp{};
};
enum class Capture { Rejected, Level, Start, End };
struct Controls {
 Mode mode=Mode::Raise;
 std::optional<double> level;
 Ramp ramp{};
 void reset(){mode=Mode::Raise;level.reset();ramp={};}
 void cycle(){mode=next_mode(mode);}
 Capture pick(at::Vec p){
  if(!valid_anchor(p))return Capture::Rejected;
  level=p.z;mode=Mode::Flatten;return Capture::Level;
 }
 Capture capture(at::Vec p){
  if(!valid_anchor(p))return Capture::Rejected;
  if(!ramp.a||ramp.b){ramp.a=p;ramp.b.reset();mode=Mode::Slope;return Capture::Start;}
  Ramp candidate=ramp;candidate.b=p;
  if(!candidate.ready())return Capture::Rejected;
  ramp=candidate;mode=Mode::Slope;return Capture::End;
 }
 Tool tool(double strength,bool lowerShortcut=false)const{
  return {lowerShortcut?Mode::Lower:mode,strength,level,ramp};
 }
};
// Full-strength central disc for Flatten / Slope; smooth transition at the rim.
inline double platform_weight(double d,double r){
 if(!(d<r)||!(r>0))return 0.;
 const double inner=.6*r;if(d<=inner)return 1.;
 const double t=(r-d)/(r-inner);return t*t*(3.-2.*t);
}
// Interpolates toward a target without overshooting in continuous height space.
// Quantization of unsigned 12-bit height codes is handled in the common writer.
inline double toward(double current,double target,double strength,double weight){
 return std::clamp(target-current,-strength,strength)*weight;
}
}
