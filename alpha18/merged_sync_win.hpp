#pragma once
#include "merged_core.hpp"
#include "refresh_queue.hpp"
#include "grass_core.hpp"
#include <atomic>
#include <tuple>
// Merged vegetation: native stream parser completes before state 5 is published.
// Never mutate an active group's instance buffer, force a cvar, or call a destructor.
namespace merged_sync {
using namespace merged_core;
constexpr uintptr_t ManagerGlobal=0x54950d0, ManagerVT=0x3c239c0, NodeVT=0x40293e0;
constexpr uintptr_t StreamVT=0x4029630, StreamRva=0x76e678, UnloadRva=0x34ee204;
constexpr size_t MaxGroups=128,MaxInstances=65536,MaxList=262144,MaxSectors=512;
using Callback=void(*)(void*,void*,uint32_t);
using Unload=bool(*)(void*);
static uintptr_t base=0;
static Callback original=nullptr;
static std::atomic<bool> installed{false};
static std::mutex mutex;
static Layout world{};
static grass::Cells exclusions;
static std::set<int> maskTouched;
static std::atomic<bool> maskSupported{false};
static std::atomic<unsigned> worldSerial{0};
static std::atomic<unsigned> maskCommits{0},maskChanged{0},maskHidden{0},maskGroups{0},maskUnknown{0},maskRefused{0},crossHidden{0},maskGroundRejected{0};
static int scanCursor=-1;
static std::set<std::string> sampledNames;
static std::vector<std::string> newNames;
// Independently qualified vegetation asset table, distinct from node manager.
static bool mask_anchors(uintptr_t b){
 uintptr_t f=0,phys=0;uint32_t scale=0;
 return match(b+0x76ef3a,"4869d0a0010000488b059061d204488b4810488b3c0a")&&
 match(b+0x34da2a9,"488943188b4e1c894b4c")&&
 match(b+0x1a81a30,"488b81a0000000c3")&&get(b+0x3a2e888+41*8,f)&&f==b+0x1a81a30&&
 match(b+0xcfe016,"418a4506488b0c3b88440a0c488b0c3b8a440a0c88440a0e")&&
 match(b+0x34e82e2,"0fb6470c488d8dd0040000488bd7660f6ec00f5bc0f30f5905e510bb00")&&
 get(b+0x40993e4,scale)&&scale==0x3c800000&&
 get(b+0x3a2e888+69*8,phys)&&phys==b+0x4aa9a4&&
 match(b+0x4aa9ee,"f68178010000204c8be1895424540f85")&&
 match(b+0x4aaa16,"4d8db42428010000897c245c498b5e08448bef492b1e0f57ff48c1fb04");
}
static bool eligible_group(uintptr_t header){
 uintptr_t mgr=0,vt=0,first=0,last=0,obj=0,path=0,first2=0,last2=0,physFirst=0,physLast=0,obj2=0;int kind=-1,kind2=-1;uint32_t flags=0;
 if(!get(base+0x54950d8,mgr)||!mgr||!get(mgr,vt)||vt!=base+0x40293c0||
    !get(mgr+0x10,first)||!get(mgr+0x18,last)||last<first||!first||(last-first)%416||
    (last-first)/416>65536||!get(header+0x4c,kind)||kind<0||size_t(kind)>=(last-first)/416||
    !get(first+size_t(kind)*416,obj)||!obj||!get(obj,vt)||vt!=base+0x3a2e888||
    !get(obj+0xa0,path)||!path)return false;
 std::string name;name.reserve(160);
 for(size_t i=0;i<512;i++){char ch=0;if(!get(path+i,ch))return false;if(!ch)break;
  if(i==511||static_cast<unsigned char>(ch)<32||static_cast<unsigned char>(ch)>126)return false;
  name+=ch=='\\'?'/':ch>='A'&&ch<='Z'?char(ch+32):ch;
 }
 if(!get(mgr+0x10,first2)||!get(mgr+0x18,last2)||first2!=first||last2!=last||
    !get(header+0x4c,kind2)||kind2!=kind||!get(first+size_t(kind)*416,obj2)||obj2!=obj)return false;
 const bool candidate=grass::eligible(name);
 // Physicalize slot 69 walks +128/+130 (16-byte entries) or the compound
 // branch selected by bit 0x20 at +178. Do not hide potential colliders.
 const bool nonphysical=get(obj+0x128,physFirst)&&get(obj+0x130,physLast)&&physFirst==physLast&&
   get(obj+0x178,flags)&&!(flags&0x20);
 const bool allow=candidate&&nonphysical;
 if(sampledNames.size()<24&&sampledNames.insert(name).second)
  newNames.push_back(std::string(allow?"eligible ":candidate?"physical/compound refused ":"other ")+name);
 return allow;
}
static std::map<int,std::shared_ptr<const brush::SectorHeights>> sectors;
using namespace refresh_queue;
static Queue queue;
static Book tickets;
static uint64_t lastTick=0,windowStart=0,lastWait=0;
static unsigned windowCalls=0;
static bool accelerate=false,allowAcceleration=true;
static std::atomic<bool> pending{false},journalActive{false};
static std::atomic<unsigned> pendingCells{0};
struct Counters {
 std::atomic<unsigned> published{0}, candidates{0}, unloaded{0}, busy{0}, refused{0},
  callbacks{0}, shifted{0}, offGround{0}, crossCell{0}, stale{0}, badBuffer{0}, expired{0}, reset{0},
  complete{0},deferred{0},inactive{0},streaming{0},job270{0},jobOther{0},groupBusy{0},identity{0},
  managerBusy{0},nativeBusy{0},retried{0},exhausted{0},waits{0},slowWait{0},
  waitMaxMs{0},publishToParseMaxMs{0},unloadToParseMaxMs{0};
};
static Counters counts;
static void max_counter(std::atomic<unsigned>&counter,uint64_t value){
 unsigned v=unsigned(std::min<uint64_t>(value,UINT32_MAX)),old=counter.load();
 while(old<v&&!counter.compare_exchange_weak(old,v)){}
}
static void sync_pending(){
 const auto n=unsigned(queue.pending());pendingCells=n;pending=n!=0;
}
static bool anchors(uintptr_t b){
 return
 match(b+0x4e6669,"488bcee85b8bf4ff84c07408488bd6e80f1afcff")&&
 match(b+0x4a814f,"488d9390c00000488b0dcb37480441b00189442428488b01ff5018")&&
 match(b+0x4a81ea,"488b8308c000004963f548897424304a8b3c3048")&&
 match(b+0x21f28a2,"83fd057508488bcfe855b92f01")&&
 match(b+0x34ee204,"48895c240848896c24104889742418574883ec208b416c488bd983f805750b33d2e8564ffafc84c0750732c0e932010000")&&
 match(b+0x34ee235,"488bd3e85fc9ffff41b10133d2458ac1488bcbe8ef4efafc41b101ba01000000458ac1488bcbe8dc4efafc")&&
 match(b+0x1ddb720,"48896c2418564883ec20488b02488bf2488be94c8b48104d85c90f84aa0000004584c0")&&
 match(b+0x493180,"40534883ec204c8d8970020000488bd984d27443488b0d8d87490441b001498bd1488b01ff50")&&
 match(b+0x76e678,"48895c240848896c241048897424185741544155415641574883ec40488bfa488bf14585c00f85a40100")&&
 match(b+0x76e7fe,"488b0f488b01ff50184c8bc0488bcde8faf65800")&&
 match(b+0xcfdf9b,"4883c60cf644186c010f858d000000488b0c3b4c8bc2410fb745004c2bda41ba020000006689040a488b0c3b410fb745026689440a02488b0c3b410fb745046689440a0443")&&
 match(b+0x43ac78,"488bd7c7476c05000000e82d000000")&&
 match(b+0x34da2e2,"f30f1006f30f5c878c0000008b5354488b0b4803d2f30f101d5941bc00f30f1015cdf0bb00f30f59c3f30f59c2f30f2cc0668904d1f30f104604f30f5c8790000000f30f59c3f30f59c2f30f2cc0668944d102f30f104e08f30f5c8f94000000f30f59cbf30f59caf30f2cc1f30f100d02edbb006689")&&
 match(b+0x34da64f,"83e31ff3410f59c148c1e305e8b2d2c5fef30f2cc0410f28c20f540531ebbb0083e01ff3410f59c14803d8e893d2c5fef30f2cc083e001488d0458488d0c40498d3cce4c8b47084c3b47107447498b18488d4d")&&
 match(b+0xb9d33f,"8b416c488bd983f8030f85cc000000c7416c04000000");
}
// Two native render branches submit work via node+0x270; both fall back
// to the same synchronous worker when the engine disables its job path.
// Native vegetation insertion also waits on this exact holder.
// Verify these bytes separately; failure disables only acceleration.
static bool wait_anchors(uintptr_t b){
 return
 match(b+0x4a0d69,"83b8f0070000000f8480000000")&&
 match(b+0x4a0da4,"488d8370020000488945a8c745c82800")&&
 match(b+0x4a0de3,"488b0d3eab4804488d55a8488b01ff5010eb1289542428498b")&&
 match(b+0x4a1032,"488d837002000048894508c745282800")&&
 match(b+0x4a1075,"488b0daca84804488d5508488b01ff5010eb13c74424280300")&&
 match(b+0x34e7a18,"4883ec388b4108f30f10410c4c8b49104c8b4118488b5120488b0989442428f30f11442420e8f2a10ffd4883c438c3")&&
 match(b+0x34da1d0,"488b0d51174501488d9770020000488be841b001488b01ff5018")&&
 match(b+0x1ddb733,"4c8b48104d85c90f84aa0000004584c07424");
}
static bool node_read(uintptr_t p,Box&box,int&key,uint32_t&state,uintptr_t&groups,uint32_t&n){
 uintptr_t vt=0,sub=0;
 return p>=0x10000&&p<=UINTPTR_MAX-0x2e0&&!(p&7)&&get(p,vt)&&vt==base+NodeVT&&
 get(p+0x58,sub)&&sub==base+StreamVT&&get(p+0x8c,box)&&cell(box,key)&&get(p+0x6c,state)&&
 get(p+0xf0,groups)&&get(p+0xf8,n)&&n&&n<=MaxGroups&&groups>=0x10000&&!(groups&7)&&groups<=UINTPTR_MAX-n*0x80;
}
enum class JobState { Invalid, Busy, Idle };
static JobState job_state(uintptr_t holder){
 uintptr_t job=0;uint32_t active=1;
 if(!get(holder,job)||job<0x10000||job>UINTPTR_MAX-0x830||!get(job+0x10,active))return JobState::Invalid;
 return active?JobState::Busy:JobState::Idle;
}
static bool job_idle(uintptr_t holder){return job_state(holder)==JobState::Idle;}
using WaitForJob=bool(*)(void*,void*,bool);
static bool native_wait(uintptr_t holder){
 uintptr_t jm=0,vt=0,fn=0,job=0;uint64_t running=0;
 if(!get(holder,job)||job<0x10000||job>UINTPTR_MAX-0x830||!get(job+0x10,running)||
    !get(base+0x492b928,jm)||!jm||!get(jm,vt)||vt!=base+0x3dbd2c0||
    !get(vt+0x18,fn)||fn!=base+0x1ddb720)return false;
 return reinterpret_cast<WaitForJob>(fn)(reinterpret_cast<void*>(jm),reinterpret_cast<void*>(holder),true);
}
static bool manager_idle(uintptr_t mgr){
 uintptr_t job=0;uint64_t running=1;
 const auto field=mgr+0xc090;
 if(!get(field,job)||!job||!get(job+0x10,running))return false;
 if(!running)return true;
 // Exactly the same fence as the following native manager phase.
 return native_wait(field)&&get(field,job)&&job&&get(job+0x10,running)&&!running;
}
struct Group {uintptr_t data=0,geom=0;uint32_t count=0,capacity=0;unsigned char flags=0;};
static bool group_read(uintptr_t p,Group&g){
 return get(p,g.data)&&get(p+0x18,g.geom)&&get(p+0x54,g.count)&&get(p+0x58,g.capacity)&&
  get(p+0x6c,g.flags)&&g.count<=g.capacity&&g.capacity<=MaxInstances&&
  (!g.count||(g.data>=0x10000&&!(g.data&15)&&g.data<=UINTPTR_MAX-size_t(g.count)*16));
}
static bool native_groups_ready(uintptr_t groups,uint32_t n){
 // Native unload discards instance storage. Never issue it for groups whose data
 // the native stream parser is documented by its code to skip (flag bit 0).
 size_t count=0;
 for(uint32_t i=0;i<n;++i){Group g{};if(!group_read(groups+i*0x80,g)||(g.flags&1))return false;
  count+=g.count;if(count>MaxInstances)return false;
  if(g.geom&&(!job_idle(g.geom+0xd0)))return false;
 }
 return count!=0;
}
static bool live_sector(Runtime&rt,const Layout&l,int key,const brush::SectorHeights&s){
 Layout live{};uintptr_t p=0,p2=0;Node n{},n2{};
 if(!rt.current(live)||!same(l,live)||!rt.locate(l,key/64,key%64,p,n)||n.size!=65||n.lod!=0||
    n.base!=s.base||n.step!=s.step||!node_shape(n,l))return false;
 auto a=std::make_unique<brush::Words>(),b=std::make_unique<brush::Words>();
 return rt.copy(n.samples,a->data(),at::Words)&&rt.copy(n.samples,b->data(),at::Words)&&*a==*b&&
  brush::same_heights(*a,s.expected)&&rt.locate(l,key/64,key%64,p2,n2)&&p==p2&&at::same_node(n,n2)&&
  rt.current(live)&&same(l,live);
}
static void reset_locked(){
 world={};sectors.clear();exclusions.clear();maskTouched.clear();queue.clear();tickets.clear();scanCursor=-1;sync_pending();journalActive=false;++counts.reset;++worldSerial;
}
static void reset(){std::lock_guard<std::mutex> l(mutex);if(world.terrain)reset_locked();}
static bool wanted(){return pending.load(std::memory_order_relaxed);}
// Native render thread only. Snapshot publication is atomic under the same
// mutex as the stream parser; dirty cells include removed footprints.
static bool set_masks(const Layout&l,const std::vector<grass::Wire>&rows){
 if(!installed||!maskSupported||rows.size()>grass::MaxMasks)return false;
 for(auto&w:rows)if(!grass::valid(w))return false;
 auto next=grass::index(rows);
 std::lock_guard<std::mutex> lock(mutex);
 if(world.terrain&&!same(world,l))reset_locked();
 world=l;
 auto delta=grass::changed(exclusions,next);
 if(delta.empty())return true;
 const auto rev=queue.begin(),now=GetTickCount64();
 for(int k:delta){
  maskTouched.insert(k);
  // A mask is horizontal, with per-instance ground validation. Refresh all
  // vertical cells at that XY, including original cells after terrain edits.
  queue.publish(k,rev,now,-10000,10000);
  queue.cells[k].deadline=now+60000;
 }
 exclusions=std::move(next);tickets.prune(queue);
 journalActive=true;sync_pending();++maskCommits;maskChanged+=unsigned(delta.size());return true;
}
static bool mask_surface(Runtime&rt,const Layout&l,int key,brush::SectorHeights&s){
 Layout live{};uintptr_t p=0,p2=0;Node n{},n2{};
 if(!rt.current(live)||!same(l,live)||!rt.locate(l,key/64,key%64,p,n)||n.size!=65||n.lod!=0||!node_shape(n,l))return false;
 s.base=n.base;s.step=n.step;
 return rt.copy(n.samples,s.baseline.data(),at::Words)&&rt.copy(n.samples,s.expected.data(),at::Words)&&s.baseline==s.expected&&
 rt.locate(l,key/64,key%64,p2,n2)&&p==p2&&at::same_node(n,n2)&&rt.current(live)&&same(l,live);
}

static void publish(const brush::Editor&ed,const brush::Result&r,const Layout&l,Time settle=150){
 if(!installed||r.status!=brush::Status::Ok)return;
 std::lock_guard<std::mutex> lock(mutex);
 if(world.terrain&&!same(world,l))reset_locked();
 world=l;
 for(int k:r.sectors){if(!sectors.count(k)&&sectors.size()>=MaxSectors){++counts.refused;continue;}
  auto ss=std::make_shared<brush::SectorHeights>();if(ed.sector_heights(k,*ss))sectors[k]=std::move(ss);
 }
 const auto rev=queue.begin(),now=GetTickCount64();
 for(int x=std::max(0,int(std::floor((r.min[0]-1)/16)));x<=std::min(255,int(std::floor((r.max[0]+1)/16)));++x)
 for(int y=std::max(0,int(std::floor((r.min[1]-1)/16)));y<=std::min(255,int(std::floor((r.max[1]+1)/16)));++y){
  const int k=x*Cells+y;if(!sectors.count(sector(k)))continue;
  const auto&ss=*sectors.at(sector(k));
  float low=r.min[2],high=r.max[2];
  const int lx=(x%4)*16,ly=(y%4)*16;
  for(int i=lx;i<=lx+16;++i)for(int j=ly;j<=ly+16;++j){
   const auto at=i*65+j;
   const float original=ss.base+float(ss.baseline[at]>>20)*ss.step;
   const float changed=ss.base+float(ss.expected[at]>>20)*ss.step;
   low=std::min(low,std::min(original,changed));high=std::max(high,std::max(original,changed));
  }
  queue.publish(k,rev,now,low,high,settle);
 }
 tickets.prune(queue);
 journalActive=true;sync_pending();++counts.published;
}
static void after_parse(uintptr_t p,const Box*before=nullptr,uintptr_t groupBefore=0,uint32_t countBefore=0){
 Box b{};int key=-1;uint32_t st=0,n=0;uintptr_t groups=0;
 if(!node_read(p,b,key,st,groups,n)||st!=4)return;
 std::lock_guard<std::mutex> lock(mutex);
 const auto it=queue.cells.find(key);const auto sec=sectors.find(sector(key));
 if(!world.terrain||it==queue.cells.end()||(sec==sectors.end()&&!maskTouched.count(key)))return;
 ++counts.callbacks;
 const auto rev=it->second.rev;
 const Identity id{p,groups,key,b.lo[2],n};
 // A failed parse must not count as completion. Fresh native parses always
 // receive the latest absolute terrain delta, even after the active queue ended.
 tickets.parse_start(id,rev,GetTickCount64());
 if(before&&(std::memcmp(before,&b,sizeof b)||groupBefore!=groups||countBefore!=n)){++counts.stale;return;}
 Runtime rt{};rt.base=base; Layout live{};
 if(!rt.current(live)||!same(live,world)){++counts.stale;return;}
 const bool terrainEdited=sec!=sectors.end();
 std::vector<grass::Mask> masks;
 auto mi=exclusions.find(key);if(mi!=exclusions.end())for(const auto&w:mi->second)masks.emplace_back(w);
 auto scratch=std::make_unique<brush::SectorHeights>();
 const auto&s=terrainEdited?*sec->second:*scratch;
 if(terrainEdited?!live_sector(rt,world,sector(key),s):(!masks.empty()&&!mask_surface(rt,world,sector(key),*scratch))){++counts.stale;return;}
 // All groups preflighted before editing, with owned freshly decoded buffers.
 struct Batch {uintptr_t group,addr;std::vector<Packed> data;std::vector<std::pair<size_t,uint16_t>> edits;std::vector<size_t> hide;unsigned overflowHidden=0;};
 std::vector<Batch> batches;
 size_t total=0;unsigned ground=0,cross=0;
 for(uint32_t i=0;i<n;i++){
  Group g{};if(!group_read(groups+i*0x80,g)){++counts.badBuffer;return;}
  if((g.flags&1)||!g.count)continue;
  total+=g.count;
  if(total>MaxInstances||!writable(g.data,size_t(g.count)*16)||
    intersects(g.data,size_t(g.count)*16,p,0x2e0)||intersects(g.data,size_t(g.count)*16,groups,n*0x80)){
   ++counts.badBuffer;return;
  }
  for(const auto&prev:batches)if(intersects(g.data,size_t(g.count)*16,prev.addr,prev.data.size()*16)){
   ++counts.badBuffer;return;
  }
  Batch batch{groups+i*0x80,g.data,std::vector<Packed>(g.count),{}, {}};
  if(!read(g.data,batch.data.data(),g.count*16)){++counts.badBuffer;return;}
  // Do not inspect assets on ordinary Z updates. Only resolve a path when
  // a mask or unrepresentable cross-cell displacement actually needs it.
  int eligibility=-1;
  const auto qualified=[&](){if(eligibility<0)eligibility=maskSupported&&eligible_group(batch.group)?1:0;return eligibility==1;};
  if(!masks.empty()){if(qualified())++maskGroups;else ++maskUnknown;}
  for(size_t j=0;j<batch.data.size();j++){
   const auto&v=batch.data[j];
   uint16_t z=v.z;auto mode=terrainEdited?shift(v,b,s,key,z):Shift::Unchanged;
   bool suppress=false;
   if(!masks.empty()&&qualified()){
    const int sk=sector(key);const double x=b.lo[0]+v.x/Units,y=b.lo[1]+v.y/Units,originalZ=b.lo[2]+v.z/Units;
    const double root=sample(s.baseline,s.base,s.step,x-(sk/64)*64,y-(sk%64)*64);
    const double current=sample(s.expected,s.base,s.step,x-(sk/64)*64,y-(sk%64)*64);
    if(std::isfinite(root)&&std::isfinite(current)){
     const bool originalGround=std::abs(originalZ-root)<=1.25;
     const bool currentGround=std::abs(originalZ-current)<=1.25;
     if(originalGround||currentGround){
      const double adjusted=originalGround?originalZ+current-root:originalZ;
      // Preserve coverage of a committed house during terrain painting.
      suppress=grass::hidden(masks,x,y,adjusted)||grass::hidden(masks,x,y,originalZ);
     }else ++maskGroundRejected;
    }
   }
   if(mode==Shift::Moved)batch.edits.emplace_back(j,z);
   else if(mode==Shift::OutsideCell){
    ++cross;
    // The packed Z cannot encode a plant in the adjacent vertical cell.
    // Avoid wrap/clamp and avoid stale floating/embedded grass. Hide only
    // qualified nonphysical grass; the next original reload restores it
    // when an Undo or new terrain height fits the cell again.
    if(qualified()){suppress=true;++batch.overflowHidden;}
   }else if(mode==Shift::NotGround)++ground;
   if(suppress)batch.hide.push_back(j);
  }
  batches.push_back(std::move(batch));
 }
 Box b2{};int key2=-1;uint32_t st2=0,n2=0;uintptr_t groups2=0;
 if(!node_read(p,b2,key2,st2,groups2,n2)||st2!=4||key2!=key||groups2!=groups||n2!=n||
    std::memcmp(&b,&b2,sizeof b)||!rt.current(live)||!same(live,world)||(terrainEdited&&!live_sector(rt,world,sector(key),s))){
  ++counts.stale;return;
 }
 // Check ownership and exact data after planning, before any write.
 for(const auto&batch:batches){
  std::vector<Packed> again(batch.data.size());
  Group g{};if((!batch.hide.empty()&&!eligible_group(batch.group))||!group_read(batch.group,g)||g.data!=batch.addr||g.count!=again.size()||(g.flags&1)||
     !writable(batch.addr,again.size()*16)||!read(batch.addr,again.data(),again.size()*16)||
     std::memcmp(again.data(),batch.data.data(),again.size()*16)){++counts.badBuffer;return;}
 }
 if(!terrainEdited&&!masks.empty()){
  auto again=std::make_unique<brush::SectorHeights>();
  if(!mask_surface(rt,world,sector(key),*again)||again->base!=s.base||again->step!=s.step||again->baseline!=s.baseline){++counts.stale;return;}
 }
 // Original parser has returned; the stream callback has not returned to engine,
 // so state 5 / listener publication has not yet happened. Only packed Z and qualified scale bytes are written.
 unsigned moved=0;
 for(const auto&batch:batches)for(auto [index,z]:batch.edits){
  auto* dst=reinterpret_cast<uint16_t*>(batch.addr+index*16+4);
  *dst=z;++moved;
 }
 unsigned hidden=0,overflow=0;
 for(const auto&batch:batches)overflow+=batch.overflowHidden;
 for(const auto&batch:batches)for(auto index:batch.hide){
  auto* dst=reinterpret_cast<unsigned char*>(batch.addr+index*16);
  dst[12]=0;dst[14]=0;++hidden;
 }
 maskHidden+=hidden;crossHidden+=overflow;
 counts.shifted+=moved;counts.offGround+=ground;counts.crossCell+=cross;
 const auto ended=GetTickCount64();
 max_counter(counts.unloadToParseMaxMs,tickets.parse_success(id,rev,ended));
 if(it->second.dirty&&ended>=it->second.published)max_counter(counts.publishToParseMaxMs,ended-it->second.published);

}
static void stream(void* self,void* streamRef,uint32_t err){
 const auto p=reinterpret_cast<uintptr_t>(self);
 uintptr_t streamObject=0,groups=0;uint32_t state=0,n=0;Box before{};int key=-1;
 const bool tracked=journalActive.load(std::memory_order_relaxed)&&p>=0x10058&&
  node_read(p-0x58,before,key,state,groups,n)&&state==4;
 const bool eligible=tracked&&err==0&&get(reinterpret_cast<uintptr_t>(streamRef),streamObject)&&streamObject;
 // Invalidate a prior success on a new native stream even if this parse
 // fails. Only after_parse can acknowledge the fresh buffer.
 if(tracked)try{
  std::lock_guard<std::mutex> lock(mutex);
  auto it=queue.cells.find(key);
  if(it!=queue.cells.end())tickets.parse_start({p-0x58,groups,key,before.lo[2],n},it->second.rev,GetTickCount64());
 }catch(...){++counts.refused;}
 original(self,streamRef,err); // owns streamRef; never inspect it after original
 if(eligible&&journalActive.load(std::memory_order_relaxed))try{after_parse(p-0x58,&before,groups,n);}catch(...){++counts.refused;}
}
static bool install(FILE*f,uintptr_t b){
 uintptr_t cb=0,finish=0;
 if(!anchors(b)||!get(b+StreamVT+2*8,cb)||cb!=b+StreamRva||
    !get(b+StreamVT+3*8,finish)||finish!=b+0x43ac18){fprintf(f,"MERGED anchors/slot FAIL; native grass unchanged\n");return false;}
 base=b;original=reinterpret_cast<Callback>(cb);
 wchar_t disable[8]{};
 accelerate=allowAcceleration&&wait_anchors(b)&&!GetEnvironmentVariableW(L"ARCHITECT_REV4_NO_WAIT",disable,8);
 auto slot=reinterpret_cast<void* volatile*>(b+StreamVT+16);DWORD old=0,tmp=0;
 if(!VirtualProtect(const_cast<void**>(slot),8,PAGE_READWRITE,&old))return false;
 auto previous=InterlockedCompareExchangePointer(slot,reinterpret_cast<void*>(&stream),reinterpret_cast<void*>(cb));
 const bool protection=VirtualProtect(const_cast<void**>(slot),8,old,&tmp)!=0;
 installed=previous==reinterpret_cast<void*>(cb)&&protection;
 maskSupported=installed&&mask_anchors(b);
 fprintf(f,"GRASS mask scale/asset anchors=%s (only decoded allowlisted instances)\n",maskSupported?"PASS":"FAIL");
 fprintf(f,"MERGED stream hook=%s (local native unload + pre-publication Z correction)\n",installed?"PASS":"FAIL");
 fprintf(f,"MERGED Rev5 render-job fence=%s (disabled by default; opt-in only; slow wait disables acceleration)\n",accelerate?"PASS":"disabled");
 return installed;
}
// The caller is the verified main render return site. No worker job is
// cancelled, no job flags changed. Keep the original cap of two unloads/100ms.
struct CellScan {
 bool bad=false,fast=false,stream=false,inactive=false,failed=false,seen=false,done=false;
 std::vector<Identity> completedNodes;
 Scan result()const{
  if(bad||fast)return Scan::Fast;
  if(stream)return Scan::Streaming;
  if(inactive)return Scan::Inactive;
  if(failed)return Scan::Failed;
  return seen&&done?Scan::Complete:Scan::Deferred;
 }
};
static void tick(uintptr_t cv){
 if(!installed||!wanted())return;
 const auto now=GetTickCount64();if(now-lastTick<RetryFast)return;lastTick=now;
 if(now-windowStart>=100){windowStart=now;windowCalls=0;}
 uintptr_t mgr=0,vt=0;int merged=0;
 Runtime rt{};rt.base=base;Layout live{};
 if(!rt.current(live))return;
 std::map<int,Work> due;
 {
  std::unique_lock<std::mutex> lock(mutex,std::try_to_lock);if(!lock)return;
  if(!same(world,live)){reset_locked();return;}
  counts.expired+=queue.expire(now);sync_pending();
  auto all=queue.due(now);
  if(all.empty())return;
  // Fair bounded scan on a large initial world snapshot.
  auto pos=all.upper_bound(scanCursor);
  for(size_t i=0;i<std::min<size_t>(48,all.size());++i){
   if(pos==all.end())pos=all.begin();scanCursor=pos->first;due.insert(*pos++);
  }
 }
 if(!get(cv+0x770,merged)||merged<=0||!get(base+ManagerGlobal,mgr)||!mgr||
    !get(mgr,vt)||vt!=base+ManagerVT||!manager_idle(mgr)){++counts.managerBusy;return;}
 proc_sync::Vector v{},v2{};size_t n=0;
 if(!get(mgr+0xc008,v)||!proc_sync::count(v,MaxList,n))return;
 std::vector<uintptr_t> list(n);
 if((n&&!read(v.begin,list.data(),n*8))||!get(mgr+0xc008,v2)||!proc_sync::same(v,v2)||!job_idle(mgr+0xc090))return;
 std::map<int,CellScan> scans;
 std::set<uintptr_t> local;
 for(const auto&kv:due){
  const int key=kv.first;auto&scan=scans[key];
  for(int z=0;z<2;z++){
   const int hash=((key/Cells)&31)*64+((key%Cells)&31)*2+z;
   const uintptr_t field=mgr+8+size_t(hash)*24;
   proc_sync::Vector a{},b{};size_t m=0;
   if(!get(field,a)||!proc_sync::count(a,512,m)){scan.bad=true;continue;}
   std::vector<uintptr_t> bucket(m);
   if((m&&!read(a.begin,bucket.data(),m*8))||!get(field,b)||!proc_sync::same(a,b)){scan.bad=true;continue;}
   local.insert(bucket.begin(),bucket.end());
   if(local.size()>2048){++counts.refused;return;}
  }
 }
 bool waited=false;
 std::map<int,bool> liveSectors;
 for(auto p:local){
  Box b{};int key=-1;uint32_t state=0,nGroups=0;uintptr_t groups=0;
  if(!node_read(p,b,key,state,groups,nGroups))continue;
  auto it=due.find(key);if(it==due.end()||b.hi[2]<it->second.low-2||b.lo[2]>it->second.high+2)continue;
  auto&scan=scans.at(key);scan.seen=true;
  const auto rev=it->second.rev;
  const Identity id{p,groups,key,b.lo[2],nGroups};
  const auto pos=std::find(list.begin(),list.end(),p);
  {
   std::unique_lock<std::mutex> lock(mutex,std::try_to_lock);if(!lock)return;
   auto*t=tickets.find(id,rev);
   if(t&&t->done&&state==5){scan.done=true;scan.completedNodes.push_back(id);continue;}
   if(state!=5){
    // State 3/4 will be handled by the engine's own stream scheduler.
    if(pos!=list.end()){scan.stream=true;++counts.streaming;}
    else{scan.inactive=true;++counts.inactive;}
    continue;
   }
   if(pos==list.end()){scan.inactive=true;++counts.inactive;continue;}
   const auto decision=tickets.decision(id,rev,now);
   if(decision==Decision::Done){scan.done=true;scan.completedNodes.push_back(id);continue;}
   if(decision==Decision::Delay){scan.stream=true;continue;}
   if(decision==Decision::Exhausted||decision==Decision::Full){scan.failed=true;++counts.exhausted;continue;}
  }
  ++counts.candidates;
  if(windowCalls>=2){scan.fast=true;continue;}
  // Validate membership *before* checking/waiting jobs; an off-screen node
  // is never forced into the active list.
  auto valid=[&](){
   Layout currentWorld{};
   Box b2{};int k2=-1;uint32_t s2=0,n2=0;uintptr_t g2=0,current=0,entry=0;
   return rt.current(currentWorld)&&same(live,currentWorld)&&pos!=list.end()&&get(v.begin+size_t(pos-list.begin())*8,entry)&&entry==p&&
    get(base+ManagerGlobal,current)&&current==mgr&&job_idle(mgr+0xc090)&&
    get(mgr+0xc008,v2)&&proc_sync::same(v,v2)&&
    node_read(p,b2,k2,s2,g2,n2)&&s2==5&&k2==key&&g2==groups&&n2==nGroups&&
    !std::memcmp(&b,&b2,sizeof b);
  };
  if(!valid()){++counts.identity;++counts.busy;scan.fast=true;continue;}
  // Rev3 rejected all active group jobs. Retain the same guard.
  if(!native_groups_ready(groups,nGroups)){++counts.groupBusy;scan.inactive=true;continue;}
  // Never unload a node merely to discover that the terrain journal is stale.
  const int sk=sector(key);
  bool maskCell=false;
  auto test=liveSectors.find(sk);
  if(test==liveSectors.end()){
   std::shared_ptr<const brush::SectorHeights> ss;
   {std::unique_lock<std::mutex> lock(mutex,std::try_to_lock);if(!lock)return;
    auto sec=sectors.find(sk);if(sec!=sectors.end())ss=sec->second;
    maskCell=maskTouched.count(key)!=0;}
   // No terrain edit journal is required for a pure vegetation refresh.
   test=liveSectors.emplace(sk,ss?live_sector(rt,live,sk,*ss):maskCell).first;
  }
  if(!test->second){++counts.stale;scan.inactive=true;continue;}
  auto j0=job_state(p+0x270),j1=job_state(p+0x278),j2=job_state(p+0x280);
  if(j1!=JobState::Idle||j2!=JobState::Idle||j0==JobState::Invalid){
   ++counts.jobOther;++counts.busy;scan.fast=true;continue;
  }
  if(j0==JobState::Busy){
   ++counts.job270;
   // Native job 270 is also executed synchronously in the render phase;
   // native insertion waits on this holder. Only wait for this known fence,
   // one wait per frame and per 100ms, after 120ms of normal retries.
   // Native wait itself has no timeout: if it returns slowly, disable the
   // accelerator for the rest of the session. Never wait on 278/280 here.
   if(!accelerate||waited||now-lastWait<100||now-it->second.published<120){
    ++counts.busy;scan.fast=true;continue;
   }
   waited=true;lastWait=now;++counts.waits;
   const auto start=GetTickCount64();
   const bool ok=native_wait(p+0x270);
   const auto elapsed=GetTickCount64()-start;
   max_counter(counts.waitMaxMs,elapsed);
   if(!ok||elapsed>12){accelerate=false;++counts.slowWait;}
   if(!ok||!valid()||!native_groups_ready(groups,nGroups)||
      !job_idle(p+0x270)||!job_idle(p+0x278)||!job_idle(p+0x280)){
    ++counts.busy;scan.fast=true;continue;
   }
  }
  // Last revalidation. No journal lock is held during any native call.
  if(!valid()||!native_groups_ready(groups,nGroups)||!job_idle(p+0x270)||!job_idle(p+0x278)||!job_idle(p+0x280)){
   ++counts.identity;++counts.busy;scan.fast=true;continue;
  }
  {
   std::unique_lock<std::mutex> lock(mutex,std::try_to_lock);if(!lock)return;
   auto c=queue.cells.find(key);
   if(c==queue.cells.end()||!c->second.dirty||c->second.rev!=rev)continue;
   if(auto*t=tickets.find(id,rev);t&&t->attempts)++counts.retried;
   if(!tickets.begin(id,rev,GetTickCount64())){scan.fast=true;continue;}
  }
  ++windowCalls;scan.stream=true;
  const bool ok=reinterpret_cast<Unload>(base+UnloadRva)(reinterpret_cast<void*>(p));
  if(ok)++counts.unloaded;else{++counts.nativeBusy;++counts.busy;}
  {
   std::lock_guard<std::mutex> lock(mutex);
   tickets.native_result(id,rev,GetTickCount64(),ok);
  }
  if(!ok)scan.fast=true;
 }
 {
  std::unique_lock<std::mutex> lock(mutex,std::try_to_lock);if(!lock)return;
  // Do not complete an empty bucket immediately after a stroke: native
  // manager may still be adding visible cells. Let one short grace window pass.
  for(auto&kv:scans){
   auto state=kv.second.result();
   if(state==Scan::Complete)for(const auto&id:kv.second.completedNodes){
    auto*t=tickets.find(id,due.at(kv.first).rev);
    if(!t||!t->done){state=Scan::Streaming;break;}
   }
   if(state==Scan::Deferred&&now-due.at(kv.first).published<250)state=Scan::Inactive;
   if(queue.observe(kv.first,due.at(kv.first).rev,now,state)){
    if(state==Scan::Complete)++counts.complete;else ++counts.deferred;
   }
  }
  // Forget fully removed masks once refresh is no longer pending. The engine
  // will restore naturally streamed inactive cells without any patch.
  for(auto it=maskTouched.begin();it!=maskTouched.end();){
   auto q=queue.cells.find(*it);
   if(q!=queue.cells.end()&&!q->second.dirty&&!exclusions.count(*it)&&!sectors.count(sector(*it))){
    queue.cells.erase(q);it=maskTouched.erase(it);
   }else ++it;
  }
  tickets.prune(queue);sync_pending();
 }
}
static void report(FILE*f){
 static uint64_t lastReport=0;
 const auto now=GetTickCount64();if(now-lastReport<500)return;lastReport=now;
 const unsigned published=counts.published.exchange(0), candidates=counts.candidates.exchange(0),
 unloaded=counts.unloaded.exchange(0),busy=counts.busy.exchange(0), refused=counts.refused.exchange(0),
 callbacks=counts.callbacks.exchange(0),shifted=counts.shifted.exchange(0),off=counts.offGround.exchange(0),
 cross=counts.crossCell.exchange(0),stale=counts.stale.exchange(0),bad=counts.badBuffer.exchange(0),
 expired=counts.expired.exchange(0),resets=counts.reset.exchange(0),
 complete=counts.complete.exchange(0),deferred=counts.deferred.exchange(0),inactive=counts.inactive.exchange(0),
 streaming=counts.streaming.exchange(0),j270=counts.job270.exchange(0),other=counts.jobOther.exchange(0),
 group=counts.groupBusy.exchange(0),identity=counts.identity.exchange(0),manager=counts.managerBusy.exchange(0),
 native=counts.nativeBusy.exchange(0),retried=counts.retried.exchange(0),exhausted=counts.exhausted.exchange(0),
 waits=counts.waits.exchange(0),slow=counts.slowWait.exchange(0),waitMax=counts.waitMaxMs.exchange(0),
 pubMax=counts.publishToParseMaxMs.exchange(0),loadMax=counts.unloadToParseMaxMs.exchange(0);
 {
  std::unique_lock<std::mutex> l(mutex,std::try_to_lock);
  if(l){for(const auto&name:newNames)fprintf(f,"GRASS asset %s\n",name.c_str());newNames.clear();}
 }
 const auto mc=maskCommits.exchange(0),md=maskChanged.exchange(0),mh=maskHidden.exchange(0),
 mg=maskGroups.exchange(0),mu=maskUnknown.exchange(0),mr=maskRefused.exchange(0),co=crossHidden.exchange(0),gr=maskGroundRejected.exchange(0);
 if(mc||md||mh||mg||mu||mr||co||gr)fprintf(f,"GRASS snapshots=%u changedCells=%u hidden=%u eligibleGroups=%u otherGroups=%u refused=%u crossHidden=%u groundRejected=%u\n",mc,md,mh,mg,mu,mr,co,gr);
 if(published||candidates||unloaded||callbacks||shifted||refused||stale||bad||expired||resets||complete||deferred||inactive||streaming||manager)
  fprintf(f,"MERGED published=%u candidates=%u unloaded=%u busy=%u refused=%u callbacks=%u shifted=%u offGround=%u crossCell=%u stale=%u badBuffer=%u expired=%u reset=%u pending=%u complete=%u deferred=%u inactive=%u streaming=%u job270=%u jobOther=%u groupBusy=%u identity=%u managerBusy=%u nativeBusy=%u retried=%u exhausted=%u waits=%u slowWait=%u waitMaxMs=%u publishToParseMaxMs=%u unloadToParseMaxMs=%u\n",
   published,candidates,unloaded,busy,refused,callbacks,shifted,off,cross,stale,bad,expired,resets,pendingCells.load(),complete,deferred,inactive,streaming,j270,other,group,identity,manager,native,retried,exhausted,waits,slow,waitMax,pubMax,loadMax);
}
}
