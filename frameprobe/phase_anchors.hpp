#pragma once
#include "plan_anchors.hpp"
static constexpr Anchor phase_anchors[]={
 {"cryaction_update",0x6676c0,0,"488bc44c8940184889501055565741544155415641574883ec40418be9"},
 {"cryaction_return",0x66793c,0,"0f28742430418ac44883c440415f415e415d415c5f5e5dc3"},
 {"sync_entry",0x9f2b6c,0,"48895c24204c894424188854241055565741544155415641574883ec20"},
 {"sync_locks",0x9f2b89,0,"4c8d6140488bd9498bcc4d8be8448af2e8ee669eff488d4350488bc84889442460e8dd669eff"},
 {"sync_unlock",0x9f2cf4,0,"488b4c2460e8b6b1a3ff498bcc488b5c24784883c420415f415e415d415c5f5e5de99ab1a3ff"},
 {"sync_thunk",0x23c9b37,0,"e9309062fe"},
};
static bool phase_check(FILE*f,uintptr_t base){
 bool ok=true;
 for(auto&a:phase_anchors){bool pass=match(base+a.rva,a.hex);fprintf(f,"PHASE ANCHOR %s %s\n",a.name,pass?"PASS":"FAIL");ok&=pass;}
 uintptr_t slot=0;
 bool vt=get(base+0x4045dc8+10*8,slot)&&slot==base+0x6676c0;
 fprintf(f,"PHASE VTABLE CCryAction slot10 %s\n",vt?"PASS":"FAIL");
 return ok&&vt&&rip(base,0x23c9b37,1,5,0x9f2b6c)&&rip(base,0x9f296c,1,5,0x9f2b6c)&&
 rip(base,0x9f2b99,1,5,0x3d928c)&&rip(base,0x9f2baa,1,5,0x3d928c)&&
 rip(base,0x9f2cf9,1,5,0x42deb4)&&rip(base,0x9f2d15,1,5,0x42deb4);
}
