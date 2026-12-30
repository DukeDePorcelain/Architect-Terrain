#include "trace_core.hpp"
#include <cassert>
#include <cstdio>
int main(){
 trace::Area a{};
 assert(trace::select(2074.1,1851.1,a)&&a.sx==32&&a.sy==28&&a.x==24&&a.y==57);
 assert(!trace::select(-1,20,a));assert(!trace::select(NAN,5,a));assert(!trace::select(64,100,a));assert(!trace::select(50,50,a));
 assert(trace::select(2074.1,1851.1,a));
 trace::Words base{},raised{};base.fill((200u<<20)|0x12345);raised=base;
 for(int i=0;i<6;i++)for(int j=0;j<6;j++)raised[(a.x+i)*65+a.y+j]+=10u<<20;
 auto d=trace::compare(base,raised,a,.05f);assert(d.changed==36&&d.inside==36&&!d.outside&&!d.low&&d.lo==10&&d.hi==10&&d.lift);
 assert(trace::hash(base)!=trace::hash(raised));assert(trace::compare(base,base,a,.05f).changed==0);
 raised[0]^=1;d=trace::compare(base,raised,a,.05f);assert(d.changed==37&&d.outside==1&&d.low==1&&!d.lift);
 raised[0]=base[0];raised[(a.x+1)*65+a.y]^=1;assert(!trace::compare(base,raised,a,.05f).lift);
 assert(!trace::compare(raised,base,a,.05f).lift);
 size_t n=9;assert(trace::count({},n)&&!n);
 assert(trace::count({0x10000,0x10010,0x10100},n)&&n==2);
 assert(trace::count({0x10000,0x10000,0x10000},n)&&n==0);
 assert(!trace::count({0,8,8},n));assert(!trace::count({0x10000,0xffff,0x10008},n));
 assert(!trace::count({0x10000,0x10009,0x10010},n));assert(!trace::count({0x10000,0x10010,0x10008},n));
 assert(!trace::count({0x10000,0x10010,0x10000+8*(trace::MaxQueue+1)},n));
 assert(!trace::count({0x10000,UINTPTR_MAX-7,UINTPTR_MAX-7},n));
 assert(!trace::same_vec({1,2,3},{1,2,4}));
 assert(!trace::same_fields({1,2,3,4,5},{1,2,0,4,5}));
 puts("PASS area, 36-word lift, exact rollback, material/outside change, bounded queue headers, field changes");
}
