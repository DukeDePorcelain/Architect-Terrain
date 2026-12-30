#pragma once
#include "height_core.hpp"
#include <windows.h>
#include <cwchar>
struct OverlayFrame {
 std::array<at::Screen,at::RingPoints> points{};
 std::array<bool,at::RingPoints> visible{};
 wchar_t label[240]{};
 bool hit=false;
};
class Overlay {
 HWND window=nullptr;
 OverlayFrame frame{};
 int lastX=0,lastY=0,lastW=0,lastH=0;
 static LRESULT CALLBACK wndproc(HWND h,UINT m,WPARAM w,LPARAM l){
  if(m==WM_NCCREATE){auto c=reinterpret_cast<CREATESTRUCTW*>(l);SetWindowLongPtrW(h,GWLP_USERDATA,reinterpret_cast<LONG_PTR>(c->lpCreateParams));}
  auto obj=reinterpret_cast<Overlay*>(GetWindowLongPtrW(h,GWLP_USERDATA));
  if(m==WM_NCHITTEST)return HTTRANSPARENT;
  if(m==WM_MOUSEACTIVATE)return MA_NOACTIVATE;
  if(m==WM_ERASEBKGND)return 1;
  if(m==WM_PAINT&&obj){obj->paint(h);return 0;}
  return DefWindowProcW(h,m,w,l);
 }
 void paint(HWND h){
   PAINTSTRUCT ps{};HDC dc=BeginPaint(h,&ps);RECT r{};GetClientRect(h,&r);
   int w=r.right,hgt=r.bottom;
   if(w>0&&hgt>0&&dc){
     HDC mem=CreateCompatibleDC(dc);HBITMAP bitmap=mem?CreateCompatibleBitmap(dc,w,hgt):nullptr;
     if(mem&&bitmap){
       HGDIOBJ old=SelectObject(mem,bitmap);FillRect(mem,&r,(HBRUSH)GetStockObject(BLACK_BRUSH));
       SetBkMode(mem,TRANSPARENT);SetTextColor(mem,RGB(100,255,170));
       HFONT font=(HFONT)GetStockObject(DEFAULT_GUI_FONT);HGDIOBJ oldFont=SelectObject(mem,font);
       TextOutW(mem,24,hgt>100?hgt-54:5,frame.label,int(wcslen(frame.label)));
       if(frame.hit){
        HPEN pen=CreatePen(PS_SOLID,2,RGB(80,255,140));
        if(pen){HGDIOBJ oldPen=SelectObject(mem,pen);
         for(unsigned i=0;i<at::RingPoints;i++){unsigned j=(i+1)%at::RingPoints;
          if(!frame.visible[i]||!frame.visible[j])continue;
          MoveToEx(mem,int(frame.points[i].x*w),int(frame.points[i].y*hgt),nullptr);
          LineTo(mem,int(frame.points[j].x*w),int(frame.points[j].y*hgt));
         }
         SelectObject(mem,oldPen);DeleteObject(pen);
        }
       }
       SelectObject(mem,oldFont);BitBlt(dc,0,0,w,hgt,mem,0,0,SRCCOPY);SelectObject(mem,old);
     }else FillRect(dc,&r,(HBRUSH)GetStockObject(BLACK_BRUSH));
     if(bitmap)DeleteObject(bitmap);
     if(mem)DeleteDC(mem);
   }
   EndPaint(h,&ps);
 }
public:
 bool init(HMODULE mod){
   WNDCLASSW c{};c.lpfnWndProc=wndproc;c.hInstance=mod;c.lpszClassName=L"ArchitectTerrain67Overlay";
   if(!RegisterClassW(&c))return false;
   window=CreateWindowExW(WS_EX_LAYERED|WS_EX_TRANSPARENT|WS_EX_TOOLWINDOW|WS_EX_NOACTIVATE,
      c.lpszClassName,L"Architect Terrain Preview",WS_POPUP,0,0,1,1,nullptr,nullptr,mod,this);
   if(!window)return false;
   if(!SetLayeredWindowAttributes(window,RGB(0,0,0),0,LWA_COLORKEY)){DestroyWindow(window);window=nullptr;return false;}
   return true;
 }
 bool target(RECT&client){
   if(!window)return false;
   HWND g=GetForegroundWindow();DWORD pid=0;if(!g||g==window||IsIconic(g))return false;
   GetWindowThreadProcessId(g,&pid);if(pid!=GetCurrentProcessId())return false;
   if(!GetClientRect(g,&client)||client.right<320||client.bottom<200)return false;
   POINT p{0,0};if(!ClientToScreen(g,&p))return false;
   client.left=p.x;client.top=p.y;client.right+=p.x;client.bottom+=p.y;return true;
 }
 void show(const RECT&r,const OverlayFrame&f){
   if(!window)return;
   frame=f;
   int w=r.right-r.left,h=r.bottom-r.top;
   if(lastX!=r.left||lastY!=r.top||lastW!=w||lastH!=h||!IsWindowVisible(window)){
      if(!SetWindowPos(window,HWND_TOPMOST,r.left,r.top,w,h,SWP_NOACTIVATE|SWP_SHOWWINDOW))return;
      lastX=r.left;lastY=r.top;lastW=w;lastH=h;
   }
   InvalidateRect(window,nullptr,FALSE);UpdateWindow(window);
 }
 void hide(){if(window&&IsWindowVisible(window))ShowWindow(window,SW_HIDE);}
 void pump(){MSG m{};while(PeekMessageW(&m,nullptr,0,0,PM_REMOVE)){TranslateMessage(&m);DispatchMessageW(&m);}}
 ~Overlay(){if(window)DestroyWindow(window);}
};
