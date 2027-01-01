#include "test_fixture.hpp"
#include "overlay_bounds.hpp"
#include <limits>
using namespace brush;
static constexpr int SX=31,SY=29,K=SX*64+SY,CX=SX*64+32,CY=SY*64+32,BX=SX*64+64,BY=SY*64+64;
static void load_four(Mock&m,Editor&e){
 for(int k:{K,K+64,K+1,K+65}){View v;CHECK(e.load(m,k,v));}
}
static double height(Mock&m,int x,int y){
 int sx=std::min(x/64,63),sy=std::min(y/64,63);return m.h(sx*64+sy,x,y);
}
static Tool flat(double z,double strength=1.){return {Mode::Flatten,strength,z,{}};}
static Tool smooth(double strength=.5){return {Mode::Smooth,strength,{},{}};}
static Tool slope(at::Vec a,at::Vec b,double strength=1.){return {Mode::Slope,strength,{},Ramp{a,b}};}
static void all_materials(Mock&m,const std::map<int,Words>&before){
 for(auto&kv:before)for(size_t i=0;i<kv.second.size();++i)
  CHECK((m.world.at(kv.first).w[i]&MaterialMask)==(kv.second[i]&MaterialMask));
}
int main(){
 // Tool UI state: pick is read-only, chooses Flatten; two-point ramp chooses
 // Slope. Invalid B never replaces a valid A. Selection retains targets.
 {
  Controls c;CHECK(c.mode==Mode::Raise&&!c.level&&!c.ramp.ready());
  for(auto mode:{Mode::Lower,Mode::Flatten,Mode::Smooth,Mode::Slope,Mode::Reset,Mode::Raise}){c.cycle();CHECK(c.mode==mode);}
  CHECK(c.pick({double(CX),double(CY),80.25})==Capture::Level&&c.mode==Mode::Flatten&&*c.level==80.25);
  CHECK(c.pick({-1.,double(CY),81.})==Capture::Rejected&&*c.level==80.25);
  CHECK(c.capture({double(CX),double(CY),80.})==Capture::Start&&c.mode==Mode::Slope&&!c.ramp.ready());
  CHECK(c.capture({double(CX+1),double(CY),81.})==Capture::Rejected&&!c.ramp.b);
  CHECK(c.capture({double(CX+129),double(CY),81.})==Capture::Rejected&&!c.ramp.b);
  CHECK(c.capture({double(CX+10),double(CY),82.})==Capture::End&&c.ramp.ready());
  CHECK(std::abs(c.ramp.grade()-.2)<1e-9);
  CHECK(c.ramp.height(CX-10,CY+10)==80.&&c.ramp.height(CX+5,CY+10)==81.&&c.ramp.height(CX+20,CY)==82.);
  CHECK(c.tool(.5,true).mode==Mode::Lower&&c.mode==Mode::Slope);
  c.cycle();CHECK(c.level&&c.ramp.ready());
  CHECK(c.capture({double(CX+2),double(CY),83.})==Capture::Start&&!c.ramp.b);
  c.reset();CHECK(c.mode==Mode::Raise&&!c.level&&!c.ramp.a);
  CHECK(platform_weight(0,8)==1.&&platform_weight(4,8)==1.&&platform_weight(8,8)==0.);
  double last=1.;for(int i=0;i<=80;i++){double f=platform_weight(i/10.,8);CHECK(f<=last+1e-10&&f>=0);last=f;}
  CHECK(toward(5.,5.1,1.,1.)<=.10000001&&toward(5.,4.,.25,.5)==-.125);
 }
 // Flatten: both sides of target, bounded step, full core, unchanged rim,
 // no modification of material fields, and exact undo/redo.
 {
  Mock m;Editor e;View v;CHECK(e.load(m,K,v));auto before=m.dump();
  double target=height(m,CX,CY)+.25;
  auto t=flat(target);
  CHECK(e.apply(m,CX,CY,6,t).status==Status::Ok);
  CHECK(std::abs(height(m,CX,CY)-target)<.026);
  for(int x=CX-6;x<=CX+6;x++)for(int y=CY-6;y<=CY+6;y++){
   double old=word_height(before[K][(x-SX*64)*65+y-SY*64],v.n);
   double now=height(m,x,y),d=std::hypot(double(x-CX),double(y-CY));
   CHECK(std::abs(now-old)<=1.026);
   if(d>=6)CHECK(std::abs(now-old)<1e-8);
   else CHECK(std::abs(now-old-toward(old,target,1.,platform_weight(d,6)))<=.026);
  }
  // A true plateau forms in the full-strength central disc after passes.
  for(int i=0;i<10;i++){auto r=e.apply(m,CX,CY,6,t);CHECK(r.status==Status::Ok||r.status==Status::Empty);}
  for(int dx=-3;dx<=3;dx++)for(int dy=-3;dy<=3;dy++)if(std::hypot(dx,dy)<=3.6)
   CHECK(std::abs(height(m,CX+dx,CY+dy)-target)<=.026);
  CHECK(e.apply(m,CX,CY,6,flat(target-.5)).status==Status::Ok);
  CHECK(std::abs(height(m,CX,CY)-(target-.5))<=.026);
  auto after=m.dump();all_materials(m,before);
  while(e.undo(m).status==Status::Ok){}CHECK(same_as(m,before));
  while(e.redo(m).status==Status::Ok){}CHECK(same_as(m,after));
 }
 // Smoothing kernel, exactly from pre-stroke snapshots; create a peak and
 // a depression. Compare every touched sample to order-independent math.
 {
  Mock m;Editor e;View v;CHECK(e.load(m,K,v));const auto initial=m.dump();
  const int x=CX+3,y=CY+3;
  CHECK(e.stroke(m,x,y,2,1.).status==Status::Ok);CHECK(e.stroke(m,x+3,y,2,-1.).status==Status::Ok);
  const auto before=m.dump();auto old=[&](int a,int b){return word_height(before.at(K)[(a-SX*64)*65+b-SY*64],v.n);};
  CHECK(e.apply(m,x,y,6,smooth(1.)).status==Status::Ok);
  CHECK(height(m,x,y)<old(x,y));CHECK(height(m,x+3,y)>old(x+3,y));
  for(int a=x-6;a<=x+6;a++)for(int b=y-6;b<=y+6;b++){
   double sum=0;for(int dx=-1;dx<=1;dx++)for(int dy=-1;dy<=1;dy++)
    sum+=(dx?1.:2.)*(dy?1.:2.)*old(a+dx,b+dy);
   auto expected=old(a,b)+toward(old(a,b),sum/16.,1.,falloff(std::hypot(double(a-x),double(b-y)),6));
   CHECK(std::abs(height(m,a,b)-expected)<=.026);
  }
  const auto after=m.dump();CHECK(e.undo(m).status==Status::Ok&&same_as(m,before));
  CHECK(e.redo(m).status==Status::Ok&&same_as(m,after));
  while(e.undo(m).status==Status::Ok){}CHECK(same_as(m,initial));
 }
 // Slope endpoints, oblique projection, no extrapolation, local ramp
 // application and flat cross-slope; repeated application reaches grade.
 {
  Mock m;Editor e;View v;CHECK(e.load(m,K,v));auto before=m.dump();
  const double h=height(m,CX,CY);
  auto t=slope({double(CX-4),double(CY),h-1.},{double(CX+4),double(CY),h+1.});
  for(int i=0;i<12;i++){auto r=e.apply(m,CX,CY,8,t);CHECK(r.status==Status::Ok||r.status==Status::Empty);}
  for(int dx=-4;dx<=4;dx++)for(int dy=-2;dy<=2;dy++){
   CHECK(std::abs(height(m,CX+dx,CY+dy)-t.ramp.height(CX+dx,CY+dy))<=.026);
  }
  auto oblique=slope({10.,10.,20.},{20.,20.,30.});CHECK(std::abs(oblique.ramp.height(10,20)-25.)<1e-9);
  CHECK(oblique.ramp.height(0,0)==20.&&oblique.ramp.height(30,30)==30.);
  all_materials(m,before);while(e.undo(m).status==Status::Ok){}CHECK(same_as(m,before));
 }
 // All new modes at a 4-sector corner, one native refresh callback per
 // transaction, exact mixed-mode history, no stale material or seams.
 {
  Mock m;Editor e;load_four(m,e);auto before=m.dump();
  const double h=height(m,BX,BY);unsigned calls=0;
  Refresh refresh=[&](const Result&r){++calls;CHECK(r.words>0&&r.vertices>0&&r.sectors.size()<=4);return true;};
  std::vector<std::map<int,Words>> states{before};
  for(auto t:{Tool{Mode::Raise,1.,{},{}},smooth(1.),flat(h+.75),slope({double(BX-5),double(BY),h-.5},{double(BX+5),double(BY),h+1.}),Tool{Mode::Lower,.25,{},{}}}){
   auto r=e.apply(m,BX,BY,t.mode==Mode::Raise?3:7,t,refresh);CHECK(r.status==Status::Ok&&r.sectors.size()==4);
   check_seams(m,SX,SY);states.push_back(m.dump());
  }
  CHECK(calls==5&&e.undo_depth()==5);
  for(int i=4;i>=0;i--){CHECK(e.undo(m,refresh).status==Status::Ok&&same_as(m,states[i]));check_seams(m,SX,SY);}
  for(int i=1;i<=5;i++){CHECK(e.redo(m,refresh).status==Status::Ok&&same_as(m,states[i]));check_seams(m,SX,SY);}
  CHECK(calls==15);all_materials(m,before);
  CHECK(e.undo(m).status==Status::Ok);CHECK(e.apply(m,BX,BY,7,flat(h+.95)).status==Status::Ok&&e.redo_depth()==0);
 }
 // Read-only smoothing halo: neighbour unavailable => refuse before any
 // store; if the halo is loaded, it is not included in changed-sector list.
 {
  Mock m;Editor e;load_four(m,e);
  const int x=BX-2,y=CY+3;CHECK(e.stroke(m,x,y,2,1.).status==Status::Ok);
  auto before=m.dump();int count=m.puts;m.unavailable.insert(K+64);
  // Radius 2 edits x in [BX-3,BX-1]; smoothing reads x=BX seam.
  auto r=e.apply(m,x,y,2,smooth(1.));CHECK(r.status==Status::Refused&&m.puts==count&&same_as(m,before));
  m.unavailable.clear();r=e.apply(m,x,y,2,smooth(1.));
  CHECK(r.status==Status::Ok&&r.sectors.size()==1&&r.sectors[0]==K&&m.world.at(K+64).w==before[K+64]);
 }
 // Smooth read-only halo changes during final verification: no store.
 {
  struct Changing:Mock{
   bool arm=false;int watched=K+64,seen=0;
   bool snapshot(int key,View&v){
    if(arm&&key==watched&&++seen==2)sector(key).w[17]^=1u;
    return Mock::snapshot(key,v);
   }
  }m;Editor e;load_four(m,e);CHECK(e.stroke(m,BX-2,CY+3,2,1.).status==Status::Ok);
  const int count=m.puts;m.arm=true;
  CHECK(e.apply(m,BX-2,CY+3,2,smooth(1.)).status==Status::Conflict&&m.puts==count);
 }
 // New modes use the same rollback path. Both a rejected write and a write
 // that lands despite failure restore exactly, and deny-native preserves history.
 for(int mode=0;mode<3;mode++)for(int fail=0;fail<3;fail++){
  Mock m;Editor e;load_four(m,e);const double h=height(m,BX,BY);
  CHECK(e.stroke(m,BX,BY,3,1.).status==Status::Ok);auto before=m.dump();
  Tool t=mode==0?flat(h+.25):mode==1?smooth(1.):slope({double(BX-5),double(BY),h-.2},{double(BX+5),double(BY),h+.2});
  if(fail==0)m.failAt=m.puts+4;
  if(fail==1)m.landAt=m.puts+4;
  const auto r=e.apply(m,BX,BY,6,t,fail==2?Refresh([](const Result&){return false;}):Refresh{});
  CHECK(r.status==(fail==2?Status::RefreshRefused:Status::Failed)&&same_as(m,before)&&!e.locked()&&e.undo_depth()==1);
 }
 // Bad target and invalid tool never write, never start history.
 {
  Mock m;Editor e;const auto nan=std::numeric_limits<double>::quiet_NaN();
  for(auto t:{Tool{Mode::Flatten,.5,{},{}},flat(nan),Tool{Mode::Slope,.5,{},{}},
   slope({10,10,20},{10,10,25}),smooth(nan),flat(90,1.5),Tool{static_cast<Mode>(99),.5,{},{}}}){
   CHECK(e.apply(m,CX,CY,5,t).status==Status::Refused&&m.puts==0&&e.undo_depth()==0);
  }
 }
 // Random mixed sessions, deterministic history including Redo.
 for(unsigned seed=1;seed<=12;seed++){
  Mock m;Editor e;load_four(m,e);auto initial=m.dump();std::mt19937 g(seed);
  for(int i=0;i<120;i++){
   int op=int(g()%7),x=BX-20+int(g()%41),y=BY-20+int(g()%41),r=2+int(g()%15);
   double h=height(m,x,y),strength=.05*(1+int(g()%20));
   if(op==5)e.undo(m);else if(op==6)e.redo(m);
   else{
    Tool t{static_cast<Mode>(op),strength,h+.4,{at::Vec{double(x-8),double(y),h-.5},at::Vec{double(x+8),double(y),h+.5}}};
    auto result=e.apply(m,x,y,r,t);CHECK(result.status==Status::Ok||result.status==Status::Empty);
   }
   CHECK(!e.locked());
  }
  auto end=m.dump();check_seams(m,SX,SY);const auto undo=e.undo_depth(),redo=e.redo_depth();
  while(e.undo(m).status==Status::Ok){}CHECK(same_as(m,initial));
  for(size_t i=0;i<undo;i++)CHECK(e.redo(m).status==Status::Ok);
  CHECK(same_as(m,end)&&e.redo_depth()==redo);
 }
 // HUD dirty rectangle contains the extra anchor markers, clipped at screen edges.
 {
  std::array<at::Screen,at::RingPoints> ring{};std::array<bool,at::RingPoints> visible{};
  std::array<at::Screen,2> anchors{{{.96,.9},{.1,.94}}};std::array<bool,2> yes{{true,true}};
  auto b=at::overlay_bounds(1920,1080,false,ring,visible,anchors,yes);
  CHECK(b.right>=int(.96*1919)&&b.bottom>=int(.94*1079)&&b.right<=1920&&b.bottom<=1080&&b.top==0);
 }
 {std::array<at::Screen,at::RingPoints> pts{};std::array<bool,at::RingPoints> visible{};
  pts[0]={.85,.85};pts[1]={.86,.86};visible[0]=visible[1]=true;
  auto worldBounds=at::overlay_bounds(1920,1080,true,pts,visible,{}, {},98,false,false);
  CHECK(worldBounds.width()<=192&&worldBounds.height()<=192&&worldBounds.left>1200);
 }
 std::puts("PASS Alpha15: mode state, flatten plateau, Gaussian smooth, slope grade, seam/halo, mixed history, rollback, fuzz, HUD");
}
