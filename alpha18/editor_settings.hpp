#pragma once
#include "profile_io.hpp"
namespace editor_settings {
struct Values {
 int radius=4,strength=3,speed=2,mode=0;
 bool operator==(const Values&o)const{return radius==o.radius&&strength==o.strength&&speed==o.speed&&mode==o.mode;}
};
inline bool valid(Values v){return v.radius>=brush::MinRadius&&v.radius<=brush::MaxRadius&&v.strength>=0&&v.strength<=7&&v.speed>=0&&v.speed<=6&&v.mode>=0&&v.mode<=5;}
inline persistence::Bytes encode(Values v){
 if(!valid(v))return {};
 persistence::Bytes b{'A','T','1','8','C','F','G','1',uint8_t(v.radius),uint8_t(v.strength),uint8_t(v.speed),uint8_t(v.mode)};
 persistence::append(b,persistence::checksum(b,b.size()),8);return b;
}
inline bool decode(const persistence::Bytes&b,Values&out){
 if(b.size()!=20)return false;
 Values v{b[8],b[9],b[10],b[11]};
 if(encode(v)!=b)return false;out=v;return true;
}
}
