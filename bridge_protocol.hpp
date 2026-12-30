#pragma once
#include "height_api.h"
#include <charconv>
#include <string>
#include <string_view>
#include <array>
namespace atbridge {
constexpr unsigned LuaMax=32;
struct Message {
 char kind=0;
 uint64_t session=0,seq=0;
 bool trosky=false;
 unsigned count=0;
 std::array<ATXY,LuaMax> points{};
 double playerZ=0;
};
inline bool token(std::string_view&in,std::string_view&out){
 auto a=in.find_first_not_of(" \t");if(a==in.npos)return false;
 in.remove_prefix(a);auto b=in.find_first_of(" \t");out=in.substr(0,b);
 if(b==in.npos)in={};else in.remove_prefix(b);
 return true;
}
template<class T> bool integer(std::string_view&in,T&v){
 std::string_view t;if(!token(in,t))return false;
 auto r=std::from_chars(t.data(),t.data()+t.size(),v);
 return r.ec==std::errc{}&&r.ptr==t.data()+t.size();
}
inline bool mm(std::string_view&in,double&v){
 int value=0;if(!integer(in,value)||value< -20000000||value>20000000)return false;
 v=double(value)/1000.;return true;
}
inline bool parse(std::string_view line,Message&out){
 if(line.size()>4096)return false;
 if(!line.empty()&&line.back()=='\r')line.remove_suffix(1);
 auto pos=line.find("ARCHT8 ");if(pos==line.npos)return false;
 // Accept a log prefix, not an arbitrary payload embedded inside another message.
 if(pos&&line[pos-1]!=' '&&line[pos-1]!='\t'&&line[pos-1]!=']')return false;
 line.remove_prefix(pos+7);Message m{};std::string_view t;
 if(!token(line,t)||t.size()!=1||(t[0]!='P'&&t[0]!='Q'))return false;
 m.kind=t[0];
 if(m.kind=='Q'&&(!integer(line,m.session)||!integer(line,m.seq)||!m.session||!m.seq||m.seq>2000000000ull))return false;
 if(!token(line,t)||(t!="trosecko"&&t!="kutnohorsko"&&t!="unknown"))return false;
 m.trosky=t=="trosecko";
 if(m.kind=='P'){
  m.count=1;if(!mm(line,m.points[0].x)||!mm(line,m.points[0].y)||!mm(line,m.playerZ))return false;
 }else{
  if(!integer(line,m.count)||!m.count||m.count>LuaMax)return false;
  for(unsigned i=0;i<m.count;++i)if(!mm(line,m.points[i].x)||!mm(line,m.points[i].y))return false;
 }
 if(token(line,t))return false;
 out=m;return true;
}
}
