// Production Surface API with synthetic checked memory; no WHGame invocation.
#include "brush_core.hpp"
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <map>
#include <vector>
#define CHECK(v) do{if(!(v)){std::fprintf(stderr,"FAIL line %d: %s\n",__LINE__,#v);std::abort();}}while(0)
static std::map<uintptr_t,std::vector<uint8_t>> blocks;
static constexpr uintptr_t terrain=0x100000,node=0x200000,pal=0x300000,words=0x400000,table=0x500000;
static bool flipPalette=false;
static bool read(uintptr_t p,void*dest,size_t n){
 for(auto&kv:blocks){
  if(p>=kv.first&&p-kv.first<=kv.second.size()&&n<=kv.second.size()-(p-kv.first)){
   memcpy(dest,kv.second.data()+(p-kv.first),n);
   if(p==pal&&flipPalette){kv.second[0]^=1;flipPalette=false;}
   return true;
  }
 }
 return false;
}
template<class T>static bool get(uintptr_t p,T&v){return read(p,&v,sizeof v);}
template<class T>static void put(uintptr_t p,T v){
 for(auto&kv:blocks)if(p>=kv.first&&p-kv.first<=kv.second.size()&&sizeof v<=kv.second.size()-(p-kv.first)){
  memcpy(kv.second.data()+p-kv.first,&v,sizeof v);return;
 }
 std::abort();
}
static bool anchorsOk=true;
static bool match(uintptr_t,const char*){return anchorsOk;}
constexpr int CP_UTF8=65001,MB_ERR_INVALID_CHARS=8;
static int MultiByteToWideChar(unsigned,unsigned,const char*s,int,wchar_t*out,int n){
 int len=int(strlen(s))+1;if(len>n)return 0;for(int i=0;i<len;i++)out[i]=uint8_t(s[i]);return len;
}
struct GameIo {
 Layout l{};bool alive=true,replaceNode=false,refuseSnapshot=false;
 bool live(){return alive;}
 bool locate(int key,uintptr_t&p,Node&n){
  if(!alive||key!=0)return false;p=replaceNode?node+0x100:node;n={};n.samples=words;n.base=60;n.step=.05f;n.size=65;return true;
 }
 bool snapshot(int key,brush::View&v){
  if(refuseSnapshot||!locate(key,v.node,v.n))return false;
  return read(words,v.w.data(),sizeof v.w);
 }
};
#include "surface_material_win.hpp"
int main(){
 blocks[terrain].resize(0x200);blocks[node].resize(0x188);blocks[pal].resize(16);blocks[words].resize(65*65*4);blocks[table].resize(128*0x1b8);
 put(terrain+0xc8,table);put(node+0xd8,pal);
 auto&p=blocks[pal];std::fill(p.begin(),p.end(),127);p[0]=7;p[1]=9;p[15]=128;
 auto&t=blocks[table];memcpy(t.data()+7*0x1b8,"soil",5);memcpy(t.data()+9*0x1b8,"rock",5);
 put(table+7*0x1b8+0x80,uintptr_t(0x1000000));put(table+9*0x1b8+0x80,uintptr_t(0x1000010));
 put<uint8_t>(table+7*0x1b8+0x1b1,7);put<uint8_t>(table+9*0x1b8+0x1b1,9);
 GameIo io;io.l.terrain=terrain;
 material_live::Catalog catalog;CHECK(material_live::anchors(0));anchorsOk=false;CHECK(!material_live::anchors(0));anchorsOk=true;
 CHECK(material_live::catalog(io,catalog)&&catalog.size()==2&&material_live::name(catalog,7)==L"soil");
 put<uint8_t>(table+9*0x1b8+0x1b1,10);CHECK(material_live::catalog(io,catalog)&&catalog.size()==1);
 material::Blend b{};material::Palette pp{};material::Decode st{};
 auto before=blocks[words];
 CHECK(material_live::sample(io,20.2,22.9,b,pp,st)&&st==material::Decode::Ok&&b.primary==7);
 put<uint32_t>(words+4*(20*65+22),0xaff07010);
 CHECK(material_live::sample(io,20.2,22.9,b,pp,st)&&st==material::Decode::Ok&&b.size==2&&b.layers[0].weight==8&&b.layers[1].weight==7);
 auto now=blocks[words];flipPalette=true;CHECK(!material_live::sample(io,20.2,22.9,b,pp,st));p[0]=7;
 io.replaceNode=true;CHECK(!material_live::sample(io,20.2,22.9,b,pp,st));io.replaceNode=false;
 io.refuseSnapshot=true;CHECK(!material_live::sample(io,20.2,22.9,b,pp,st));io.refuseSnapshot=false;
 p[15]=0;CHECK(!material_live::sample(io,20.2,22.9,b,pp,st));p[15]=128;
 put(node+0xd8,words);CHECK(!material_live::sample(io,20.2,22.9,b,pp,st));put(node+0xd8,pal);
 io.alive=false;CHECK(!material_live::catalog(io,catalog)&&!material_live::sample(io,20.2,22.9,b,pp,st));io.alive=true;
 CHECK(blocks[words]==now&&material_live::sample(io,20.2,22.9,b,pp,st));
 puts("PASS production read-only adapter: stable table, name, local/global palette, native coordinates, changing palette/world/node, alias and hole-sentinel refusal. No sample writes.");
}
