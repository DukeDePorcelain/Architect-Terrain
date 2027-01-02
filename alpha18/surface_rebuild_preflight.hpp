#pragma once
// Rev2 research checkpoint: a conservative, read-only gate for a future
// material executor. No native calls and no changes to the existing planner.
// 35582FC scans inclusive leaf bounds via f6c760; 740FA0 releases existing
// mesh objects but does not insert surface records. This gate is necessary,
// NOT sufficient for runtime painting (texture publication is still unknown).
#include "surface_material.hpp"
#include <bitset>
namespace material_rebuild {
using Ids=std::bitset<material::Types>;
struct Snapshot {
 material::Sectors sectors;
 // IDs of non-null catalog material records in the leaf and its ancestor
 // chain (from leaf to root); captured by a future validated read adapter.
 std::map<int,std::vector<Ids>> records;
};
enum class Status {Eligible,InvalidPlan,MissingSector,InvalidMaterial,MissingRecords,ChangedInventory,MissingLayer};
struct Check {Status status=Status::InvalidPlan;int key=-1;unsigned level=0;Ids before,after;};
inline Status inventory(const material::Sectors& s,int key,Ids&out) {
 if(key<0||key>=4096)return Status::InvalidPlan;
 out.reset();
 int x0=key/64*64,y0=key%64*64;
 // Native scans x0..x0+64 and y0..y0+64 inclusive, then clamps at map edge.
 for(int x=x0;x<=x0+64;++x)for(int y=y0;y<=y0+64;++y) {
  material::Cell c{};
  if(!material::cell(std::min(x,4095),std::min(y,4095),c))return Status::InvalidPlan;
  auto it=s.find(c.key);if(it==s.end())return Status::MissingSector;
  material::Blend b{};
  auto st=material::resolve(it->second.words[c.index],it->second.palette,b);
  if(st!=material::Decode::Ok)return Status::InvalidMaterial; // holes, undefined and corrupt words are fail-closed
  for(unsigned i=0;i<b.size;++i)out.set(b.layers[i].id);
 }
 return Status::Eligible;
}
inline bool usage(const material::Sectors& s,int key,Ids&out) {
 return inventory(s,key,out)==Status::Eligible;
}
inline Check preflight(const Snapshot& snapshot,const material::Plan& plan) {
 Check c;
 if(plan.edits.empty()||plan.edits.size()>4096)return c;
 auto after=snapshot.sectors;
 if(!material::apply_plan(after,plan))return c;
 std::set<int> keys;
 for(const auto&e:plan.edits) {
  int x=e.index/65,y=e.index%65;
  if(x<2||x>62||y<2||y>62)return c;
  keys.insert(e.key);
 }
 // Seam exclusion means no other leaf's inclusive scan contains a changed
 // cell. Still include the positive-edge neighbour cells in usage().
 for(int key:keys) {
  c.key=key;c.level=0;
  c.status=inventory(snapshot.sectors,key,c.before);
  if(c.status!=Status::Eligible)return c;
  c.status=inventory(after,key,c.after);
  if(c.status!=Status::Eligible)return c;
  auto rec=snapshot.records.find(key);
  if(rec==snapshot.records.end()||rec->second.size()!=7) {
   c.status=Status::MissingRecords;return c; // conservative full chain for 64m -> 4096m; validate runtime topology later
  }
  if(c.before!=c.after) {c.status=Status::ChangedInventory;return c;}
  for(size_t i=0;i<rec->second.size();++i) {
   c.level=unsigned(i);
   if((c.after&~rec->second[i]).any()){c.status=Status::MissingLayer;return c;}
  }
 }
 c.status=Status::Eligible;return c;
}
}
