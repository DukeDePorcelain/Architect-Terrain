#pragma once
#include <array>
#include <cstdint>
#include <cmath>
#include <algorithm>
namespace construction {
// Fields shared with the Lua bridge. All are signed 32 bit integer CVars.
// World positions in millimetres, direction in millionths. No entity pointers.
enum Field { Active, Session, Tick, Seq, Op, Arg, X,Y,Z,PX,PY,PZ,DX,DY,DZ,Valid,Panel,GrassTool,ActionId,Epoch,CatalogOpen,Ack,Ready,Result,Reason,Receipt,PreviewState,AimUid,PreviewReason,PreviewBuildSerial,PreviewCpuMs, Protocol, Count };
inline constexpr const char* names[Count]={
 "at18_active","at18_session","at18_tick","at18_seq","at18_op","at18_arg",
 "at18_x","at18_y","at18_z","at18_px","at18_py","at18_pz","at18_dx","at18_dy","at18_dz",
 "at18_valid","at18_panel","at18_grass","at18_action","at18_epoch","at18_catalog","at18_ack","at18_ready","at18_result","at18_reason","at18_receipt","at18_preview","at18_aim_uid","at18_preview_reason","at18_preview_build_serial","at18_preview_cpu_ms","at18_protocol"};
enum Command { None, Place, Cancel, Next, Prev, Rotate, Grid, Line, Move, Delete, Undo, Redo, Height, SearchChar, SearchBack, SearchClear, SearchSelect, SearchStep, GrassHide, GrassRestore, CancelSession, Duplicate, SearchCategory, CatalogFavorite, CatalogHighlight, GroupToggle, GroupCopy, GroupMove, ScatterCycle, ScatterRadius };
inline constexpr int SceneProtocol=19;
inline constexpr bool extension_op(int op){return op>=GroupToggle&&op<=ScatterRadius;}
struct Target {
 int x=0,y=0,z=0,px=0,py=0,pz=0,dx=0,dy=0,dz=0;
 bool valid=false,panel=false,grass=false,catalog=false;int action=0,epoch=0;
};
inline bool quantize(double x,double scale,int& out) {
 if(!std::isfinite(x)||std::abs(x*scale)>16000000.)return false;
 out=int(std::lround(x*scale));return true;
}
struct Packet { int session=0,seq=0,op=0,arg=0;uint64_t when=0;Target target{}; };
struct Completion { uint64_t event=0; Packet packet{}; int result=0,reason=0,receipt=0; };
class Channel {
 int session_=0,seq_=0,ack_=0,ready_=0,result_=0;
 bool on_=false,fault_=false; Packet pending_{};
 uint64_t heartbeat_=0;
 Completion completed_{};
 void complete(int result,int reason=0,int receipt=0){if(busy()){completed_={completed_.event+1,pending_,result,reason,receipt};pending_={};result_=result;}}
public:
 bool active()const{return on_;}
 bool ready()const{return on_&&!fault_&&ready_==session_;}
 bool busy()const{return pending_.op!=0;}
 int result()const{return result_;}
 int session()const{return session_;}
 int sequence()const{return seq_;}
 Completion completion()const{return completed_;}
 bool fault()const{return fault_;}
 void start(uint64_t now){if(on_)return; if(session_>=16000000)session_=0;
  ++session_;seq_=ack_=ready_=result_=0;pending_={};fault_=false;on_=true;heartbeat_=now;}
 void stop(){complete(-3);on_=false;pending_={};ready_=0;heartbeat_=0;}
 void pulse(uint64_t now){if(on_)heartbeat_=now;}
 bool live(uint64_t now)const{return on_&&!fault_&&now>=heartbeat_&&now-heartbeat_<=350;}
 bool send(int op,int arg,Target t,uint64_t now){
  if(!ready()||busy()||op<=None||op>ScatterRadius||seq_>=16000000||!live(now))return false;
  pending_={session_,++seq_,op,arg,now,t};return true;
 }
 void observe(int ready,int ack,int result,uint64_t now,int reason=0,int receipt=0){
  if(!on_||fault_)return;
  ready_=ready;ack_=ack;
  if(ready==session_&&busy()&&ack==pending_.seq){complete(result,reason,receipt);}
  // Never resend an unacknowledged mutation; force explicit exit/re-enter.
  const bool removal=pending_.op==Delete||pending_.op==Place||pending_.op==Undo||pending_.op==Redo||pending_.op==CancelSession;
  if(busy()&&(now<pending_.when||now-pending_.when>(pending_.op==CancelSession?30000u:removal?2200u:500u))){fault_=true;complete(-2);}
 }
 std::array<int,Count> wire(Target t,int tick,uint64_t now)const{
  std::array<int,Count> v{};
  v[Session]=session_;v[Tick]=tick;v[Seq]=seq_;
  v[Active]=live(now)?1:0;
  if(v[Active]&&busy()){t=pending_.target;v[Op]=pending_.op;v[Arg]=pending_.arg;}
  v[X]=t.x;v[Y]=t.y;v[Z]=t.z;v[PX]=t.px;v[PY]=t.py;v[PZ]=t.pz;
  v[DX]=t.dx;v[DY]=t.dy;v[DZ]=t.dz;v[Valid]=t.valid?1:0;v[Panel]=t.panel?1:0;v[GrassTool]=t.grass?1:0;v[ActionId]=t.action;v[Epoch]=t.epoch;v[CatalogOpen]=t.catalog?1:0;
  return v;
 }
};
}
