// Windows integration test against a FAKE WHGame.dll: exercises the real GameIo,
// camera read, render-slot hook, call-site filter and invalidation executor.
// It does not prove anything about the real game's behaviour.
#include "editor_win.cpp"
#include <atomic>
#include <functional>
#include <set>
#define CHECK(x) do{if(!(x)){std::fprintf(stderr,"FAIL line %d: %s\n",__LINE__,#x);std::exit(1);}}while(0)
static uintptr_t B;
template<class T> static void poke(uintptr_t p,T v){std::memcpy(reinterpret_cast<void*>(p),&v,sizeof v);}
static void code(uint32_t rva,const char*hex){
 auto val=[](char c){return c<='9'?c-'0':c-'a'+10;};
 for(size_t i=0;hex[2*i];++i)poke<unsigned char>(B+rva+i,(unsigned char)(val(hex[2*i])*16+val(hex[2*i+1])));
}
static void jump(uint32_t rva,uintptr_t to){code(rva,"48b8");poke(B+rva+2,to);code(rva+10,"ffe0");}
static std::atomic<int> invalidations{0};
static refresh::Sphere lastSphere{};
static uintptr_t fakeTerrain=0,fakeCvar=0;
static int flagDuringCall=-1;
static void invalidate(void*owner,const refresh::Sphere*s){
 CHECK(static_cast<uintptr_t*>(owner)[3]==fakeTerrain);
 flagDuringCall=*reinterpret_cast<int*>(fakeCvar+0x370);lastSphere=*s;++invalidations;
}
// Stand-ins for the exact native fence/unloader entry points used by Rev4.
// The real tick revalidates the fake active list, jobs and terrain journal.
static uintptr_t expectedJobHolder=0;
static unsigned fakeWaits=0,fakeUnloads=0;
static bool fake_wait(void*,void*holder,bool wait){
 CHECK((uintptr_t)holder==expectedJobHolder&&wait);
 uintptr_t job=0;CHECK(get((uintptr_t)holder,job)&&job);
 poke<uint64_t>(job+0x10,0);++fakeWaits;return true;
}
static bool fake_unload(void*node){
 const auto p=(uintptr_t)node;
 uint32_t state=0;CHECK(get(p+0x6c,state)&&state==5);
 CHECK(merged_sync::job_idle(p+0x270)&&merged_sync::job_idle(p+0x278)&&merged_sync::job_idle(p+0x280));
 poke<uint32_t>(p+0x6c,3);++fakeUnloads;return true;
}
static void* zeroed(size_t n){void*p=VirtualAlloc(nullptr,n,MEM_COMMIT|MEM_RESERVE,PAGE_READWRITE);CHECK(p);return p;}
static double ref_height(int x,int y){
 auto at_ref=[](int wx,int wy){
  int fx=std::min(wx/file_side,file_width-1),fy=std::min(wy/file_side,file_width-1);
  return refs[fx*file_width+fy][((wx-fx*file_side)/ref_spacing)*5+(wy-fy*file_side)/ref_spacing]*double(file_quant);
 };
 int x0=x/16*16,y0=y/16*16;double u=(x-x0)/16.,v=(y-y0)/16.;
 return (1-u)*((1-v)*at_ref(x0,y0)+v*at_ref(x0,y0+16))+u*((1-v)*at_ref(x0+16,y0)+v*at_ref(x0+16,y0+16));
}
int main(){
 setvbuf(stdout,nullptr,_IONBF,0);
 HMODULE game=LoadLibraryW(L"WHGame.dll");CHECK(game);B=(uintptr_t)game;
 DWORD old=0;CHECK(VirtualProtect(reinterpret_cast<void*>(B+0x10000),0x5500000,PAGE_EXECUTE_READWRITE,&old));
 // system object, vtable, state
 auto sys=(uintptr_t)zeroed(0x4000);poke(B+RSystem,sys);poke(sys,B+VSystem);
 poke(B+VSystem+0x430,B+0x5d7a40);poke(B+VSystem+196*8,B+0x8672d0);poke<int>(sys+0x2ae0,13);
 // terrain layout
 fakeTerrain=(uintptr_t)zeroed(0x1000);auto grid=(uintptr_t)zeroed(0x100);auto nodes=(uintptr_t)zeroed(4096*8);auto d=(uintptr_t)zeroed(0x100);
 poke(B+0x54950a0,fakeTerrain);poke(fakeTerrain+0x10,grid);poke(grid,nodes);poke<int>(grid+8,64);
 poke(fakeTerrain+0x28,(uintptr_t)1);poke<int>(fakeTerrain+0x60,6);poke<int>(fakeTerrain+0xe0,4096);poke(fakeTerrain+0x238,d);
 poke<float>(B+0x491e100,1);poke<float>(B+0x491e0e8,1);poke<int>(B+0x491e0fc,64);poke<int>(B+0x491e104,4096);
 std::map<int,uint32_t*> samples;
 for(int sx=31;sx<=32;sx++)for(int sy=29;sy<=30;sy++){
  const int key=sx*64+sy;auto node=(uintptr_t)zeroed(0x100);auto w=(uint32_t*)zeroed(at::Words*4);
  double lo=1e9;for(int i=0;i<65;i++)for(int j=0;j<65;j++)lo=std::min(lo,ref_height(sx*64+i,sy*64+j));
  const float base=float(std::floor(lo)-2);
  for(int i=0;i<65;i++)for(int j=0;j<65;j++)w[i*65+j]=(uint32_t(std::llround((ref_height(sx*64+i,sy*64+j)-base)/.05f))<<20)|7u;
  poke(nodes+8ull*key,node);poke(node+0xc0,base);poke(node+0xc4,.05f);poke(node+0xc8,(uintptr_t)w);poke<uint16_t>(node+0xd0,65);
  samples[key]=w;
 }
 // Surface API read-only against synthetic but correctly laid out native table.
 code(0x486814,"8a0141b80f0000004122c04c8bca88028a01c0e8048842018a41014122c08842028a4101c0e8040fb6d0418851048a41024122c00fb6c8418bc02bc1418849052bc2780c413bc0440f4cc045884103c34533c0ebf6");
 code(0x486928,"438b148881e2ffff0f0089542438488d542430e8d4feffff0fb644243083e00f428a04184883c428");
 code(0x5f69b2,"488b8dc80000004983c9ff4869fbb80100004c8bc6498bd64803cfe852f34b00");
 code(0x5f69f5,"488b85c8000000889c07b1010000");
 code(0x3553598,"4881c3b80100004881fb00dc00007cb2");
 CHECK(material_live::anchors(B));
 auto table=(uintptr_t)zeroed(128*0x1b8);poke(fakeTerrain+0xc8,table);
 auto mat=table+7*0x1b8;
 std::memcpy(reinterpret_cast<void*>(mat),"Test surface",13);
 poke(mat+0x80,(uintptr_t)0x100000);poke<uint8_t>(mat+0x1b1,7);
 const int testKey=31*64+29;
 uintptr_t node=0;CHECK(get(nodes+8ull*testKey,node));
 auto pal=(uintptr_t)zeroed(16);material::Palette testPal{};testPal.fill(material::Undefined);testPal[7]=7;testPal[15]=material::Hole;
 std::memcpy(reinterpret_cast<void*>(pal),testPal.data(),testPal.size());poke(node+0xd8,pal);
 Runtime testRt{B};GameIo materialIo{testRt,{},{}};CHECK(testRt.current(materialIo.l));
 material_live::Catalog materials;CHECK(material_live::catalog(materialIo,materials));CHECK(materials.size()==1&&materials[0].id==7&&materials[0].name=="Test surface");
 material::Blend blend{};material::Palette gotPal{};material::Decode surfaceStatus{};
 CHECK(material_live::sample(materialIo,2024.25,1870.5,blend,gotPal,surfaceStatus));
 CHECK(surfaceStatus==material::Decode::Ok&&blend.primary==7&&blend.layers[0].weight==15&&gotPal==testPal);
 const auto beforeMaterial=samples[testKey][40*65+14];
 poke<uint8_t>(pal+15,0);CHECK(!material_live::sample(materialIo,2024.25,1870.5,blend,gotPal,surfaceStatus));
 poke<uint8_t>(pal+15,material::Hole);CHECK(samples[testKey][40*65+14]==beforeMaterial);
 printf("PASS fake WHGame: material anchors, table names, packed palette sampling, invalid palette refusal, no writes\n");
 // renderer, frame globals, cvar
 auto renderer=(uintptr_t)zeroed(0x100);poke(B+0x5495108,renderer);poke(renderer,B+0x3dfb0f8);
 poke(B+0x3dfb0f8+165*8,B+0xa62e24);code(0xa62e24,"c3");
 poke<DWORD>(B+0x492b9a8,GetCurrentThreadId());
 fakeCvar=(uintptr_t)zeroed(0x1000);poke(B+0x5495118,fakeCvar);
 code(0x740fa0,"488bc44889580848896810488970184889782041564883ec4033db498bf8448af2488bf1");
 code(0x35411d0,"488bc448895808488970104889781855488d68a14881ecf00000000f2970e8488bda0f29");
 code(0x3541212,"488b05ff3ef501440f2974247083b87003000000");
 code(0x3541453,"4533c033d2e843fb1ffd");code(0x354540e,"e8bdbdffff");
 code(0x4e6649,"488b0db8eafa044c8bce448b056e7a43048b156c7a4304488b01ff9028050000");
 code(0x741b75,"488b1d2435d5044c8bea0f2970b84533e40f2978a8440f294098488b5328");
 code(0x742033,"33d2488bcbe8533de102");
 code(0x3555e44,"488b0c17e8f3aaffff84c0");
 code(0x3550a46,"f6878800000001740732c0e9420c000033d2488bcf");
 code(0x3550ea5,"488b0df441f401410f28d1410f28cae8d344effc");
 code(0x355168f,"808f8800000001b001");
 code(0x524008,"4883ec28f30f1089440100004c8d8938010000");
 code(0x524055,"8b8134010000f20f10812c010000f20f1102f20f1044240c8942088b442414f20f11420c894214");
 code(0x15c2fff,"488d975407000048894424204533c9488d0d2b65a7024533c0");
 code(0x15c4624,"488d977007000048894424204533c9488d0d5693a702");
 code(0x15c0cab,"488d974c050000488d055f37a702458bc6488d0d4537a702");
 code(0x15c086b,"488d5754488944242041b900000001488d0d7f45a702");
 code(0x15c17d6,"488d97880300004889442420488d0d274ca702");
 // Active procedural nodes: one inside the edited area and one well outside.
 auto procNode=(uintptr_t)zeroed(0x188), farNode=(uintptr_t)zeroed(0x188), procList=(uintptr_t)zeroed(16);
 poke(procList,procNode);poke(procList+8,farNode);
 poke(fakeTerrain+0x108,procList);poke(fakeTerrain+0x110,procList+16);poke(fakeTerrain+0x118,procList+16);
 poke(procNode+0x12c,proc_sync::Bounds{{2048,1920,0},{2112,1984,300},0});
 poke(farNode+0x12c,proc_sync::Bounds{{2560,2560,0},{2624,2624,300},0});
 poke<unsigned char>(procNode+0x88,0x81);poke<unsigned char>(farNode+0x88,0x81);
 poke<int>(fakeCvar+0x754,1);
 FILE*log=stdout;
 CHECK(refresh::install(log,B));CHECK(!refresh::install(log,B));   // second hook refused
 jump(0x35411d0,(uintptr_t)&invalidate);
 // render "call site": push rsi; sub rsp,20h; mov rsi,rcx; jmp 4e6649 ... 4e6669: add rsp,20h; pop rsi; ret
 code(0x1000000,"564883ec204889ce");jump(0x1000008,B+0x4e6649);code(0x4e6669,"4883c4205ec3");
 auto present=reinterpret_cast<void(*)(void*)>(B+0x1000000);
 auto pass=zeroed(0x100);

 Runtime rt{};rt.base=B;GameIo io{rt,{},{}};CHECK(rt.current(io.l));
 brush::Editor editor;
 const int cx=31*64+64,cy=29*64+64;           // four-sector corner
 auto copy=[&]{std::map<int,std::vector<uint32_t>>o;for(auto&p:samples)o[p.first]={p.second,p.second+at::Words};return o;};
 const auto original=copy();
 std::atomic<bool> finished{false};
 struct Ctx{std::function<void()> work;std::atomic<bool>*done;} ctx;
 ctx.done=&finished;
 ctx.work=[&]{
  auto stepTool=[&](refresh::Action action,int x,int y,int radius,brush::Tool tool){
   if(!x)x=cx;if(!y)y=cy;
   const int n=invalidations;
   auto r=refresh::run(log,{&editor,&io,action,x,y,radius,tool});
   CHECK(r.result.status==brush::Status::Ok&&r.invoked&&invalidations==n+1&&flagDuringCall==1);
   CHECK(*reinterpret_cast<int*>(fakeCvar+0x370)==0);CHECK(lastSphere.radius>=5);return r;
  };
  auto step=[&](refresh::Action action,int x=0,int y=0,int radius=6,double delta=.5){
   return stepTool(action,x,y,radius,{delta>0?brush::Mode::Raise:brush::Mode::Lower,std::abs(delta),{},{}});
  };
  auto r=step(refresh::Action::Stroke,cx,cy,6,.5);CHECK(r.result.sectors.size()==4);
  CHECK(r.veg.marked==1&&*reinterpret_cast<unsigned char*>(procNode+0x88)==0x80);
  CHECK(*reinterpret_cast<unsigned char*>(farNode+0x88)==0x81);
  CHECK(std::hypot(lastSphere.x-cx,lastSphere.y-cy)<.01&&lastSphere.radius>7);
  CHECK(copy()!=original);
  const auto once=copy();
  step(refresh::Action::Stroke,cx,cy,6,-.25);step(refresh::Action::Undo);CHECK(copy()==once);
  step(refresh::Action::Undo);CHECK(copy()==original);step(refresh::Action::Redo);CHECK(copy()==once);step(refresh::Action::Undo);
  // Busy mesh queues: no height writes, history edits or native call.
  poke<uintptr_t>(d+0x10,1);poke<uintptr_t>(d+0x18,0);const int n=invalidations;
  auto blocked=refresh::run(log,{&editor,&io,refresh::Action::Stroke,cx-20,cy-20,3,{brush::Mode::Raise,.5,{},{}}});
  CHECK(!blocked.invoked&&blocked.result.status==brush::Status::Refused&&invalidations==n&&copy()==original);
  poke<uintptr_t>(d+0x10,0);
  step(refresh::Action::Stroke,cx-20,cy-20,3,.5);step(refresh::Action::Undo);CHECK(copy()==original);
  // Every new tool must go through the same actual native executor and
  // unified history, including sector copies at the four-sector corner.
  {
   const double h=ref_height(cx,cy);
   const brush::Tool flatten{brush::Mode::Flatten,.5,h+.75,{}};
   const brush::Tool slope{brush::Mode::Slope,.5,{},brush::Ramp{at::Vec{double(cx-8),double(cy),h-.5},at::Vec{double(cx+8),double(cy),h+1.}}};
   auto f=stepTool(refresh::Action::Stroke,cx,cy,6,flatten);CHECK(f.result.sectors.size()==4);
   const auto flat=copy();CHECK(flat!=original);
   stepTool(refresh::Action::Stroke,cx,cy,6,slope);const auto sloped=copy();CHECK(sloped!=flat);
   step(refresh::Action::Stroke,cx,cy,2,1.0);const auto peak=copy();
   stepTool(refresh::Action::Stroke,cx,cy,5,{brush::Mode::Smooth,.5,{},{}});const auto smooth=copy();CHECK(smooth!=peak);
   step(refresh::Action::Undo);CHECK(copy()==peak);
   step(refresh::Action::Undo);CHECK(copy()==sloped);
   step(refresh::Action::Undo);CHECK(copy()==flat);
   step(refresh::Action::Undo);CHECK(copy()==original);
   step(refresh::Action::Redo);CHECK(copy()==flat);
   step(refresh::Action::Redo);CHECK(copy()==sloped);
   step(refresh::Action::Redo);CHECK(copy()==peak);
   step(refresh::Action::Redo);CHECK(copy()==smooth);
   for(int i=0;i<4;i++)step(refresh::Action::Undo);
   CHECK(copy()==original);
  }
  // Actual Windows executor: save a four-sector stroke as absolute codes,
  // simulate original terrain reload, replay every tile, then Reset + history.
  {
   persistence::Profile profile;brush::Editor saved;
   saved.set_edit_guard([&](int k,const brush::View&v){return profile.verify(k,v,saved,true);});
   auto op=refresh::run(log,{&saved,&io,refresh::Action::Stroke,cx,cy,4,{brush::Mode::Raise,.5,{},{}}});
   CHECK(op.invoked&&op.result.status==brush::Status::Ok&&profile.capture(saved,op.result));
   auto edited=copy();CHECK(edited!=original);
   auto bytes=persistence::encode(profile);persistence::Profile loaded;
   CHECK(persistence::decode(bytes,"default",loaded));
   {
    std::lock_guard<std::mutex> renderLock(refresh::guard);
    for(auto&kv:original)std::copy(kv.second.begin(),kv.second.end(),samples.at(kv.first));
   }
   brush::Editor replay;
   replay.set_edit_guard([&](int k,const brush::View&v){return loaded.verify(k,v,replay,true);});
   std::set<persistence::TileId> tiles;
   for(auto&kv:loaded.sectors)for(auto&e:kv.second.words)tiles.insert(persistence::tile_for(kv.first,e.index));
   for(auto t:tiles){
    auto patch=loaded.tile(t);const int n=invalidations;
    auto r=refresh::run(log,{&replay,&io,refresh::Action::Replay,0,0,0,{},&patch,
      [&](int k,const brush::View&v){return loaded.verify(k,v,replay,false);}});
    CHECK(r.invoked&&r.result.status==brush::Status::Ok&&invalidations==n+1);
    auto again=refresh::run(log,{&replay,&io,refresh::Action::Replay,0,0,0,{},&patch,
      [&](int k,const brush::View&v){return loaded.verify(k,v,replay,false);}});
    CHECK(!again.invoked&&again.result.status==brush::Status::Empty&&invalidations==n+1);
   }
   CHECK(copy()==edited&&replay.undo_depth()==0);
   auto reset=refresh::run(log,{&replay,&io,refresh::Action::Stroke,cx,cy,6,{brush::Mode::Reset,.5,{},{}}});
   CHECK(reset.invoked&&reset.result.status==brush::Status::Ok&&loaded.capture(replay,reset.result)&&loaded.count()==0&&copy()==original);
   auto undo=refresh::run(log,{&replay,&io,refresh::Action::Undo});
   CHECK(undo.invoked&&undo.result.status==brush::Status::Ok&&loaded.capture(replay,undo.result)&&copy()==edited);
   auto redo=refresh::run(log,{&replay,&io,refresh::Action::Redo});
   CHECK(redo.invoked&&redo.result.status==brush::Status::Ok&&loaded.capture(replay,redo.result)&&copy()==original&&loaded.count()==0);
  }
  // Rev4 exercises actual queue/tick and buffer guards using synthetic
  // native jobs, active-list membership, unload and state-4 parser data.
  {
   merged_sync::base=B;merged_sync::installed=true;
   const int x=cx-20,y=cy-20,sk=(x/64)*64+y/64;
   auto r3=stepTool(refresh::Action::Stroke,x,y,4,{brush::Mode::Flatten,.5,ref_height(x,y)+.75,{}});
   brush::SectorHeights ss{};CHECK(editor.sector_heights(sk,ss));
   const double h=merged_core::sample(ss.baseline,ss.base,ss.step,x%64,y%64);
   const float bx=float(x/16*16),by=float(y/16*16),bz=float(std::floor(h/16)*16);
   merged_core::Box box{{bx,by,bz},{bx+16,by+16,bz+16}};int key=0;CHECK(merged_core::cell(box,key));
   auto node=(uintptr_t)zeroed(0x2e0),group=(uintptr_t)zeroed(0x80),data=(uintptr_t)zeroed(16);
   poke(node,B+merged_sync::NodeVT);poke(node+0x58,B+merged_sync::StreamVT);poke<uint32_t>(node+0x6c,4);
   poke(node+0x8c,box);poke(node+0xf0,group);poke<uint32_t>(node+0xf8,1);
   poke(group,data);poke<uint32_t>(group+0x54,1);poke<uint32_t>(group+0x58,1);
   merged_core::Packed packed{};
   packed.x=uint16_t(std::lround((x-bx)*merged_core::Units));packed.y=uint16_t(std::lround((y-by)*merged_core::Units));
   packed.z=uint16_t(std::lround((h-bz)*merged_core::Units));std::memset(packed.rest,0x55,sizeof packed.rest);
   // Choose a sample with enough headroom in its native cell. For an exact
   // upper-bound sample shift() correctly refuses; test both outcomes against the guard.
   uint16_t expected=0;auto mode=merged_core::shift(packed,box,ss,key,expected);
   CHECK(mode==merged_core::Shift::Moved||mode==merged_core::Shift::OutsideCell);
   poke(data,packed);
   {
    // Freeze the fake render loop while constructing the synthetic manager.
    // These functions never call the real WHGame; run tick deterministically.
    std::lock_guard<std::mutex> renderLock(refresh::guard);
    const auto mgr=(uintptr_t)zeroed(0xc100),list=(uintptr_t)zeroed(8),
     bucket=(uintptr_t)zeroed(8),idleJob=(uintptr_t)zeroed(0x1000),
     renderJob=(uintptr_t)zeroed(0x1000),jm=(uintptr_t)zeroed(0x1000);
    poke(B+merged_sync::ManagerGlobal,mgr);poke(mgr,B+merged_sync::ManagerVT);
    poke(B+0x492b928,jm);poke(jm,B+0x3dbd2c0);poke(B+0x3dbd2c0+0x18,B+0x1ddb720);
    jump(0x1ddb720,(uintptr_t)&fake_wait);jump(0x34ee204,(uintptr_t)&fake_unload);
    poke(list,node);poke(bucket,node);
    poke(mgr+0xc008,proc_sync::Vector{list,list+8,list+8});
    const int z=int(std::lround(bz/16))&1,hash=((key/256)&31)*64+((key%256)&31)*2+z;
    poke(mgr+8+size_t(hash)*24,proc_sync::Vector{bucket,bucket+8,bucket+8});
    poke(mgr+0xc090,idleJob);
    poke(node+0x270,renderJob);poke(node+0x278,idleJob);poke(node+0x280,idleJob);
    poke<uint32_t>(node+0x6c,5);poke<uint64_t>(renderJob+0x10,1);
    expectedJobHolder=node+0x270;
    poke<int>(fakeCvar+0x770,1);merged_sync::accelerate=true;
    {
     std::lock_guard<std::mutex> l(merged_sync::mutex);
     auto&work=merged_sync::queue.cells.at(key);
     work.published=GetTickCount64()-200;work.next=0;
    }
    merged_sync::lastTick=0;merged_sync::lastWait=0;merged_sync::windowCalls=0;
    // Busy 278 must prevent even the accelerated 270 wait.
    auto otherJob=(uintptr_t)zeroed(0x1000);
    poke(node+0x278,otherJob);poke<uint64_t>(otherJob+0x10,1);
    merged_sync::tick(fakeCvar);CHECK(fakeWaits==0&&fakeUnloads==0);
    poke<uint64_t>(otherJob+0x10,0);
    {std::lock_guard<std::mutex> l(merged_sync::mutex);merged_sync::queue.cells.at(key).next=0;}
    merged_sync::lastTick=0;
    merged_sync::tick(fakeCvar);CHECK(fakeWaits==1&&fakeUnloads==1);
    uint32_t state=0;CHECK(get(node+0x6c,state)&&state==3);
    // Native stream returns with a bad group on its first attempt. It must
    // not be stamped successful; the same revision is still retryable.
    poke<uint32_t>(node+0x6c,4);poke<uint32_t>(group+0x54,2);
    merged_sync::after_parse(node);
    {
     std::lock_guard<std::mutex> l(merged_sync::mutex);
     auto&work=merged_sync::queue.cells.at(key);
     auto*t=merged_sync::tickets.find({node,group,key,bz,1},work.rev);
     CHECK(t&&!t->done&&t->attempts==1);t->next=0;work.next=0;
    }
    poke<uint32_t>(group+0x54,1);poke<uint32_t>(node+0x6c,5);merged_sync::lastTick=0;
    merged_sync::tick(fakeCvar);CHECK(fakeWaits==1&&fakeUnloads==2);
    poke<uint32_t>(node+0x6c,4);merged_sync::after_parse(node);
    poke<uint32_t>(node+0x6c,5);
    {std::lock_guard<std::mutex> l(merged_sync::mutex);merged_sync::queue.cells.at(key).next=0;}
    merged_sync::lastTick=0;merged_sync::tick(fakeCvar);
    {std::lock_guard<std::mutex> l(merged_sync::mutex);CHECK(!merged_sync::queue.cells.at(key).dirty);}
    poke<int>(fakeCvar+0x770,0); // remainder checks parser against undo
   }
   merged_core::Packed out{};CHECK(get(data,out)&&out.x==packed.x&&out.y==packed.y&&out.z==expected&&
    std::memcmp(out.rest,packed.rest,sizeof out.rest)==0);
   step(refresh::Action::Undo);CHECK(copy()==original);
   poke<uint32_t>(node+0x6c,4);poke(data,packed);merged_sync::after_parse(node);
   CHECK(get(data,out)&&std::memcmp(&out,&packed,sizeof out)==0);
   merged_sync::reset();merged_sync::installed=false;
  }
  // read-only page: refused without writing
  DWORD was=0;CHECK(VirtualProtect(samples.begin()->second,at::Words*4,PAGE_READONLY,&was));
  CHECK(editor.stroke(io,cx,cy,6,.5).status==brush::Status::Refused&&copy()==original);
  CHECK(VirtualProtect(samples.begin()->second,at::Words*4,was,&was));
  // world leaves RUNNING state: nothing is written
  poke<int>(sys+0x2ae0,5);CHECK(editor.stroke(io,cx,cy,6,.5).status!=brush::Status::Ok&&copy()==original);poke<int>(sys+0x2ae0,13);
  // camera looking straight down picks the edited surface
  const float z=float(ref_height(cx-10,cy-10));
  float m[23]={1,0,0,float(cx-10), 0,0,1,float(cy-10), 0,-1,0,z+10};
  m[20]=1;m[21]=1;m[22]=.5625f;std::memcpy(reinterpret_cast<void*>(sys+0x288),m,sizeof m);
  at::Camera cam{};CHECK(camera_read(B,cam));brush::Surface<GameIo> surface(editor,io);at::RayHit hit{};
  CHECK(at::raycast(surface,cam.pos,cam.forward,100,hit)==AT_OK&&std::abs(hit.p.z-z)<.06);
  CHECK(surface.finish());brush::Controls controls;CHECK(controls.pick(hit.p)==brush::Capture::Level);
  CHECK(controls.level&&std::abs(*controls.level-hit.p.z)<1e-8&&copy()==original);
  finished=true;
 };
 HANDLE worker=CreateThread(nullptr,0,[](void*p)->DWORD{static_cast<Ctx*>(p)->work();return 0;},&ctx,0,nullptr);CHECK(worker);
 while(!finished){present(pass);Sleep(5);CHECK(WaitForSingleObject(worker,0)==WAIT_TIMEOUT||finished);}
 WaitForSingleObject(worker,INFINITE);
 std::printf("PASS fake-game Windows integration: %d invalidations\n",invalidations.load());
}
