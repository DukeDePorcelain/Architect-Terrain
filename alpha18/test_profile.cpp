#include "test_fixture.hpp"
#include "profile_io.hpp"
#include <chrono>
#include <limits>
using namespace persistence;
constexpr int SX=31,SY=29,K=SX*64+SY,CX=SX*64+32,TestCenterY=SY*64+32,BX=SX*64+64,BY=SY*64+64;
static void four(Mock&m,Editor&e){for(int k:{K,K+64,K+1,K+65}){View v;CHECK(e.load(m,k,v));}}
static void guard(Editor&e,Profile&p){e.set_edit_guard([&](int key,const View&v){return p.verify(key,v,e,true);});}
static Result apply(Mock&m,Editor&e,Profile&p,int x,int y,int r,Tool tool){
 auto result=e.apply(m,x,y,r,tool);CHECK(result.status==Status::Ok);CHECK(p.capture(e,result));return result;
}
static Result restore(Mock&m,Editor&e,const Profile&p,const Stroke&patch,const Refresh&ref={}){
 return e.replay(m,patch,[&](int key,const View&v){return p.verify(key,v,e,false);},ref);
}
static unsigned restore_all(Mock&m,Editor&e,const Profile&p){
 Scheduler sched;unsigned n=0;
 for(int i=0;i<2000;i++){
  auto tile=sched.next(m,e,p,BX,BY);
  if(tile.empty())return n;
  auto r=restore(m,e,p,tile);CHECK(r.status==Status::Ok||r.status==Status::Empty);if(r.status==Status::Ok)++n;
 }
 CHECK(false);return n;
}
static void fix_checksum(Bytes&b){auto h=checksum(b,b.size()-8);for(int i=0;i<8;i++)b[b.size()-8+i]=uint8_t(h>>(8*i));}
int main(){
 Profile p;p.name="village";Mock a;Editor first;four(a,first);guard(first,p);
 auto original=a.dump();
 apply(a,first,p,BX,BY,5,{Mode::Raise,.75,{},{}});
 apply(a,first,p,CX,TestCenterY,6,{Mode::Lower,.5,{},{}});
 apply(a,first,p,BX+5,BY+3,4,{Mode::Flatten,.5,a.h(K+65,BX+5,BY+3)+.5,{}});
 auto edited=a.dump();CHECK(p.count()>100&&p.sectors.size()==4&&p.valid());
 const auto bytes=encode(p);Profile decoded;CHECK(decode(bytes,"village",decoded)&&encode(decoded)==bytes);
 CHECK(!decode(bytes,"different",decoded));
 CHECK(!valid_name("../default")&&!valid_name("A")&&!valid_name("a/b")&&!valid_name("x:")&&valid_name("village-2"));
 // Every truncated / corrupted file fails, even if the invalid version or
 // build ID has its checksum recomputed.
 for(size_t n=0;n<bytes.size();n++){Bytes cut(bytes.begin(),bytes.begin()+n);CHECK(!decode(cut,p.name,decoded));}
 for(size_t n=0;n<bytes.size();n++){auto bad=bytes;bad[n]^=1;CHECK(!decode(bad,p.name,decoded));}
 {auto bad=bytes;bad[8]=42;fix_checksum(bad);CHECK(!decode(bad,p.name,decoded));}
 {auto bad=bytes;bad[12]^=1;fix_checksum(bad);CHECK(!decode(bad,p.name,decoded));}
 {Profile invalid=p;invalid.sectors.begin()->second.words[0].target=4096;CHECK(encode(invalid).empty());}
 {Profile invalid=p;auto&s=invalid.sectors.begin()->second;s.words.insert(s.words.begin(),s.words[0]);CHECK(encode(invalid).empty());}
 // Valid restart: absolute replay, no history entries, exact seam and
 // material-preserving restoration; repeat without height inflation.
 Mock b;Editor second;four(b,second);guard(second,p);
 CHECK(second.stroke(b,BX,BY,5,.25).status==Status::Refused&&b.puts==0);
 CHECK(restore_all(b,second,p)>0&&same_as(b,edited)&&second.undo_depth()==0);
 check_seams(b,SX,SY);int puts=b.puts;CHECK(restore_all(b,second,p)==0&&b.puts==puts);
 auto tile=p.tile(tile_for(K,p.sectors.at(K).words.front().index));
 CHECK(restore(b,second,p,tile).status==Status::Empty&&b.puts==puts);
 // Repaint is never reverted by replay; preserve material words.
 {Mock m;Editor ed;four(m,ed);guard(ed,p);auto idx=p.sectors.at(K).words[0].index;
  m.sector(K).w[idx]=(m.sector(K).w[idx]&~MaterialMask)|0xabcde;
  CHECK(restore_all(m,ed,p)>0);
  CHECK((m.sector(K).w[idx]&MaterialMask)==0xabcde&&same_heights(m.sector(K).w,edited.at(K)));}
 // Non-reference unknown data, original code mismatch, format mismatch:
 // whole-sector fingerprint blocks before the first write.
 {Mock m;Editor ed;four(m,ed);guard(ed,p);m.sector(K).w[17*65+17]^=1u<<20;
  CHECK(restore(m,ed,p,tile).status!=Status::Ok&&m.puts==0);}
 {Mock m;Editor ed;four(m,ed);guard(ed,p);m.sector(K).n.base+=.05f;
  CHECK(restore(m,ed,p,tile).status!=Status::Ok&&m.puts==0);}
 // A seam tile waits for all required sectors, and a denied native request
 // rolls back exactly. Test landed failure and ordinary failure too.
 const auto seam=p.tile({BX/8,BY/8});CHECK(seam.size()>4);
 {Mock m;Editor ed;four(m,ed);guard(ed,p);m.unavailable.insert(K+65);
  CHECK(restore(m,ed,p,seam).status==Status::Refused&&m.puts==0&&same_as(m,original));}
 for(int mode=0;mode<3;mode++){
  Mock m;Editor ed;four(m,ed);guard(ed,p);
  if(mode==0)m.failAt=3;if(mode==1)m.landAt=3;
  auto r=restore(m,ed,p,seam,mode==2?Refresh([](const Result&){return false;}):Refresh{});
  CHECK(r.status==(mode==2?Status::RefreshRefused:Status::Failed)&&same_as(m,original)&&ed.undo_depth()==0&&!ed.locked());
 }
 {Mock m;Editor ed;four(m,ed);guard(ed,p);m.dieAt=3;
  CHECK(restore(m,ed,p,seam).status==Status::Locked&&ed.locked());}
 // Reset brush after restart, undo/redo update the saved profile too.
 const auto prior=p;auto beforeReset=b.dump();
 auto rr=apply(b,second,p,BX,BY,16,{Mode::Reset,.05,{},{}});
 CHECK(rr.words>0&&second.undo_depth()==1&&p.count()<prior.count());
 for(int k:rr.sectors)for(int i=0;i<int(at::Words);i++){
  const int x=(k/64)*64+i/65,y=(k%64)*64+i%65;
  if(std::hypot(double(x-BX),double(y-BY))<16)CHECK(b.sector(k).w[i]==original.at(k)[i]);
 }
 auto resetState=b.dump();auto resetBytes=encode(p);
 auto undo=second.undo(b);CHECK(undo.status==Status::Ok&&p.capture(second,undo)&&same_as(b,beforeReset)&&encode(p)==encode(prior));
 // Capturing Undo and Redo must update file, not just memory.
 auto redo=second.redo(b);CHECK(redo.status==Status::Ok&&p.capture(second,redo)&&encode(p)==resetBytes&&same_as(b,resetState));
 // Reload a sector after a live edit. Persistent guard refuses new edits,
 // retains verified history identity, then replay restores the saved version.
 b.world.erase(K);b.sector(K);auto n=b.puts;
 CHECK(second.stroke(b,CX,TestCenterY,3,.25).status!=Status::Ok&&b.puts==n);
 CHECK(restore_all(b,second,p)>0);
 CHECK(same_as(b,resetState));
 // Rev5 session rollback survives history clear, preserves older edits and
 // includes vertices reset to their original values during the session.
 {Mock m;Editor e;Profile live;four(m,e);guard(e,live);
  apply(m,e,live,BX,BY,5,{Mode::Raise,.5,{},{}});auto baseline=live;auto old=m.dump();e.clear_history();
  e.begin_stroke();apply(m,e,live,BX,BY,6,{Mode::Lower,.25,{},{}});unsigned g=e.undo_group();
  apply(m,e,live,BX+3,BY+3,4,{Mode::Raise,.4,{},{}});CHECK(e.undo_group()==g);e.end_stroke();
  auto u=e.undo(m);CHECK(u.status==Status::Ok&&live.capture(e,u)&&e.redo_group()==g); // actual group segment
  auto rd=e.redo(m);CHECK(rd.status==Status::Ok&&live.capture(e,rd)&&e.undo_group()==g);
  apply(m,e,live,BX,BY,3,{Mode::Reset,.05,{},{}});e.clear_history();
  std::vector<Stroke> patches;CHECK(session_delta(live,baseline,patches)&&!patches.empty());
  for(auto&patch:patches){
   auto res=e.replay(m,patch,[&](int k,const View&v){return live.verify(k,v,e,true)&&(live.sectors.count(k)||!baseline.sectors.count(k)||baseline.verify(k,v,e,false));});
   CHECK(res.status==Status::Ok&&live.capture(e,res));
  }
  CHECK(same_as(m,old)&&encode(live)==encode(baseline));check_seams(m,SX,SY);
  CHECK(session_delta(live,baseline,patches)&&patches.empty());
 }
 // Real filesystem transactions + isolated named profiles.
 const auto temp=fs::temp_directory_path()/("architect16-test-"+std::to_string(pid())+"-"+std::to_string(std::chrono::steady_clock::now().time_since_epoch().count()));
 CHECK(fs::create_directory(temp));auto root=temp/"profiles";auto selector=temp/"selector";
 {std::string name;CHECK(select_profile(selector,name)&&name=="default");CHECK(publish(selector,Bytes{'v','i','l','l','a','g','e','\r','\n'}));CHECK(select_profile(selector,name)&&name=="village");CHECK(publish(selector,Bytes{'.','.'}));CHECK(!select_profile(selector,name));}
 Bytes firstCommit,secondCommit;
 {
  Store store;Profile disk;CHECK(store.open(root,"village",disk)&&disk.count()==0);disk=prior;
  CHECK(store.save(disk)&&disk.generation==1);CHECK(read_bytes(store.path(),firstCommit));CHECK(store.checkpoint(disk));Bytes sessionBackup;CHECK(read_bytes(store.path().parent_path()/"terrain.atp.session.bak",sessionBackup)&&sessionBackup==firstCommit);
  {auto wrong=disk;wrong.name="different";CHECK(!store.save(wrong));wrong.name=disk.name;--wrong.generation;CHECK(!store.save(wrong));}
  Store competing;Profile invalid;CHECK(!competing.open(root,"village",invalid));
  Store other;Profile otherProfile;CHECK(other.open(root,"other",otherProfile)&&otherProfile.count()==0&&other.save(otherProfile));
  disk.sectors=p.sectors;CHECK(store.save(disk)&&disk.generation==2);CHECK(read_bytes(store.path(),secondCommit)&&secondCommit!=firstCommit);
  Bytes backup;CHECK(read_bytes(store.path().parent_path()/"terrain.atp.bak",backup)&&backup==firstCommit);
  // A blocked backup path prevents replacement of the intact primary.
  auto backupPath=store.path().parent_path()/"terrain.atp.bak";CHECK(fs::remove(backupPath)&&fs::create_directory(backupPath));
  CHECK(!store.save(disk)&&disk.generation==2);Bytes intact;CHECK(read_bytes(store.path(),intact)&&intact==secondCommit);
  CHECK(fs::remove(backupPath)&&publish(backupPath,firstCommit));
 }
 {
  Store reopened;Profile disk;CHECK(reopened.open(root,"village",disk)&&disk.generation==2&&disk.count()==p.count());
  CHECK(publish(reopened.path(),firstCommit)); // external replacement; cannot overwrite
  CHECK(!reopened.save(disk));Bytes intact;CHECK(read_bytes(reopened.path(),intact)&&intact==firstCommit);
 }
 const auto file=root/"p_village"/"terrain.atp";
 {auto bad=firstCommit;bad.back()^=1;CHECK(publish(file,bad));Store broken;Profile unchanged;CHECK(!broken.open(root,"village",unchanged));Bytes after;CHECK(read_bytes(file,after)&&after==bad);}
 CHECK(fs::remove(file));
 {Store missing;Profile unchanged;CHECK(!missing.open(root,"village",unchanged));}
 // Backup remains readable after primary corruption/removal and is usable
 // after deliberate recovery outside the game.
 CHECK(publish(file,firstCommit));
 {Store recovered;Profile disk;CHECK(recovered.open(root,"village",disk)&&disk.generation==1);}
#ifndef _WIN32
 {CHECK(fs::create_directory(root/"outside"));fs::create_directory_symlink(root/"outside",root/"p_unsafe");Store unsafe;Profile disk;CHECK(!unsafe.open(root,"unsafe",disk));}
#endif
 fs::remove_all(temp);
 std::puts("PASS Alpha16+Rev5 session delta and grouped history: exact persistent replay, idempotence, seam/halo, reset/undo/redo, streaming, profile codec, corruption, real atomic filesystem/backup/lock, profile isolation");
}
