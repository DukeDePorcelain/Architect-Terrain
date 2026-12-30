#pragma once
#include <atomic>
#include <array>
#include <cstdint>
#include <cstddef>
#include "unload_core.hpp"
namespace life {
enum class Kind:uint8_t {FrameEnter, FrameLeave, ReleaseZero, DeleteEnter, DeleteLeave, ReleaseOther, BuildBBox};
struct Event {
 uint64_t begin=0,end=0,id=0;
 uintptr_t self=0,caller=0,targetNode=0,targetOwner=0,targetMesh=0,targetJob=0;
 uint32_t tid=0,main=0,render=0,waiting=0,running=0,flags=0;
 uint8_t buckets=0;
 int32_t releaseResult=0;uint32_t surfaces=0,lastUsed=0;uint64_t surfaceHash=0;float cameraDistance=-1;std::array<float,6> box{};
 bool hasMesh=false,queues=false,bucketsValid=false,targetValid=false,targetBaseMatch=false,targetDetailMatch=false,bboxMatch=false;
 unload::Sample unloadInfo{};
 Kind kind=Kind::FrameEnter;
};
template<size_t N> struct Buffer {
 struct Slot {std::atomic<bool> ready{false};Event value{};};
 std::array<Slot,N> slots{};
 std::atomic<uint64_t> next{0};
 bool put(Event const&e) noexcept {
  auto i=next.fetch_add(1,std::memory_order_relaxed);
  if(i>=N)return false;
  slots[size_t(i)].value=e;
  slots[size_t(i)].ready.store(true,std::memory_order_release);
  return true;
 }
 bool get(size_t i,Event&e)const noexcept{
  if(i>=N||!slots[i].ready.load(std::memory_order_acquire))return false;
  e=slots[i].value;return true;
 }
};
constexpr bool deferred(uintptr_t caller){return caller==0x57f5ec;}
constexpr bool known_thread(uint32_t actual,uint32_t expected){return actual&&expected&&actual==expected;}
constexpr bool write_allowed(){return false;}
}
