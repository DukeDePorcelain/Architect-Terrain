#include "flight_core.hpp"
#include "menu.hpp"
#include <cstdio>
#include <cstdlib>
#define CHECK(x) do{if(!(x)){std::fprintf(stderr,"FAIL line %d: %s\n",__LINE__,#x);std::abort();}}while(0)
int main(){
 using namespace flight;
 at::Camera c{{2020,1850,78},{1,0,0},{0,1,0},{0,0,1},1.2,.8};
 Pose p;CHECK(p.begin(c));CHECK(same_pose(c,p.camera(c.tanX,c.tanY)));
 p.step({true},0,0,.05);CHECK(std::abs(p.pos.y-1850.2)<1e-8);
 p.step({false,true},0,0,.05);CHECK(std::abs(p.pos.y-1850)<1e-8);
 const auto start=p.pos;p.step({true,false,false,true},0,0,.05);
 auto d=p.pos-start;CHECK(std::abs(std::sqrt(at::dot(d,d))-.2)<1e-8);
 p.step({},150,-80,.05);CHECK(at::camera_ok(p.camera(1.2,.8)));
 for(int i=0;i<1000;i++)p.step({true},100,-100,.05);
 CHECK(p.pitch<=1.553343&&at::camera_ok(p.camera(1.2,.8)));
 p.change_speed(200);CHECK(p.speed==6);p.change_speed(-100);CHECK(p.speed==0);
 p.change_speed(6);for(int i=0;i<1000;i++)p.step({true,false,false,false,true,false,true},0,0,1);
 CHECK(std::hypot(p.pos.x-p.origin.x,p.pos.y-p.origin.y)<=RangeXY+1e-7);
 CHECK(p.pos.z<=p.origin.z+RangeZ);
 Pose painting;CHECK(painting.begin(c));painting.change_speed(6);painting.step({true,false,false,false,false,false,true,true},0,0,.05);CHECK(std::abs(painting.pos.y-c.pos.y-.2)<1e-8);
 const auto saved=p.pos;p.step({true},NAN,0,.1);CHECK(at::dot(saved-p.pos,saved-p.pos)==0);
 c.pos.x=4095.9;CHECK(p.begin(c));for(int i=0;i<100;i++)p.step({false,false,false,true},0,0,.1);
 CHECK(p.pos.x<4096);c.pos.x=-1;CHECK(!p.begin(c));
 auto m=matrix(p.camera(1.2,.8));float raw[29]{};std::copy(m.begin(),m.end(),raw);
 raw[12]=1.1f;raw[20]=-.12f;raw[21]=.1f;raw[22]=.08f;raw[24]=1.;raw[27]=500.;
 at::Camera read{};CHECK(parse_camera(raw,read)&&lens_ok(raw));CHECK(same_pose(read,p.camera(1.2,.8)));
 raw[27]=0;CHECK(!lens_ok(raw));raw[21]=0;CHECK(!parse_camera(raw,read));
 StampGate gate;CHECK(!gate.tick(true,true,0));CHECK(!gate.tick(false,true,1));CHECK(gate.tick(true,true,2));
 CHECK(!gate.tick(true,true,300));CHECK(gate.tick(true,true,352));CHECK(gate.tick(true,true,10000));CHECK(!gate.tick(true,true,10001));
 gate.failed();CHECK(!gate.tick(true,true,20000));CHECK(!gate.tick(false,true,20001));CHECK(gate.tick(true,true,20002));
 CHECK(!gate.tick(true,false,21000));CHECK(!gate.tick(true,true,22000));CHECK(!gate.tick(false,true,22001));CHECK(gate.tick(true,true,22002));
 for(unsigned i=0;i<0x2000;i++)CHECK(ordinary_event(i));
 CHECK(!ordinary_event(0x2001)&&!ordinary_event(0x2002)&&!ordinary_event(0xffffffffu));
 PanelPoint cursor;CHECK(cursor.tool()==4);cursor.move(-2000,2000);CHECK(cursor.tool()==3);cursor.move(2000,0);CHECK(cursor.tool()==5);
 at::Camera rayCam{{2020,1850,78},{1,0,0},{0,1,0},{0,0,1},1.2,.8};
 auto dRay=cursor_ray(rayCam,.2,.7);at::Screen screen{};CHECK(at::project(rayCam,rayCam.pos+dRay*10.,screen));CHECK(std::abs(screen.x-.2)<1e-8&&std::abs(screen.y-.7)<1e-8);
 CHECK(menu::screen_hit(50./1920,60./1080,1920,1080)==0);CHECK(menu::screen_hit(610./1920,60./1080,1920,1080)==-1);CHECK(!menu::screen_panel(.5,.5,1920,1080));
 CHECK(pressed(1)&&!pressed(2)&&!pressed(8));
 std::puts("PASS flight pose, normalized motion, dt/speed/range limits, native matrix/lens, six tools, bounded held strokes and release/failure gates");
}
