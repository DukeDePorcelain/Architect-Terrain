#pragma once
#include <atomic>
#include <array>
#include <cstdint>
#include <cstddef>
namespace frame {
enum class Boundary:uint8_t {ActionEnter, ActionLeave, RenderEnter, RenderLeave};
struct Event {
 uint64_t tick=0, call=0, action=0;
 uintptr_t caller=0, instance=0, terrain=0, root=0, dispatcher=0;
 uint32_t tid=0, mainTid=0, waiting=0, running=0;
 Boundary kind=Boundary::ActionEnter;
 bool snapshot=false, nativePath=false;
};
enum class Gate {WrongThread, NoNativePath, NoWorkerOwnership, NoRenderFence, NoLifetime, Disabled};
constexpr Gate gate(bool main,bool path,bool worker=false,bool render=false,bool lifetime=false){
 return !main?Gate::WrongThread:!path?Gate::NoNativePath:!worker?Gate::NoWorkerOwnership:
 !render?Gate::NoRenderFence:!lifetime?Gate::NoLifetime:Gate::Disabled;
}
template<size_t N> struct Buffer {
 struct Slot {std::atomic<bool> ready{false};Event value{};};
 std::array<Slot,N> slots{};
 std::atomic<uint64_t> next{0};
 bool put(const Event&e) noexcept {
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
}
