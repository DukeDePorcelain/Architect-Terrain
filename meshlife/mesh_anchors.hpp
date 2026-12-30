#pragma once
#include "runtime_win.hpp"
static bool mesh_check(FILE*f,uintptr_t base){
 bool ok=true;
 static constexpr Anchor meshes[]={
 {"dispatcher_owner",0x3556a20,0,"488b0d79e6f3014885c97412488b89380200004c8bc3488bd7e812c049fd"},
 {"dispatcher_owner_second",0x794fd5,0,"498b89380200004d8bc6488bd6e869da2500"},
 {"waiting_vector",0x9f2bb2,0,"488b7b18482b7b1048c1ff034885ff400f94c533f64885ff743f488b53104d"},
 {"active_vector",0x9f2c0b,0,"488b7b3033f6482b7b2848c1ff034885ff0f84840000004c8b642470488b43284c8b2cf04d8bb5a0000000498b068b"},
 {"job_attach",0x9f2e71,0,"4c89bea000000041384c2402448a88050400000f"},
 {"job_completion",0x9f2c2f,0,"4d8bb5a0000000498b068b481085c97550498b46088b481085c97545498bd4498bcde85ee8b2ff"},
 {"job_clear",0x9f2c6b,0,"49c785a000000000000000"},
 {"render_owner",0x7939f1,0,"488b81e0000000488b98300800004885db7417488b03488bcbff50"},
 {"render_finalize",0x52154d,0,"488b9fe00000004885db0f84b1020000488b4f304885c974224881c1f8000000ba05000000e8d9a48b01488b4f308781fc000000c74738ffffffff488b97a00000"},
 {"render_mesh_slot",0x523c08,0,"4c8ba1e00000004c8bf9448b05e328ba044981c430080000"},
 };
 for(const auto&a:meshes){bool pass=match(base+a.rva,a.hex);fprintf(f,"MESH ANCHOR %s %s\n",a.name,pass?"PASS":"FAIL");ok&=pass;}
 return ok&&rip(base,0x3556a20,3,7,0x54950a0)&&rip(base,0x3556a39,1,5,0x9f2a50)&&rip(base,0x794fe2,1,5,0x9f2a50)&&rip(base,0x9f2c51,1,5,0x5214b4);
}
