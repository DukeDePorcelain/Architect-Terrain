#pragma once
// Material-only persistence codec and replay for offline transactions.
// Intentionally not registered in the live profile scheduler until the
// native texture/physics/vegetation refresh is certified. Height .atp untouched.
#include "surface_material.hpp"
#include <cstring>
namespace material {
using Bytes=std::vector<uint8_t>;
inline constexpr char Build[]="b5c529279c73950b5f53a30b5554f94ebe176a5a551823bfdfd6fd74425148a2";
inline void push(Bytes&b,uint64_t v,int n){for(int i=0;i<n;++i){b.push_back(uint8_t(v));v>>=8;}}
inline uint64_t hash(const uint8_t*p,size_t n){uint64_t h=14695981039346656037ull;for(size_t i=0;i<n;i++)h=(h^p[i])*1099511628211ull;return h;}
inline uint64_t fingerprint(int key,const Sector&s){
 Bytes b;push(b,key,2);b.insert(b.end(),s.palette.begin(),s.palette.end());
 for(auto w:s.words)push(b,w&Mask,3);
 return hash(b.data(),b.size());
}
struct Record {uint16_t index=0;uint32_t original=0,target=0;};
struct SavedSector {Palette palette{};uint64_t originalHash=0;std::vector<Record> words;};
struct Profile {
 std::string name;
 std::map<int,SavedSector> sectors;
};
constexpr size_t MaxRecords=1000000,MaxBytes=12*1024*1024;
inline bool name_ok(const std::string&s){return !s.empty()&&s.size()<=32&&std::all_of(s.begin(),s.end(),[](char c){return (c>='a'&&c<='z')||(c>='0'&&c<='9')||c=='-'||c=='_';});}
inline bool valid(const Profile&p){
 if(!name_ok(p.name)||p.sectors.size()>4096)return false;
 size_t count=0;
 for(const auto&kv:p.sectors){
  const auto&s=kv.second;if(kv.first<0||kv.first>=4096||!palette_ok(s.palette)||s.words.empty()||s.words.size()>Count)return false;
  int prev=-1;for(auto&r:s.words){Blend blend{};
   if(r.index>=Count||r.index<=prev||r.original>Mask||r.target>Mask||r.original==r.target||
      resolve(r.original,s.palette,blend)!=Decode::Ok||resolve(r.target,s.palette,blend)!=Decode::Ok)return false;
   prev=r.index;
  }
  count+=s.words.size();if(count>MaxRecords)return false;
 }
 return true;
}
inline bool capture(const std::string&name,const Sectors&original,const Sectors&current,Profile&out){
 if(!name_ok(name)||original.size()!=current.size())return false;
 Profile p{name,{}};
 for(auto&kv:original){
  auto it=current.find(kv.first);if(it==current.end()||it->second.palette!=kv.second.palette)return false;
  SavedSector saved{kv.second.palette,fingerprint(kv.first,kv.second),{}};
  for(unsigned i=0;i<Count;i++){
   auto a=kv.second.words[i]&Mask,b=it->second.words[i]&Mask;
   if(a!=b)saved.words.push_back({uint16_t(i),a,b});
  }
  if(!saved.words.empty())p.sectors.emplace(kv.first,std::move(saved));
 }
 if(!valid(p))return false;
 out=std::move(p);return true;
}
inline Bytes encode_profile(const Profile&p){
 if(!valid(p))return {};
 Bytes b;constexpr char magic[]="AT19MAT1";
 b.insert(b.end(),magic,magic+8);b.insert(b.end(),Build,Build+64);
 push(b,p.name.size(),1);b.insert(b.end(),p.name.begin(),p.name.end());push(b,p.sectors.size(),2);
 for(auto&kv:p.sectors){
  const auto&s=kv.second;push(b,kv.first,2);b.insert(b.end(),s.palette.begin(),s.palette.end());push(b,s.originalHash,8);push(b,s.words.size(),2);
  for(auto&r:s.words){push(b,r.index,2);push(b,r.original,3);push(b,r.target,3);}
 }
 push(b,hash(b.data(),b.size()),8);return b.size()<=MaxBytes?b:Bytes{};
}
struct Reader {
 const Bytes&b;size_t pos=0,end=0;bool ok=true;
 uint64_t take(unsigned n){if(!ok||n>8||pos>end||n>end-pos){ok=false;return 0;}uint64_t v=0;for(unsigned i=0;i<n;i++)v|=uint64_t(b[pos++])<<(8*i);return v;}
 std::string str(size_t n){if(!ok||pos>end||n>end-pos){ok=false;return {};}std::string s(b.begin()+pos,b.begin()+pos+n);pos+=n;return s;}
};
inline bool decode_profile(const Bytes&b,const std::string&name,Profile&out){
 if(b.size()<84||b.size()>MaxBytes||!name_ok(name))return false;
 Reader tail{b,b.size()-8,b.size(),true};
 if(tail.take(8)!=hash(b.data(),b.size()-8))return false;
 Reader r{b,0,b.size()-8,true};
 if(r.str(8)!="AT19MAT1"||r.str(64)!=Build)return false;
 auto len=r.take(1);if(len<1||len>32||r.str(size_t(len))!=name)return false;
 unsigned ns=unsigned(r.take(2));if(ns>4096)return false;
 Profile p{name,{}};size_t total=0;int prev=-1;
 for(unsigned i=0;i<ns;i++){
  int key=int(r.take(2));if(key<=prev||key>=4096)return false;prev=key;
  SavedSector s{};for(auto&c:s.palette)c=uint8_t(r.take(1));s.originalHash=r.take(8);
  unsigned n=unsigned(r.take(2));total+=n;
  if(!r.ok||!n||n>Count||total>MaxRecords||r.end-r.pos<n*8)return false;
  s.words.reserve(n);for(unsigned j=0;j<n;j++){
   Record rec{uint16_t(r.take(2)),uint32_t(r.take(3)),uint32_t(r.take(3))};s.words.push_back(rec);
  }
  p.sectors.emplace(key,std::move(s));
 }
 if(!r.ok||r.pos!=r.end||!valid(p))return false;
 out=std::move(p);return true;
}
// Verify every original packed material and palette, then apply correct lower
// bits to current height words; this intentionally refuses changed palettes.
inline bool replay(Sectors&live,const Profile&p,bool reset=false){
 if(!valid(p))return false;
 for(auto&kv:p.sectors){
  auto it=live.find(kv.first);if(it==live.end()||it->second.palette!=kv.second.palette)return false;
  Sector reconstructed=it->second;for(auto&r:kv.second.words){
   auto w=reconstructed.words[r.index];auto low=w&Mask;
   if(low!=r.original&&low!=r.target)return false;
   reconstructed.words[r.index]=(w&HeightMask)|r.original;
  }
  if(fingerprint(kv.first,reconstructed)!=kv.second.originalHash)return false;
 }
 for(auto&kv:p.sectors)for(auto&r:kv.second.words){
  auto&w=live.at(kv.first).words[r.index];w=(w&HeightMask)|(reset?r.original:r.target);
 }
 return true;
}
}
