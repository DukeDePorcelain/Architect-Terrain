#pragma once
#include "overlay_bounds.hpp"
#include "flight_core.hpp"
#include "menu.hpp"
#include <chrono>
#include <windows.h>
#include <cwchar>
#include <cstdio>
#include <cstring>
#include <string>
struct OverlayFrame {
 std::array<at::Screen,at::RingPoints> points{};
 std::array<bool,at::RingPoints> visible{};
 std::array<at::Screen,2> anchors{};std::array<bool,2> anchorVisible{};
 wchar_t title[240]{},context[240]{},label[240]{};
 COLORREF brushColor=RGB(100,255,100);
 bool hit=false,flying=false,palette=false,construction=false,cursor=false,hud=true;
 int page=0,selected=-1;bool catalog=false;
 std::array<std::wstring,6> surfaceLabels{};
 int selectedTool=0;double speed=0;flight::PanelPoint pointer{};
 wchar_t flightLine[240]{};
};
class Overlay {
 HWND window=nullptr;
 HMODULE module=nullptr;
 bool ownClass=false;
 static constexpr const wchar_t* className=L"ArchitectTerrain18Overlay";
 HDC surface=nullptr;
 HBITMAP bitmap=nullptr;
 HGDIOBJ original=nullptr;
 uint32_t* pixels=nullptr;
 int width=0,height=0;
 uint64_t nextLog=0,lastHash=0;bool displayed=false;
 static LRESULT CALLBACK wndproc(HWND h,UINT m,WPARAM w,LPARAM l){
  if(m==WM_NCHITTEST)return HTTRANSPARENT;
  if(m==WM_MOUSEACTIVATE)return MA_NOACTIVATE;
  if(m==WM_ERASEBKGND)return 1;
  return DefWindowProcW(h,m,w,l);
 }
 void release(){
  if(surface&&original)SelectObject(surface,original);
  if(surface)DeleteDC(surface);
  if(bitmap)DeleteObject(bitmap);
  surface=nullptr;bitmap=nullptr;original=nullptr;pixels=nullptr;width=height=0;
 }
 bool resize(int w,int h){
  if(w==width&&h==height&&pixels)return true;
  release();
  if(w<1||h<1||w>8192||h>8192||uint64_t(w)*h>33554432)return false;
  surface=CreateCompatibleDC(nullptr);if(!surface)return false;
  BITMAPINFO info{};info.bmiHeader.biSize=sizeof(BITMAPINFOHEADER);
  info.bmiHeader.biWidth=w;info.bmiHeader.biHeight=-h;
  info.bmiHeader.biPlanes=1;info.bmiHeader.biBitCount=32;info.bmiHeader.biCompression=BI_RGB;
  void* bits=nullptr;
  bitmap=CreateDIBSection(surface,&info,DIB_RGB_COLORS,&bits,nullptr,0);
  if(!bitmap||!bits){release();return false;}
  HGDIOBJ old=SelectObject(surface,bitmap);
  if(!old||old==HGDI_ERROR){release();return false;}
  original=old;pixels=static_cast<uint32_t*>(bits);width=w;height=h;return true;
 }
public:
 bool init(HMODULE mod){
   module=mod;
   WNDCLASSW c{};c.lpfnWndProc=wndproc;c.hInstance=mod;c.lpszClassName=className;
   if(RegisterClassW(&c))ownClass=true;
   else{
     if(GetLastError()!=ERROR_CLASS_ALREADY_EXISTS)return false;
     WNDCLASSW existing{};
     if(!GetClassInfoW(mod,className,&existing)||existing.lpfnWndProc!=wndproc||existing.hInstance!=mod)return false;
   }
   window=CreateWindowExW(WS_EX_LAYERED|WS_EX_TRANSPARENT|WS_EX_TOOLWINDOW|WS_EX_NOACTIVATE|WS_EX_TOPMOST,
      c.lpszClassName,L"Architect Terrain Brush",WS_POPUP,0,0,1,1,nullptr,nullptr,mod,nullptr);
   // Do not call SetLayeredWindowAttributes: it would disable UpdateLayeredWindow.
   return window!=nullptr;
 }
 bool target(RECT&client,HWND&targetWindow){
   targetWindow=nullptr;
   if(!window)return false;
   HWND g=GetForegroundWindow();DWORD pid=0;if(!g||g==window||IsIconic(g))return false;
   GetWindowThreadProcessId(g,&pid);if(pid!=GetCurrentProcessId())return false;
   // Only a visible, unowned top-level window; do not assume locale-specific title.
   if(!IsWindowVisible(g)||GetAncestor(g,GA_ROOT)!=g||GetWindow(g,GW_OWNER)||
      (GetWindowLongPtrW(g,GWL_EXSTYLE)&WS_EX_TOOLWINDOW))return false;
   if(!GetClientRect(g,&client)||client.right<320||client.bottom<200)return false;
   POINT p{0,0};if(!ClientToScreen(g,&p))return false;
   client.left=p.x;client.top=p.y;client.right+=p.x;client.bottom+=p.y;targetWindow=g;return true;
 }
 void show(HWND targetWindow,const RECT&r,const OverlayFrame&f,FILE*log){
   if(!window)return;
   RECT current{};HWND currentWindow=nullptr;
   // Recheck target after the read lock was released; never present stale geometry to another window.
   if(!target(current,currentWindow)||currentWindow!=targetWindow||
      current.left!=r.left||current.top!=r.top||current.right!=r.right||current.bottom!=r.bottom){hide();return;}
   const uint64_t now=GetTickCount64();const bool report=now>=nextLog;
   if(report)nextLog=now+60000;
   int w=int(r.right-r.left),h=int(r.bottom-r.top);
   uint64_t hash=14695981039346656037ull;
   auto mix=[&](uint64_t n){hash=(hash^n)*1099511628211ull;};
   for(auto n:{r.left,r.top,r.right,r.bottom})mix(uint64_t(n));
   mix(f.hud);mix(f.hit);mix(f.palette);mix(f.catalog);mix(f.cursor);mix(f.page);mix(f.selected);mix(f.brushColor);
   for(const auto*c=f.title;*c;++c)mix(*c);
   if(f.page==3)for(const auto&label:f.surfaceLabels){for(auto c:label)mix(c);mix(0);}
   if(f.cursor){mix(int(f.pointer.x*(w-1)));mix(int(f.pointer.y*(h-1)));}
   if(f.hit)for(unsigned i=0;i<at::RingPoints;++i){mix(f.visible[i]);if(f.visible[i]){mix(int(f.points[i].x*(w-1)));mix(int(f.points[i].y*(h-1)));}}
   for(unsigned i=0;i<2;++i){mix(f.anchorVisible[i]);if(f.anchorVisible[i]){mix(int(f.anchors[i].x*(w-1)));mix(int(f.anchors[i].y*(h-1)));}}
   if(displayed&&hash==lastHash&&!report)return;
   auto begin=std::chrono::steady_clock::now();
   auto bounds=at::overlay_bounds(w,h,f.hit,f.points,f.visible,f.anchors,f.anchorVisible,f.flightLine[0]?178:98,false,f.hud);
   if(f.hud&&f.palette&&!f.catalog){bounds.left=0;bounds.top=0;bounds.right=std::max(bounds.right,std::min(w,640));bounds.bottom=std::max(bounds.bottom,std::min(h,menu::bottom(h,f.page)+20));}
   if(f.cursor){int x=int(f.pointer.x*(w-1)),y=int(f.pointer.y*(h-1));bounds.left=std::min(bounds.left,std::max(0,x-3));bounds.top=std::min(bounds.top,std::max(0,y-3));bounds.right=std::max(bounds.right,std::min(w,x+15));bounds.bottom=std::max(bounds.bottom,std::min(h,y+17));}
   if(bounds.left>=bounds.right||bounds.top>=bounds.bottom){hide();return;}
   int bw=bounds.width(),bh=bounds.height();
   if(!resize(bw,bh)){if(report)fprintf(log,"OVERLAY surface=FAIL size=%dx%d error=%lu\n",bw,bh,(unsigned long)GetLastError());hide();return;}
   if(!SetViewportOrgEx(surface,-bounds.left,-bounds.top,nullptr)){hide();return;}
   // 32-bit top-down BGRA DIB, fully transparent except actual drawn pixels.
   const size_t count=size_t(bw)*bh;
   memset(pixels,0,count*sizeof(*pixels));
   RECT panel{16,16,std::min(w-16,616),f.palette&&!f.catalog?menu::bottom(h,f.page):54};
   const auto fill=[&](RECT r,COLORREF color){auto br=CreateSolidBrush(color);if(br){FillRect(surface,&r,br);DeleteObject(br);}};
   if(f.hud)fill(panel,RGB(23,30,34));
   SetBkMode(surface,TRANSPARENT);
   HGDIOBJ oldFont=SelectObject(surface,GetStockObject(DEFAULT_GUI_FONT));
   constexpr UINT flags=DT_SINGLELINE|DT_END_ELLIPSIS|DT_NOPREFIX|DT_VCENTER;
   RECT bar{27,17,panel.right-8,53};
   if(f.hud){SetTextColor(surface,RGB(235,240,229));DrawTextW(surface,f.title,-1,&bar,flags);}
   if(f.hud&&f.palette&&!f.catalog){
    const int left=24,right=panel.right-8,top=55,bottom=panel.bottom-7;
    const int hover=f.cursor?menu::screen_hit(f.pointer.x,f.pointer.y,w,h,f.page):-1;
    for(int i=0;i<menu::rows(f.page)*3;i++){
     int col=i%3,row=i/3;
     RECT tile{left+(right-left)*col/3,top+(bottom-top)*row/menu::rows(f.page),left+(right-left)*(col+1)/3-3,top+(bottom-top)*(row+1)/menu::rows(f.page)-3};
     const bool on=(f.page!=3&&i==(f.page==2?1:f.page))||i==f.selected;
     fill(tile,i==hover?RGB(76,99,102):on?RGB(35,91,77):RGB(39,49,54));
     SetTextColor(surface,i==8&&f.page==1?RGB(255,154,136):on?RGB(169,255,209):RGB(235,238,230));
     const wchar_t* caption=f.page==3&&i>=3&&i<=8?f.surfaceLabels[i-3].c_str():menu::label(f.page,i);
     DrawTextW(surface,caption,-1,&tile,flags|DT_CENTER);
    }
    }
   if(f.cursor){
    const int x=int(f.pointer.x*(w-1)),y=int(f.pointer.y*(h-1));
    POINT arrow[]={{x,y},{x+2,y+13},{x+5,y+9},{x+12,y+8}};
    auto brush=SelectObject(surface,GetStockObject(WHITE_BRUSH));Polygon(surface,arrow,4);SelectObject(surface,brush);
   }
   if(oldFont&&oldFont!=HGDI_ERROR)SelectObject(surface,oldFont);
   unsigned segments=0;
   HPEN pen=CreatePen(PS_SOLID,3,f.brushColor);
   if(pen){
    HGDIOBJ old=SelectObject(surface,pen);
    if(old&&old!=HGDI_ERROR){
     if(f.hit)for(unsigned i=0;i<at::RingPoints;i++){unsigned j=(i+1)%at::RingPoints;
      if(!f.visible[i]||!f.visible[j])continue;
      MoveToEx(surface,int(f.points[i].x*(w-1)),int(f.points[i].y*(h-1)),nullptr);
      if(LineTo(surface,int(f.points[j].x*(w-1)),int(f.points[j].y*(h-1))))++segments;
     }
     if(f.anchorVisible[0]&&f.anchorVisible[1]){
      MoveToEx(surface,int(f.anchors[0].x*(w-1)),int(f.anchors[0].y*(h-1)),nullptr);
      LineTo(surface,int(f.anchors[1].x*(w-1)),int(f.anchors[1].y*(h-1)));
     }
     SetTextColor(surface,f.brushColor);
     for(unsigned i=0;i<2;++i)if(f.anchorVisible[i]){
      int x=int(f.anchors[i].x*(w-1)),y=int(f.anchors[i].y*(h-1));
      MoveToEx(surface,x-6,y,nullptr);LineTo(surface,x+7,y);
      MoveToEx(surface,x,y-6,nullptr);LineTo(surface,x,y+7);
      TextOutW(surface,x+9,y-9,i?L"B":L"A",1);
     }
     SelectObject(surface,old);
    }
    DeleteObject(pen);
   }
   if(!GdiFlush()){if(report)fprintf(log,"OVERLAY GdiFlush=FAIL\n");hide();return;}
   size_t opaque=0;
   for(size_t i=0;i<count;++i){
    const uint32_t rgb=pixels[i]&0x00ffffffu;
    pixels[i]=rgb?rgb|0xff000000u:0u;
    opaque+=rgb!=0;
   }
   if(!SetViewportOrgEx(surface,0,0,nullptr)){hide();return;}
   POINT dest{r.left+bounds.left,r.top+bounds.top},src{0,0};SIZE size{bw,bh};BLENDFUNCTION blend{AC_SRC_OVER,0,255,AC_SRC_ALPHA};
   BOOL updated=UpdateLayeredWindow(window,nullptr,&dest,&size,surface,&src,0,&blend,ULW_ALPHA);
   DWORD updateError=updated?0:GetLastError();
   BOOL positioned=FALSE;DWORD positionError=0;
   if(updated){
    positioned=displayed?TRUE:SetWindowPos(window,HWND_TOPMOST,0,0,0,0,SWP_NOMOVE|SWP_NOSIZE|SWP_NOACTIVATE|SWP_SHOWWINDOW);
    if(!positioned)positionError=GetLastError();
   }
   if(report){
    double ms=std::chrono::duration<double,std::milli>(std::chrono::steady_clock::now()-begin).count();
    fprintf(log,"OVERLAY lane=%s update=%d error=%lu topmost=%d posError=%lu visible=%d hwnd=%p target=%d,%d %dx%d segments=%u opaque=%zu surface=%dx%d bytes=%zu render_ms=%.3f\n",f.hud?"hud":"world",int(updated),(unsigned long)updateError,int(positioned),(unsigned long)positionError,int(IsWindowVisible(window)),(void*)targetWindow,int(r.left),int(r.top),w,h,segments,opaque,bw,bh,count*4,ms);
   }
   if(!updated||!positioned)hide();else{displayed=true;lastHash=hash;}
 }
 void hide(){displayed=false;if(window&&IsWindowVisible(window))ShowWindow(window,SW_HIDE);}
 void pump(){MSG m{};while(PeekMessageW(&m,nullptr,0,0,PM_REMOVE)){TranslateMessage(&m);DispatchMessageW(&m);}}
 ~Overlay(){if(window)DestroyWindow(window);release();if(ownClass)UnregisterClassW(className,module);}
};
