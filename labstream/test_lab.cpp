#include "lab_core.hpp"
#include <cstdio>
#include <cstdlib>
#include <limits>
#define CHECK(x) do{if(!(x)){std::fprintf(stderr,"FAIL line %d: %s\n",__LINE__,#x);std::abort();}}while(0)
struct Mock {
 lab::Words mem{};
 int calls=0,failAt=-1,corruptAt=-1,reportedFailureAt=-1,matchCalls=0,loseAt=-1,warnings=0;
 bool identity=true;
 bool matches(const lab::Words& expected){++matchCalls;if(matchCalls==loseAt)identity=false;return identity&&mem==expected;}
 bool put(size_t index,uint32_t expected,uint32_t value){
  int call=calls++;
  CHECK(index<mem.size());
  if(!identity||mem[index]!=expected||call==failAt)return false;
  if(call==corruptAt){mem[index]^=0x100u;return false;}
  mem[index]=value;return call!=reportedFailureAt;
 }
 void write_warning(){++warnings;}
};
int main(){
 using namespace lab;
 Area a{};CHECK(!area_for(2024.25,1870.5,a));
 CHECK(a.sx==31&&a.sy==29&&a.x==38&&a.y==12);
 CHECK(area_for(0,0,a));CHECK(area_for(63.5,50,a));CHECK(area_for(4096,10,a));
 CHECK(area_for(std::numeric_limits<double>::quiet_NaN(),10,a));
 CHECK(area_for(16,16,a));CHECK(area_for(15.9,15.9,a));
 CHECK(!area_for(20.5,20.5,a));
 Node n{};n.size=65;n.step=.05f;n.base=60;
 Words raw{};for(size_t i=0;i<raw.size();i++)raw[i]=(uint32_t(200+i%50)<<20)|uint32_t((i*1777)&MaterialMask);
 Plan p{};CHECK(!make_plan(a,n,raw,p));CHECK(std::abs(p.lift-.5)<1e-6);
 unsigned changed=0;
 for(size_t i=0;i<raw.size();i++){
  if(raw[i]!=p.after[i]){++changed;CHECK((p.after[i]&MaterialMask)==(raw[i]&MaterialMask));CHECK((p.after[i]>>20)==(raw[i]>>20)+10);}
 }
 CHECK(changed==36);
 CHECK(p.edits.front().index==size_t(a.x)*65+a.y);
 CHECK(p.edits.back().index==size_t(a.x+5)*65+a.y+5);
 for(double x=a.x+.1;x<a.x+5;x+=.21)for(double y=a.y+.1;y<a.y+5;y+=.23)
  CHECK(std::abs(sample_height(n,p.after,x,y)-sample_height(n,raw,x,y)-.5)<.0001);
 CHECK(sample_height(n,p.after,a.x-1,a.y+2)==sample_height(n,raw,a.x-1,a.y+2));
 CHECK(std::isnan(sample_height(n,raw,NAN,5)));
 Node bad=n;bad.lod=1;CHECK(make_plan(a,bad,raw,p));bad=n;bad.step=.07f;CHECK(make_plan(a,bad,raw,p));
 bad=n;bad.step=1e-12f;CHECK(make_plan(a,bad,raw,p));
 auto high=raw;high[p.edits[1].index]=0xffff0123;CHECK(make_plan(a,n,high,p));CHECK(p.before==raw);
 Area ref{0,0,14,14};CHECK(make_plan(ref,n,raw,p));
 Area seam{0,0,60,20};CHECK(make_plan(seam,n,raw,p));
 // Exhaustive cursor grid: accepted edits may not touch edges or reference vertices.
 unsigned accepted=0;
 for(int x=0;x<64;x++)for(int y=0;y<64;y++){
  Area area{};
  if(!area_for(x+.5,y+.5,area)){Plan tmp{};CHECK(!make_plan(area,n,raw,tmp));++accepted;
   for(auto&e:tmp.edits){int xx=int(e.index/65),yy=int(e.index%65);CHECK(xx>=2&&xx<=62&&yy>=2&&yy<=62);CHECK(xx%16||yy%16);}
  }
 }
 CHECK(accepted>1000);
 // Successful application and exact rollback.
 {Mock m{raw};Transaction t(p);CHECK(t.apply(m)==Result::Applied);CHECK(m.mem==p.after&&m.calls==36);
 CHECK(t.restore(m)==Result::Restored);CHECK(m.mem==raw&&m.calls==72&&t.count==0);}
 // Initial unrelated edit: do not write.
 {Mock m{raw};m.mem[0]^=1;Transaction t(p);CHECK(t.apply(m)==Result::Refused&&m.calls==0);}
 // Every possible write failure, before modification and after modification:
 // restore exactly the confirmed prefix, never overwrite other words.
 for(int i=0;i<36;i++){
  Mock m{raw};m.failAt=i;Transaction t(p);CHECK(t.apply(m)==Result::FailedRestored);CHECK(m.mem==raw&&t.count==0);
  Mock m2{raw};m2.reportedFailureAt=i;Transaction t2(p);CHECK(t2.apply(m2)==Result::FailedRestored);CHECK(m2.mem==raw&&m2.warnings==1);
  Mock m3{raw};m3.corruptAt=i;Transaction t3(p);CHECK(t3.apply(m3)==Result::Lost&&t3.locked);CHECK(m3.calls==i+1);
  CHECK(t3.restore(m3)==Result::Lost&&m3.calls==i+1);
 }
 // Lose identity at every snapshot check in the forward pass. No stale writes.
 for(int i=1;i<=73;i++){
  Mock m{raw};m.loseAt=i;Transaction t(p);auto r=t.apply(m);CHECK(r==Result::Lost||r==Result::Refused);
  int writes=m.calls;CHECK(!m.identity);CHECK(t.restore(m)==Result::Lost);CHECK(m.calls==writes);
 }
 // External mutation after apply: refuse rollback completely.
 {Mock m{raw};Transaction t(p);CHECK(t.apply(m)==Result::Applied);m.mem[0]^=1;CHECK(t.restore(m)==Result::Lost&&m.calls==36);}
 {Mock m{raw};Transaction t(p);CHECK(t.apply(m)==Result::Applied);m.identity=false;CHECK(t.restore(m)==Result::Lost&&m.calls==36);}
 // Rollback failure: lock instead of blindly trying again.
 for(int i=36;i<72;i++){
  Mock m{raw};Transaction t(p);CHECK(t.apply(m)==Result::Applied);m.failAt=i;
  CHECK(t.restore(m)==Result::Lost);int writes=m.calls;CHECK(t.restore(m)==Result::Lost&&m.calls==writes);
 }
 std::printf("PASS: %u accepted cursor cells; 36 samples; quantization/materials; exact rollback; all write/rollback failure positions; lost identity\n",accepted);
}
