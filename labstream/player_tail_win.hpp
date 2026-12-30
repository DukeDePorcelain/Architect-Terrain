#pragma once
#include "stream_probe.hpp"
#include <filesystem>
#include <fstream>
#include <algorithm>
struct PlayerTail {
 std::filesystem::path path; uint64_t offset=0,stamp=0; bool started=false,discard=true;
 std::string line; streamprobe::Player player{};
 void init(){wchar_t exe[32768]{};auto n=GetModuleFileNameW(nullptr,exe,32768);if(n&&n<32768)path=std::filesystem::path(exe).parent_path().parent_path().parent_path()/L"kcd.log";}
 void poll(uint64_t now){try{
 if(path.empty())return;std::error_code ec;auto size=std::filesystem::file_size(path,ec);if(ec){player={};return;}
 if(!started||size<offset){started=true;offset=size;line.clear();discard=true;player={};return;}
 if(size-offset>65536){offset=size-65536;line.clear();discard=true;player={};}
 std::ifstream f(path,std::ios::binary);if(!f)return;f.seekg(static_cast<std::streamoff>(offset));
 while(offset<size){char c;if(!f.get(c))break;++offset;if(c=='\n'){
 if(!discard&&line.find("ARCHT8 P ")!=std::string::npos){player=streamprobe::parse(line);stamp=now;}
 line.clear();discard=false;
 }else if(!discard){if(line.size()<4096)line+=c;else{line.clear();discard=true;}}}
 }catch(...){player={};}}
 streamprobe::Player fresh(uint64_t now)const{return now-stamp<=5000?player:streamprobe::Player{};}
};
