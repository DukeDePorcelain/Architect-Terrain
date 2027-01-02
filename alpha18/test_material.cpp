#include "surface_profile.hpp"
#include "menu.hpp"
#include <cstdio>
#include <cstdlib>
#include <limits>
#define CHECK(x) do{if(!(x)){std::fprintf(stderr,"FAIL line %d: %s\n",__LINE__,#x);std::abort();}}while(0)
using namespace material;
static Palette palette(){
 Palette p{};p.fill(Undefined);p[0]=4;p[1]=7;p[2]=9;p[3]=12;p[15]=Hole;return p;
}
static Sector sector(){
 Sector s{};s.palette=palette();for(size_t i=0;i<s.words.size();i++)s.words[i]=(uint32_t(i%4000)<<20);
 return s;
}
static bool equivalent(const Sectors&a,const Sectors&b){
 if(a.size()!=b.size())return false;
 for(auto&kv:a){auto it=b.find(kv.first);if(it==b.end()||it->second.palette!=kv.second.palette||it->second.words!=kv.second.words)return false;}return true;
}
int main(){
 // Exhaustive decoder comparison with instruction-equivalent independent byte arithmetic.
 for(uint32_t w=0;w<=Mask;++w){
  const auto a=decode(w);const uint8_t x=uint8_t(w),y=uint8_t(w>>8),z=uint8_t(w>>16);
  CHECK(a.slots[0]==x%16&&a.slots[1]==x/16&&a.slots[2]==y%16);
  CHECK(a.weights[1]==y/16&&a.weights[2]==z%16&&a.weights[0]==std::max(0,15-int(y/16)-int(z%16)));
 }
 const auto p=palette();CHECK(palette_ok(p));CHECK(slot_for(p,7)==1&&slot_for(p,5)==-1&&slot_for(p,128)==-1);
 auto bad=p;bad[15]=7;CHECK(!palette_ok(bad));bad=p;bad[4]=7;CHECK(slot_for(bad,7)==-1);
 Blend b{};CHECK(resolve(0,p,b)==Decode::Ok&&b.size==1&&b.layers[0].id==4&&b.layers[0].weight==15);
 CHECK(resolve(0xf,p,b)==Decode::Hole);CHECK(resolve(14,p,b)==Decode::Invalid);
 CHECK(resolve(0xff000,p,b)==Decode::Invalid);
 CHECK(resolve(0x7010,p,b)==Decode::Ok&&b.size==2&&b.layers[0].weight==8&&b.layers[1].weight==7);
 uint32_t out=0,w=0xc3400000;
 CHECK(mix(w,p,7,0,out)==Paint::Same&&out==w);
 CHECK(mix(w,p,7,1,out)==Paint::Changed&&(out&HeightMask)==(w&HeightMask));
 CHECK(resolve(out,p,b)==Decode::Ok&&b.size==1&&b.layers[0].id==7&&b.layers[0].weight==15);
 int prev=-1;
 for(int k=0;k<=100;k++){
  auto result=mix(w,p,7,k*.01,out);
  CHECK(result==Paint::Changed||result==Paint::Same);
  CHECK((out&HeightMask)==(w&HeightMask));CHECK(resolve(out,p,b)==Decode::Ok);
  int sum=0,weight=0;for(unsigned i=0;i<b.size;i++){sum+=b.layers[i].weight;if(b.layers[i].id==7)weight=b.layers[i].weight;}
  CHECK(sum==15&&weight>=prev);prev=weight;
 }
 CHECK(mix(w,p,45,1,out)==Paint::PaletteMissing);CHECK(mix(w|15,p,7,.5,out)==Paint::Hole);
 CHECK(mix(w|0x55210,p,12,.2,out)==Paint::LayerLimit);
 CHECK(mix(w,p,7,std::numeric_limits<double>::quiet_NaN(),out)==Paint::Invalid);
 // Same local index represents different global material in another sector.
 auto p2=p;std::swap(p2[0],p2[1]);CHECK(resolve(0,p2,b)==Decode::Ok&&b.layers[0].id==7);
 CHECK(mix(w,p2,4,1,out)==Paint::Changed&&(out&15)==1);
 Cell c{};CHECK(cell(64.9,129.99,c)&&c.key==66&&c.index==1);
 CHECK(!cell(4096,0,c)&&!cell(-.01,2,c)&&!cell(NAN,2,c));CHECK(cell(4095.9,4095.9,c)&&c.index==63*65+63);
 Sectors original{{0,sector()}},live=original;
 auto reader=[&](int k,Sector&s){auto it=live.find(k);if(it==live.end())return false;s=it->second;return true;};
 Plan plan1{};CHECK(plan(reader,32.1,32.1,8,.7,7,plan1)==PlanStatus::Ok&&!plan1.edits.empty());
 for(auto&e:plan1.edits){CHECK(e.key==0&&((e.from^e.to)&HeightMask)==0);CHECK(std::hypot(double(e.index/65-32),double(e.index%65-32))<8);}
 CHECK(plan(reader,62.0,32,8,1,7,plan1)==PlanStatus::Seam&&plan1.edits.empty());
 CHECK(plan(reader,96,32,8,1,7,plan1)==PlanStatus::Unavailable&&plan1.edits.empty());
 CHECK(plan(reader,32,32,8,1,45,plan1)==PlanStatus::PaletteMissing&&plan1.edits.empty());
 live.at(0).words[32*65+32]|=15;CHECK(plan(reader,32,32,8,1,7,plan1)==PlanStatus::Hole&&plan1.edits.empty());live=original;
 CHECK(plan(reader,32,32,8,1,7,plan1)==PlanStatus::Ok);
 History hist;CHECK(hist.commit(live,plan1));auto painted=live;CHECK(!equivalent(live,original));
 CHECK(hist.undo(live)&&equivalent(live,original));CHECK(hist.redo(live)&&equivalent(live,painted));
 auto conflict=live;conflict[0].palette[0]=44;auto before=conflict;CHECK(!hist.undo(conflict)&&equivalent(conflict,before));CHECK(hist.undo(live));CHECK(equivalent(live,original));
 auto tamper=plan1;tamper.edits.back().to^=1u<<20;CHECK(!apply_plan(live,tamper)&&equivalent(live,original));
 tamper=plan1;tamper.edits.push_back(tamper.edits.front());CHECK(!apply_plan(live,tamper)&&equivalent(live,original));
 CHECK(hist.redo(live));
 Profile prof{};CHECK(capture("default",original,live,prof));const auto bytes=encode_profile(prof);CHECK(!bytes.empty());
 Profile restored{};CHECK(decode_profile(bytes,"default",restored)&&!decode_profile(bytes,"other",restored));
 for(size_t i=0;i<bytes.size();i++){auto badBytes=bytes;badBytes[i]^=1;Profile tmp;CHECK(!decode_profile(badBytes,"default",tmp));}
 for(size_t n=0;n<bytes.size();n++){Bytes cut(bytes.begin(),bytes.begin()+n);Profile tmp;CHECK(!decode_profile(cut,"default",tmp));}
 auto reload=original;for(auto&v:reload[0].words)v^=1u<<20;
 CHECK(replay(reload,restored));for(int i=0;i<Count;i++)CHECK((reload[0].words[i]&Mask)==(painted[0].words[i]&Mask)&&(reload[0].words[i]&HeightMask)==((original[0].words[i]^1u<<20)&HeightMask));
 CHECK(replay(reload,restored,true));for(int i=0;i<Count;i++)CHECK((reload[0].words[i]&Mask)==(original[0].words[i]&Mask));
 reload=original;reload[0].words[0]^=1;before=reload;CHECK(!replay(reload,restored)&&equivalent(reload,before));
 reload=original;reload[0].palette=p2;before=reload;CHECK(!replay(reload,restored)&&equivalent(reload,before));
 CHECK(menu::screen_hit(.1,345./720,1280,720,1)>=21 && menu::label(1,23)!=nullptr);
 CHECK(menu::rows(3)==7&&menu::rows(0)==6&&menu::rows(1)==8&&menu::rows(2)==5);
 CHECK(menu::hit(.9,.99,3)==20&&menu::hit(.9,.99,0)==17);
 CHECK(menu::screen_hit(50./1920,60./1080,1920,1080,3)==0);
 printf("PASS: 1048576 packed words; palette/hole/weight guards; curved blend; seam refusal; %zu planned cells; exact undo/redo; profile corruption, conflicting originals and reset; menu layout\n",plan1.edits.size());
}
