#pragma once
#include "frame_anchors.hpp"
namespace life {
constexpr uintptr_t MeshVT=0x3a51de8, DeleteFn=0x57f6b4, AddRefFn=0x793420, ReleaseFn=0x793428;
constexpr uintptr_t InternalRenderer=0x547bad0, Buckets=0x51ded40;
}
static constexpr Anchor life_anchors[]={
 {"mesh_release",0x793428,0,"48895c2408574883ec20488bf983cbfff00fc1998000000083eb01740d8bc348"},
 {"mesh_dtor",0x57f6b4,0,"48895c2408574883ec208bfa488bd9e82408000040f6c7017412488bcb40f6c7"},
 {"mesh_addref",0x793420,0,"f0ff8180000000c3"},
 {"deferred_cleanup",0x57f4fc,0,"488bc44889580848896810488970184889782041564883ec30488b15b4c5ef04"},
 {"deferred_delete_call",0x57f5ea,0,"ff10"},
 {"render_thread_store",0x19dcfb8,0,"40534883ec20488bd9ff1551580202488b1502eba9034c8b82f8000000418980f0000000"},
 {"render_thread_cleanup",0x8676ac,0,"e84b7ed1ff"},
 {"force_destructor_call",0x9f2967,0,"b201488bcfe8fb010000"},
 {"force_branch",0x9f2cb8,0,"4584f675064183ff047719488b4318"},
 {"smart_replace",0x3c8b2c,0,"48895c2408574883ec20488b19488bf9483bd3750e488b5c2430488bc74883c4205fc34889114885d275"},
 {"frame_index",0x580db4,0,"40534883ec20488b050fadef04488b98f8000000ff154a1a48033b83f4000000"},
};
static bool life_check(FILE*f,uintptr_t base){
 bool ok=true; for(auto&a:life_anchors){bool pass=match(base+a.rva,a.hex); fprintf(f,"LIFE ANCHOR %s %s\n",a.name,pass?"PASS":"FAIL");ok&=pass;}
 uintptr_t d=0,a=0,r=0,col=0;uint32_t sig=0,offset=1,td=0,self=0;
 char name[18]{};
 bool slots=get(base+life::MeshVT,d)&&d==base+life::DeleteFn&&get(base+life::MeshVT+8,a)&&a==base+life::AddRefFn&&get(base+life::MeshVT+16,r)&&r==base+life::ReleaseFn&&
 get(base+life::MeshVT-8,col)&&col==base+0x4172bf8&&get(col,sig)&&sig==1&&get(col+4,offset)&&offset==0&&get(col+12,td)&&td==0x4a4b9f0&&get(col+20,self)&&self==0x4172bf8&&get(base+td+16,name)&&!memcmp(name,".?AVCRenderMesh@@",18);
 fprintf(f,"MESH RTTI AND ORIGINAL SLOTS %s\n",slots?"PASS":"FAIL");return ok&&slots;
}
