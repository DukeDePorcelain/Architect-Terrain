#pragma once
#include "construction_wire.hpp"
#include <mutex>
#include <atomic>
#include <utility>
// Only main render callback accesses game console; worker exchanges plain packets.
namespace construction_bridge {
using namespace construction;
using Find=uintptr_t(*)(uintptr_t,const char*);
using Register=uintptr_t(*)(uintptr_t,const char*,int,int,const char*,void*);
struct Anchor{uint32_t rva;const char* hex;};
static constexpr Anchor anchors[]={
 {0xb9baa4,"48895c24184889542410555657415641574883ec30488bea488bf94881c1c0000000488d542468458bf1458bf8e856f6ffff"},
 {0xb9bb43,"488d05ee2aee0244897b48488903"},
 {0x9df788,"48895c240848897424184889542410574883ec40488bfa488bf14885d2753c48"},
 {0x9df828,"488d8ec0000000e860849dff488b5c2430807b19007592488b5320488bcfff1574450203"},
 {0x9ae640,"488b4120488b80a8000000c3"},
 {0x1a723b0,"8b4148c3"},{0x1a73610,"48634148c3"}
};
static std::mutex mutex;
static Channel channel;
static Target target{};
static bool supported=false,registered=false,failed=false;
static std::atomic<bool> needsTick{false};
static Find find_fn=nullptr;static Register register_fn=nullptr;
static uintptr_t console=0,base=0;
static uint64_t last=0;
static int ticks=0,previewState=0,aimUid=0,previewReason=0,previewBuildSerial=0,previewCpuMs=-1,protocol=0;
static std::array<int,Count> sentValues{};bool sentValid=false;
static std::array<uintptr_t,Count> objects{};
static bool anchors_ok(uintptr_t b){
 for(auto& a:anchors)if(!match(b+a.rva,a.hex))return false;
 uintptr_t x=0;
 for(auto p:std::array<std::pair<uintptr_t,uintptr_t>,5>{{{VSystem+79*8,0x9ae640},{0x3dce830+3*8,0xb9baa4},{0x3dce830+23*8,0x9df788},{0x3a7e638+2*8,0x1a723b0},{0x3a7e638+3*8,0x1a73610}}})
  if(!get(b+p.first,x)||x!=b+p.second)return false;
 return true;
}
static void init(uintptr_t b){std::lock_guard<std::mutex> l(mutex);base=b;supported=anchors_ok(b);if(supported){find_fn=reinterpret_cast<Find>(base+0x9df788);register_fn=reinterpret_cast<Register>(base+0xb9baa4);}}
static bool wanted(){return needsTick.load();}
static bool begin(uint64_t now,int epoch=0){
 std::lock_guard<std::mutex> l(mutex);
 if(!supported||failed)return false;
 channel.start(now);previewState=aimUid=previewReason=previewBuildSerial=0;previewCpuMs=-1;protocol=0;target={};target.epoch=epoch;needsTick=true;return true;
}
static void stop(){std::lock_guard<std::mutex> l(mutex);channel.stop();protocol=0;target={};}
struct Status{bool supported,ready,busy,fault;int result,session,sequence;Completion completed;int preview,aimUid,previewReason,previewBuildSerial,previewCpuMs,protocol;};
static Status status(){std::lock_guard<std::mutex> l(mutex);return {supported&&!failed,channel.ready(),channel.busy(),channel.fault()||failed,channel.result(),channel.session(),channel.sequence(),channel.completion(),previewState,aimUid,previewReason,previewBuildSerial,previewCpuMs,protocol};}
static void update(Target t,uint64_t now){std::lock_guard<std::mutex> l(mutex);target=t;channel.pulse(now);}
static bool command(int op,int arg,Target t,uint64_t now){
 std::lock_guard<std::mutex> l(mutex);if(extension_op(op)&&protocol!=SceneProtocol)return false;return channel.send(op,arg,t,now);
}
static bool valid_object(uintptr_t v){
 uintptr_t vt=0;return v&&get(v,vt)&&vt==base+0x3a7e638&&writable(v+0x48,sizeof(int));
}
static void store(Field f,int value){InterlockedExchange(reinterpret_cast<volatile LONG*>(objects[f]+0x48),LONG(value));}
static bool load(Field f,int& value){return get(objects[f]+0x48,value);}
static void main_tick(){
 std::unique_lock<std::mutex> l(mutex,std::try_to_lock);
 if(!l)return;
 if(!supported||failed||(!channel.active()&&!registered)){needsTick=false;return;}
 auto now=GetTickCount64();
 if(now>=last&&now-last<50)return;
 last=now;
 uintptr_t sys=0,env=0,c=0,vt=0;int state=-1;
 if(!system_read(base,sys,state)||!get(sys+0x20,env)||!env||!get(env+0xa8,c)||!c||!get(c,vt)||vt!=base+0x3dce830||!anchors_ok(base)){
  // Don't dereference a vanished console. Lua heartbeat closes the ghost.
  channel.stop();registered=false;console=0;objects={};needsTick=false;return;
 }
 if(console!=c){registered=false;objects={};console=c;sentValid=false;}
 auto find=find_fn;auto reg=register_fn;
 if(!registered){
  if(!channel.active()||state!=13)return;
  // Names/help are static storage in this pinned module. Fresh independent
  // namespace; never replace any existing game/other mod variable.
  for(int i=0;i<Count;i++){
   uintptr_t v=find(c,names[i]);
   if(v){ // only accept our previous registrations, never an unknown owner
    if(objects[i]!=v){failed=true;channel.stop();return;}
   }else v=reg(c,names[i],0,0,"Architect Alpha18 local editor bridge",nullptr);
   if(!valid_object(v)||find(c,names[i])!=v){failed=true;channel.stop();return;}
   objects[i]=v;
  }
  registered=true;sentValid=false;store(Active,0);store(Ready,0);store(Ack,0);store(Reason,0);store(Protocol,0);
 }
 // Verify console membership and live object type before any read/write.
 for(int i=0;i<Count;i++)if(find(c,names[i])!=objects[i]||!valid_object(objects[i])){
  failed=true;channel.stop();registered=false;return;
 }
 bool capture=state==13&&freecam::active.load()&&freecam::lease()&&
   now>=freecam::lastApplied.load()&&now-freecam::lastApplied.load()<500;
 if(!capture||!channel.live(now)){sentValid=false;store(Active,0);channel.stop();needsTick=false;return;}
 int ready=0,ack=0,result=0,reason=0,receipt=0;if(!load(Ready,ready)||!load(Ack,ack)||!load(Result,result)||!load(Reason,reason)||!load(Receipt,receipt)||!load(PreviewState,previewState)||!load(AimUid,aimUid)||!load(PreviewReason,previewReason)||!load(PreviewBuildSerial,previewBuildSerial)||!load(PreviewCpuMs,previewCpuMs)||!load(Protocol,protocol)){store(Active,0);channel.stop();return;}
 if(ready!=channel.session())protocol=0;
 channel.observe(ready,ack,result,now,reason,receipt);
 if(ticks>=16000000)ticks=0;
 auto values=channel.wire(target,++ticks,now);
 if(!values[Active]){store(Active,0);needsTick=false;return;}
 // Commit seq after all args and coordinates. Lua timer runs on game main thread.
 for(int i=Session;i<Ack;i++)if(i!=Seq&&i!=Tick&&(!sentValid||values[i]!=sentValues[i]))store(static_cast<Field>(i),values[i]);
 sentValues=values;sentValid=true;
 store(Tick,values[Tick]);store(Seq,values[Seq]);store(Active,1);
}
static Target make_target(const at::Camera& cam, const at::RayHit& hit,bool aim,bool panel){
 Target out{};out.panel=panel;
 const bool pose=quantize(cam.pos.x,1000,out.px)&&quantize(cam.pos.y,1000,out.py)&&quantize(cam.pos.z,1000,out.pz)&&
  quantize(cam.forward.x,1000000,out.dx)&&quantize(cam.forward.y,1000000,out.dy)&&quantize(cam.forward.z,1000000,out.dz);
 out.valid=pose&&aim&&quantize(hit.p.x,1000,out.x)&&quantize(hit.p.y,1000,out.y)&&quantize(hit.p.z,1000,out.z);
 return out;
}
}
