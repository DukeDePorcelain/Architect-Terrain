#pragma once
#include <algorithm>
#include <cstdint>
namespace restore_pacing {
// Restoration is discretionary work, never ahead of tools or a moving
// camera. Pace from COMPLETION rather than the stale start of the worker loop.
struct Gate {
 uint64_t next=0;
 uint64_t pressureSince=0;
 unsigned postponed=0;
 void user(uint64_t now){next=std::max(next,now+650);pressureSince=0;}
 bool ready(uint64_t now,unsigned pending){
  if(now<next)return false;
  if(pending>=3){
   if(!pressureSince)pressureSince=now;
   // Still permit occasional progress if far-away/inactive vegetation cells
   // remain queued. No waiting on a job, no starvation from grass alone.
   if(now-pressureSince<2000){next=now+180;++postponed;return false;}
  }
  pressureSince=0;return true;
 }
 void scanned(uint64_t now){next=now+300;}
 void completed(uint64_t now,uint64_t elapsed,unsigned pending,bool ok){
  const auto gap=ok?std::clamp<uint64_t>(300+elapsed+(pending>=3?200:0),350,1000):1000;
  next=now+gap;pressureSince=0;
 }
};
}
