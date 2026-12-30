#pragma once
#include <array>
#include <vector>
#include <cstdint>
#include <cmath>
#include <limits>
#include <algorithm>
#include <utility>
namespace plan {
struct Box {float min[3]{},max[3]{};};
static_assert(sizeof(Box)==24,"AABB ABI");
inline bool valid(const Box&b){for(int i=0;i<3;i++)if(!std::isfinite(b.min[i])||!std::isfinite(b.max[i])||b.min[i]>b.max[i]||std::abs(b.min[i])>100000||std::abs(b.max[i])>100000)return false;return true;}
inline bool overlap(const Box&a,const Box&b){for(int i=0;i<3;i++)if(a.min[i]>=b.max[i]||b.min[i]>=a.max[i])return false;return true;}
inline bool same(const Box&a,const Box&b){for(int i=0;i<3;i++)if(a.min[i]!=b.min[i]||a.max[i]!=b.max[i])return false;return true;}
constexpr uintptr_t Stride=0x188;
constexpr size_t MaxNodes=128;
struct Node {
 uintptr_t p=0,child=0,job=0,owner=0,mesh=0,vt=0;
 uint8_t level=0;uint16_t x=0,y=0;
 Box box{};
};
inline bool same(const Node&a,const Node&b){return a.p==b.p&&a.child==b.child&&a.job==b.job&&a.owner==b.owner&&a.mesh==b.mesh&&a.vt==b.vt&&a.level==b.level&&a.x==b.x&&a.y==b.y&&same(a.box,b.box);}
inline bool safe_ptr(uintptr_t p,size_t bytes){return p>=0x10000&&!(p&7)&&p<=(std::numeric_limits<uintptr_t>::max)()-bytes;}
enum class Status {OK, BadBox, ReadFailed, InvalidTree, Budget, LeafMismatch, Empty};
inline const char* name(Status s){switch(s){case Status::OK:return "OK";case Status::BadBox:return "BAD_BOX";case Status::ReadFailed:return "READ_FAILED";case Status::InvalidTree:return "INVALID_TREE";case Status::Budget:return "BUDGET";case Status::LeafMismatch:return "LEAF_MISMATCH";default:return "EMPTY";}}
struct Walk {std::vector<Node> visited,affected;unsigned leaves=0;};
inline bool same(const Walk&a,const Walk&b){if(a.leaves!=b.leaves||a.visited.size()!=b.visited.size()||a.affected.size()!=b.affected.size())return false;for(size_t i=0;i<a.visited.size();i++)if(!same(a.visited[i],b.visited[i]))return false;for(size_t i=0;i<a.affected.size();i++)if(!same(a.affected[i],b.affected[i]))return false;return true;}
// Read-only prediction of native strict 3D overlap traversal. Validate every child header
// encountered, including non-overlapping children; never trust a null pointer as a leaf at level>0.
template<class Read,class Leaf> Status walk(uintptr_t root,const Box&area,uintptr_t vt,Read read,Leaf leaf,Walk&out){
 if(!valid(area)||area.min[0]>=area.max[0]||area.min[1]>=area.max[1]||area.min[2]>=area.max[2])return Status::BadBox;
 Walk w{};
 auto visit=[&](auto&&self,uintptr_t p,int expected)->Status{
  if(w.visited.size()>=MaxNodes)return Status::Budget;
  if(!safe_ptr(p,Stride)||std::any_of(w.visited.begin(),w.visited.end(),[&](const Node&n){return n.p==p;}))return Status::InvalidTree;
  Node n{};if(!read(p,n))return Status::ReadFailed;
  if(n.p!=p||n.vt!=vt||!valid(n.box)||n.level>6||(expected>=0&&n.level!=expected)||
     (n.level==0&&n.child)||(n.level>0&&!safe_ptr(n.child,Stride*4)))return Status::InvalidTree;
  w.visited.push_back(n);
  if(!overlap(n.box,area))return Status::OK;
  w.affected.push_back(n);
  if(n.level==0){if(!leaf(n))return Status::LeafMismatch;++w.leaves;return Status::OK;}
  for(unsigned i=0;i<4;i++){auto s=self(self,n.child+i*Stride,n.level-1);if(s!=Status::OK)return s;}
  return Status::OK;
 };
 auto s=visit(visit,root,6);
 if(s!=Status::OK)return s;
 if(!w.leaves)return Status::Empty;
 out=std::move(w);return Status::OK;
}
}
