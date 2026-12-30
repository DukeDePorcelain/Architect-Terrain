#pragma once
#include "life_anchors.hpp"
static constexpr Anchor core_anchors[]={
 {"native_unload_entry",0x509cd0,0,"488bc44889580848897010488978185541564157488bec4883ec70f30f1089440100004c"},
 {"native_unload_call",0x509c87,0,"498b0410488b0cc84885c9741d488bd5e834000000448b0d49444104"},
 {"native_unload_scan",0x509bd8,0,"be20000000448b1510454104448b1d0d454104488b43280fb690"},
 {"native_unload_time_distance",0x509da7,0,"8b8390000000f30f2cd03bd08bca0f4dc88d42f0898b900000003bc80f8d920000000f2f35e0f2b8030f868500000048"},
 {"surface_vector",0x509dd6,0,"488b93a80000004533f6488b83b0000000482bc248c1f8054885c0744533f6488d7a0841bf030000"},
 {"surface_release",0x509e7a,0,"48c70700000000488b01ff5010eb"},
 {"native_owner_release",0x509e89,0,"4881c1300800004883390074ae33d2e88fecebffeba5e81037d900ebaa"},
 {"native_mesh_build_entry",0x523bec,0,"48895c24185556574154415541564157488d6c24d94881ecf00000004c8ba1e00000004c8bf9448b"},
 {"mesh_create_dispatch",0x523e6e,0,"4c8b90f8050000488d0574b6b1034488ac24900000004889942488000000488d"},
 {"mesh_create_call",0x523ecb,0,"488b064889442428c64424200941ffd2488bd0498bcce8cedcffff488d4d6fe82d2ce7ff"},
 {"mesh_transfer",0x521bb4,0,"48895c2408574883ec20488bfa488bd9483bca7415488b094885c9751b488b0748890348c70700000000488bc3488b5c24304883c4205fc3488b01ff5010"},
 {"mesh_transfer_release",0x521bec,0,"488b01ff5010ebdd"},
 {"native_finalize_to_build",0x52158f,0,"488db3300800004883ea804889742450488bcfe845260000"},
 {"terrain_setbbox_call",0x523efb,0,"498b0c244c8d451b488d550f488b01ff90200100004d8b3424498b87a000"},
 {"mesh_setbbox_impl",0x521c00,0,"f20f1002f20f1181840100008b420889818c010000f2410f1000f20f118190010000418b4008898198010000c3"},
};
static bool core_check(FILE*f,uintptr_t base){
 bool ok=true;for(auto&a:core_anchors){bool pass=match(base+a.rva,a.hex);fprintf(f,"CORE ANCHOR %s %s\n",a.name,pass?"PASS":"FAIL");ok&=pass;}
 uintptr_t bbox=0,create=0;char name[14]{};
 float distance=0;bool targets=get(base+life::MeshVT+0x120,bbox)&&bbox==base+0x521c00&&get(base+frame::RenderVT+0x5f8,create)&&create==base+0x792ae4&&get(base+0x403f4f0,name)&&!memcmp(name,"TerrainSector",14)&&get(base+0x40990b0,distance)&&distance==512.f&&
 rip(base,0x509c97,1,5,0x509cd0)&&rip(base,0x509dc9,3,7,0x40990b0)&&
 rip(base,0x5215a2,1,5,0x523bec)&&rip(base,0x523ee1,1,5,0x521bb4);
 fprintf(f,"NATIVE UNLOAD / BUILD PATH %s threshold=%.1f\n",targets?"PASS":"FAIL",distance);return ok&&targets;
}
