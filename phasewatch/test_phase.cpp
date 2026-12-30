#include "phase_core.hpp"
#include <cassert>
#include <cstdio>
int main(){
 using namespace phase;
 Evidence e{};
 assert(gate(e)==Gate::NoFrameCallback);
 e.frameCallback=true; assert(gate(e)==Gate::WrongThread);
 e.engineThread=true; assert(gate(e)==Gate::NoWorkerFence);
 e.workerFence=true; assert(gate(e)==Gate::NoRenderFence);
 e.renderFence=true; assert(gate(e)==Gate::NoLifetime);
 e.lifetime=true; assert(gate(e)==Gate::Disabled);
 for(unsigned flags=0;flags<32;++flags){
  Evidence x{bool(flags&1),bool(flags&2),bool(flags&4),bool(flags&8),bool(flags&16)};
  assert(gate(x)==(flags==31?Gate::Disabled:!(flags&1)?Gate::NoFrameCallback:!(flags&2)?Gate::WrongThread:!(flags&4)?Gate::NoWorkerFence:!(flags&8)?Gate::NoRenderFence:Gate::NoLifetime));
 }
 Job a{1,2,3,4,0,1},b=a;
 assert(same(a,b));++b.second;assert(!same(a,b));b=a;++b.job;assert(!same(a,b));
 Statistics s{};s.add(false);s.add(true);s.add(true,true,true,true,true,true);
 assert(s.valid==2&&s.rejected==1&&s.busy==1&&s.targetBusy==1&&s.counters==1&&s.counterBusy==1&&s.transitions==1);
 puts("PASS all 32 gate combinations reject mutation, job counters and statistics");
}
