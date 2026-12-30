#pragma once
#include <cstdint>
#include <array>
namespace phase {
// These are observation results, not ownership or synchronization primitives.
enum class Gate { NoFrameCallback, WrongThread, NoWorkerFence, NoRenderFence, NoLifetime, Disabled };
struct Evidence {
 bool frameCallback=false, engineThread=false, workerFence=false, renderFence=false, lifetime=false;
};
constexpr Gate gate(const Evidence&e) {
 if(!e.frameCallback)return Gate::NoFrameCallback;
 if(!e.engineThread)return Gate::WrongThread;
 if(!e.workerFence)return Gate::NoWorkerFence;
 if(!e.renderFence)return Gate::NoRenderFence;
 if(!e.lifetime)return Gate::NoLifetime;
 return Gate::Disabled; // deliberately no success value in 10D
}
struct Job {
 uintptr_t node=0, job=0, a=0, b=0;
 uint32_t first=0,second=0;
};
inline bool same(const Job&a,const Job&b){
 return a.node==b.node&&a.job==b.job&&a.a==b.a&&a.b==b.b&&a.first==b.first&&a.second==b.second;
}
struct Statistics {
 unsigned valid=0, rejected=0, busy=0, targetBusy=0, counters=0, counterBusy=0, transitions=0;
 void add(bool ok,bool globalBusy=false,bool localBusy=false,bool observed=false,bool running=false,bool changed=false){
  if(!ok){++rejected;return;}++valid;busy+=globalBusy;targetBusy+=localBusy;counters+=observed;counterBusy+=running;transitions+=changed;
 }
};
// No game pointers are retained as writable locations. A journal operates solely
// on an owned array and can be abandoned on any observation failure.
}
