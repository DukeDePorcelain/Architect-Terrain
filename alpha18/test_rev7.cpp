#include "test_fixture.hpp"
#include "profile_core.hpp"
#include "catalog_input.hpp"
#include "restore_pacing.hpp"
#include "refresh_queue.hpp"
using namespace persistence;
using namespace construction;
int main(){
 CatalogInput q;
 CHECK(q.push(SearchStep,2)&&q.push(SearchStep,4)&&q.front().arg==6);
 CHECK(q.push(SearchChar,'b')&&q.push(SearchStep,-2)&&q.push(SearchStep,1));
 q.pop();CHECK(q.front().op==SearchChar&&q.front().arg=='b');q.pop();CHECK(q.front().arg==-1);q.pop();
 CHECK(q.front().op==None);
 for(int i=0;i<48;i++)CHECK(q.push(SearchChar,'a'));
 CHECK(!q.push(SearchChar,'a'));q.clear();CHECK(q.front().op==None);
 CHECK(catalog_click(50,86).op==SearchCategory&&catalog_click(350,86).arg==1);
 CHECK(catalog_click(100,111).arg==101&&catalog_click(210,111).arg==102&&catalog_click(250,111).arg==103&&catalog_click(350,111).arg==104&&catalog_click(450,111).arg==115&&catalog_click(550,111).arg==116);
 CHECK(catalog_click(50,158).op==CatalogHighlight&&catalog_click(50,349).arg==8);
 CHECK(catalog_click(50,374).op==SearchSelect&&catalog_click(350,374).op==CatalogFavorite&&catalog_click(610,374).op==None);
 CHECK(std::string(reason_text(10))=="line_requires_fence_or_straight_path_and_no_group");
 Channel c;c.start(100);c.observe(c.session(),0,0,100);Target t{};t.catalog=t.panel=true;
 CHECK(c.send(CatalogHighlight,2,t,101));auto w=c.wire({},2,102);CHECK(w[CatalogOpen]==1&&w[Op]==CatalogHighlight&&w[Arg]==2);
 c.observe(c.session(),c.sequence(),1,103);CHECK(!c.busy());
 restore_pacing::Gate g;g.user(1000);CHECK(!g.ready(1649,0)&&g.ready(1650,0));
 g.completed(2000,437,3,true);CHECK(g.next==2937&&!g.ready(2936,0));
 CHECK(!g.ready(2937,3));CHECK(!g.ready(3117,3));CHECK(g.ready(5000,3)); // bounded pressure defer
 g.completed(5500,500,0,false);CHECK(g.next==6500);
 // Bounded queue produces exactly the old round-robin due set/order,
 // including wraparound, inactive cells, revisions and expiry.
 refresh_queue::Queue cells;auto r=cells.begin();
 for(int i=0;i<170;i++){cells.publish(i,r,100,1,2,i%5==0?400:0);if(i%7==0)cells.observe(i,r,101,refresh_queue::Scan::Complete);}
 int scan=33,old=33;
 for(int k=0;k<8;k++){
  auto all=cells.due(200);std::map<int,refresh_queue::Work> expected;
  auto it=all.upper_bound(old);
  for(size_t i=0;i<std::min<size_t>(48,all.size());++i){if(it==all.end())it=all.begin();old=it->first;expected.insert(*it++);}
  auto actual=cells.due_bounded(200,scan,48);CHECK(actual.size()==expected.size()&&old==scan);
  for(auto&kv:actual)CHECK(expected.count(kv.first)&&expected.at(kv.first).rev==kv.second.rev);
 }
 // The real replay executor can merge exactly two adjacent interior tiles;
 // default one-tile replay remains unchanged and rejects this input.
 constexpr int key=31*64+29,x=31*64+24,y=29*64+20;
 Mock source;Editor e;Profile p;View v;CHECK(e.load(source,key,v));
 e.set_edit_guard([&](int k,const View&v){return p.verify(k,v,e,true);});
 auto changed=e.stroke(source,x,y,4,.5);CHECK(changed.status==Status::Ok&&p.capture(e,changed));
 Mock dest;Editor restore;CHECK(restore.load(dest,key,v));Scheduler sched;
 auto pair=sched.next(dest,restore,p,x,y,true);
 CHECK(brush::compact_replay_pair(pair));
 auto guard=[&](int k,const View&v){return p.verify(k,v,restore,false);};
 CHECK(restore.replay(dest,pair,guard).status==Status::Refused&&dest.puts==0);
 auto bad=pair;bad[0].index=0;CHECK(!brush::compact_replay_pair(bad));
 auto far=pair;far[0].index=60*65+60;CHECK(!brush::compact_replay_pair(far));
 auto wrong=pair;wrong[0].key++;CHECK(!brush::compact_replay_pair(wrong));
 auto initial=dest.dump();
 unsigned native=0;auto refused=restore.replay(dest,pair,guard,[&](const brush::Result&){++native;return false;},true);
 CHECK(refused.status==Status::RefreshRefused&&native==1&&same_as(dest,initial));
 auto applied=restore.replay(dest,pair,guard,[&](const brush::Result& r){++native;CHECK(r.max[0]-r.min[0]<=15&&r.max[1]-r.min[1]<=15);return true;},true);
 CHECK(applied.status==Status::Ok&&native==2&&same_as(dest,source.dump())&&restore.undo_depth()==0);
 CHECK(restore.replay(dest,pair,guard,{},true).status==Status::Empty);
 std::puts("PASS Rev7: ordered catalog input, bounded scroll, safe click map and wire; completion-paced restore; bounded same-cell queue; real adjacent-tile replay, rollback, seam/distance refusal and idempotence");
}
