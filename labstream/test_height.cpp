#include "snapshot.hpp"
#include <cstdio>
#include <map>
#include <limits>
#define CHECK(v) do { if(!(v)){std::fprintf(stderr,"FAIL line %d: %s\n",__LINE__,#v);return 1;} }while(0)
struct Plane {
 int extent()const{return 4096;}
 ATStatus cell(int x,int y,at::Cell&c){double z=10+.1*x+.2*y;c={z,z+.1,z+.2,z+.3};return AT_OK;}
};
struct Ridge {
 int extent()const{return 4096;}
 ATStatus cell(int x,int,at::Cell&c){double a=x==2?5:0,b=x+1==2?5:0;c={a,b,a,b};return AT_OK;}
};
struct StepSurface {
 int boundary=64;double rise=.05;bool reverse=false,axisY=false;ATStatus failure=AT_OK;
 int extent()const{return 4096;}
 ATStatus cell(int x,int y,at::Cell&c){bool high=(axisY?y:x)>=boundary;if(reverse)high=!high;
  if(high&&failure!=AT_OK)return failure;
  double z=high?rise:0;c={z,z,z,z};return AT_OK;}
};
struct Mock {
 Layout l{};bool live=true,changed=false,corrupt=false,unsupported=false,seam=false,duplicate=false,junction=false,allowedSeam=false;
 std::map<int,std::array<uint32_t,at::Words>> data;
 Mock(){l.terrain=1;l.grid=2;l.nodes=3;l.root=4;l.width=64;l.shift=6;l.units=4096;l.sectorMetres=64;l.worldExtent=4096;l.unit=l.inv=1;}
 bool current(Layout&out){out=l;return live;}
 static double sample(int x,int y){
  int sx=std::min(x/64,63),sy=std::min(y/64,63);int i=(x-sx*64)/16,j=(y-sy*64)/16;
  return refs[sx*64+sy][i*5+j];
 }
 bool locate(const Layout&,int x,int y,uintptr_t&p,Node&n){
  int k=x*64+y;p=0x100000+uintptr_t(k)*0x100;
  n.samples=0x10000000+uintptr_t(k)*0x10000;n.size=65;n.base=0;n.step=.05f;n.lod=unsupported?1:0;
  if(duplicate){p=0x100000;n.samples=0x10000000;}
  if(changed)p+=8;
  if(data.find(k)==data.end()){
    auto& a=data[k];
    // Choose a per-sector quantization base to keep 12-bit code in range;
    // test world near origin has z<204 m, so zero base remains valid.
    for(int i=0;i<65;i++)for(int j=0;j<65;j++){
      int wx=x*64+i,wy=y*64+j;
      int xx=wx/16*16,yy=wy/16*16;
      double z=sample(xx,yy);
      a[size_t(i)*65+j]=uint32_t(z)<<20;
    }
  }
  return live;
 }
 bool copy(uintptr_t p,uint32_t*o,size_t n){
  int k=int((p-0x10000000)/0x10000);
  auto it=data.find(k);if(it==data.end()||n!=at::Words)return false;
  std::copy(it->second.begin(),it->second.end(),o);
  if(seam&&k==64)o[5]+=20u<<20;
  if(allowedSeam&&k==64){o[5]+=1u<<20;o[6]+=1u<<20;}
  // Each neighbor differs from owner by 0.10, but extremes differ by 0.20.
  // Mock has a 0.05 step; use four quantization steps between extremes.
  if(junction&&k==1)o[64*65]+=2u<<20;
  if(junction&&k==64)o[64]-=2u<<20;
  if(corrupt)o[10]^=1;
  return true;
 }
};
int main(){
 using namespace at;
 Cell c{0,0,0,10};CHECK(height(c,.25,.25)==0);CHECK(std::abs(height(c,.75,.75)-5)<1e-10);
 Plane p;double z=0;CHECK(height_at(p,3.5,4.5,z)==AT_OK&&std::abs(z-11.25)<1e-8);
 CHECK(height_at(p,4096,1,z)==AT_OUTSIDE&&height_at(p,-.01,1,z)==AT_OUTSIDE);
 RayHit h{};CHECK(raycast(p,{3.5,4.5,20},{0,0,-1},100,h)==AT_OK&&std::abs(h.p.z-11.25)<1e-8);
 CHECK(raycast(p,{3.5,4.5,20},{1,0,-1},100,h)==AT_OK&&std::abs(h.p.z-(10+.1*h.p.x+.2*h.p.y))<1e-8);
 Vec d{1,0,-1};CHECK(normalize(d));Vec e=h.p-(Vec{3.5,4.5,20}+d*h.distance);CHECK(dot(e,e)<1e-18);
 CHECK(raycast(p,{64,64,50},{-1,-1,-1},100,h)==AT_OK&&h.p.x<64&&h.p.y<64);
 CHECK(raycast(p,{3,4,0},{0,0,-1},100,h)==AT_BELOW_SURFACE);
 CHECK(raycast(p,{3,4,0},{0,0,1},100,h)==AT_BELOW_SURFACE);
 CHECK(raycast(p,{3,4,100},{0,0,1},100,h)==AT_NO_HIT);
 CHECK(raycast(p,{3,4,100},{0,0,0},100,h)==AT_BAD_ARGUMENT);
 Ridge ridge;CHECK(raycast(ridge,{.5,.5,2},{1,0,0},5,h)==AT_OK&&std::abs(h.p.x-1.4)<1e-8);
 // Regression: sector discontinuities 5 and 11 cm; preserve point/ray consistency.
 StepSurface step;
 CHECK(raycast(step,{63.5,1.5,.025},{1,0,0},2,h)==AT_OK&&h.seamTransition&&std::abs(h.p.x-64)<1e-10&&std::abs(h.p.z-.025)<1e-10&&std::abs(h.distance-.5)<1e-10);
 step.rise=.11;
 CHECK(raycast(step,{63.5,1.5,.055},{1,0,0},2,h)==AT_OK&&h.seamTransition);
 step.rise=.111;
 CHECK(raycast(step,{63.5,1.5,.055},{1,0,0},2,h)==AT_SEAM);
 step.rise=.05;step.boundary=63;
 CHECK(raycast(step,{62.5,1.5,.025},{1,0,0},2,h)==AT_SEAM);
 step.boundary=64;step.reverse=true;
 CHECK(raycast(step,{64.5,1.5,.025},{-1,0,0},2,h)==AT_OK&&h.seamTransition);
 CHECK(raycast(step,{63.5,1.5,.025},{1,0,0},2,h)==AT_BELOW_SURFACE);
 step.reverse=false;step.axisY=true;
 CHECK(raycast(step,{1.5,63.5,.025},{0,1,0},2,h)==AT_OK&&h.seamTransition);
 step.axisY=false;
 CHECK(raycast(step,{63.5,63.5,.025},{1,1,0},2,h)==AT_OK&&h.seamTransition);
 step.failure=AT_UNVERIFIED;
 CHECK(raycast(step,{63.5,1.5,.025},{1,0,0},2,h)==AT_UNVERIFIED);
 step.failure=AT_OK;
 CHECK(raycast(step,{63.5,1.5,1},{0,0,-1},2,h)==AT_OK&&!h.seamTransition);
 CHECK(raycast(step,{63.5,1.5,.1},{1,0,0},2,h)==AT_NO_HIT);
 Camera cam{{0,0,0},{1,0,0},{0,1,0},{0,0,1},1,.5};Screen sc{};
 CHECK(camera_ok(cam)&&project(cam,{0,10,0},sc)&&sc.x==.5&&sc.y==.5);
 CHECK(project(cam,{5,10,2.5},sc)&&sc.x==.75&&sc.y==.25);CHECK(!project(cam,{0,-1,0},sc));
 std::array<Vec,RingPoints> ring{};CHECK(brush(p,{100,100,0},5,ring)==AT_OK&&std::abs(ring[0].x-105)<1e-9);
 CHECK(brush(p,{1,1,0},5,ring)==AT_OUTSIDE&&brush(p,{100,100,0},31,ring)==AT_BAD_ARGUMENT);
 Mock m;CHECK(geometry(m.l));Batch<Mock>b(m,m.l);
 CHECK(height_at(b,63.9,5.5,z)==AT_OK&&b.finish()==AT_OK&&b.unique()==2);
 Mock m2;m2.seam=true;Batch<Mock>b2(m2,m2.l);CHECK(height_at(b2,63.9,5.5,z)==AT_SEAM);
 Mock m3;Batch<Mock>b3(m3,m3.l);CHECK(height_at(b3,2,3,z)==AT_OK);m3.corrupt=true;CHECK(b3.finish()==AT_CHANGED);
 Mock m4;Batch<Mock>b4(m4,m4.l);CHECK(height_at(b4,2,3,z)==AT_OK);m4.changed=true;CHECK(b4.finish()==AT_CHANGED);
 Mock m5;Batch<Mock>b5(m5,m5.l);CHECK(height_at(b5,2,3,z)==AT_OK);m5.live=false;CHECK(b5.finish()==AT_CHANGED);
 Mock m6;m6.unsupported=true;Batch<Mock>b6(m6,m6.l);CHECK(height_at(b6,1,1,z)==AT_UNSUPPORTED);
 Mock m7;Batch<Mock>b7(m7,m7.l);CHECK(height_at(b7,1,1,z)==AT_OK);m7.l.nodes=100;CHECK(b7.finish()==AT_CHANGED);
 Mock m8;m8.duplicate=true;Batch<Mock>b8(m8,m8.l);CHECK(b8.verify_sector(0,0)==AT_OK&&b8.verify_sector(0,1)==AT_UNVERIFIED&&b8.unique()==1);
 Mock m10;m10.junction=true;Batch<Mock>b10(m10,m10.l);CHECK(height_at(b10,63.9,63.9,z)==AT_SEAM);
 // Real Batch path: its neighbor check must accept the sample mismatch
 // before the ray may handle it as a valid seam transition.
 Mock m11;m11.allowedSeam=true;Batch<Mock>b11(m11,m11.l);
 double lower=0,higher=0;
 CHECK(height_at(b11,63.999999,5.5,lower)==AT_OK&&height_at(b11,64,5.5,higher)==AT_OK&&higher>lower+.04&&higher<lower+.06);
 CHECK(raycast(b11,{63.999999,5.5,(lower+higher)*.5},{1,0,0},1,h)==AT_OK&&h.seamTransition&&b11.finish()==AT_OK);
 Mock m12;Batch<Mock>b12(m12,m12.l);ATXY pts[3]={{2,2},{3,3},{4,4}};double zz[3]{-1,-1,-1};
 CHECK(heights_at(b12,pts,3,zz)==AT_OK&&b12.unique()==1);
 Mock m13;Batch<Mock>b13(m13,m13.l);pts[2]={4096,0};zz[0]=zz[1]=zz[2]=-1;
 CHECK(heights_at(b13,pts,3,zz)==AT_OUTSIDE&&zz[0]==-1&&zz[1]==-1&&zz[2]==-1);
 Mock m9;Batch<Mock>b9(m9,m9.l);CHECK(height_at(b9,1,1,z)==AT_OK);m9.l.system=222;CHECK(b9.finish()==AT_CHANGED);
 std::puts("PASS: triangles, ray traversal, brush, projection, bounds, both sides of seam, LOD refusal, data/header/layout invalidation; verified sector-step crossings");
}
