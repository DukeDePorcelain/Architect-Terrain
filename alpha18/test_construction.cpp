#include "construction_wire.hpp"
#include <cstdio>
#include <cstdlib>
#include <limits>
#define CHECK(v) do{if(!(v)){std::fprintf(stderr,"FAIL line %d: %s\n",__LINE__,#v);std::abort();}}while(0)
int main(){
 using namespace construction;
 Channel c;Target a{};a.x=12345;a.valid=true;
 CHECK(!c.send(Place,0,a,1));c.start(100);CHECK(c.active()&&!c.ready());
 auto w=c.wire(a,1,100);CHECK(w[Active]==1&&w[Session]==1&&w[Seq]==0);
 c.observe(1,0,0,120);CHECK(c.ready());
 CHECK(c.send(Place,0,a,125));CHECK(!c.send(Delete,0,a,125));CHECK(c.busy());
 Target b=a;b.x=456;
 w=c.wire(b,2,130);CHECK(w[X]==12345&&w[Seq]==1&&w[Op]==Place);
 c.observe(0,1,1,140);CHECK(c.busy());c.observe(1,1,1,150);CHECK(!c.busy()&&c.result()==1);CHECK(c.completion().event==1&&c.completion().packet.seq==1&&c.completion().packet.op==Place);
 w=c.wire(b,3,155);CHECK(w[X]==456&&w[Op]==0&&w[Seq]==1);
 CHECK(c.send(GrassHide,4,b,160));c.observe(1,2,1,170);CHECK(c.completion().event==2&&c.completion().packet.op==GrassHide&&c.completion().result==1);
 CHECK(c.send(Move,0,b,180));c.pulse(1500);c.observe(1,1,1,1500);CHECK(c.fault()&&!c.ready());CHECK(c.completion().event==3&&c.completion().result==-2);
 CHECK(c.wire(b,4,1500)[Active]==0);c.stop();c.start(1600);CHECK(c.session()==2&&!c.ready());
 c.observe(2,0,0,1620);CHECK(c.ready());CHECK(c.send(Delete,0,b,1630));
 CHECK(!c.live(2000));CHECK(c.wire(b,5,2000)[Active]==0);c.stop();CHECK(!c.active());CHECK(c.completion().event==4&&c.completion().result==-3);
 c.start(3000);c.observe(3,0,0,3100);b.epoch=42;CHECK(c.send(CancelSession,0,b,3120));CHECK(c.wire(b,7,3121)[Epoch]==42);c.pulse(15000);c.observe(3,0,0,15000);CHECK(c.busy());c.observe(3,1,-1,15001,9);CHECK(!c.busy()&&c.completion().reason==9);
 int q=0;CHECK(quantize(1.2345,1000,q)&&q==1235);CHECK(!quantize(std::numeric_limits<double>::quiet_NaN(),1000,q));
 CHECK(!quantize(1e20,1000,q));
 std::puts("PASS: command gate, session, frozen target, ACK, no retries, expiry, finite coordinate encoding");
}
