#pragma once
#include <windows.h>
#include <algorithm>
#include <cstdint>
#include <cwchar>
#include <cstring>
// Separate non-activating 2-line panel; does not intercept game input.
inline bool game_window(RECT& r){
 HWND g=GetForegroundWindow();DWORD pid=0;
 if(!g||IsIconic(g)||!IsWindowVisible(g)||GetAncestor(g,GA_ROOT)!=g||
    GetWindow(g,GW_OWNER)||(GetWindowLongPtrW(g,GWL_EXSTYLE)&WS_EX_TOOLWINDOW))return false;
 GetWindowThreadProcessId(g,&pid);if(pid!=GetCurrentProcessId())return false;
 if(!GetClientRect(g,&r)||r.right<640||r.bottom<240)return false;
 POINT p{0,0};if(!ClientToScreen(g,&p))return false;
 r.left=p.x;r.top=p.y;r.right+=p.x;r.bottom+=p.y;return true;
}
class Hud {
 static constexpr int W=600,H=66;
 static constexpr const wchar_t* Class=L"ArchitectTerrainLab9HUD";
 HWND w=nullptr;HMODULE mod=nullptr;HDC dc=nullptr;HBITMAP bmp=nullptr;HGDIOBJ old=nullptr;
 uint32_t* pixels=nullptr;bool registered=false,shown=false;
 wchar_t last[256]{};POINT lastPos{};
 static LRESULT CALLBACK proc(HWND h,UINT m,WPARAM a,LPARAM b){
  if(m==WM_NCHITTEST)return HTTRANSPARENT;
  if(m==WM_MOUSEACTIVATE)return MA_NOACTIVATE;
  return DefWindowProcW(h,m,a,b);
 }
public:
 bool init(HMODULE self){
  mod=self;WNDCLASSW c{};c.lpfnWndProc=proc;c.hInstance=self;c.lpszClassName=Class;
  if(!RegisterClassW(&c))return false;
  registered=true;
  w=CreateWindowExW(WS_EX_LAYERED|WS_EX_TRANSPARENT|WS_EX_TOOLWINDOW|WS_EX_NOACTIVATE|WS_EX_TOPMOST,
     Class,L"Terrain Lab",WS_POPUP,0,0,W,H,nullptr,nullptr,self,nullptr);
  if(!w)return false;
  dc=CreateCompatibleDC(nullptr);if(!dc)return false;
  BITMAPINFO bi{};bi.bmiHeader.biSize=sizeof(BITMAPINFOHEADER);bi.bmiHeader.biWidth=W;
  bi.bmiHeader.biHeight=-H;bi.bmiHeader.biPlanes=1;bi.bmiHeader.biBitCount=32;bi.bmiHeader.biCompression=BI_RGB;
  void* bits=nullptr;bmp=CreateDIBSection(dc,&bi,DIB_RGB_COLORS,&bits,nullptr,0);
  if(!bmp||!bits)return false;
  old=SelectObject(dc,bmp);if(!old||old==HGDI_ERROR){old=nullptr;return false;}
  pixels=static_cast<uint32_t*>(bits);return true;
 }
 bool show(const RECT&r,const wchar_t* line){
  if(!pixels)return false;
  POINT dest{r.left+16,r.bottom-H-36};
  if(shown&&IsWindowVisible(w)&&dest.x==lastPos.x&&dest.y==lastPos.y&&!wcscmp(last,line))return true;
  std::fill_n(pixels,W*H,0xff172220u);
  SetBkMode(dc,TRANSPARENT);SetTextColor(dc,RGB(255,215,132));
  HGDIOBJ font=SelectObject(dc,GetStockObject(DEFAULT_GUI_FONT));
  const wchar_t* title=L"TERRAIN LAB ALPHA 9 | 5 x 5 m | +0.50 m | EXPERIMENT";
  TextOutW(dc,12,10,title,int(wcslen(title)));TextOutW(dc,12,34,line,int(wcslen(line)));
  if(font&&font!=HGDI_ERROR)SelectObject(dc,font);
  if(!GdiFlush())return false;
  for(int i=0;i<W*H;++i)pixels[i]|=0xff000000u;
  POINT src{0,0};SIZE size{W,H};BLENDFUNCTION blend{AC_SRC_OVER,0,255,AC_SRC_ALPHA};
  if(!UpdateLayeredWindow(w,nullptr,&dest,&size,dc,&src,0,&blend,ULW_ALPHA)||
     !SetWindowPos(w,HWND_TOPMOST,0,0,0,0,SWP_NOMOVE|SWP_NOSIZE|SWP_NOACTIVATE|SWP_SHOWWINDOW)){hide();return false;}
  shown=true;lastPos=dest;wcscpy_s(last,256,line);return true;
 }
 void hide(){if(w&&shown)ShowWindow(w,SW_HIDE);shown=false;}
 void pump(){MSG m{};while(PeekMessageW(&m,nullptr,0,0,PM_REMOVE)){TranslateMessage(&m);DispatchMessageW(&m);}}
 ~Hud(){if(w)DestroyWindow(w);if(dc&&old)SelectObject(dc,old);if(dc)DeleteDC(dc);if(bmp)DeleteObject(bmp);if(registered)UnregisterClassW(Class,mod);}
};
