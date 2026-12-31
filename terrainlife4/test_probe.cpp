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
 std::cout<<"probe tests PASS; capacity bytes="<<sizeof(Buffer<Capacity>)<<"\n";
}
