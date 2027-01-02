#pragma once
// Persistent height codes only. No pointers, material data, engine objects,
// game save files, or native calls. A whole-sector original-height fingerprint
// prevents applying a patch to a different heightfield or quantization format.
#include "brush_core.hpp"
#include <cstring>
#include <string>
#include <set>
namespace persistence {
constexpr size_t MaxRecords=1000000,MaxBytes=8*1024*1024;
constexpr unsigned Tile=8;
constexpr char Build[]="b5c529279c73950b5f53a30b5554f94ebe176a5a551823bfdfd6fd74425148a2";
static_assert(sizeof(Build)==65);
using Bytes=std::vector<uint8_t>;
inline bool valid_name(const std::string&s){
 if(s.empty()||s.size()>32)return false;
 for(char c:s)if(!((c>='a'&&c<='z')||(c>='0'&&c<='9')||c=='_'||c=='-'))return false;
 return true;
}
inline uint32_t bits(float v){uint32_t n=0;std::memcpy(&n,&v,4);return n;}
inline float real(uint32_t n){float v=0;std::memcpy(&v,&n,4);return v;}
inline bool format_ok(float base,float step){return std::isfinite(base)&&std::abs(base)<=10000&&std::isfinite(step)&&step>0&&step<=.2f;}
struct Hash {
 uint64_t value=14695981039346656037ull;
 void byte(uint8_t b){value=(value^b)*1099511628211ull;}
 void uint(uint64_t n,unsigned count){for(unsigned i=0;i<count;i++){byte(uint8_t(n));n>>=8;}}
};
inline uint64_t checksum(const Bytes&data,size_t size){Hash h;for(size_t i=0;i<size;i++)h.byte(data[i]);return h.value;}
inline uint64_t fingerprint(int key,float base,float step,const brush::Words&w){
 Hash h;h.uint(unsigned(key),2);h.uint(bits(base),4);h.uint(bits(step),4);
 for(uint32_t word:w)h.uint(word>>20,2);
 return h.value;
}
struct Record { uint16_t index=0,original=0,target=0; };
struct Sector {
 uint32_t base=0,step=0;uint64_t originalHash=0;
 std::vector<Record> words;
};
using TileId=std::pair<int,int>;
inline TileId tile_for(int key,unsigned index){
 return {((key/brush::Side)*brush::Side+int(index/brush::Grid))/int(Tile),
         ((key%brush::Side)*brush::Side+int(index%brush::Grid))/int(Tile)};
}
struct Profile {
 std::string name="default";uint64_t generation=0;
 std::map<int,Sector> sectors;
 size_t count()const{size_t n=0;for(auto&kv:sectors)n+=kv.second.words.size();return n;}
 bool valid()const{
  if(!valid_name(name)||sectors.size()>4096||count()>MaxRecords)return false;
  for(auto&kv:sectors){
   const auto&s=kv.second;
   if(kv.first<0||kv.first>=4096||!format_ok(real(s.base),real(s.step))||s.words.empty()||s.words.size()>at::Words)return false;
   int prev=-1;for(auto&e:s.words){if(e.index>=at::Words||e.index<=prev||e.original>4095||e.target>4095||e.original==e.target)return false;prev=e.index;}
  }
  return true;
 }
 // Validate every live height, including unmodified vertices. Materials may
 // legitimately change independently and never participate in the hash.
 // An untracked, already-deformed sector is NOT adopted as an original.
 bool verify(int key,const brush::View&v,const brush::Editor&ed,bool complete)const{
  auto it=sectors.find(key);if(it==sectors.end())return true;
  const auto&s=it->second;
  if(bits(v.n.base)!=s.base||bits(v.n.step)!=s.step||v.n.size!=brush::Grid||v.n.lod!=0)return false;
  auto original=std::make_unique<brush::Words>(v.w);
  for(auto&e:s.words){
   const uint32_t code=v.w[e.index]>>20;
   if(complete?code!=e.target:(code!=e.original&&code!=e.target))return false;
   (*original)[e.index]=(uint32_t(e.original)<<20)|(v.w[e.index]&brush::MaterialMask);
  }
  if(fingerprint(key,v.n.base,v.n.step,*original)!=s.originalHash)return false;
  auto tracked=std::make_unique<brush::SectorHeights>();
  if(ed.sector_heights(key,*tracked))
   return bits(tracked->base)==s.base&&bits(tracked->step)==s.step&&
    fingerprint(key,tracked->base,tracked->step,tracked->baseline)==s.originalHash;
  return !complete&&brush::same_heights(v.w,*original);
 }
 // Replace only sectors changed by a committed user transaction.
 // Replay never calls this: unloaded and partially restored records survive.
 bool capture(const brush::Editor&ed,const brush::Result&r){
  if(r.status!=brush::Status::Ok||r.sectors.empty())return false;
  std::map<int,Sector> replacements;size_t total=count();
  for(int key:r.sectors){
   if(key<0||key>=4096||replacements.count(key))return false;
   auto ss=std::make_unique<brush::SectorHeights>();
   if(!ed.sector_heights(key,*ss)||!format_ok(ss->base,ss->step))return false;
   Sector s{bits(ss->base),bits(ss->step),fingerprint(key,ss->base,ss->step,ss->baseline),{}};
   auto prev=sectors.find(key);
   if(prev!=sectors.end()){
    if(prev->second.originalHash!=s.originalHash||prev->second.base!=s.base||prev->second.step!=s.step)return false;
    total-=prev->second.words.size();
   }
   for(unsigned i=0;i<at::Words;i++){
    auto a=uint16_t(ss->baseline[i]>>20),b=uint16_t(ss->expected[i]>>20);
    if(a!=b)s.words.push_back({uint16_t(i),a,b});
   }
   total+=s.words.size();replacements.emplace(key,std::move(s));
  }
  if(total>MaxRecords)return false;
  for(auto&kv:replacements){if(kv.second.words.empty())sectors.erase(kv.first);else sectors[kv.first]=std::move(kv.second);}
  return true;
 }
 brush::Stroke tile(TileId t)const{
  brush::Stroke out;
  if(t.first<0||t.second<0||t.first>512||t.second>512)return out;
  const int x=t.first*int(Tile),y=t.second*int(Tile);
  const int sx=std::min(x/64,63),sy=std::min(y/64,63);
  // A tile beginning on a sector boundary may contain its duplicate
  // on the preceding sector. No other sector can contribute.
  const int bx=x>0&&x<4096&&x%64==0?sx-1:sx;
  const int by=y>0&&y<4096&&y%64==0?sy-1:sy;
  for(int i=bx;i<=sx;i++)for(int j=by;j<=sy;j++){
   const int key=i*64+j;auto it=sectors.find(key);if(it==sectors.end())continue;
   for(auto&e:it->second.words)if(tile_for(key,e.index)==t)out.push_back({key,e.index,uint32_t(e.original)<<20,uint32_t(e.target)<<20});
  }
  return out;
 }
};
// Session rollback is independent of the bounded Undo history. Compare only
// height codes from the same world fingerprint; partition into native-safe 8m tiles.
inline bool session_delta(const Profile&current,const Profile&baseline,std::vector<brush::Stroke>&out){
 out.clear();if(current.name!=baseline.name||!current.valid()||!baseline.valid())return false;
 std::map<TileId,brush::Stroke> tiles;std::set<int> keys;
 for(auto&kv:current.sectors)keys.insert(kv.first);
 for(auto&kv:baseline.sectors)keys.insert(kv.first);
 for(int key:keys){
  auto ci=current.sectors.find(key),bi=baseline.sectors.find(key);
  const Sector*c=ci==current.sectors.end()?nullptr:&ci->second;
  const Sector*b=bi==baseline.sectors.end()?nullptr:&bi->second;
  if(c&&b&&(c->base!=b->base||c->step!=b->step||c->originalHash!=b->originalHash))return false;
  std::map<unsigned,std::pair<const Record*,const Record*>> records;
  if(c)for(auto&r:c->words)records[r.index].first=&r;
  if(b)for(auto&r:b->words)records[r.index].second=&r;
  for(auto&kv:records){
   auto a=kv.second.first,z=kv.second.second;
   if(a&&z&&a->original!=z->original)return false;
   unsigned from=a?a->target:z->original,to=z?z->target:a->original;
   if(from!=to)tiles[tile_for(key,kv.first)].push_back({key,kv.first,uint32_t(from)<<20,uint32_t(to)<<20});
  }
 }
 for(auto&kv:tiles)out.push_back(std::move(kv.second));
 return true;
}
inline void append(Bytes&b,uint64_t n,unsigned size){for(unsigned i=0;i<size;i++){b.push_back(uint8_t(n));n>>=8;}}
inline Bytes encode(const Profile&p){
 if(!p.valid())return {};
 Bytes b; b.reserve(128+p.count()*6+p.sectors.size()*20);
 constexpr char magic[]="AT16MAP1";b.insert(b.end(),magic,magic+8);
 append(b,1,4);b.insert(b.end(),Build,Build+64);
 append(b,p.name.size(),1);b.insert(b.end(),p.name.begin(),p.name.end());
 append(b,p.generation,8);append(b,p.sectors.size(),4);append(b,p.count(),4);
 for(auto&kv:p.sectors){
  const auto&s=kv.second;
  append(b,kv.first,2);append(b,s.words.size(),2);append(b,s.base,4);append(b,s.step,4);append(b,s.originalHash,8);
  for(auto&e:s.words){append(b,e.index,2);append(b,e.original,2);append(b,e.target,2);}
 }
 append(b,checksum(b,b.size()),8);if(b.size()>MaxBytes)return {};return b;
}
struct Reader {
 const Bytes&b;size_t at=0,end=0;bool ok=true;
 uint64_t take(unsigned n){
  if(!ok||n>8||at>end||n>end-at){ok=false;return 0;}
  uint64_t v=0;for(unsigned i=0;i<n;++i)v|=uint64_t(b[at++])<<(8*i);return v;
 }
 std::string str(size_t n){
  if(!ok||at>end||n>end-at){ok=false;return {};}
  std::string s(b.begin()+at,b.begin()+at+n);at+=n;return s;
 }
};
inline bool decode(const Bytes&b,const std::string&name,Profile&out){
 if(!valid_name(name)||b.size()<101||b.size()>MaxBytes)return false;
 Reader tail{b,b.size()-8,b.size(),true};
 if(tail.take(8)!=checksum(b,b.size()-8))return false;
 Reader r{b,0,b.size()-8,true};
 if(r.str(8)!="AT16MAP1"||r.take(4)!=1||r.str(64)!=Build)return false;
 const auto len=r.take(1);if(len<1||len>32||r.str(size_t(len))!=name)return false;
 Profile p;p.name=name;p.generation=r.take(8);
 const auto n=r.take(4),total=r.take(4);
 if(!r.ok||n>4096||total>MaxRecords||total*6+n*20!=r.end-r.at)return false;
 int prev=-1;size_t actual=0;
 for(unsigned i=0;i<n;i++){
  const int key=int(r.take(2)),count=int(r.take(2));
  if(!r.ok||key<=prev||key>=4096||count<1||count>int(at::Words)||actual+size_t(count)>total)return false;
  prev=key;actual+=size_t(count);Sector s{};s.base=uint32_t(r.take(4));s.step=uint32_t(r.take(4));s.originalHash=r.take(8);
  if(!format_ok(real(s.base),real(s.step)))return false;
  s.words.reserve(count);int last=-1;
  for(int j=0;j<count;j++){
   Record e{uint16_t(r.take(2)),uint16_t(r.take(2)),uint16_t(r.take(2))};
   if(!r.ok||e.index<=last||e.index>=at::Words||e.original>4095||e.target>4095||e.original==e.target)return false;
   last=e.index;s.words.push_back(e);
  }
  p.sectors.emplace(key,std::move(s));
 }
 if(!r.ok||r.at!=r.end||actual!=total||!p.valid())return false;
 out=std::move(p);return true;
}
// Bounded discovery: only examine saved sectors near the camera, with a
// rotating start so an unloaded boundary or busy tile cannot starve others.
class Scheduler {
 size_t sectorCursor=0,tileCursor=0;
public:
 unsigned unavailable=0,mismatch=0,checked=0;
 void reset(){sectorCursor=tileCursor=0;unavailable=mismatch=checked=0;}
 template<class Io> brush::Stroke next(Io&io,const brush::Editor&ed,const Profile&p,double x,double y,bool allowPair=false){
  unavailable=mismatch=checked=0;
  if(!at::inside(x,y)||p.sectors.empty())return {};
  std::vector<int> nearby;const int sx=int(x/64),sy=int(y/64);
  for(int a=std::max(0,sx-2);a<=std::min(63,sx+2);a++)for(int b=std::max(0,sy-2);b<=std::min(63,sy+2);b++)
   if(p.sectors.count(a*64+b))nearby.push_back(a*64+b);
  if(nearby.empty())return {};
  auto v=std::make_unique<brush::View>();
  for(size_t i=0;i<std::min<size_t>(4,nearby.size());i++){
   const int key=nearby[sectorCursor++%nearby.size()];
   if(!io.snapshot(key,*v)){++unavailable;continue;}
   if(!p.verify(key,*v,ed,false)){++mismatch;continue;}
   ++checked;
   std::set<TileId> missing;
   for(auto&e:p.sectors.at(key).words){
    if((v->w[e.index]>>20)==e.target)continue;
    auto t=tile_for(key,e.index);
    if(std::hypot(t.first*8.+4-x,t.second*8.+4-y)<=96.)missing.insert(t);
   }
   if(!missing.empty()){
    auto it=missing.begin();std::advance(it,tileCursor++%missing.size());auto out=p.tile(*it);
    if(allowPair){
     // Both tiles were observed missing in the same fingerprint-checked
     // snapshot. Recheck every word in replay before touching game memory.
     for(const auto&d:std::array<TileId,4>{{{1,0},{-1,0},{0,1},{0,-1}}}){
      TileId neighbour{it->first+d.first,it->second+d.second};if(!missing.count(neighbour))continue;
      auto extra=p.tile(neighbour);if(extra.empty())continue;
      auto joined=out;joined.insert(joined.end(),extra.begin(),extra.end());
      if(brush::compact_replay_pair(joined))return joined;
     }
    }
    return out;
   }
  }
  return {};
 }
};
}
