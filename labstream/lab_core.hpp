#pragma once
#include "snapshot.hpp"
#include <array>
#include <cstdint>
#include <cmath>
#include <cstring>
namespace lab {
constexpr int Side=64, Grid=65, N=36;
constexpr uint32_t MaterialMask=0x000fffffu;
using Words=std::array<uint32_t,at::Words>;
struct Area {int sx=0,sy=0,x=0,y=0;};
inline bool same_area(const Area&a,const Area&b){return a.sx==b.sx&&a.sy==b.sy&&a.x==b.x&&a.y==b.y;}
inline const char* area_for(double x,double y,Area& a){
 if(!at::inside(x,y))return "OUTSIDE";
 int wx=int(std::floor(x))-2,wy=int(std::floor(y))-2;
 int sx=int(x)/Side,sy=int(y)/Side;
 Area t{sx,sy,wx-sx*Side,wy-sy*Side};
 // Full 5x5 cells plus one-cell transition, away from sector boundaries.
 if(t.x<2||t.y<2||t.x+5>62||t.y+5>62)return "SECTOR EDGE";
 for(int i=0;i<6;++i)for(int j=0;j<6;++j)
   if((t.x+i)%ref_spacing==0&&(t.y+j)%ref_spacing==0)return "REFERENCE VERTEX";
 a=t;return nullptr;
}
struct Edit {size_t index=0;uint32_t oldWord=0,newWord=0;};
struct Plan {
 Area a{};Words before{},after{};std::array<Edit,N> edits{};double lift=0;
};
inline const char* make_plan(Area a,const Node&n,const Words&raw,Plan&out){
 if(a.sx<0||a.sx>=64||a.sy<0||a.sy>=64||a.x<2||a.y<2||a.x+5>62||a.y+5>62)return "SECTOR EDGE";
 if(n.size!=Grid||n.lod!=0||!std::isfinite(n.base)||!std::isfinite(n.step)||n.step<=0||n.step>.2f)return "LOD / FORMAT";
 const double ratio=.5/double(n.step);
 if(!std::isfinite(ratio)||ratio>4095)return "QUANTIZATION";
 const auto inc=uint32_t(std::llround(ratio));
 const double lift=inc*double(n.step);
 if(!inc||std::abs(lift-.5)>.005)return "QUANTIZATION";
 Plan p{};p.a=a;p.before=raw;p.after=raw;p.lift=lift;
 unsigned k=0;
 for(int i=0;i<6;++i)for(int j=0;j<6;++j){
   int x=a.x+i,y=a.y+j;
   if(x%ref_spacing==0&&y%ref_spacing==0)return "REFERENCE VERTEX";
   size_t idx=size_t(x)*Grid+y;
   uint32_t old=raw[idx],code=old>>20;
   if(code>4095-inc)return "HEIGHT OVERFLOW";
   uint32_t value=((code+inc)<<20)|(old&MaterialMask);
   float h0=0,h1=0;
   if(!decode_height(old,n.base,n.step,h0)||!decode_height(value,n.base,n.step,h1)||
      std::abs(double(h1)-h0-lift)>.002)return "HEIGHT INVALID";
   p.edits[k++]={idx,old,value};p.after[idx]=value;
 }
 out=p;return nullptr;
}
inline double sample_height(const Node&n,const Words&raw,double x,double y){
 if(!at::inside(x,y,64))return NAN;
 int ix=int(std::floor(x)),iy=int(std::floor(y));
 if(ix<0||iy<0||ix>=64||iy>=64)return NAN;
 float z[4]{};
 for(int i=0;i<4;i++)if(!decode_height(raw[size_t(ix+(i&1))*Grid+iy+(i>>1)],n.base,n.step,z[i]))return NAN;
 return at::height({z[0],z[1],z[2],z[3]},x-ix,y-iy);
}
// Fixed journal: only an exact prefix of edits is owned by this transaction.
// IO::matches compares the FULL current sector and identity; IO::put performs
// one checked 4-byte write. Nothing may be retried if the outcome is unknown.
enum class Result { Applied, Restored, Refused, FailedRestored, Lost };
struct Transaction {
 const Plan* plan=nullptr;Words expected{};unsigned count=0;bool locked=false;
 explicit Transaction(const Plan&p):plan(&p),expected(p.before){}
 template<class IO> Result restore(IO&io){
  if(locked)return Result::Lost;
  if(!io.matches(expected)){locked=true;return Result::Lost;}
  while(count){
   const auto&e=plan->edits[count-1];
   if(!io.matches(expected)){locked=true;return Result::Lost;}
   bool ok=io.put(e.index,e.newWord,e.oldWord);
   expected[e.index]=e.oldWord;
   if(!io.matches(expected)){locked=true;return Result::Lost;}
   --count;
   // A write with a reported failure but exact verified restoration is
   // accepted as restored; no retry or further application is allowed.
   if(!ok){io.write_warning();}
  }
  return Result::Restored;
 }
 template<class IO> Result apply(IO&io){
  if(locked||count||!io.matches(expected))return Result::Refused;
  for(const auto&e:plan->edits){
   if(!io.matches(expected)){locked=true;return Result::Lost;}
   bool ok=io.put(e.index,e.oldWord,e.newWord);
   expected[e.index]=e.newWord;
   if(io.matches(expected)){
    ++count;
    if(ok)continue;
    io.write_warning();
   }else{
    expected[e.index]=e.oldWord;
    if(!io.matches(expected)){locked=true;return Result::Lost;}
   }
   // Known partial prefix or unchanged word: rollback immediately.
   return restore(io)==Result::Restored?Result::FailedRestored:Result::Lost;
  }
  return Result::Applied;
 }
};
}
