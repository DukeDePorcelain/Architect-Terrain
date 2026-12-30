#include "height_core.hpp"
#include "bridge_protocol.hpp"
#include "overlay_bounds.hpp"
#include <cstdio>
#define CHECK(v) do{if(!(v)){std::fprintf(stderr,"FAIL line %d: %s\n",__LINE__,#v);return 1;}}while(0)
struct Source {
 unsigned calls=0,finishes=0;ATStatus finalStatus=AT_OK;
 int extent()const{return 4096;}
 ATStatus cell(int x,int y,at::Cell&c){++calls;double z=x+2*y;c={z,z+1,z+2,z+3};return AT_OK;}
 ATStatus finish(){++finishes;return finalStatus;}
};
int main(){
 Source s;ATXY xy[3]={{1.5,2.5},{2,2},{63.99,64.01}};double z[3]={-99,-99,-99};
 CHECK(at::heights_at(s,xy,3,z)==AT_OK&&s.calls==3&&s.finishes==1);
 CHECK(std::abs(z[0]-6.5)<1e-10&&z[1]==6&&std::abs(z[2]-192.01)<1e-8);
 s.finalStatus=AT_CHANGED;z[0]=z[1]=z[2]=-99;
 CHECK(at::heights_at(s,xy,3,z)==AT_CHANGED&&z[0]==-99&&z[2]==-99);
 xy[1].x=4096;CHECK(at::heights_at(s,xy,3,z)==AT_OUTSIDE&&z[0]==-99);
 CHECK(at::heights_at(s,xy,0,z)==AT_BAD_ARGUMENT&&at::heights_at(s,xy,129,z)==AT_BAD_ARGUMENT);
 atbridge::Message m;
 CHECK(atbridge::parse("ARCHT8 P trosecko 2000000 1800000 76000\r",m)&&m.kind=='P'&&m.trosky&&m.playerZ==76);
 CHECK(atbridge::parse("[Lua] ARCHT8 Q 1234 9 trosecko 2 0 1000 2000 3000",m)&&m.count==2&&m.points[1].y==3&&m.seq==9);
 CHECK(atbridge::parse("ARCHT8 P kutnohorsko 0 0 0",m)&&!m.trosky);
 CHECK(!atbridge::parse("ARCHT8 Q 1234 9 trosecko 33 0 0",m));
 CHECK(!atbridge::parse("ARCHT8 Q 1234 9 trosecko 1 0 0 extra",m));
 CHECK(!atbridge::parse("ARCHT8 P trosecko nan 0 0",m));
 CHECK(!atbridge::parse("ARCHT8 P trosecko 20000001 0 0",m));
 std::array<at::Screen,at::RingPoints> points{};std::array<bool,at::RingPoints> visible{};
 auto b=at::overlay_bounds(1920,1080,false,points,visible);
 CHECK(b.width()*b.height()<1920*1080&&b.right>=960+13&&b.bottom>=540+13);
 points[0]={1,1};visible[0]=true;b=at::overlay_bounds(1920,1080,true,points,visible);
 CHECK(b.right==1920&&b.bottom==1080);
 CHECK(at::overlay_bounds(200,100,false,points,visible).width()==0);
 std::puts("PASS: atomic batch publication, rejection, Lua protocol, dirty bounds");
}
