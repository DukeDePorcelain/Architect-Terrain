#include "terrain_gate.hpp"
#include <cassert>
#include <thread>
#include <cstdio>
int main(){
 for(unsigned i=0;i<1024;++i){
  core::Evidence e{bool(i&1),bool(i&2),bool(i&4),bool(i&8),bool(i&16),bool(i&32),bool(i&64),bool(i&128),bool(i&256),bool(i&512)};
  assert(!core::can_write(e));
  unsigned first=0;while(first<10&&(i&(1u<<first)))++first;
  assert(unsigned(core::gate(e))==first);
 }
 std::array<float,6> b{1984,1856,50,2048,1920,80};assert(core::bbox_matches_sector(31,29,b));
 b[3]+=64;assert(!core::bbox_matches_sector(31,29,b));b[3]=NAN;assert(!core::bbox_matches_sector(31,29,b));
 core::AddressHistory<1024> h;assert(!h.contains(0));
 std::atomic<bool> done{false};std::thread reader([&]{while(!done.load()){auto n=h.size();if(n)assert(h.contains(n));}});
 for(uintptr_t i=1;i<=1024;++i){assert(h.add(i));assert(h.contains(i));assert(h.add(i));}
 done.store(true);reader.join();assert(h.size()==1024&&!h.overflow());assert(!h.add(1025)&&h.overflow());assert(!h.contains(1025));
 puts("PASS all 1024 gate masks closed, address history concurrent reads, dedup and overflow");
}
