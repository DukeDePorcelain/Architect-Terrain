#include "probe_core.hpp"
#include <thread>
#include <vector>
#include <iostream>
#define CHECK(x) do {if(!(x)){std::cerr<<"FAIL line "<<__LINE__<<"\n";return 1;}}while(0)
int main(){
 using namespace probe;
 uint32_t n=99;
 CHECK(count({},n)&&n==0);CHECK(count({0x10000,0x10008,0x10010},n)&&n==1);
 CHECK(!count({0x10000,0x10010,0x10008},n));CHECK(!count({0x10001,0x10008,0x10010},n));CHECK(!count({0x10000,0x10008,0x30000},n));
 CHECK(!count({0,0,8},n));CHECK(!valid({}));CHECK(valid({1,2,3,4,5,6}));
 CHECK(!valid({1,2,3,4,5,NAN}));CHECK(stage(0x9f2eda)==1&&stage(0x9f2f2e)==2&&!stage(0x9f2f45));
 CHECK(!expired(60099,100)&&expired(60100,100)&&!expired(1,100));CHECK(!rebuild_allowed());
 Buffer<256> b; Event e{}; CHECK(!b.get(0,e));
 // Concurrent reservations cannot overwrite committed slots or exceed capacity.
 std::vector<std::thread> writers; for(unsigned k=0;k<8;++k)writers.emplace_back([&,k]{for(unsigned i=0;i<100;++i){Event v{};v.id=k*100+i+1;v.node=v.id*8; b.put(v);}});
 for(auto&t:writers)t.join();
 CHECK(b.full()&&b.next==256&&b.dropped==544);
 std::array<bool,801> seen{};for(unsigned i=0;i<256;++i){CHECK(b.get(i,e));CHECK(e.id>0&&e.id<=800&&!seen[e.id]&&e.node==e.id*8);seen[e.id]=true;}
 CHECK(!b.get(256,e));CHECK(!b.put(e));CHECK(b.next==256);
 Registry<32> registry{};CHECK(!registry.has(0)&&!registry.has(0x10000));
 CHECK(registry.add(0x10000)&&registry.has(0x10000)&&registry.add(0x10000));
 for(unsigned i=1;i<32;++i)CHECK(registry.add(0x10000+i*16));
 CHECK(!registry.add(0x20000)&&registry.overflow==1);
 // Replay a flood of incidental positive releases; no detail capacity is consumed.
 Capture<8,4> capture;Registry<32> r;
 auto st=r.locate(0x90000,true);CHECK(st);
 std::vector<std::thread> traffic;
 for(unsigned k=0;k<8;++k)traffic.emplace_back([&]{for(unsigned i=0;i<10000;++i){
  st->release_start(false,false,0x396b2e);
  if(st->release_end(false,1)){Event a{},b{};a.kind=Kind::ReleaseEnter;b.kind=Kind::ReleaseLeave;capture.pair(a,b);}
 }});
 for(auto&t:traffic)t.join();
 CHECK(st->releaseEnter==80000&&st->releaseReturn==80000&&st->positive==80000&&st->suppressed==80000);
 CHECK(capture.reserved()==0&&capture.dropped()==0);
 Event a{},z{};a.kind=Kind::Enter;z.kind=Kind::Leave;
 for(unsigned i=0;i<4;++i)CHECK(capture.pair(a,z));
 CHECK(!capture.pair(a,z)&&capture.normal.dropped==2);
 a.kind=Kind::ReleaseEnter;z.kind=Kind::ReleaseLeave;
 CHECK(st->release_end(true,1)&&keep_release(false,0)&&keep_release(false,-1));
 CHECK(capture.pair(a,z));a.kind=Kind::DeleteEnter;z.kind=Kind::DeleteLeave;
 CHECK(capture.pair(a,z));CHECK(!capture.pair(a,z)&&capture.life.dropped==2);
 CHECK(capture.get(8,e)&&e.kind==Kind::ReleaseEnter&&capture.get(11,e)&&e.kind==Kind::DeleteLeave);
 CHECK(capture.reserved()==12&&capture.dropped()==4);
 CHECK(!expired(60099,100)); // saturation cannot shorten session deadline.
 Buffer<3> odd;CHECK(odd.pair(a,z));CHECK(!odd.pair(a,z)&&odd.next==2);CHECK(odd.put(e));
 std::cout<<"probe tests PASS; capacity bytes="<<(sizeof(Capture<>)+sizeof(Registry<>))<<"\n";
}
