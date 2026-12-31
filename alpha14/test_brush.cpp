#include "brush_core.hpp"
#include "proc_sync.hpp"
#include <cstdio>
#include <cstdlib>
#include <random>
#include <set>
#define CHECK(x) do{if(!(x)){std::fprintf(stderr,"FAIL line %d: %s\n",__LINE__,#x);std::exit(1);}}while(0)
using namespace brush;
static double ref_height(int x,int y){ // bilinear between the real 16 m reference points
 auto at_ref=[](int wx,int wy){
  int fx=std::min(wx/file_side,file_width-1),fy=std::min(wy/file_side,file_width-1);
  return refs[fx*file_width+fy][((wx-fx*file_side)/ref_spacing)*5+(wy-fy*file_side)/ref_spacing]*double(file_quant);
 };
 int x0=x/16*16,y0=y/16*16,x1=std::min(x0+16,4096),y1=std::min(y0+16,4096);
 double u=(x-x0)/16.,v=(y-y0)/16.;
 return (1-u)*((1-v)*at_ref(x0,y0)+v*at_ref(x0,y1))+u*((1-v)*at_ref(x1,y0)+v*at_ref(x1,y1));
}
struct Mock {
 Layout l{};std::map<int,View> world;std::set<int> unavailable;
 int puts=0,failAt=-1,landAt=-1,dieAt=-1;float step=.05f;
 Mock(){l.shift=6;l.unit=l.inv=1;l.sectorMetres=64;}
 const Layout&layout()const{return l;}
 View&sector(int key){
  auto it=world.find(key);if(it!=world.end())return it->second;
  View&v=world[key];v.node=0x1000+key;v.n.size=65;v.n.step=step;
  const int sx=key/64,sy=key%64;double lo=1e9;
  for(int i=0;i<65;i++)for(int j=0;j<65;j++)lo=std::min(lo,ref_height(sx*64+i,sy*64+j));
  v.n.base=float(std::floor(lo)-(key%3));   // different base per sector
  for(int i=0;i<65;i++)for(int j=0;j<65;j++){
   auto code=std::llround((ref_height(sx*64+i,sy*64+j)-v.n.base)/step);CHECK(code>=0&&code<=4095);
   v.w[i*65+j]=(uint32_t(code)<<20)|uint32_t((i*977+j*13)&MaterialMask);
  }
  return v;
 }
 bool snapshot(int key,View&out){if(unavailable.count(key))return false;out=sector(key);return true;}
 bool put(int key,const View&,size_t i,uint32_t expected,uint32_t value){
  const int call=puts++;if(call==failAt||(dieAt>=0&&call>=dieAt))return false;
  View&v=sector(key);if(v.w[i]!=expected)return false;
  v.w[i]=value;return call!=landAt;
 }
 std::map<int,Words> dump()const{std::map<int,Words>d;for(auto&p:world)d[p.first]=p.second.w;return d;}
 double h(int key,int x,int y){View&v=sector(key);return word_height(v.w[(x-key/64*64)*65+(y-key%64*64)],v.n);}
};
static bool same_as(Mock&m,const std::map<int,Words>&d){for(auto&p:d)if(m.world.at(p.first).w!=p.second)return false;return true;}
// Every vertex stored in two sectors stays within one quantization step.
static void check_seams(Mock&m,int sx,int sy){
 for(int i=0;i<=64;i++){
  CHECK(std::abs(m.h(sx*64+sy,sx*64+64,sy*64+i)-m.h((sx+1)*64+sy,sx*64+64,sy*64+i))<=.0501);
  CHECK(std::abs(m.h(sx*64+sy,sx*64+i,sy*64+64)-m.h(sx*64+sy+1,sx*64+i,sy*64+64))<=.0501);
 }
}
static bool passes(int sx,int sy){Mock m;int k=sx*64+sy;Editor e;View v;return e.load(m,k,v);}
int main(){
 // A 2x2 block of sectors with enough relief to pass the reference check.
 int SX=-1,SY=-1;
 for(int r=0;r<20&&SX<0;r++)for(int x=31-r;x<=31+r&&SX<0;x++)for(int y=29-r;y<=29+r;y++)
  if(passes(x,y)&&passes(x+1,y)&&passes(x,y+1)&&passes(x+1,y+1)){SX=x;SY=y;break;}
 CHECK(SX>=0);
 const int K=SX*64+SY,cx=SX*64+32,cy=SY*64+32,bx=SX*64+64,by=SY*64+64;
 // Brush shape: circular, smooth, maximum at the centre, zero at the rim.
 {Mock m;Editor e;View a;CHECK(e.load(m,K,a));auto before=m.dump();
  auto r=e.stroke(m,cx,cy,6,.5);CHECK(r.status==Status::Ok&&r.sectors.size()==1);
  View&v=m.sector(K);
  CHECK(std::abs(m.h(K,cx,cy)-word_height(before[K][32*65+32],v.n)-.5)<.001);
  for(int i=0;i<65;i++)for(int j=0;j<65;j++){
   const double d=std::hypot(i-32.,j-32.),dh=word_height(v.w[i*65+j],v.n)-word_height(before[K][i*65+j],v.n);
   CHECK((v.w[i*65+j]&MaterialMask)==(before[K][i*65+j]&MaterialMask));
   if(d>=6)CHECK(v.w[i*65+j]==before[K][i*65+j]);
   else CHECK(std::abs(dh-.5*falloff(d,6))<=.0501);
  }
  // Accumulation, then exact undo / redo.
  auto one=m.dump();CHECK(e.stroke(m,cx,cy,6,.5).status==Status::Ok);
  CHECK(std::abs(m.h(K,cx,cy)-word_height(before[K][32*65+32],v.n)-1.0)<.001);
  auto two=m.dump();
  CHECK(e.undo(m).status==Status::Ok&&same_as(m,one));CHECK(e.undo(m).status==Status::Ok&&same_as(m,before));
  CHECK(e.undo(m).status==Status::Empty);
  CHECK(e.redo(m).status==Status::Ok&&same_as(m,one));CHECK(e.redo(m).status==Status::Ok&&same_as(m,two));
  CHECK(e.redo(m).status==Status::Empty);
  // A new stroke clears redo.
  CHECK(e.undo(m).status==Status::Ok);CHECK(e.stroke(m,cx+10,cy,4,-.25).status==Status::Ok);CHECK(e.redo_depth()==0);
 }
 // Edited reference vertices keep the sector usable for this editor.
 {Mock m;Editor e;for(int i=0;i<6;i++)CHECK(e.stroke(m,SX*64+32,SY*64+32,8,1.0).status==Status::Ok);
  View v;CHECK(e.load(m,K,v));Editor fresh;CHECK(!fresh.load(m,K,v));}
 // Lowering mirrors raising.
 {Mock m;Editor e;View a;CHECK(e.load(m,K,a));double h0=m.h(K,cx,cy);auto r=e.stroke(m,cx,cy,5,-.3);
  CHECK(r.status==Status::Ok&&(std::abs(m.h(K,cx,cy)-h0+.3)<.001||r.clamped));}
 // Sector edge and four-sector corner: all copies written, seams closed.
 {Mock m;Editor e;
  for(int k:{K,K+64,K+1,K+65}){View v;CHECK(e.load(m,k,v));}
  check_seams(m,SX,SY);auto before=m.dump();
  auto r=e.stroke(m,bx,cy,7,.75);CHECK(r.status==Status::Ok&&r.sectors.size()==2);check_seams(m,SX,SY);
  CHECK(std::abs(m.h(K,bx,cy)-m.h(K+64,bx,cy))<=.0501);
  r=e.stroke(m,bx,by,9,.6);CHECK(r.status==Status::Ok&&r.sectors.size()==4&&r.words>r.vertices);check_seams(m,SX,SY);
  for(int i=0;i<30;i++){r=e.stroke(m,bx,by,9,(i%2)?-.15:.2);CHECK(r.status==Status::Ok);check_seams(m,SX,SY);}
  while(e.undo(m).status==Status::Ok){}
  CHECK(same_as(m,before));
  // Unavailable neighbour: whole stroke refused, nothing written.
  m.unavailable.insert(K+65);int n=m.puts;CHECK(e.stroke(m,bx,by,5,.5).status==Status::Refused&&m.puts==n&&same_as(m,before));
 }
 // Height range limits are clamped, never wrapped.
 {Mock m;Editor e;Status last=Status::Ok;for(int i=0;i<20000&&last==Status::Ok;i++)last=e.stroke(m,cx,cy,4,1.0).status;
  CHECK(last==Status::Empty);View&v=m.sector(K);CHECK((v.w[32*65+32]>>20)==4095);
  for(int i=0;i<20000;i++)if(e.stroke(m,cx,cy,4,-1.0).status!=Status::Ok)break;
  CHECK((v.w[32*65+32]>>20)==0);}
 // Write failures: every position, with and without the word landing.
 {Mock probe;Editor pe;const int words=int(pe.stroke(probe,bx,by,4,.5).words);CHECK(words>40);
  for(int i=0;i<words;i++)for(int landed=0;landed<2;landed++){
   Mock m;Editor e;for(int k:{K,K+64,K+1,K+65}){View v;CHECK(e.load(m,k,v));}
   auto before=m.dump();(landed?m.landAt:m.failAt)=i;
   CHECK(e.stroke(m,bx,by,4,.5).status==Status::Failed&&same_as(m,before)&&!e.locked()&&e.undo_depth()==0);
  }
  Mock m;Editor e;m.dieAt=5;CHECK(e.stroke(m,cx,cy,5,.5).status==Status::Locked&&e.locked());
  int n=m.puts;CHECK(e.stroke(m,cx,cy,5,.5).status==Status::Locked&&e.undo(m).status==Status::Locked&&m.puts==n);}
 // Failure during undo restores the edited state and keeps history.
 {Mock m;Editor e;CHECK(e.stroke(m,cx,cy,5,.5).status==Status::Ok);auto after=m.dump();m.failAt=m.puts+7;
  CHECK(e.undo(m).status==Status::Failed&&same_as(m,after)&&e.undo_depth()==1);m.failAt=-1;CHECK(e.undo(m).status==Status::Ok);}
 // Sector reloaded by the game: its history is dropped, no stale writes.
 {Mock m;Editor e;CHECK(e.stroke(m,cx,cy,5,.5).status==Status::Ok);CHECK(e.stroke(m,cx+160,cy,5,.5).status!=Status::Locked);
  const size_t depth=e.undo_depth();m.world.erase(K);
  auto r=e.stroke(m,cx+3,cy,4,.25);CHECK(r.status==Status::Ok&&r.purged>0&&e.undo_depth()==depth);}
 {Mock m;Editor e;CHECK(e.stroke(m,cx,cy,5,.5).status==Status::Ok);m.world.erase(K);int n=m.puts;
  auto r=e.undo(m);CHECK(r.status==Status::Empty&&r.purged>0&&m.puts==n);}
 // One side of an edge reloaded: the next stroke still works and heals it.
 {Mock m;Editor e;for(int i=0;i<3;i++)CHECK(e.stroke(m,bx,cy,6,.8).status==Status::Ok);
  m.world.erase(K+64);CHECK(e.stroke(m,bx,cy,6,.2).status==Status::Ok);
  CHECK(std::abs(m.h(K,bx,cy)-m.h(K+64,bx,cy))<=.0501);}
 // Unknown third-party change on an edited sector: refused, not overwritten.
 {Mock m;Editor e;CHECK(e.stroke(m,cx,cy,8,1.0).status==Status::Ok);CHECK(e.stroke(m,cx,cy,8,1.0).status==Status::Ok);
  m.sector(K).w[0]+=100u<<20;int n=m.puts;CHECK(e.undo(m).status!=Status::Ok&&m.puts==n);}
 // Another mod repaints materials: history survives and the paint is kept.
 {Mock m;Editor e;CHECK(e.stroke(m,cx,cy,5,.5).status==Status::Ok);View&v=m.sector(K);const size_t at_=32*65+32;
  const uint32_t before=v.w[at_];v.w[at_]=(before&~MaterialMask)|0x12345u;
  auto r=e.undo(m);CHECK(r.status==Status::Ok&&r.purged==0);CHECK((v.w[at_]&MaterialMask)==0x12345u&&(v.w[at_]>>20)==(before>>20)-10);
  CHECK(e.redo(m).status==Status::Ok&&(v.w[at_]&MaterialMask)==0x12345u&&(v.w[at_]>>20)==(before>>20));}
 // Native-preflight refusal is transactional: no history is published or lost.
 {Mock m;Editor e;View v;CHECK(e.load(m,K,v));auto initial=m.dump();
  unsigned called=0;
  Refresh deny=[&](const Result&r){++called;CHECK(r.words>0);return false;};
  CHECK(e.stroke(m,cx,cy,5,.5,deny).status==Status::RefreshRefused);
  CHECK(called==1&&same_as(m,initial)&&e.undo_depth()==0&&e.redo_depth()==0&&!e.locked());
  Refresh allow=[&](const Result&){++called;return true;};
  CHECK(e.stroke(m,cx,cy,5,.5,allow).status==Status::Ok);auto raised=m.dump();
  CHECK(e.undo(m,deny).status==Status::RefreshRefused&&same_as(m,raised)&&e.undo_depth()==1&&e.redo_depth()==0);
  CHECK(e.undo(m,allow).status==Status::Ok&&same_as(m,initial)&&e.redo_depth()==1);
  CHECK(e.redo(m,deny).status==Status::RefreshRefused&&same_as(m,initial)&&e.redo_depth()==1);
  CHECK(e.stroke(m,cx+3,cy,5,.5,deny).status==Status::RefreshRefused&&same_as(m,initial)&&e.redo_depth()==1);
  CHECK(e.redo(m,allow).status==Status::Ok&&same_as(m,raised));
 }
 {Mock m;Editor e;Refresh denyAndLose=[&](const Result&){m.dieAt=m.puts;return false;};
  CHECK(e.stroke(m,cx,cy,5,.5,denyAndLose).status==Status::Locked&&e.locked());}
 {using namespace proc_sync;size_t n=99;
  CHECK(count({},MaxActive,n)&&n==0);CHECK(count({0x10000,0x10010,0x10020},MaxActive,n)&&n==2);
  CHECK(!count({0x10000,0x10020,0x10010},MaxActive,n));
  CHECK(!count({0x10000,0x10001,0x10020},MaxActive,n));
  CHECK(!count({0x10000,0x20000,0x20000},MaxActive,n));
  const Bounds local{{100,100,30},{164,164,50},0},far{{200,200,30},{264,264,50},0},big{{0,0,0},{4096,4096,500},0};
  float lo[3]={120,120,52},hi[3]={125,125,54};
  CHECK(intersects(local,lo,hi)&&bounded(local)&&!intersects(far,lo,hi)&&!bounded(big));
 }
 // Bad arguments.
 {Mock m;Editor e;CHECK(e.stroke(m,cx,cy,1,.5).status==Status::Refused);CHECK(e.stroke(m,cx,cy,17,.5).status==Status::Refused);
  CHECK(e.stroke(m,cx,cy,5,0).status==Status::Refused);CHECK(e.stroke(m,-1,cy,5,.5).status==Status::Refused);CHECK(m.puts==0);}
 // Encoding matches the words the confirmed Alpha13 wrote in the game log
 // (sector 31,27: base 73.6, step 0.05, +0.50 m).
 {Node n{};n.base=73.6f;n.step=.05f;
  const uint32_t log[][2]={{0x06300000,0x06D00000},{0x06200007,0x06C00007},{0x06700009,0x07100009},{0x05D00004,0x06700004}};
  for(auto&p:log){const auto code=std::llround((word_height(p[0],n)+.5-n.base)/n.step);
   CHECK(((uint32_t(code)<<20)|(p[0]&MaterialMask))==p[1]);}}
 // Raycast source sees the edited surface.
 {Mock m;Editor e;CHECK(e.stroke(m,cx,cy,5,.5).status==Status::Ok);Surface<Mock> s(e,m);at::RayHit hit{};
  CHECK(at::raycast(s,{double(cx),double(cy),m.h(K,cx,cy)+10},{0,0,-1},50,hit)==AT_OK&&std::abs(hit.p.z-m.h(K,cx,cy))<.001);}
 // Random sessions across 4 sectors: undo-all returns the exact original.
 for(unsigned seed=1;seed<=20;seed++){
  Mock m;Editor e;std::mt19937 g(seed);for(int k:{K,K+64,K+1,K+65}){View v;CHECK(e.load(m,k,v));}
  auto before=m.dump();
  for(int i=0;i<150;i++){
   const int op=g()%8;
   if(op==0)e.undo(m);else if(op==1)e.redo(m);
   else{int x=bx-20+int(g()%41),y=by-20+int(g()%41),r=2+int(g()%15);double d=(1+g()%20)*.05*((g()%2)?1:-1);
    auto res=e.stroke(m,x,y,r,d);CHECK(res.status==Status::Ok||res.status==Status::Empty);}
   CHECK(!e.locked());
  }
  check_seams(m,SX,SY);while(e.undo(m).status==Status::Ok){}
  CHECK(same_as(m,before));
 }
 std::printf("PASS brush tests (test sectors %d,%d)\n",SX,SY);
}
