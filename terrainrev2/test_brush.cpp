#include "brush_core.hpp"
#include <cassert>
#include <cstdio>
using namespace brush;
int main(){
 Format f{100,.05};Image src{};for(size_t i=0;i<Words;++i)src[i]=(1000u<<20)|uint32_t(i);
 Params p{};Plan a{};assert(plan(src,f,p,a)==Status::Ok);
 assert(a.after[index(32,32)]>>20==1010);assert(a.before==src);
 assert(a.after[index(35,32)]==src[index(35,32)]);
 Key key{1,31,29,f};Journal j(key);Image w=src;
 assert(j.apply(key,a,w)==Status::Ok&&w==a.after);assert(j.undo(key,w)==Status::Ok&&w==src);
 assert(j.redo(key,w)==Status::Ok&&w==a.after);
 auto conflict=w;conflict[0]^=1;assert(j.undo(key,conflict)==Status::Conflict&&conflict[0]!=w[0]);
 assert(j.undo(Key{2,31,29,f},w)==Status::Conflict);assert(j.undo(key,w)==Status::Ok);
 p.mode=Mode::Lower;Plan b{};assert(plan(src,f,p,b)==Status::Ok);assert(b.after[index(32,32)]>>20==990);
 assert(j.apply(key,b,w)==Status::Ok&&j.redo_count()==0&&w==b.after);
 p.mode=Mode::Flatten;p.level=149.8;Plan c{};assert(plan(src,f,p,c)==Status::Ok);assert(c.after[index(32,32)]>>20==996);
 p.mode=Mode::Smooth;auto peak=src;peak[index(32,32)]=(1100u<<20)|(src[index(32,32)]&MaterialMask);
 assert(plan(peak,f,p,c)==Status::Ok&&c.after[index(32,32)]>>20==1090);
 assert(plan(src,f,p,c)==Status::NoChange);
 for(auto* q:{&a,&b,&c})for(size_t i=0;i<Words;++i)assert((q->before[i]&MaterialMask)==(q->after[i]&MaterialMask));
 p.x=2;assert(plan(src,f,p,c)==Status::Edge);p.x=32;p.radius=NAN;assert(plan(src,f,p,c)==Status::Invalid);
 p.radius=3;p.mode=Mode::Lower;Image low{};assert(plan(low,f,p,c)==Status::Overflow);
 p.mode=Mode::Raise;Image high{};high.fill(0xfff00000);assert(plan(high,f,p,c)==Status::Overflow);
 p.strength=.5;p.radius=30;assert(plan(src,f,p,c)==Status::Ok);assert(c.after[0]==src[0]);
 Journal limit(key);w=src;p.radius=3;for(int i=0;i<20;++i){assert(plan(w,f,p,c)==Status::Ok);assert(limit.apply(key,c,w)==Status::Ok);}
 assert(limit.undo_count()==16);for(int i=0;i<16;++i)assert(limit.undo(key,w)==Status::Ok);assert(limit.undo(key,w)==Status::Empty);
 puts("PASS brush math, edge/overflow/invalid refusal, material bits, journal rollback/redo/branch/conflict/cap");
}
