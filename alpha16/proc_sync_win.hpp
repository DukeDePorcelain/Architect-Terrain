#pragma once
// Included after GameIo. Uses the engine's active procedural-node list;
// never calls RemoveProcObjects, allocates native containers, or frees anything.
#include "proc_sync.hpp"
namespace vegetation {
struct Stats {int proc=-1,merged=-1,vegetation=-1,decals=-1,textureDelay=-1;unsigned active=0,overlap=0,ready=0,marked=0,objects=0,skipped=0;const char*why="not invoked";};
static bool anchors(uintptr_t b){
 return match(b+0x741b75,"488b1d2435d5044c8bea0f2970b84533e40f2978a8440f294098488b5328")&&
 match(b+0x742033,"33d2488bcbe8533de102")&&match(b+0x3555e44,"488b0c17e8f3aaffff84c0")&&
 match(b+0x3550a46,"f6878800000001740732c0e9420c000033d2488bcf")&&
 match(b+0x3550ea5,"488b0df441f401410f28d1410f28cae8d344effc")&&
 match(b+0x355168f,"808f8800000001b001")&&
 match(b+0x524008,"4883ec28f30f1089440100004c8d8938010000")&&
 match(b+0x524055,"8b8134010000f20f10812c010000f20f1102f20f1044240c8942088b442414f20f11420c894214")&&
 match(b+0x15c2fff,"488d975407000048894424204533c9488d0d2b65a7024533c0")&&
 match(b+0x15c4624,"488d977007000048894424204533c9488d0d5693a702")&&
 match(b+0x15c0cab,"488d974c050000488d055f37a702458bc6488d0d4537a702")&&
 match(b+0x15c086b,"488d5754488944242041b900000001488d0d7f45a702")&&
 match(b+0x15c17d6,"488d97880300004889442420488d0d274ca702");
}
static bool clear_ready(uintptr_t address,unsigned char before){
 if(!(before&proc_sync::readyBit)||!writable(address,1))return false;
 auto*p=reinterpret_cast<volatile char*>(address);
 const char desired=static_cast<char>(before&~proc_sync::readyBit);
#ifdef _MSC_VER
 return _InterlockedCompareExchange8(p,desired,static_cast<char>(before))==static_cast<char>(before);
#else
 char expected=static_cast<char>(before);
 return __atomic_compare_exchange_n(p,&expected,desired,false,__ATOMIC_SEQ_CST,__ATOMIC_SEQ_CST);
#endif
}
static Stats request(GameIo&io,uintptr_t cvar,const brush::Result&r,bool enabled){
 Stats s{};
 get(cvar+0x754,s.proc);get(cvar+0x770,s.merged);get(cvar+0x54c,s.vegetation);
 get(cvar+0x54,s.decals);get(cvar+0x388,s.textureDelay);
 if(!enabled){s.why="signature mismatch; skipped";return s;}
 if(s.proc<=0){s.why="procedural vegetation disabled; merged/static vegetation not changed";return s;}
 if(!io.live()){s.why="layout changed";return s;}
 using namespace proc_sync;
 const auto field=io.l.terrain+0x108;
 Vector a{},b{};size_t n=0;
 std::array<uintptr_t,MaxActive> list{},again{};
 if(!get(field,a)||!count(a,MaxActive,n)|| (n&&!read(a.begin,list.data(),n*8))||
    !get(field,b)||!same(a,b)||(n&&!read(a.begin,again.data(),n*8))||list!=again){
  s.why="active list unavailable or changing";return s;
 }
 s.active=unsigned(n);
 struct Candidate{uintptr_t node;Bounds bounds;Vector instances;unsigned char flags;};
 std::array<Candidate,MaxTouched> todo{};size_t used=0;
 for(size_t i=0;i<n;++i){
  auto p=list[i];if(p<0x10000||p>UINTPTR_MAX-0x188||(p&7)){++s.skipped;continue;}
  Bounds bounds{};if(!get(p+0x12c,bounds)||!intersects(bounds,r.min,r.max))continue;
  ++s.overlap;
  unsigned char flags=0;Vector instances{};size_t objects=0;
  if(!bounded(bounds)||!get(p+0x88,flags)||!get(p+0xe8,instances)||!count(instances,MaxObjects,objects)){
   ++s.skipped;continue;
  }
  if(!(flags&readyBit))continue;
  ++s.ready;
  bool duplicate=false;for(size_t k=0;k<used;++k)if(todo[k].node==p)duplicate=true;
  if(duplicate)continue;
  if(used==todo.size()){s.why="local candidate limit exceeded; none marked";return s;}
  todo[used++]={p,bounds,instances,flags};s.objects+=unsigned(objects);
 }
 if(!io.live()||!get(field,b)||!same(a,b)||(n&&!read(a.begin,again.data(),n*8))||again!=list){
  s.why="active list changed; none marked";return s;
 }
 for(size_t i=0;i<used;++i){
  const auto&t=todo[i];Bounds bounds{};Vector v{};unsigned char flags=0;
  if(!io.live()||!get(field,b)||!same(a,b)||!get(t.node+0x12c,bounds)||
     memcmp(&bounds,&t.bounds,sizeof bounds)||!get(t.node+0xe8,v)||!same(v,t.instances)||
     !get(t.node+0x88,flags)||flags!=t.flags||!clear_ready(t.node+0x88,flags)){++s.skipped;continue;}
  ++s.marked;
 }
 s.why=s.marked?"native procedural regeneration requested":"no ready local procedural nodes";
 return s;
}
}
