#pragma once
// Separate inbound snapshot lane. Runs even outside freecam. It never writes
// construction command CVars and never invokes engine functions off main thread.
namespace grass_bridge {
enum Field { Epoch, ReqEpoch, Serial, Revision, Offset, Total, Ack, Next, Result, Checksum, LuaState, LuaCount, Data, Count=Data+int(grass::BatchSize)*7 };
static std::array<std::string,Count> names;
static std::array<uintptr_t,Count> objects{};
static bool supported=false,registered=false,failed=false;
static uintptr_t console=0,base=0;
static Layout world{};
static grass::Receiver receiver;
static int epoch=0,seen=0;
static unsigned resetSeen=0;
static uint64_t last=0;
static std::atomic<bool> enabled{false};
static std::atomic<uint64_t> nextDue{0};
static std::atomic<int> applied{0},stateForHud{0};
static std::atomic<int> rxSerial{0},rxRevision{0},rxTotal{0},rxResult{0},rxOffset{0},luaState{0},luaCount{0};
static std::atomic<unsigned> received{0};
static void init(uintptr_t b){
 base=b;supported=construction_bridge::status().supported&&merged_sync::maskSupported;
 const char* head[]={"epoch","request_epoch","serial","revision","offset","total","ack","next","result","checksum","lua_state","lua_count"};
 for(int i=0;i<Data;++i)names[i]=std::string("at18g_")+head[i];
 for(int i=Data;i<Count;++i)names[i]="at18g_d"+std::to_string(i-Data);
 enabled=supported;
}
static bool wanted(){return enabled.load();}
static bool due(){return enabled.load()&&GetTickCount64()>=nextDue.load();}
static void store(int f,int v){InterlockedExchange(reinterpret_cast<volatile LONG*>(objects[f]+0x48),LONG(v));}
static bool load(int f,int&v){return get(objects[f]+0x48,v);}
static void invalidate(){
 world={};receiver.clear();seen=0;applied=0;
 if(epoch>=grass::WireLimit)epoch=0;++epoch;stateForHud=0;rxSerial=rxRevision=rxTotal=rxResult=rxOffset=0;luaState=luaCount=0;
}
static void main_tick(){
 if(!enabled)return;
 const auto now=GetTickCount64();if(now<nextDue.load())return;last=now;nextDue=now+(luaState.load()==1?25:80);
 uintptr_t sys=0,env=0,c=0,vt=0;int state=-1;
 if(!system_read(base,sys,state)||!get(sys+0x20,env)||!env||!get(env+0xa8,c)||!c||!get(c,vt)||vt!=base+0x3dce830||!construction_bridge::anchors_ok(base)){
  if(world.terrain)invalidate();
  registered=false;console=0;objects={};return;
 }
 if(console!=c){registered=false;console=c;objects={};invalidate();}
 auto find=construction_bridge::find_fn;auto reg=construction_bridge::register_fn;
 if(!registered){
  if(state!=13)return;
  for(int i=0;i<Count;++i){
   uintptr_t v=find(c,names[i].c_str());
   if(v){if(objects[i]!=v){failed=true;enabled=false;stateForHud=-1;return;}}
   else v=reg(c,names[i].c_str(),0,0,"Architect Alpha18 Rev5 vegetation snapshot",nullptr);
   if(!construction_bridge::valid_object(v)||find(c,names[i].c_str())!=v){failed=true;enabled=false;stateForHud=-1;return;}
   objects[i]=v;
  }
  registered=true;store(Epoch,0);store(Ack,0);store(Result,0);store(Next,0);
 }
 // Read the script status even while no batch is submitted. This tells a
 // transport write failure from an empty or rejected native snapshot.
 for(auto f:{LuaState,LuaCount}){
  int value=0;
  if(find(c,names[f].c_str())==objects[f]&&construction_bridge::valid_object(objects[f])&&load(f,value)){
   if(f==LuaState)luaState=value;else luaCount=value;
  }
 }
 // Idle lane only needs epoch and serial. Verify all fields before receiving any batch.
 int probe=0;
 if(find(c,names[Serial].c_str())!=objects[Serial]||!construction_bridge::valid_object(objects[Serial])||!load(Serial,probe)){enabled=false;stateForHud=-1;return;}
 const bool idle=probe==seen&&world.terrain&&state==13&&resetSeen==merged_sync::worldSerial.load();
 if(idle){Runtime check{};check.base=base;Layout current{};if(check.current(current)&&same(current,world))return;}
 for(int i=0;i<Count;++i)if(find(c,names[i].c_str())!=objects[i]||!construction_bridge::valid_object(objects[i])){
  failed=true;enabled=false;stateForHud=-1;return;
 }
 Runtime rt{};rt.base=base;Layout live{};
 if(state!=13||!rt.current(live)){
  if(world.terrain)invalidate();store(Epoch,0);return;
 }
 // merged_sync reset counter is monotonic for this purpose (separate from
 // its periodically drained diagnostic counters).
 const auto reset=merged_sync::worldSerial.load();
 if(!world.terrain||!same(world,live)||resetSeen!=reset){
  invalidate();world=live;resetSeen=reset;store(Ack,0);store(Next,0);store(Result,0);
 }
 store(Epoch,epoch);
 int req=0,serial=0,rev=0,offset=0,total=0,hash=0;
 if(!load(ReqEpoch,req)||req!=epoch||!load(Serial,serial)||serial<=0||serial>grass::WireLimit||serial<=seen)return;
 if(!load(Revision,rev)||!load(Offset,offset)||!load(Total,total)||!load(Checksum,hash))return;
 int result=-1;
 if(total>=0&&total<=int(grass::MaxMasks)&&offset>=0&&offset<=total){
  std::vector<grass::Wire> batch(static_cast<size_t>(std::min<int>(int(grass::BatchSize),total-offset)));
  bool valid=true;
  for(size_t i=0;i<batch.size();++i)for(int j=0;j<7;++j)valid=load(Data+int(i)*7+j,batch[i][j])&&valid;
  int req2=0,serial2=0;
  if(!valid||!load(ReqEpoch,req2)||req2!=req||!load(Serial,serial2)||serial2!=serial)return;
  if(hash!=grass::checksum(req,serial,rev,total,offset,batch))result=-2;
  else if(receiver.batch(rev,total,offset,batch)){
   result=1;
   if(receiver.done()){
    if(merged_sync::set_masks(live,receiver.rows())){result=2;applied=int(receiver.rows().size());stateForHud=1;resetSeen=merged_sync::worldSerial.load();}
    else result=-3;
   }
  }
 }
 if(result<0){receiver.clear();++merged_sync::maskRefused;stateForHud=-1;}
 seen=serial;rxSerial=serial;rxRevision=rev;rxTotal=total;rxOffset=offset;rxResult=result;++received;
 store(Next,receiver.offset());store(Result,result);store(Ack,serial);
}
}
