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
  Pending pending;
  auto step=[&](brush::Result r){CHECK(r.status==brush::Status::Ok);pending.add(r);const int n=invalidations;
   CHECK(flush_refresh(log,editor,io,pending));CHECK(invalidations==n+1&&flagDuringCall==1);
   CHECK(*reinterpret_cast<int*>(fakeCvar+0x370)==0);CHECK(lastSphere.radius>=5);};
  auto r=editor.stroke(io,cx,cy,6,.5);CHECK(r.sectors.size()==4);step(r);
  CHECK(std::hypot(lastSphere.x-cx,lastSphere.y-cy)<.01&&lastSphere.radius>7);
  CHECK(copy()!=original);
  const auto once=copy();
  step(editor.stroke(io,cx,cy,6,-.25));step(editor.undo(io));CHECK(copy()==once);
  step(editor.undo(io));CHECK(copy()==original);step(editor.redo(io));CHECK(copy()==once);step(editor.undo(io));
  // busy mesh queues: no native call, refresh stays pending
  auto r2=editor.stroke(io,cx-20,cy-20,3,.5);CHECK(r2.status==brush::Status::Ok);pending.add(r2);
  poke<uintptr_t>(d+0x10,1);poke<uintptr_t>(d+0x18,0);const int n=invalidations;
  CHECK(!flush_refresh(log,editor,io,pending)&&pending.active&&invalidations==n);
  poke<uintptr_t>(d+0x10,0);CHECK(flush_refresh(log,editor,io,pending)&&invalidations==n+1);
  CHECK(editor.undo(io).status==brush::Status::Ok&&copy()==original);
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
  finished=true;
 };
 HANDLE worker=CreateThread(nullptr,0,[](void*p)->DWORD{static_cast<Ctx*>(p)->work();return 0;},&ctx,0,nullptr);CHECK(worker);
 while(!finished){present(pass);Sleep(5);CHECK(WaitForSingleObject(worker,0)==WAIT_TIMEOUT||finished);}
 WaitForSingleObject(worker,INFINITE);
 std::printf("PASS fake-game Windows integration: %d invalidations\n",invalidations.load());
}
