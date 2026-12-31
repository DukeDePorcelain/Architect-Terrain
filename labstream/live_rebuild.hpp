#pragma once
#include "lab_core.hpp"
#include <algorithm>
namespace live {
struct Bounds { float min[3],max[3]; };
static_assert(sizeof(Bounds)==24);
enum class State { Idle, Pending, Blocked, Executed };
struct Request {
 Bounds bounds{}; uintptr_t terrain=0,node=0,samples=0; bool undo=false; State state=State::Idle;
 bool prepare(const lab::Plan& p,const Node& n,uintptr_t t,uintptr_t nd,bool restore) {
  if(!t||!nd||!n.samples)return false;
  float lo=INFINITY,hi=-INFINITY;
  for(int x=p.a.x-1;x<=p.a.x+6;++x)for(int y=p.a.y-1;y<=p.a.y+6;++y){
   if(x<0||y<0||x>=lab::Grid||y>=lab::Grid)return false;
   auto i=size_t(x)*lab::Grid+y;float a=0,b=0;
   if(!decode_height(p.before[i],n.base,n.step,a)||!decode_height(p.after[i],n.base,n.step,b))return false;
   lo=std::min(lo,std::min(a,b));hi=std::max(hi,std::max(a,b));
  }
  bounds={{float(p.a.sx*64+p.a.x-1),float(p.a.sy*64+p.a.y-1),lo-1.f},
          {float(p.a.sx*64+p.a.x+6),float(p.a.sy*64+p.a.y+6),hi+1.f}};
  terrain=t;node=nd;samples=n.samples;undo=restore;state=State::Pending;return true;
 }
 void block(){state=State::Blocked;}
};
// Executor contract: phase proof must originate from a verified engine callback.
// A main-thread ID or empty queue alone is not sufficient.
template<class Validate, class Invoke>
bool execute(Request& r, bool exclusive_phase, Validate validate, Invoke invoke) {
 if(r.state!=State::Pending || !exclusive_phase) return false;
 if(!validate(r)){r.block();return false;}
 invoke(r.node); // native nonrecursive path; never manual Release/Delete
 r.state=State::Executed;return true;
}
// No verified exclusive engine callback yet.
inline constexpr bool execution_enabled=false;
}
