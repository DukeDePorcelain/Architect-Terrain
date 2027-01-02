#pragma once
// Included after GameIo. Read-only, bounded RPM, double checked identity.
// No native invocation and no material writes.
#include "surface_material.hpp"
#include <cstring>
namespace material_live {
struct Entry{uint8_t id=0;std::string name;};
using Catalog=std::vector<Entry>;
inline bool anchors(uintptr_t base){
 return match(base+0x486814,"8a0141b80f0000004122c04c8bca88028a01c0e8048842018a41014122c08842028a4101c0e8040fb6d0418851048a41024122c00fb6c8418bc02bc1418849052bc2780c413bc0440f4cc045884103c34533c0ebf6")&&
 match(base+0x486928,"438b148881e2ffff0f0089542438488d542430e8d4feffff0fb644243083e00f428a04184883c428")&&
 match(base+0x5f69b2,"488b8dc80000004983c9ff4869fbb80100004c8bc6498bd64803cfe852f34b00")&&
 match(base+0x5f69f5,"488b85c8000000889c07b1010000")&&
 match(base+0x3553598,"4881c3b80100004881fb00dc00007cb2");
}
inline bool safe_name(const char*p,size_t n,std::string&out){
 const char*end=static_cast<const char*>(std::memchr(p,0,n));
 if(!end||end==p)return false;
 for(auto*q=p;q<end;q++)if(static_cast<unsigned char>(*q)<32||static_cast<unsigned char>(*q)==127)return false;
 out.assign(p,end);return true;
}
inline bool catalog(GameIo&io,Catalog&out){
 out.clear();uintptr_t ptr=0,after=0;
 constexpr size_t stride=0x1b8,bytes=128*stride;
 if(!io.live()||!get(io.l.terrain+0xc8,ptr)||ptr<0x10000)return false;
 auto a=std::make_unique<std::array<unsigned char,bytes>>();
 auto b=std::make_unique<std::array<unsigned char,bytes>>();
 if(!read(ptr,a->data(),bytes)||!read(ptr,b->data(),bytes)||
    !get(io.l.terrain+0xc8,after)||after!=ptr||!io.live())return false;
 for(int id=0;id<material::Types;id++){
  const auto*p=a->data()+size_t(id)*stride;const auto*q=b->data()+size_t(id)*stride;
  if(std::memcmp(p,q,0x88)||p[0x1b1]!=q[0x1b1])continue;
  uintptr_t mat=0;std::memcpy(&mat,p+0x80,sizeof mat);std::string name;
  if(p[0x1b1]==id&&mat>=0x10000&&safe_name(reinterpret_cast<const char*>(p),128,name))
   out.push_back({uint8_t(id),std::move(name)});
 }
 return !out.empty();
}
inline bool snapshot(GameIo&io,int key,material::Sector&out){
 if(key<0||key>=4096)return false;
 uintptr_t node=0,node2=0,ptr=0,ptr2=0;Node n{},n2{};
 if(!io.locate(key,node,n)||!get(node+0xd8,ptr)||ptr<0x10000||
   intersects(ptr,16,n.samples,at::Words*4)||intersects(ptr,16,node,0x188)||
   !read(ptr,out.palette.data(),out.palette.size())||!material::palette_ok(out.palette))return false;
 auto v=std::make_unique<brush::View>();
 material::Palette after{};
 if(!io.snapshot(key,*v)||v->node!=node||!at::same_node(n,v->n)||
    !io.locate(key,node2,n2)||node2!=node||!at::same_node(n,n2)||
    !get(node2+0xd8,ptr2)||ptr2!=ptr||!read(ptr,after.data(),after.size())||after!=out.palette||!io.live())return false;
 out.words=v->w;return true;
}
inline bool sample(GameIo&io,double x,double y,material::Blend&blend,material::Palette&palette,material::Decode&status){
 material::Cell c{};if(!material::cell(x,y,c))return false;
 material::Sector s{};if(!snapshot(io,c.key,s))return false;
 palette=s.palette;status=material::resolve(s.words[c.index],s.palette,blend);return true;
}
inline std::wstring name(const Catalog&c,int id){
 for(const auto&e:c)if(e.id==id){
  wchar_t out[128]{};const int n=MultiByteToWideChar(CP_UTF8,MB_ERR_INVALID_CHARS,e.name.c_str(),-1,out,128);
  if(n>0)return out;
 }
 return L"ID "+std::to_wstring(id);
}
}
