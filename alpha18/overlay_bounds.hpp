#pragma once
#include "height_core.hpp"
namespace at {
struct Bounds {int left=0,top=0,right=0,bottom=0; int width()const{return right-left;}int height()const{return bottom-top;}};
inline Bounds overlay_bounds(int w,int h,bool hit,const std::array<Screen,RingPoints>&p,const std::array<bool,RingPoints>&visible,
 const std::array<Screen,2>&anchors={},const std::array<bool,2>&anchorVisible={},int panelBottom=98,bool center=true,bool hud=true){
 if(w<320||h<200||w>8192||h>8192)return {};
 // Include status panel and cross, plus a margin around every visible ring segment.
 Bounds b=hud?Bounds{16,16,std::min(w-16,760),std::clamp(panelBottom,98,h)}:Bounds{w,h,0,0};
 auto include=[&](int x,int y,int pad){
  b.left=std::min(b.left,x-pad);b.top=std::min(b.top,y-pad);
  b.right=std::max(b.right,x+pad+1);b.bottom=std::max(b.bottom,y+pad+1);
 };
 if(center)include(w/2,h/2,13);
 if(hit)for(unsigned i=0;i<RingPoints;++i){
  if(!visible[i]||!std::isfinite(p[i].x)||!std::isfinite(p[i].y)||p[i].x<0||p[i].x>1||p[i].y<0||p[i].y>1)continue;
  include(int(p[i].x*(w-1)),int(p[i].y*(h-1)),5);
 }
 for(unsigned i=0;i<2;i++)if(anchorVisible[i]&&std::isfinite(anchors[i].x)&&std::isfinite(anchors[i].y)&&
  anchors[i].x>=0&&anchors[i].x<=1&&anchors[i].y>=0&&anchors[i].y<=1)
  include(int(anchors[i].x*(w-1)),int(anchors[i].y*(h-1)),24);
 if(b.left>=b.right||b.top>=b.bottom)return {w,h,0,0};
 // Round to 64px tiles to avoid reallocating the DIB on tiny camera moves.
 b.left=std::max(0,(std::max(0,b.left-2)/64)*64);
 b.top=std::max(0,(std::max(0,b.top-2)/64)*64);
 b.right=std::min(w,((b.right+2+63)/64)*64);
 b.bottom=std::min(h,((b.bottom+2+63)/64)*64);
 return b;
}
}
