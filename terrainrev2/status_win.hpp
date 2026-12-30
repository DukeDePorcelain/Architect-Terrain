#pragma once
#include <windows.h>
#include <cwchar>
#include <mutex>
#include "unload_core.hpp"
// Worker owns all HWND/GDI operations. Callback only copies a POD under try_lock.
struct HudState {unload::Sample info{};uint64_t time=0;uint64_t count=0;int x=-1,y=-1;};
class StatusWindow{
 HWND win=nullptr;wchar_t lines[6][180]{}; HMODULE mod=nullptr;
 static LRESULT CALLBACK proc(HWND h,UINT m,WPARAM w,LPARAM l){
  if(m==WM_NCCREATE){auto* c=reinterpret_cast<CREATESTRUCTW*>(l);SetWindowLongPtrW(h,GWLP_USERDATA,reinterpret_cast<LONG_PTR>(c->lpCreateParams));}
  if(m==WM_NCHITTEST)return HTTRANSPARENT;
  if(m==WM_MOUSEACTIVATE)return MA_NOACTIVATE;
  if(m==WM_PAINT){
   PAINTSTRUCT ps{};auto dc=BeginPaint(h,&ps);
   auto* s=reinterpret_cast<StatusWindow*>(GetWindowLongPtrW(h,GWLP_USERDATA));
   RECT r{};GetClientRect(h,&r);FillRect(dc,&r,reinterpret_cast<HBRUSH>(GetStockObject(BLACK_BRUSH)));
   SetBkMode(dc,TRANSPARENT);SetTextColor(dc,RGB(180,255,190));SelectObject(dc,GetStockObject(DEFAULT_GUI_FONT));
   if(s)for(int i=0;i<6;++i)TextOutW(dc,8,7+i*19,s->lines[i],int(wcslen(s->lines[i])));
   EndPaint(h,&ps);return 0;
  }
  return DefWindowProcW(h,m,w,l);
 }
public:
 bool init(HMODULE h){
  WNDCLASSW c{};c.lpfnWndProc=proc;c.hInstance=h;c.lpszClassName=L"ArchitectTerrainRev2Status";
  if(!RegisterClassW(&c))return false;mod=h;
  win=CreateWindowExW(WS_EX_LAYERED|WS_EX_TRANSPARENT|WS_EX_TOOLWINDOW|WS_EX_NOACTIVATE,L"ArchitectTerrainRev2Status",L"",WS_POPUP,0,0,540,121,nullptr,nullptr,h,this);
  if(!win){UnregisterClassW(c.lpszClassName,h);mod=nullptr;return false;}
  if(!SetLayeredWindowAttributes(win,0,230,2)){DestroyWindow(win);win=nullptr;return false;}return true;
 }
 void update(const HudState& s,uint64_t elapsed,HWND game){
  if(!win||!game)return;
  auto& v=s.info;
  swprintf_s(lines[0],180,L"ARCHITECT TERRAIN 11 Rev2 | %llu/600 s | sector %d,%d",(unsigned long long)(elapsed/1000),s.x,s.y);
  if(s.time&&GetTickCount64()-s.time<=1500){
   swprintf_s(lines[1],180,L"Pass camera: %.1f %.1f %.1f | valid %d",v.pass[0],v.pass[1],v.pass[2],int(v.passValid));
   swprintf_s(lines[2],180,L"Box %.1f m x zoom %.3f = %.1f / 512 m",v.rawDist,v.zoom,v.scaled);
   swprintf_s(lines[3],180,L"Age %d s / >16 | scan L%u X%u Y%u | window %d",v.age,v.cursor.level,v.cursor.x,v.cursor.y,int(v.window));
   swprintf_s(lines[4],180,L"%hs | prior cursor advance %d | samples %llu",unload::label(v.why),int(v.priorAdvance),(unsigned long long)s.count);
  }else{
   swprintf_s(lines[1],180,L"Waiting for native render callback / stale sample");
   lines[2][0]=lines[3][0]=lines[4][0]=0;
  }
  swprintf_s(lines[5],180,L"READ ONLY TERRAIN | Ctrl+Alt+L stop | no rebuild");
  POINT p{12,12};if(ClientToScreen(game,&p)){SetWindowPos(win,HWND_TOPMOST,p.x,p.y,540,121,SWP_NOACTIVATE|SWP_SHOWWINDOW);InvalidateRect(win,nullptr,FALSE);}
  MSG msg{};while(PeekMessageW(&msg,win,0,0,PM_REMOVE)){TranslateMessage(&msg);DispatchMessageW(&msg);}
 }
 ~StatusWindow(){if(win)DestroyWindow(win);if(mod)UnregisterClassW(L"ArchitectTerrainRev2Status",mod);}
};
