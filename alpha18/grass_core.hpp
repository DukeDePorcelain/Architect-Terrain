#pragma once
#include <array>
#include <vector>
#include <map>
#include <set>
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <string_view>
#include "cleanup_filter.hpp"
namespace grass {
// Coordinates in mm, angles in milliradians. Automatic rectangles always
// win over manual discs. Manual operations are evaluated in saved order.
enum Kind { Building=1, Hide=2, Restore=3 };
using Wire=std::array<int,7>; // kind,x,y,z,halfX,halfY,yaw
constexpr size_t MaxMasks=406, BatchSize=4;
// Script GetCVar uses an IEEE float even for integer CVars. Keep all counters
// within its exact integer range. The checksum detects partially written batches.
constexpr int WireLimit=16000000, CheckMod=65521;
inline int checksum(int epoch,int serial,int rev,int total,int offset,const std::vector<Wire>&rows){
 int h=17;
 auto append=[&](int v){int rem=v%CheckMod;if(rem<0)rem+=CheckMod;h=(h*31+rem)%CheckMod;};
 for(int v:{epoch,serial,rev,total,offset})append(v);
 for(const auto&w:rows)for(int v:w)append(v);
 return h;
}
inline bool valid(const Wire&w){
 if(w[0]<Building||w[0]>Restore||w[1]<0||w[1]>=4096000||w[2]<0||w[2]>=4096000||w[3]<-500000||w[3]>2000000||
    w[4]<250||w[4]>32000||w[5]<250||w[5]>32000||w[6]<-7000||w[6]>7000)return false;
 return w[0]==Building||(w[4]==w[5]&&w[4]>=1000&&w[4]<=16000&&w[6]==0);
}
struct Mask{
 Wire w{};double x=0,y=0,z=0,hx=0,hy=0,c=1,s=0;
 explicit Mask(const Wire&v):w(v),x(v[1]/1000.),y(v[2]/1000.),z(v[3]/1000.),hx(v[4]/1000.),hy(v[5]/1000.),c(std::cos(v[6]/1000.)),s(std::sin(v[6]/1000.)){}
 bool contains(double px,double py,double pz)const{
  const auto dx=px-x,dy=py-y;
  if(w[0]==Building)return std::abs(c*dx+s*dy)<=hx&&std::abs(-s*dx+c*dy)<=hy&&pz>=z-3&&pz<=z+1.25;
  return dx*dx+dy*dy<=hx*hx;
 }
};
using Cells=std::map<int,std::vector<Wire>>;
inline Cells index(const std::vector<Wire>&rows){
 Cells out;
 for(const auto&w:rows){
  Mask m(w);
  double ex=m.hx,ey=m.hy;
  if(w[0]==Building){ex=std::abs(m.c)*m.hx+std::abs(m.s)*m.hy;ey=std::abs(m.s)*m.hx+std::abs(m.c)*m.hy;}
  for(int x=std::max(0,int(std::floor((m.x-ex)/16)));x<=std::min(255,int(std::floor((m.x+ex)/16)));++x)
   for(int y=std::max(0,int(std::floor((m.y-ey)/16)));y<=std::min(255,int(std::floor((m.y+ey)/16)));++y)out[x*256+y].push_back(w);
 }
 return out;
}
inline std::set<int> changed(const Cells&a,const Cells&b){
 std::set<int> out;for(auto&kv:a){auto it=b.find(kv.first);if(it==b.end()||it->second!=kv.second)out.insert(kv.first);}
 for(auto&kv:b){auto it=a.find(kv.first);if(it==a.end()||it->second!=kv.second)out.insert(kv.first);}return out;
}
inline bool hidden(const std::vector<Mask>&m,double x,double y,double z){
 bool hide=false;
 for(auto&v:m)if(v.contains(x,y,z)){if(v.w[0]==Building)return true;hide=v.w[0]==Hide;}
 return hide;
}
inline bool eligible(std::string_view p){
 if(architect_cleanup::eligible(p))return true;
 constexpr std::string_view small[]={
 "objects/natural/vegetation/bushes/corylus/corylus_small_a.cgf",
 "objects/natural/vegetation/bushes/crataegus/crataegus_small_a.cgf",
 "objects/natural/vegetation/bushes/prunus_spinosa/prunus_spinosa_small_a.cgf",
 "objects/natural/vegetation/bushes/sambucus_nigra/sambucus_nigra_small_a.cgf",
 "objects/natural/vegetation/bushes/sambucus_nigra/sambucus_nigra_small_b.cgf"};
 for(auto v:small)if(p==v)return true;
 return false;
}
// Batch protocol: native receiver accepts exact offsets of a complete
// snapshot. Old active masks survive malformed/interrupted transfers.
class Receiver{
 int rev_=0,total_=0;
 std::vector<Wire> stage_;
public:
 void clear(){rev_=total_=0;stage_.clear();}
 int rev()const{return rev_;}
 int offset()const{return int(stage_.size());}
 bool batch(int revision,int total,int offset,const std::vector<Wire>& rows){
  if(revision<=0||revision>WireLimit||total<0||total>int(MaxMasks)||offset<0||
     rows.size()>BatchSize||offset>total||rows.size()!=std::min(BatchSize,size_t(total-offset)))return false;
  for(auto&w:rows)if(!valid(w))return false;
  if(revision!=rev_){if(revision<rev_||offset!=0)return false;clear();rev_=revision;total_=total;}
  if(total!=total_||offset!=int(stage_.size()))return false;
  stage_.insert(stage_.end(),rows.begin(),rows.end());return true;
 }
 bool done()const{return rev_>0&&int(stage_.size())==total_;}
 const std::vector<Wire>& rows()const{return stage_;}
};
}
