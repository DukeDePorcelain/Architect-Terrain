#pragma once
#include "profile_core.hpp"
#include <filesystem>
#include <fstream>
#include <atomic>
#include <system_error>
#ifdef _WIN32
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#else
#include <fcntl.h>
#include <unistd.h>
#include <sys/file.h>
#include <cerrno>
#endif
namespace persistence {
namespace fs=std::filesystem;
enum class PathKind { Missing, File, Directory, Unsafe };
inline PathKind kind(const fs::path&p){
#ifdef _WIN32
 const DWORD a=GetFileAttributesW(p.c_str());
 if(a==INVALID_FILE_ATTRIBUTES){auto e=GetLastError();return e==ERROR_FILE_NOT_FOUND||e==ERROR_PATH_NOT_FOUND?PathKind::Missing:PathKind::Unsafe;}
 if(a&FILE_ATTRIBUTE_REPARSE_POINT)return PathKind::Unsafe;
 return a&FILE_ATTRIBUTE_DIRECTORY?PathKind::Directory:PathKind::File;
#else
 std::error_code e;auto status=fs::symlink_status(p,e);
 if(e&&e!=std::errc::no_such_file_or_directory)return PathKind::Unsafe;
 if(!fs::exists(status))return PathKind::Missing;
 if(fs::is_regular_file(status))return PathKind::File;
 if(fs::is_directory(status))return PathKind::Directory;
 return PathKind::Unsafe;
#endif
}
inline bool directory(const fs::path&p){
 auto k=kind(p);if(k==PathKind::Directory)return true;if(k!=PathKind::Missing)return false;
 std::error_code e;fs::create_directory(p,e);return !e&&kind(p)==PathKind::Directory;
}
inline bool read_bytes(const fs::path&p,Bytes&out,size_t cap=MaxBytes){
 if(kind(p)!=PathKind::File)return false;
 std::error_code ec;auto n=fs::file_size(p,ec);if(ec||n>cap)return false;
 std::ifstream f(p,std::ios::binary);if(!f)return false;
 Bytes b(static_cast<size_t>(n));if(n&&!f.read(reinterpret_cast<char*>(b.data()),std::streamsize(n)))return false;
 if(f.peek()!=std::char_traits<char>::eof()||f.bad())return false;
 out=std::move(b);return true;
}
inline unsigned long pid(){
#ifdef _WIN32
 return GetCurrentProcessId();
#else
 return static_cast<unsigned long>(getpid());
#endif
}
// Exact new file, flushed before publication. Old file is never truncated.
inline bool durable_new(const fs::path&p,const Bytes&data){
#ifdef _WIN32
 HANDLE h=CreateFileW(p.c_str(),GENERIC_WRITE,0,nullptr,CREATE_NEW,FILE_ATTRIBUTE_NORMAL,nullptr);
 if(h==INVALID_HANDLE_VALUE)return false;
 DWORD n=0;bool ok=WriteFile(h,data.data(),DWORD(data.size()),&n,nullptr)&&n==data.size()&&FlushFileBuffers(h);
 if(!CloseHandle(h))ok=false;return ok;
#else
 int h=::open(p.c_str(),O_WRONLY|O_CREAT|O_EXCL|O_NOFOLLOW,0600);if(h<0)return false;
 size_t done=0;bool ok=true;
 while(done<data.size()){
  auto n=::write(h,data.data()+done,data.size()-done);
  if(n<0&&errno==EINTR)continue;
  if(n<=0){ok=false;break;}done+=size_t(n);
 }
 if(ok&&::fsync(h)!=0)ok=false;
 if(::close(h)!=0)ok=false;return ok;
#endif
}
inline bool publish(const fs::path&path,const Bytes&data){
 static std::atomic<unsigned long> serial{0};
 const auto k=kind(path);if(k!=PathKind::Missing&&k!=PathKind::File)return false;
 fs::path temp=path;temp+=fs::path(".tmp."+std::to_string(pid())+"."+std::to_string(++serial));
 if(!durable_new(temp,data))return false;
 Bytes verify;if(!read_bytes(temp,verify)||verify!=data)return false;
#ifdef _WIN32
 return MoveFileExW(temp.c_str(),path.c_str(),MOVEFILE_REPLACE_EXISTING|MOVEFILE_WRITE_THROUGH)!=0;
#else
 std::error_code e;fs::rename(temp,path,e);if(e)return false;
 // Rename is already committed; flush the directory where supported.
 int dir=::open(path.parent_path().c_str(),O_RDONLY|O_DIRECTORY);
 if(dir>=0){::fsync(dir);::close(dir);}return true;
#endif
}
class Store {
 fs::path root,folder,primary,backup;
 Bytes committed;
 bool existed=false,opened=false,attempted=false;
 std::string ownedName;uint64_t lastGeneration=0;
#ifdef _WIN32
 HANDLE lock=INVALID_HANDLE_VALUE;
#else
 int lock=-1;
#endif
 bool acquire(const fs::path&p){
  auto k=kind(p);if(k!=PathKind::Missing&&k!=PathKind::File)return false;
#ifdef _WIN32
  lock=CreateFileW(p.c_str(),GENERIC_READ|GENERIC_WRITE,0,nullptr,OPEN_ALWAYS,FILE_ATTRIBUTE_NORMAL|FILE_FLAG_OPEN_REPARSE_POINT,nullptr);
  if(lock==INVALID_HANDLE_VALUE)return false;
  BY_HANDLE_FILE_INFORMATION info{};return GetFileInformationByHandle(lock,&info)&&!(info.dwFileAttributes&FILE_ATTRIBUTE_REPARSE_POINT);
#else
  lock=::open(p.c_str(),O_RDWR|O_CREAT|O_NOFOLLOW,0600);
  return lock>=0&&::flock(lock,LOCK_EX|LOCK_NB)==0;
#endif
 }
public:
 Store()=default;Store(const Store&)=delete;Store&operator=(const Store&)=delete;
 ~Store(){
#ifdef _WIN32
  if(lock!=INVALID_HANDLE_VALUE)CloseHandle(lock);
#else
  if(lock>=0)::close(lock);
#endif
 }
 const fs::path& path()const{return primary;}
 // No fallback on corruption: preserve primary and backup for explicit
 // recovery. A missing primary with a backup is NOT a fresh profile.
 bool open(const fs::path&base,const std::string&name,Profile&out){
  if(attempted||!valid_name(name))return false;
  attempted=true;root=base;folder=root/fs::path("p_"+name);primary=folder/"terrain.atp";backup=folder/"terrain.atp.bak";
  if(!directory(root)||!directory(folder)||!acquire(folder/"session.lock"))return false;
  const auto k=kind(primary);
  if(k==PathKind::Missing){
   if(kind(backup)!=PathKind::Missing||kind(folder/"terrain.atp.session.bak")!=PathKind::Missing)return false;
   Profile p;p.name=name;out=std::move(p);
  }else if(k==PathKind::File){
   if(!read_bytes(primary,committed)||!decode(committed,name,out)||out.generation==UINT64_MAX)return false;
   existed=true;
  }else return false;
  ownedName=name;lastGeneration=out.generation;opened=true;return true;
 }
 // One durable pre-editor checkpoint, independent of the rolling .bak.
 // Never create a phantom primary on an unused profile.
 bool checkpoint(const Profile&p){
  if(!opened||p.name!=ownedName||p.generation!=lastGeneration||kind(root)!=PathKind::Directory||kind(folder)!=PathKind::Directory)return false;
  if(!existed)return p.sectors.empty()&&kind(primary)==PathKind::Missing&&kind(backup)==PathKind::Missing;
  Bytes current;if(!read_bytes(primary,current)||current!=committed||encode(p)!=committed)return false;
  return publish(folder/"terrain.atp.session.bak",committed);
 }
 bool save(Profile&p){
  if(!opened||p.name!=ownedName||p.generation!=lastGeneration||kind(root)!=PathKind::Directory||kind(folder)!=PathKind::Directory||p.generation==UINT64_MAX)return false;
  // Detect an external edit even while our lock is held.
  if(existed){
   Bytes current;if(!read_bytes(primary,current)||current!=committed)return false;
  }else if(kind(primary)!=PathKind::Missing||kind(backup)!=PathKind::Missing)return false;
  ++p.generation;Bytes bytes;
  try{bytes=encode(p);}catch(...){--p.generation;throw;}
  --p.generation;
  if(bytes.empty())return false;
  // Backup the last fully validated commit FIRST. Failure leaves primary as-is.
  if(existed&&!publish(backup,committed))return false;
  if(!publish(primary,bytes))return false;
  committed=std::move(bytes);existed=true;++p.generation;lastGeneration=p.generation;return true;
 }
};
// Optional selector read at startup; only safe ASCII names, never a path.
// Missing selector explicitly means default.
inline bool select_profile(const fs::path&file,std::string&name){
 if(kind(file)==PathKind::Missing){name="default";return true;}
 Bytes data;if(!read_bytes(file,data,80))return false;
 std::string s(data.begin(),data.end());
 while(!s.empty()&&(s.back()=='\r'||s.back()=='\n'))s.pop_back();
 if(!valid_name(s))return false;name=std::move(s);return true;
}
}
