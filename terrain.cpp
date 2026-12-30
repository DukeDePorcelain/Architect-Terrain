#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <cstdio>
#include <cstdint>
#include <cmath>
#include <cstring>
#include <cwchar>
#include <limits>
#include <new>
#include "anchors.hpp"
static_assert(sizeof(void*)==8,"x64 only");
static HMODULE self;
static bool read(uintptr_t p,void* out,size_t n){
 SIZE_T got=0;return p&&n&&p<=(std::numeric_limits<uintptr_t>::max)()-n&&
 ReadProcessMemory(GetCurrentProcess(),reinterpret_cast<const void*>(p),out,n,&got)&&got==n;
}
template<class T> static bool get(uintptr_t p,T& v){return read(p,&v,sizeof v);}
static bool match(uintptr_t p,const char* hex){
 unsigned char b[128];size_t n=strlen(hex)/2;if(n>sizeof b||!read(p,b,n))return false;
 auto val=[](char c){return c>='0'&&c<='9'?c-'0':c-'a'+10;};
 for(size_t i=0;i<n;++i)if(b[i]!=unsigned(val(hex[2*i])*16+val(hex[2*i+1])))return false;
 return true;
}
static bool rip(uintptr_t b,uint32_t instruction,unsigned disp,unsigned len,uint32_t target){
 int32_t d=0;return get(b+instruction+disp,d)&&int64_t(instruction)+len+d==target;
}
static bool pe_check(FILE*f,uintptr_t b){
 IMAGE_DOS_HEADER dos{};IMAGE_NT_HEADERS64 nt{};
 if(!get(b,dos)||dos.e_magic!=IMAGE_DOS_SIGNATURE||dos.e_lfanew<64||dos.e_lfanew>4096||
 !get(b+dos.e_lfanew,nt)||nt.Signature!=IMAGE_NT_SIGNATURE||nt.FileHeader.Machine!=IMAGE_FILE_MACHINE_AMD64||
 nt.OptionalHeader.Magic!=IMAGE_NT_OPTIONAL_HDR64_MAGIC||nt.FileHeader.TimeDateStamp!=0x699c44d3||
 nt.OptionalHeader.SizeOfImage!=0x5b2b000||nt.FileHeader.NumberOfSections>32||
 nt.FileHeader.SizeOfOptionalHeader!=sizeof(IMAGE_OPTIONAL_HEADER64))return false;
 uintptr_t sections=b+dos.e_lfanew+sizeof(DWORD)+sizeof(IMAGE_FILE_HEADER)+nt.FileHeader.SizeOfOptionalHeader;
 unsigned found=0;constexpr uint32_t checks[]={0x491e0e8,0x491e0fc,0x491e100,0x491e104,0x54950a0};
 for(unsigned i=0;i<nt.FileHeader.NumberOfSections;i++){
   IMAGE_SECTION_HEADER s{};if(!get(sections+i*sizeof(s),s))return false;
   for(uint32_t r:checks)if(r>=s.VirtualAddress&&uint64_t(r)+8<=uint64_t(s.VirtualAddress)+s.Misc.VirtualSize){
     bool good=!memcmp(s.Name,".data",5)&&(s.Characteristics&IMAGE_SCN_MEM_WRITE);
     fprintf(f,"PE GLOBAL RVA=%08X section=%.8s writable=%d\n",r,(char*)s.Name,good);if(good)++found;
   }
 }
 return found==sizeof(checks)/sizeof(checks[0]);
}
#include "probe.hpp"
static DWORD WINAPI run(void*){
 // Keep the diagnostic worker's code mapped until process exit.
 HMODULE pin=nullptr; if(!GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS|GET_MODULE_HANDLE_EX_FLAG_PIN,reinterpret_cast<LPCWSTR>(self),&pin))return 0;
 wchar_t path[MAX_PATH];DWORD len=GetModuleFileNameW(self,path,MAX_PATH);if(!len||len>=MAX_PATH)return 0;
 auto slash=wcsrchr(path,L'\\');if(!slash)return 0;
 if(wcscpy_s(slash+1,MAX_PATH-(slash+1-path),L"ArchitectTerrain.log"))return 0;
 FILE*f=nullptr;if(_wfopen_s(&f,path,L"w")||!f)return 0;
 fprintf(f,"ArchitectTerrain 1.6.2 Alpha 4-5 Rev.2 | READ ONLY | NO ENGINE CALLS | NO HEIGHT API\n");
 fprintf(f,"REFERENCE file_extent=%d file_unit=%g leaves=4096 material_weight_nonzero=%llu invalid=%llu (weights UNVERIFIED)\n",file_extent,file_unit,file_weight_nonzero,file_weight_invalid);fflush(f);
 uintptr_t base=0;for(int i=0;i<120&&!base;++i){base=(uintptr_t)GetModuleHandleW(L"WHGame.dll");if(!base)Sleep(1000);}
 if(!base){fprintf(f,"STOP WHGame.dll missing\n");fclose(f);return 0;}
 bool ok=pe_check(f,base);
 for(auto& a:anchors){bool pass=match(base+a.rva,a.hex);fprintf(f,"ANCHOR %s RVA=%08X legacy_target=%08X %s\n",a.name,a.rva,a.target,pass?"PASS":"FAIL");ok&=pass;}
 for(auto& a:required_extra){bool pass=match(base+a.rva,a.hex);fprintf(f,"ANCHOR %s RVA=%08X %s\n",a.name,a.rva,pass?"PASS":"FAIL");ok&=pass;}
 bool ripok=rip(base,0x3493ca1,3,7,0x54950a0)&&rip(base,0x3493cb2,1,5,0x44538c)&&
 rip(base,0x354122c,5,9,0x491e100)&&rip(base,0x4453ae,4,8,0x491e0e8)&&
 rip(base,0x445459,1,5,0x4a231c)&&rip(base,0x21dd29a,2,6,0x491e0fc);
 fprintf(f,"RIP TARGETS %s | ABI inferred only, no calls\n",ripok?"PASS":"FAIL");
 if(!ok||!ripok){fprintf(f,"STOP incompatible PE or signatures\n");fclose(f);return 0;}
 void* storage=VirtualAlloc(nullptr,sizeof(Arena),MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE);
 Arena* a=storage?::new(storage) Arena:nullptr;
 MEMORY_BASIC_INFORMATION stack{};int marker=0;
 if(!a||!VirtualQuery(&marker,&stack,sizeof stack)){fprintf(f,"STOP scratch/stack identification failed\n");if(a)VirtualFree(a,0,MEM_RELEASE);fclose(f);return 0;}
 uintptr_t stackBase=(uintptr_t)stack.AllocationBase;init_index(a);
 Layout previous{};ScanState scan{};uint64_t nextProbe=0;unsigned evidence=0,probeCursor=0;bool hadMap=false;
 for(;;){
   if((uintptr_t)GetModuleHandleW(L"WHGame.dll")!=base){fprintf(f,"STOP module changed\n");break;}
   Layout l{};bool good=layout(base,l);
   if(!good){
     if(hadMap||GetTickCount64()>=nextProbe){fprintf(f,"WAIT layout not ready (no cached pointers or heights used)\n");fflush(f);nextProbe=GetTickCount64()+30000;}
     hadMap=false;previous={};scan={};evidence=0;probeCursor=0;Sleep(1000);continue;
   }
   if(!hadMap||!same(l,previous)){fprintf(f,"LAYOUT GENERATION CHANGED; reset scan and evidence\n");previous=l;scan={};evidence=0;probeCursor=0;nextProbe=0;hadMap=true;}
   if(GetTickCount64()>=nextProbe){evidence=probe(f,base,l,a,stackBase,probeCursor);nextProbe=GetTickCount64()+30000;}
   if(!evidence){Layout check{};if(layout(base,check)&&same(l,check))scan_slice(f,l,a,stackBase,scan);}
   Sleep(1000);
 }
 VirtualFree(a,0,MEM_RELEASE);fclose(f);return 0;
}
BOOL WINAPI DllMain(HINSTANCE h,DWORD reason,LPVOID){
 if(reason==DLL_PROCESS_ATTACH){self=h;DisableThreadLibraryCalls(h);HANDLE t=CreateThread(nullptr,0,run,nullptr,0,nullptr);if(t)CloseHandle(t);}
 return TRUE;
}
