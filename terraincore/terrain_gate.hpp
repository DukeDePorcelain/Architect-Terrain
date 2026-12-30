#pragma once
#include <cstdint>
#include <cstddef>
#include <atomic>
#include <array>
#include <cmath>
namespace core {
enum class Gate{Build,World,NativeFrame,Target,Release,Destroy,Recreate,JobOwnership,RenderFence,Rollback,Disabled};
struct Evidence{bool build=false,world=false,nativeFrame=false,target=false,release=false,destroy=false,recreate=false,jobOwnership=false,renderFence=false,rollback=false;};
constexpr Gate gate(Evidence e){
 return !e.build?Gate::Build:!e.world?Gate::World:!e.nativeFrame?Gate::NativeFrame:!e.target?Gate::Target:
 !e.release?Gate::Release:!e.destroy?Gate::Destroy:!e.recreate?Gate::Recreate:
 !e.jobOwnership?Gate::JobOwnership:!e.renderFence?Gate::RenderFence:!e.rollback?Gate::Rollback:Gate::Disabled;
}
constexpr bool can_write(Evidence){return false;} // no runtime writer or rebuild entry in this release
inline bool bbox_matches_sector(int x,int y,const std::array<float,6>&b){
 if(x<0||x>=64||y<0||y>=64)return false;
 for(auto v:b)if(!std::isfinite(v))return false;
 return std::abs(b[0]-x*64)<=1&&std::abs(b[1]-y*64)<=1&&
 std::abs(b[3]-(x+1)*64)<=1&&std::abs(b[4]-(y+1)*64)<=1&&b[2]<=b[5];
}
// Bounded address history, single native-frame producer, concurrent observer readers.
// Never remove/reuse a slot. Addresses are candidates, not retained objects.
template<size_t N> class AddressHistory{
 std::array<std::atomic<uintptr_t>,N> slots{};
 std::atomic<size_t> count{0};
 std::atomic<bool> full{false};
public:
 AddressHistory(){for(auto&s:slots)s.store(0,std::memory_order_relaxed);}
 bool contains(uintptr_t p)const{
  if(!p)return false;size_t n=count.load(std::memory_order_acquire);
  for(size_t i=0;i<n;++i)if(slots[i].load(std::memory_order_relaxed)==p)return true;return false;
 }
 bool add(uintptr_t p){
  if(!p||contains(p))return true;size_t n=count.load(std::memory_order_relaxed);
  if(n==N){full.store(true,std::memory_order_relaxed);return false;}
  slots[n].store(p,std::memory_order_relaxed);count.store(n+1,std::memory_order_release);return true;
 }
 size_t size()const{return count.load(std::memory_order_acquire);}
 bool overflow()const{return full.load(std::memory_order_relaxed);}
};
}
