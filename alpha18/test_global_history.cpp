#include "test_fixture.hpp"
#include "profile_core.hpp"
#include "global_history.hpp"
#include "editor_settings.hpp"
#include "construction_wire.hpp"
using namespace unified;
int main(){
 using namespace persistence;
 const int key=31*64+29,x=31*64+32,y=29*64+32;
 Mock m;Editor ed;Profile p;
 View v;CHECK(ed.load(m,key,v));auto original=m.dump();
 ed.set_edit_guard([&](int k,const View&now){return p.verify(k,now,ed,true);});
 History h;
 auto paint=[&](int xx){auto r=ed.stroke(m,xx,y,4,.5);CHECK(r.status==Status::Ok&&p.capture(ed,r));CHECK(h.record({Domain::Terrain,ed.undo_group()}));};
 // One mouse stroke consists of two committed terrain segments.
 ed.begin_stroke();paint(x);const auto a=h.top(false);paint(x+2);ed.end_stroke();CHECK(h.undo_size()==1);
 const auto beforeScene=m.dump();
 construction::Channel c;c.start(100);c.observe(1,0,0,100);construction::Target t{};t.epoch=1;
 CHECK(c.send(construction::Place,0,t,101));c.observe(1,1,1,120,0,5);
 auto ack=c.completion();CHECK(ack.result==1&&ack.receipt==5);CHECK(h.record({Domain::Scene,unsigned(ack.receipt)}));
 // First fence anchor or selection ACK is explicitly not an action.
 CHECK(c.send(construction::Place,0,t,121));c.observe(1,2,1,122,0,0);
 CHECK(!h.record({Domain::Scene,unsigned(c.completion().receipt)})&&h.undo_size()==2);
 paint(x+10);const auto b=h.top(false);
 CHECK(b.domain==Domain::Terrain&&b.id!=a.id&&h.undo_size()==3);
 const auto final=m.dump();
 auto step=[&](bool redo){const auto e=h.top(redo);CHECK(e.id&&e.domain==Domain::Terrain);
  do {auto r=redo?ed.redo(m,{},e.id):ed.undo(m,{},e.id);CHECK(r.status==Status::Ok&&p.capture(ed,r));}
  while((redo?ed.redo_group():ed.undo_group())==e.id);
  CHECK(h.finish(redo,e));
 };
 step(false);CHECK(same_as(m,beforeScene)&&h.top(false).domain==Domain::Scene);
 auto scene=h.top(false);CHECK(scene.id==5);
 CHECK(!h.finish(false,{Domain::Scene,999}));CHECK(h.top(false)==scene);
 CHECK(c.send(construction::Undo,int(scene.id),t,123));c.observe(1,3,1,124,0,5);CHECK(h.finish(false,{Domain::Scene,unsigned(c.completion().receipt)}));
 // A bad expected terrain group may not pop even if the native stack has entries.
 unsigned n=m.puts;CHECK(ed.undo(m,{},999).status==Status::Refused&&m.puts==int(n));
 step(false);CHECK(same_as(m,original)&&h.undo_size()==0&&h.redo_size()==3);
 step(true);CHECK(same_as(m,beforeScene));CHECK(h.top(true)==scene);
 CHECK(c.send(construction::Redo,int(scene.id),t,125));c.observe(1,4,1,126,0,5);CHECK(h.finish(true,scene));
 step(true);CHECK(same_as(m,final)&&h.redo_size()==0);
 // Same ID survives editor transport reconnection; no unexpected journal entry.
 c.stop();c.start(200);c.observe(2,0,0,200);CHECK(h.undo_size()==3);
 step(false);CHECK(h.redo_size()==1);
 CHECK(h.record({Domain::Scene,6})&&h.redo_size()==0);
 // A normal streamed reload preserves the guarded native group but refuses
 // premature Undo; the durable profile replay restores it before Undo.
 Mock sm;Editor se;Profile sp;
 CHECK(se.load(sm,key,v));auto base=sm.dump();se.set_edit_guard([&](int k,const View&now){return sp.verify(k,now,se,true);});
 auto rr=se.stroke(sm,x,y,4,.5);CHECK(rr.status==Status::Ok&&sp.capture(se,rr));auto token=se.undo_group();
 sm.world.erase(key);sm.sector(key);
 CHECK(se.undo(sm,{},token).status==Status::Refused&&se.undo_group()==token);
 Scheduler sched;
 for(int i=0;i<100;i++){auto patch=sched.next(sm,se,sp,x,y);if(patch.empty())break;
  auto r=se.replay(sm,patch,[&](int k,const View&now){return sp.verify(k,now,se,false);});
  CHECK(r.status==Status::Ok||r.status==Status::Empty);}
 CHECK(se.undo_group()==token);auto u=se.undo(sm,{},token);CHECK(u.status==Status::Ok&&sp.capture(se,u)&&same_as(sm,base));
 // Capacity, new branches, and ambiguous ACK: don't silently pop any entry.
 h.clear();for(unsigned i=1;i<=History::Limit+3;i++)CHECK(h.record({Domain::Scene,i}));
 CHECK(h.undo_size()==History::Limit&&h.top(false).id==History::Limit+3);
 h.block();CHECK(!h.record({Domain::Terrain,1})&&!h.finish(false,h.top(false)));h.clear();
 CHECK(!h.blocked()&&h.undo_size()==0);
 editor_settings::Values settings{16,7,6,5},decoded{};
 auto encoded=editor_settings::encode(settings);CHECK(editor_settings::decode(encoded,decoded)&&decoded==settings);
 for(size_t i=0;i<encoded.size();++i){auto bad=encoded;bad[i]^=1;CHECK(!editor_settings::decode(bad,decoded));}
 CHECK(editor_settings::encode({99,0,0,0}).empty());
 std::puts("PASS: mixed terrain/scene global chronology, exact action IDs, grouped stroke, branch invalidation, reconnect, streamed replay before Undo, capacity and ambiguity");
}
