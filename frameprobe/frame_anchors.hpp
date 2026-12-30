#pragma once
#include "phase_anchors.hpp"
namespace frame {
constexpr uintptr_t MainTid=0x492b9a8, Framework=0x54960d0, Renderer=0x5495108;
constexpr uintptr_t ActionVT=0x4045dc8, ActionSlot=ActionVT+10*8, ActionFn=0x6676c0;
constexpr uintptr_t RenderVT=0x3dfb0f8, RenderSlot=RenderVT+165*8, RenderFn=0xa62e24;
constexpr uintptr_t RenderReturn=0x4e6669;
}
static constexpr Anchor frame_anchors[]={
 {"main_thread_store",0x7a6c5d,0,"ff15b5bb2503b92801000089053a4d1804"},
 {"main_thread_quit",0x245cf18,0,"8b3d8aea4c02ff15f4585a0144897424304c8d05f068960148895c2428448bc8488d1d819b6001897c242048"},
 {"action_system_update",0x66781e,0,"488b4f484533c084c0418bd5448af6440f44c583ca0184c0488b01410f44d5ff5028"},
 {"system_update_entry",0x667ac4,0,"488bc4488958104889701848897820554154415541564157488da878fcffff4881ec600400000f2970c80f2978b8440f2940a8440f294898440f295088488b05b85429044833"},
 {"system_update_return",0x668ef9,0,"418ac6488b8d000300004833cce8e5585b01"},
 {"framework_global",0xb8cbd7,0,"488b0df2949004488b01ff90680400004885c07466"},
 {"native_sync_wrapper",0x23c9b24,0,"488b0d75b50c034c8bc233d2488b8938020000e9309062fe"},
 {"render_sync_site",0x4e660e,0,"4c392d8beafa047408488bd6e80535ee01"},
 {"render_end_site",0x4e6649,0,"488b0db8eafa044c8bce448b056e7a43048b156c7a4304488b01ff9028050000"},
 {"render_end_entry",0xa62e24,0,"48895c241048896c2418565741564883ec20448bf2488be94883caff498bc9498bf1418bf8e8f2000000"},
};
static bool frame_check(FILE*f,uintptr_t base){
 bool ok=true;
 for(auto&a:frame_anchors){bool pass=match(base+a.rva,a.hex);fprintf(f,"FRAME ANCHOR %s %s\n",a.name,pass?"PASS":"FAIL");ok&=pass;}
 uintptr_t a=0,r=0,s=0;
 bool slots=get(base+frame::ActionSlot,a)&&a==base+frame::ActionFn&&
 get(base+frame::RenderSlot,r)&&r==base+frame::RenderFn&&
 get(base+VSystem+5*8,s)&&s==base+0x667ac4;
 fprintf(f,"FRAME VTABLE ORIGINALS %s\n",slots?"PASS":"FAIL");
 return ok&&slots&&rip(base,0x7a6c68,2,6,frame::MainTid)&&rip(base,0x245cf18,2,6,frame::MainTid)&&
 rip(base,0xb8cbd7,3,7,frame::Framework)&&rip(base,0x23c9b24,3,7,0x54950a0)&&
 rip(base,0x4e660e,3,7,0x54950a0)&&rip(base,0x4e661a,1,5,0x23c9b24)&&
 rip(base,0x4e6649,3,7,frame::Renderer);
}
