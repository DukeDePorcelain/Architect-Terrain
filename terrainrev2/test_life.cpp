#include "life_core.hpp"
#include <cassert>
#include <thread>
#include <set>
#include <cstdio>
int main(){
 static_assert(!life::write_allowed());
 assert(life::deferred(0x57f5ec)&&!life::deferred(0x57f5eb));
 assert(life::known_thread(5,5)&&!life::known_thread(5,0)&&!life::known_thread(0,0));
 static life::Buffer<4096> b;life::Event e{};
 assert(!b.get(0,e));
 std::array<std::thread,4> t;
 for(unsigned i=0;i<4;i++)t[i]=std::thread([&,i]{for(unsigned j=0;j<1024;j++){
  life::Event v{};v.id=i*1024+j;v.self=v.id+0x1000;v.kind=life::Kind::ReleaseZero;assert(b.put(v));
 }});
 for(auto&x:t)x.join();
 std::set<uint64_t> ids;
 for(unsigned i=0;i<4096;i++){assert(b.get(i,e));assert(e.self==e.id+0x1000);ids.insert(e.id);}
 assert(ids.size()==4096);assert(!b.put(e));assert(!b.get(4096,e));assert(b.next==4097);
 puts("mesh lifetime buffer, thread classification, hard-disabled mutation: PASS");
}
