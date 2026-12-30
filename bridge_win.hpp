#pragma once
#include "bridge_protocol.hpp"
#include <windows.h>
#include <filesystem>
#include <fstream>
#include <chrono>
#include <cstdio>
#include <sstream>
#include <locale>
#include <iomanip>
#include <cmath>
#include <algorithm>
namespace atbridge {
class Bridge {
 std::filesystem::path gameLog,fallbackLog,sessionFile,responseFile;
 uint64_t session=0,lastSeq=0,nextPoll=0,offset=0;
 bool started=false,discard=false,sessionOk=false,logged=false;
 std::string line;
 static bool replaceFile(const std::filesystem::path&p,const std::string&data){
  auto tmp=p;tmp+=L".tmp";
  {std::ofstream f(tmp,std::ios::binary|std::ios::trunc);if(!f)return false;f.write(data.data(),static_cast<std::streamsize>(data.size()));f.close();if(!f)return false;}
  return MoveFileExW(tmp.c_str(),p.c_str(),MOVEFILE_REPLACE_EXISTING|MOVEFILE_WRITE_THROUGH)!=0;
 }
 void process(const Message&m,FILE*log){
  if(m.kind=='Q'&&(!sessionOk||m.session!=session||m.seq<=lastSeq))return;
  if(m.kind=='Q')lastSeq=m.seq;
  std::array<double,LuaMax> z{};
  auto begin=std::chrono::steady_clock::now();
  uint32_t st=m.trosky?AT_GetHeights(m.points.data(),m.count,z.data()):AT_UNSUPPORTED;
  double ms=std::chrono::duration<double,std::milli>(std::chrono::steady_clock::now()-begin).count();
  if(m.kind=='P'){
   fprintf(log,"PLAYER Z map=%s x=%.3f y=%.3f player_z=%.3f status=%u",m.trosky?"trosecko":"other",m.points[0].x,m.points[0].y,m.playerZ,st);
   if(st==AT_OK)fprintf(log," ground_z=%.4f delta=%.4f",z[0],m.playerZ-z[0]);
   fprintf(log," ms=%.3f\n",ms);return;
  }
  std::ostringstream o;o.imbue(std::locale::classic());
  o<<"AT8R "<<session<<' '<<m.seq<<' '<<st<<' '<<(st==AT_OK?m.count:0);
  if(st==AT_OK)for(unsigned i=0;i<m.count;++i)o<<' '<<std::llround(z[i]*1000.);
  o<<"\n";
  bool ok=replaceFile(responseFile,o.str());
  fprintf(log,"LUA BATCH seq=%llu count=%u status=%u reply=%d ms=%.3f\n",(unsigned long long)m.seq,m.count,st,ok,ms);
 }
public:
 void init(FILE*log){
  try{
   wchar_t exe[32768]{};auto n=GetModuleFileNameW(nullptr,exe,32768);
   if(!n||n>=32768)return;
   auto root=std::filesystem::path(exe).parent_path().parent_path().parent_path();
   gameLog=root/L"kcd.log";auto cwd=std::filesystem::current_path();fallbackLog=cwd/L"kcd.log";
   sessionFile=cwd/L"ArchitectTerrainBridge.session.txt";responseFile=cwd/L"ArchitectTerrainBridge.response.txt";
   // Fits the exact-integer range of Lua's double; Luas compare the decimal string.
   session=(GetTickCount64()%1000000000ull)*100000ull+GetCurrentProcessId()%100000ull+1;
   sessionOk=replaceFile(sessionFile,std::to_string(session)+"\n");
   fprintf(log,"LUA BRIDGE log_tail=1 session_file=%d api=%u\n",sessionOk,AT_GetApiVersion());
  }catch(...){fprintf(log,"LUA BRIDGE init failed (native API still available)\n");}
 }
 void poll(FILE*log){
  uint64_t now=GetTickCount64();if(now<nextPoll||gameLog.empty())return;nextPoll=now+350;
  try{
   std::error_code ec;auto size=std::filesystem::file_size(gameLog,ec);
   if(ec&&!started&&fallbackLog!=gameLog){ec.clear();size=std::filesystem::file_size(fallbackLog,ec);if(!ec)gameLog=fallbackLog;}
   if(ec)return;
   if(!started||size<offset){offset=size;started=true;line.clear();discard=false;return;}
   if(size==offset)return;
   constexpr uint64_t budget=65536;
   if(size-offset>budget){offset=size-budget;line.clear();discard=true;}
   std::ifstream f(gameLog,std::ios::binary);if(!f)return;f.seekg(static_cast<std::streamoff>(offset));if(!f)return;
   char buf[8192];unsigned processed=0;uint64_t left=size-offset;
   // During a burst retain latest telemetry and at most one outstanding Lua query.
   Message player{},query{};bool havePlayer=false,haveQuery=false;
   while(left&&processed<budget){
    auto want=static_cast<std::streamsize>(std::min<uint64_t>(left,sizeof buf));f.read(buf,want);auto got=f.gcount();if(got<=0)break;
    offset+=got;left-=got;processed+=static_cast<unsigned>(got);
    for(std::streamsize i=0;i<got;++i){char c=buf[i];
      if(c=='\n'){
       if(!discard){Message m{};if(parse(line,m)){if(m.kind=='P'){player=m;havePlayer=true;}else if(m.session==session&&m.seq>lastSeq&&(!haveQuery||m.seq>query.seq)){query=m;haveQuery=true;}}}
       line.clear();discard=false;
      }else if(!discard){if(line.size()>=4096){line.clear();discard=true;}else line.push_back(c);}
    }
   }
   if(!logged){fprintf(log,"LUA BRIDGE tail active\n");logged=true;}
   if(havePlayer)process(player,log);
   if(haveQuery)process(query,log);
  }catch(...){fprintf(log,"LUA BRIDGE poll failed\n");}
 }
};
}
