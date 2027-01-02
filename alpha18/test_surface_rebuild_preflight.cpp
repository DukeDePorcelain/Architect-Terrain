#include "surface_rebuild_preflight.hpp"
#include <cstdlib>
#include <cstdio>
#define CHECK(x) do{if(!(x)){std::fprintf(stderr,"FAIL line %d: %s\n",__LINE__,#x);std::abort();}}while(0)
using namespace material;
using namespace material_rebuild;
static Sector make(int id0,int id1) {
 Sector s{};s.palette.fill(Undefined);s.palette[0]=uint8_t(id0);s.palette[1]=uint8_t(id1);s.palette[15]=Hole;
 s.words.fill(0xabc00000u);return s;
}
int main(){
 Snapshot s; s.sectors[0]=make(4,7);s.sectors[1]=make(11,7);s.sectors[64]=make(19,7);s.sectors[65]=make(22,7);
 // Put target in the same leaf already, not just in its reserved palette.
 s.sectors[0].words[4*65+4]=0xabc00111;
 Ids ids;for(int id:{4,7,11,19,22})ids.set(id);
 s.records[0]=std::vector<Ids>(7,ids);
 Ids u;CHECK(usage(s.sectors,0,u));CHECK(u==ids);
 Plan p;
 CHECK(plan([&](int key,Sector&out){auto it=s.sectors.find(key);if(it==s.sectors.end())return false;out=it->second;return true;},20,20,5,1,7,p)==PlanStatus::Ok);
 auto a=preflight(s,p);CHECK(a.status==Status::Eligible);
 auto b=s;b.sectors.erase(65);CHECK(preflight(b,p).status==Status::MissingSector);
 b=s;b.records[0].pop_back();CHECK(preflight(b,p).status==Status::MissingRecords);
 for(int level=0;level<7;level++){b=s;b.records[0][level].reset(7);auto q=preflight(b,p);CHECK(q.status==Status::MissingLayer&&q.level==unsigned(level));}
 // If the target was only reserved in palette (not used), metadata set changes.
 b=s;b.sectors[0].words[4*65+4]=0xabc00000;
 CHECK(preflight(b,p).status==Status::ChangedInventory);
 b=s;b.sectors[65].words[0]=0xabc0000f;CHECK(preflight(b,p).status==Status::InvalidMaterial);
 b=s;b.sectors[0].words[p.edits.front().index]^=0x100000;CHECK(preflight(b,p).status==Status::InvalidPlan);
 auto original=s.sectors;auto malicious=p;malicious.edits.front().to^=0x100000;CHECK(preflight(s,malicious).status==Status::InvalidPlan);
 CHECK(s.sectors[0].words==original[0].words);
 // Last leaf must clamp to 4095 and not require nonexistent neighbours.
 Sectors edge;edge[4095]=make(4,7);CHECK(usage(edge,4095,u)&&u.count()==1&&u.test(4));
 std::puts("PASS: inclusive native footprint, neighbouring palettes, leaf/ancestor records, inventory changes, stale plan, hole and world edge; no mutations.");
}
