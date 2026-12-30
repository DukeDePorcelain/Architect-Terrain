#include "plan_core.hpp"
#include <cassert>
#include <map>
#include <iostream>
using namespace plan;
int main(){
 constexpr uintptr_t vt=0x222000;
 std::map<uintptr_t,Node> nodes;
 uintptr_t next=0x200000;
 auto build=[&](auto&&self,uintptr_t p,int level,int x,int y)->void{
  auto&n=nodes[p];n.p=p;n.vt=vt;n.level=uint8_t(level);n.x=uint16_t(x);n.y=uint16_t(y);
  float side=float(64<<level);n.box={{float(x),float(y),-5},{float(x)+side,float(y)+side,30}};
  if(level){n.child=next;next+=4*Stride;int d=32<<level;for(int i=0;i<4;i++)self(self,n.child+i*Stride,level-1,x+(i&1)*d,y+((i>>1)&1)*d);}
 };
 build(build,0x100000,6,0,0);
 auto read=[&](uintptr_t p,Node&n){auto i=nodes.find(p);if(i==nodes.end())return false;n=i->second;return true;};
 auto leaf=[](const Node&n){return n.x%64==0&&n.y%64==0;};
 Box a{{61,61,-100},{67,67,100}}; Walk w{},b{};
 assert(walk(0x100000,a,vt,read,leaf,w)==Status::OK&&w.leaves==4);
 assert(walk(0x100000,a,vt,read,leaf,b)==Status::OK&&same(w,b));
 nodes[w.affected.back().p].job=0x555000;
 assert(walk(0x100000,a,vt,read,leaf,b)==Status::OK&&!same(w,b));
 Box z{{61,61,30},{67,67,100}};assert(walk(0x100000,z,vt,read,leaf,b)==Status::Empty);
 Box touch{{1,1,-1},{64,64,1}};assert(walk(0x100000,touch,vt,read,leaf,b)==Status::OK&&b.leaves==1);
 Box all{{0,0,-1},{4096,4096,1}};assert(walk(0x100000,all,vt,read,leaf,b)==Status::Budget);
 auto saved=nodes[0x100000].child;nodes[0x100000].child=0;
 assert(walk(0x100000,a,vt,read,leaf,b)==Status::InvalidTree);nodes[0x100000].child=saved;
 assert(walk(0x100000,a,vt,read,[](const Node&){return false;},b)==Status::LeafMismatch);
 auto missing=[&](uintptr_t p,Node&n){return p!=saved&&read(p,n);};
 assert(walk(0x100000,a,vt,missing,leaf,b)==Status::ReadFailed);
 a.max[2]=std::numeric_limits<float>::quiet_NaN();assert(walk(0x100000,a,vt,read,leaf,b)==Status::BadBox);
 std::cout<<"PASS plan footprint, strict edge, 4 leaves, stale snapshots, invalid tree, budget\n";
}
