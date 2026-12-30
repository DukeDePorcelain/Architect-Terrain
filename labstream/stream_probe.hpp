#pragma once
#include "lab_core.hpp"
#include "height_api.h"
#include <sstream>
#include <string>
#include <locale>
namespace streamprobe {
struct Player { double x=0,y=0,z=0; bool valid=false; };
inline Player parse(const std::string& line){
 auto p=line.find("ARCHT8 P "); if(p==std::string::npos)return {};
 std::istringstream s(line.substr(p+9));s.imbue(std::locale::classic());
 std::string map; long long x,y,z;
 if(!(s>>map>>x>>y>>z)||map!="trosecko"||x<0||x>=4096000||y<0||y>=4096000||z< -10000000||z>10000000)return {};
 return {x/1000.,y/1000.,z/1000.,true};
}
struct Probe {ATXY xy{};double original=0,expected=0;};
inline Probe center(const lab::Plan& p,const Node& n){
 double x=p.a.x+2.5,y=p.a.y+2.5;
 return {{p.a.sx*64+x,p.a.sy*64+y},lab::sample_height(n,p.before,x,y),lab::sample_height(n,p.after,x,y)};
}
inline double distance(const Player& p,const Probe& q){return p.valid?std::hypot(p.x-q.xy.x,p.y-q.xy.y):NAN;}
}
