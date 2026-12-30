#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <cstdio>
#include <cstdint>
#include <cmath>
#include <cstring>
#include <cwchar>
#include "anchors.hpp"
static HMODULE self;
static bool read(uintptr_t p,void* out,size_t n){SIZE_T got=0;return p && ReadProcessMemory(GetCurrentProcess(),reinterpret_cast<void*>(p),out,n,&got)&&got==n;}
template<class T> static bool get(uintptr_t p,T& v){return read(p,&v,sizeof v);}
static bool match(uintptr_t p,const char* hex){unsigned char b[128];size_t n=strlen(hex)/2;if(n>sizeof b||!read(p,b,n))return false;for(size_t i=0;i<n;++i){unsigned x=0;if(sscanf_s(hex+2*i,"%2x",&x)!=1||b[i]!=x)return false;}return true;}
#include "probe.hpp"
static DWORD WINAPI run(void*){
 wchar_t path[MAX_PATH]; if(!GetModuleFileNameW(self,path,MAX_PATH))return 0; auto slash=wcsrchr(path,L'\\');if(!slash)return 0;wcscpy_s(slash+1,MAX_PATH-(slash+1-path),L"ArchitectTerrain.log"); FILE* f=nullptr;if(_wfopen_s(&f,path,L"w"))return 0;
 fprintf(f,"ArchitectTerrain 1.6.2 Alpha 3 | READ ONLY | no hooks or engine calls\n");fflush(f);
 uintptr_t base=0;for(int i=0;i<120&&!base;++i){base=reinterpret_cast<uintptr_t>(GetModuleHandleW(L"WHGame.dll"));if(!base)Sleep(1000);}if(!base){fprintf(f,"FAIL module missing\n");fclose(f);return 0;}
 bool ok=true;for(auto& a:anchors){bool pass=match(base+a.rva,a.hex);fprintf(f,"ANCHOR %s RVA=%08X target=%08X %s\n",a.name,a.rva,a.target,pass?"PASS":"FAIL");ok&=pass;}if(!ok){fprintf(f,"STOP incompatible code\n");fclose(f);return 0;}
 float unit=0;bool u=get(base+anchors[1].target,unit)&&std::isfinite(unit)&&unit>0&&unit<=64;fprintf(f,"UNIT candidate=%g %s\n",unit,u?"PLAUSIBLE":"FAIL");fflush(f);if(!u){fclose(f);return 0;}
 for(int i=0;i<180;++i){uintptr_t terrain=0,map=0,grid=0,nodes=0,root=0;int width=0,shift=0,units=0;bool good=get(base+anchors[0].target,terrain)&&get(terrain+80,map)&&map&&get(map+16,grid)&&grid&&get(grid,nodes)&&nodes&&get(grid+8,width)&&get(map+40,root)&&root&&get(map+96,shift)&&get(map+224,units)&&width>0&&width<=4096&&shift>=0&&shift<=16&&units>0&&units<=1048576;
 if(good){uintptr_t t2=0,m2=0;good=get(base+anchors[0].target,t2)&&t2==terrain&&get(terrain+80,m2)&&m2==map;}
 if(good){fprintf(f,"LAYOUT CANDIDATE terrain=%p map=%p grid=%p nodes=%p root=%p width=%d shift=%d units=%d\n",(void*)terrain,(void*)map,(void*)grid,(void*)nodes,(void*)root,width,shift,units);probe(f,terrain,nodes,width,shift,units,unit);fprintf(f,"READ ONLY PROBE PASS (plausibility only; no ABI proof)\n");fclose(f);return 0;}
 if(i%10==0){fprintf(f,"WAIT terrain/map candidate not ready (%d s)\n",i);fflush(f);}Sleep(1000);}
 fprintf(f,"TIMEOUT no plausible layout\n");fclose(f);return 0;
}
BOOL WINAPI DllMain(HINSTANCE h,DWORD reason,LPVOID){if(reason==DLL_PROCESS_ATTACH){self=h;DisableThreadLibraryCalls(h);HANDLE t=CreateThread(nullptr,0,run,nullptr,0,nullptr);if(t)CloseHandle(t);}return TRUE;}
