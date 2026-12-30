#pragma once
#include <windows.h>
#include <cstdio>
#include <cstring>
#include <limits>
#include "snapshot.hpp"
#include "anchors.hpp"
static bool read(uintptr_t p,void* out,size_t n){
 SIZE_T got=0;return p>=0x10000&&n&&p<=(std::numeric_limits<uintptr_t>::max)()-n&&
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
 nt.OptionalHeader.Magic!=IMAGE_NT_OPTIONAL_HDR64_MAGIC||nt.FileHeader.NumberOfSections>32||
 nt.FileHeader.SizeOfOptionalHeader!=sizeof(IMAGE_OPTIONAL_HEADER64)){fprintf(f,"PE header unsupported or unreadable\n");return false;}
 fprintf(f,"PE build timestamp=%08X expected=699C44D3 image=%08X expected=05B2B000\n",unsigned(nt.FileHeader.TimeDateStamp),unsigned(nt.OptionalHeader.SizeOfImage));
 if(nt.FileHeader.TimeDateStamp!=0x699c44d3||nt.OptionalHeader.SizeOfImage!=0x5b2b000)return false;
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
static constexpr uintptr_t RSystem=0x492b8c0, VSystem=0x3dc1888;
static bool system_read(uintptr_t base,uintptr_t&sys,int&state){
 uintptr_t vt=0,cameraFn=0,stateFn=0;
 return get(base+RSystem,sys)&&sys&&get(sys,vt)&&vt==base+VSystem&&
 get(vt+0x430,cameraFn)&&cameraFn==base+0x5d7a40&&get(vt+196*8,stateFn)&&stateFn==base+0x8672d0&&
 get(sys+0x2ae0,state)&&state>=0&&state<=13;
}
static bool layout_raw(uintptr_t base,Layout& l){
 return get(base+0x54950a0,l.terrain)&&l.terrain&&
 get(l.terrain+0x10,l.grid)&&l.grid&&get(l.grid,l.nodes)&&l.nodes&&
 get(l.grid+8,l.width)&&get(l.terrain+0x28,l.root)&&l.root&&
 get(l.terrain+0x60,l.shift)&&get(l.terrain+0xe0,l.units)&&
 get(base+0x491e100,l.unit)&&get(base+0x491e0e8,l.inv)&&
 get(base+0x491e0fc,l.sectorMetres)&&get(base+0x491e104,l.worldExtent);
}
struct Runtime {
 uintptr_t base=0;
 bool current(Layout&l){
   uintptr_t sys=0,sys2=0;int state=-1,state2=-1;
   bool ok=base&&(uintptr_t)GetModuleHandleW(L"WHGame.dll")==base&&system_read(base,sys,state)&&state==13&&
   layout_raw(base,l)&&at::geometry(l)&&system_read(base,sys2,state2)&&sys==sys2&&state2==13;
   if(ok)l.system=sys;
   return ok;
 }
 bool locate(const Layout& l,int x,int y,uintptr_t&p,Node&n){
   if(x<0||x>=64||y<0||y>=64)return false;
   return get(l.nodes+8ull*(64*x+y),p)&&p&&
     get(p+0xc0,n.base)&&get(p+0xc4,n.step)&&get(p+0xc8,n.samples)&&
     get(p+0xd0,n.size)&&get(p+0xd2,n.lod)&&get(p+0x8b,n.sectorShift);
 }
 bool copy(uintptr_t p,uint32_t*out,size_t count){return count==at::Words&&!(p&3)&&read(p,out,count*4);}
};
static bool camera_static_check(FILE*f,uintptr_t base){
 uintptr_t camera=0,state=0,running=0;char name[8]{};
 bool ok=match(base+0x393dd6,"488b0de37a5904488bfa488b01ff9030040000")&&rip(base,0x393dd6,3,7,0x492b8c0)&&
 match(base+0x5d7a40,"488d8188020000c3")&&match(base+0x8672d0,"8b81e02a0000c3")&&
 match(base+0x9b9d04,"4863c14883f80e730c488d0d2c426e03488b04c1c3")&&
 match(base+0x5393c8,"f30f59c1f30f114b54f30f59c2f30f1143500f28c7f30f59c1f30f108c2488000000f30f114b6cf30f59c2f30f59d1f30f114358")&&
 get(base+VSystem+0x430,camera)&&camera==base+0x5d7a40&&get(base+VSystem+196*8,state)&&state==base+0x8672d0&&
 get(base+0x409dfa8,running)&&running==base+0x40a1838&&read(running,name,8)&&!memcmp(name,"RUNNING",8);
 fprintf(f,"CAMERA / SYSTEM STATE static=%s (RUNNING=13)\n",ok?"PASS":"FAIL");return ok;
}
static bool verify_build(FILE*f,uintptr_t base){
 bool ok=pe_check(f,base);
 for(auto&a:anchors){bool pass=match(base+a.rva,a.hex);fprintf(f,"ANCHOR %s %s\n",a.name,pass?"PASS":"FAIL");ok&=pass;}
 for(auto&a:required_extra){bool pass=match(base+a.rva,a.hex);fprintf(f,"ANCHOR %s %s\n",a.name,pass?"PASS":"FAIL");ok&=pass;}
 bool ripok=rip(base,0x3493ca1,3,7,0x54950a0)&&rip(base,0x3493cb2,1,5,0x44538c)&&rip(base,0x354122c,5,9,0x491e100)&&rip(base,0x4453ae,4,8,0x491e0e8)&&rip(base,0x445459,1,5,0x4a231c)&&rip(base,0x21dd29a,2,6,0x491e0fc);
 return ok&&ripok&&camera_static_check(f,base);
}
