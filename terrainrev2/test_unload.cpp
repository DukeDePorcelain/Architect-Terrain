#include "unload_core.hpp"
#include <cassert>
#include <limits>
int main(){
 using namespace unload;
 Box b{};assert(bounds({2048,1792,70,2112,1856,12,70},32,28,b));assert(b[5]==82);
 assert(distance({2080,1824,75},b)==0);assert(distance({2624,1824,75},b)==512);
 assert(distance({2624,1824,85},b)>512);
 assert(!bounds({0,0,0,1,1,1,1},32,28,b));
 assert(reason(true,true,1,16,600,true)==Age);assert(reason(true,true,1,17,512,true)==Distance);
 assert(reason(true,true,1,17,513,true)==Eligible);assert(reason(true,true,1,17,513,false)==NoMesh);
 assert(reason(true,false,1,100,900,true)==PassExcluded);assert(reason(true,true,0,100,900,true)==SurfaceDisabled);
 assert(reason(false,true,1,100,900,true)==Unknown);assert(reason(true,true,-1,100,900,true)==Unknown);
 assert(age(100,120)==0);assert(age(100,83)==17);int32_t s=0;assert(timer_seconds(10000000,1e-5f,s)&&s==100);
 assert(!timer_seconds(-1e9,1e-5f,s));
 Cursor c{0,64,0,32};auto w=window(c,6,32,28);assert(w.valid&&w.contains&&w.end.y==32);
 assert(!window(c,6,32,0).contains);assert(!window({0,32,0,0},6,0,0).valid);
 assert(eq(step({6,64,0,0},6),{0,64,0,0}));assert(eq(step({0,64,63,63},6),{1,64,0,0}));
 assert(window({6,64,0,0},6,0,0).contains);
 Cursor start{0,64,0,0},cur=start;unsigned hits=0;
 for(unsigned i=0;i<5461;++i){
  auto w=window(cur,6,32,28);assert(w.valid);hits+=w.contains;
  cur=step(cur,6);
 }
 assert(eq(cur,start)&&hits==32);

}
