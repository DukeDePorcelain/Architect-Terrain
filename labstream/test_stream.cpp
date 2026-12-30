#include "stream_probe.hpp"
#include <cassert>
int main(){
 auto p=streamprobe::parse("prefix ARCHT8 P trosecko 1000000 2000000 77000");assert(p.valid&&p.x==1000&&p.y==2000&&p.z==77);
 assert(!streamprobe::parse("ARCHT8 P other 1 2 3").valid);assert(!streamprobe::parse("ARCHT8 P trosecko -1 2 3").valid);
 assert(!streamprobe::parse("ARCHT8 P trosecko 1 2").valid);
 lab::Plan plan{};plan.a={15,31,38,13};Node n{};n.base=70;n.step=.05f;plan.before.fill(0);plan.after.fill(10u<<20);
 auto q=streamprobe::center(plan,n);assert(std::abs(q.expected-q.original-.5)<.001);assert(std::abs(streamprobe::distance(p,q)-std::hypot(1000-q.xy.x,2000-q.xy.y))<.001);
 assert(std::isnan(streamprobe::distance({},q)));
}
