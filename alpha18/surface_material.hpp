#pragma once
// Alpha19.1 — verified packed surface data, no engine calls or memory writes.
// WHGame build b5c529...: 0x486814 decode; 0x48686c / 0xf6c7dc resolve;
// 0x3553660 reserves slot 14/15. See SURFACE_EVIDENCE_RU.txt.
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <map>
#include <set>
#include <string>
#include <vector>

namespace material {
constexpr uint32_t Mask=0xfffff, HeightMask=~Mask;
constexpr int Side=64, Grid=65, Count=Grid*Grid, World=4096, Types=127;
constexpr uint8_t Undefined=0x7f, Hole=0x80;
using Palette=std::array<uint8_t,16>;
using Words=std::array<uint32_t,Count>;
struct Packed {
 std::array<uint8_t,3> slots{},weights{};
};
inline Packed decode(uint32_t w) {
 const uint8_t b=uint8_t((w>>12)&15),c=uint8_t((w>>16)&15);
 return {{uint8_t(w&15),uint8_t((w>>4)&15),uint8_t((w>>8)&15)},
         {uint8_t(std::max(0,15-int(b)-int(c))),b,c}};
}
inline bool palette_ok(const Palette&p){
 if(p[14]!=Undefined||p[15]!=Hole)return false;
 for(int i=0;i<14;i++)if(p[i]>Undefined)return false;
 return true;
}
inline int slot_for(const Palette&p,int id){
 if(id<0||id>=Types||!palette_ok(p))return -1;
 int slot=-1;
 for(int i=0;i<14;i++)if(p[i]==id){if(slot>=0)return -1;slot=i;}
 return slot;
}
struct Layer {uint8_t id=0,weight=0;};
struct Blend {std::array<Layer,3> layers{};unsigned size=0;uint8_t primary=Undefined;};
enum class Decode {Ok,Invalid,Hole};
inline Decode resolve(uint32_t w,const Palette&p,Blend&out){
 out={};if(!palette_ok(p))return Decode::Invalid;
 const auto a=decode(w);out.primary=p[a.slots[0]];
 if(a.slots[0]==15)return Decode::Hole; // native hole test on first nibble (even if weight=0)
 if(a.slots[0]>=14||out.primary>=Types||int(a.weights[1])+a.weights[2]>15)return Decode::Invalid;
 for(int i=0;i<3;i++)if(a.weights[i]){
  const int slot=a.slots[i];if(slot>=14||p[slot]>=Types)return Decode::Invalid;
  unsigned j=0;for(;j<out.size;j++)if(out.layers[j].id==p[slot])break;
  if(j==out.size)out.layers[out.size++].id=p[slot];
  out.layers[j].weight=uint8_t(out.layers[j].weight+a.weights[i]);
 }
 return out.size?Decode::Ok:Decode::Invalid;
}
inline bool encode(const Blend&b,const Palette&p,uint32_t&low){
 if(!b.size||b.size>3)return false;
 std::array<uint8_t,3> s{},weights{};unsigned sum=0;
 std::set<int> ids;
 for(unsigned i=0;i<b.size;i++){
  const auto l=b.layers[i];const int slot=slot_for(p,l.id);
  if(slot<0||!l.weight||l.weight>15||!ids.insert(l.id).second)return false;
  s[i]=uint8_t(slot);weights[i]=l.weight;sum+=l.weight;
 }
 if(sum!=15)return false;
 // Unused indices repeat the primary, never an unknown or hole.
 for(unsigned i=b.size;i<3;i++)s[i]=s[0];
 low=uint32_t(s[0])|(uint32_t(s[1])<<4)|(uint32_t(s[2])<<8)|
     (uint32_t(weights[1])<<12)|(uint32_t(weights[2])<<16);
 return true;
}
enum class Paint {Changed,Same,Invalid,Hole,PaletteMissing,LayerLimit};
inline Paint mix(uint32_t word,const Palette&p,int selected,double opacity,uint32_t&out){
 out=word;
 if(!std::isfinite(opacity)||opacity<0||opacity>1)return Paint::Invalid;
 if(slot_for(p,selected)<0)return Paint::PaletteMissing;
 Blend b{};auto st=resolve(word,p,b);
 if(st!=Decode::Ok)return st==Decode::Hole?Paint::Hole:Paint::Invalid;
 if(opacity==0)return Paint::Same;
 // Scale existing global weights, add target, quantize to 15 units with largest remainder.
 std::array<double,Types> raw{};std::array<int,Types> q{};
 for(unsigned i=0;i<b.size;i++)raw[b.layers[i].id]=b.layers[i].weight*(1-opacity);
 raw[selected]+=15*opacity;
 int left=15;
 for(int i=0;i<Types;i++){q[i]=int(std::floor(raw[i]));left-=q[i];}
 while(left>0){
  int best=0;for(int i=1;i<Types;i++)
   if(raw[i]-q[i]>raw[best]-q[best]+1e-12)best=i;
  ++q[best];--left;
 }
 bool same=true;for(int i=0;i<Types;i++){
  unsigned old=0;for(unsigned j=0;j<b.size;j++)if(b.layers[j].id==i)old=b.layers[j].weight;
  if(q[i]!=int(old))same=false;
 }
 if(same)return Paint::Same; // preserve exact original bits including order
 Blend next{};
 for(int i=0;i<Types;i++)if(q[i]){
  if(next.size==3)return Paint::LayerLimit; // no implicit loss of fourth material
  next.layers[next.size++]={uint8_t(i),uint8_t(q[i])};
 }
 auto before=[&](Layer a,Layer z){
  if(a.weight!=z.weight)return a.weight>z.weight;
  if(a.id==selected)return z.id!=selected;
  if(z.id==selected)return false;
  return a.id<z.id;
 };
 for(unsigned i=1;i<next.size;i++)for(unsigned j=i;j>0&&before(next.layers[j],next.layers[j-1]);j--)std::swap(next.layers[j],next.layers[j-1]);
 uint32_t low=0;if(!encode(next,p,low))return Paint::Invalid;
 out=(word&HeightMask)|low;return out==word?Paint::Same:Paint::Changed;
}
inline double falloff(double distance,double radius){
 if(!(distance>=0&&distance<radius))return 0;
 double t=1-distance/radius;return t*t*(3-2*t);
}
// Game queries use floor coordinates and index (x&63)*65+(y&63).
// The 65th row/column and a two-cell seam margin remain excluded until
// material seam/refill semantics are validated in-game.
struct Cell {int key=-1,index=-1,x=0,y=0;};
inline bool cell(double x,double y,Cell&e){
 if(!std::isfinite(x)||!std::isfinite(y)||x<0||y<0||x>=World||y>=World)return false;
 int ix=int(std::floor(x)),iy=int(std::floor(y));
 e={ix/Side*Side+iy/Side,(ix%Side)*Grid+iy%Side,ix,iy};return true;
}
struct Sector {Palette palette{};Words words{};};
using Sectors=std::map<int,Sector>;
struct Edit {int key=0,index=0;uint32_t from=0,to=0;};
struct Plan {std::vector<Edit> edits;std::map<int,Palette> palettes;unsigned skipped=0;};
enum class PlanStatus {Ok,Empty,Invalid,Unavailable,Seam,PaletteMissing,Hole,LayerLimit};
inline const char* text(PlanStatus s){
 switch(s){
  case PlanStatus::Ok:return "ok";case PlanStatus::Empty:return "no effective change";
  case PlanStatus::Invalid:return "invalid surface word or parameters";
  case PlanStatus::Unavailable:return "sector not available";
  case PlanStatus::Seam:return "sector seam not certified";
  case PlanStatus::PaletteMissing:return "material absent or ambiguous in local palette";
  case PlanStatus::Hole:return "terrain hole protected";
  default:return "would need four simultaneous layers";
 }
}
// All-or-nothing planning: no write if any touched cell is unsafe.
// Io/future publishing must check the same complete palette and full words.
template<class ReadSector> PlanStatus plan(ReadSector read,double x,double y,int radius,
 double opacity,int selected,Plan&out){
 out={};Cell centre{};
 if(!cell(x,y,centre)||radius<2||radius>16||selected<0||selected>=Types||
    !std::isfinite(opacity)||opacity<=0||opacity>1)return PlanStatus::Invalid;
 if(centre.x-radius<0||centre.x+radius>=World||centre.y-radius<0||centre.y+radius>=World)return PlanStatus::Seam;
 Sectors sectors;Plan temp;
 for(int ix=centre.x-radius;ix<=centre.x+radius;ix++)for(int iy=centre.y-radius;iy<=centre.y+radius;iy++){
  const auto w=opacity*falloff(std::hypot(double(ix-centre.x),double(iy-centre.y)),radius);
  if(w<=0)continue;
  if(ix%64<2||ix%64>62||iy%64<2||iy%64>62)return PlanStatus::Seam;
  Cell c{};if(!cell(ix,iy,c))return PlanStatus::Invalid;
  auto it=sectors.find(c.key);
  if(it==sectors.end()){Sector s{};if(!read(c.key,s))return PlanStatus::Unavailable;
   it=sectors.emplace(c.key,std::move(s)).first;temp.palettes.emplace(c.key,it->second.palette);}
  const auto&sec=it->second;const auto from=sec.words[c.index];uint32_t to=0;
  switch(mix(from,sec.palette,selected,w,to)){
   case Paint::Changed:temp.edits.push_back({c.key,c.index,from,to});break;
   case Paint::Same:++temp.skipped;break;
   case Paint::Hole:return PlanStatus::Hole;
   case Paint::PaletteMissing:return PlanStatus::PaletteMissing;
   case Paint::LayerLimit:return PlanStatus::LayerLimit;
   default:return PlanStatus::Invalid;
  }
 }
 if(temp.edits.empty())return PlanStatus::Empty;
 out=std::move(temp);return PlanStatus::Ok;
}
// Offline transaction replay used by tests and future material executor.
// Checks exact originals/palette and forbids height changes. No engine access.
inline bool apply_plan(Sectors&sectors,const Plan&p,bool reverse=false){
 if(p.edits.empty()||p.edits.size()>4096)return false;
 std::set<std::pair<int,int>> seen;
 for(const auto&e:p.edits){
  auto it=sectors.find(e.key);auto pal=p.palettes.find(e.key);
  if(e.key<0||e.key>=4096||e.index<0||e.index>=Count||it==sectors.end()||pal==p.palettes.end()||
    it->second.palette!=pal->second||!seen.emplace(e.key,e.index).second||
    ((e.from^e.to)&HeightMask)||e.from==e.to)return false;
  const auto expected=reverse?e.to:e.from,desired=reverse?e.from:e.to;Blend b{};
  if(it->second.words[e.index]!=expected||resolve(expected,pal->second,b)!=Decode::Ok||
    resolve(desired,pal->second,b)!=Decode::Ok)return false;
 }
 for(const auto&e:p.edits)sectors.at(e.key).words[e.index]=reverse?e.from:e.to;
 return true;
}
class History {
 std::vector<Plan> undo_,redo_;
public:
 bool commit(Sectors&s,Plan p){if(!apply_plan(s,p))return false;
  redo_.clear();undo_.push_back(std::move(p));if(undo_.size()>256)undo_.erase(undo_.begin());return true;}
 bool undo(Sectors&s){if(undo_.empty()||!apply_plan(s,undo_.back(),true))return false;
  redo_.push_back(std::move(undo_.back()));undo_.pop_back();return true;}
 bool redo(Sectors&s){if(redo_.empty()||!apply_plan(s,redo_.back()))return false;
  undo_.push_back(std::move(redo_.back()));redo_.pop_back();return true;}
};
}
