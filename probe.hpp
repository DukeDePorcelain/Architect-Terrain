#pragma once
#include "reader_core.hpp"

constexpr size_t MaxSide=257, MaxSamples=MaxSide*MaxSide;
constexpr size_t Chunk=1024*1024, Overlap=2*MaxSide*4+32;
constexpr unsigned Buckets=65536, FingerCount=sizeof(fingerprints)/sizeof(fingerprints[0]);
struct Arena {
 uint32_t first[MaxSamples], second[MaxSamples];
 uint32_t scan[(Chunk+Overlap)/4];
 int head[Buckets], next[FingerCount];
 uintptr_t verifiedNode[65536], verifiedSamples[65536];
};
static bool layout(uintptr_t base,Layout& l){
 if(!get(base+0x54950a0,l.terrain)||!l.terrain||
    !get(l.terrain+0x10,l.grid)||!l.grid||!get(l.grid,l.nodes)||!l.nodes||
    !get(l.grid+8,l.width)||!get(l.terrain+0x28,l.root)||!l.root||
    !get(l.terrain+0x60,l.shift)||!get(l.terrain+0xe0,l.units)||
    !get(base+0x491e100,l.unit)||!get(base+0x491e0e8,l.inv)||
    !get(base+0x491e0fc,l.sectorMetres)||!get(base+0x491e104,l.worldExtent))return false;
 if(l.width<1||l.width>256||l.shift<1||l.shift>8||l.units!=l.width*(1<<l.shift)||
    !std::isfinite(l.unit)||!std::isfinite(l.inv)||l.unit<1||l.unit>8||
    l.unit!=std::floor(l.unit)||std::abs(l.unit*l.inv-1.f)>0.0001f||
    l.sectorMetres<1||l.sectorMetres>4096||l.worldExtent<1||l.worldExtent>1048576)return false;
 return true;
}
static bool node_header(uintptr_t p,Node& h){
 return get(p+0xc0,h.base)&&get(p+0xc4,h.step)&&get(p+0xc8,h.samples)&&
        get(p+0xd0,h.size)&&get(p+0xd2,h.lod)&&get(p+0x8b,h.sectorShift);
}
static bool same(const Node&a,const Node&b){
 return a.samples==b.samples&&a.base==b.base&&a.step==b.step&&a.size==b.size&&a.lod==b.lod&&a.sectorShift==b.sectorShift;
}
static bool own_range(Arena* a,uintptr_t stackBase,uintptr_t address,size_t n){
 if(intersects(address,n,reinterpret_cast<uintptr_t>(a),sizeof(Arena)))return true;
 MEMORY_BASIC_INFORMATION m{};
 return VirtualQuery(reinterpret_cast<void*>(address),&m,sizeof m)&&reinterpret_cast<uintptr_t>(m.AllocationBase)==stackBase;
}
static unsigned probe(FILE*f,uintptr_t mod,const Layout& l,Arena* a,uintptr_t stackBase,unsigned& cursor){
 unsigned valid=0,matched=0,empty=0,rejected=0,changed=0,readfail=0,logged=0; uint64_t weights=0,badweights=0;
 unsigned lods[9]={}; bool geometry=l.units*l.unit==float(l.worldExtent)&&l.worldExtent==file_extent;
 fprintf(f,"LAYOUT CANDIDATE terrain=%p grid=%p nodes=%p root=%p width=%d shift=%d units=%d runtime_unit=%g inverse=%g sector_m=%d world_m=%d file_m=%d geometry=%s\n",
 (void*)l.terrain,(void*)l.grid,(void*)l.nodes,(void*)l.root,l.width,l.shift,l.units,l.unit,l.inv,l.sectorMetres,l.worldExtent,file_extent,geometry?"CONSISTENT":"UNCONFIRMED");
 const unsigned sectors=unsigned(l.width*l.width);
 unsigned seen=0;uint64_t readbytes=0;const uint64_t deadline=GetTickCount64()+3000;
 if(cursor>=sectors)cursor=0;
 for(;seen<sectors&&readbytes<160ull*1024*1024&&GetTickCount64()<deadline;++seen){
   unsigned index=cursor;cursor=(cursor+1)%sectors;int x=int(index/unsigned(l.width)),y=int(index%unsigned(l.width));
   uintptr_t entry=l.nodes+8ull*(y+l.width*x),p=0,p2=0;
   if(!get(entry,p)){++readfail;continue;} if(!p){++empty;continue;}
   Node h{};if(!node_header(p,h)||!node_shape(h,l)){
      ++rejected;if(logged++<8){
        fprintf(f,"NODE REJECT %d,%d ptr=%p size=%u lod=%u sectorShift=%u samples=%p base=%g step=%g\n",x,y,(void*)p,unsigned(h.size),unsigned(h.lod),unsigned(h.sectorShift),(void*)h.samples,h.base,h.step);
        // Dump to own arena, not thread heap.
        if(read(p,a->first,256)){for(unsigned i=0;i<64;i++)fprintf(f," %02X:%08X",i*4,a->first[i]);fputc('\n',f);}
      }continue;
   }
   size_t count=size_t(h.size)*h.size,bytes=count*4;readbytes+=2*bytes;
   if((h.samples&3)||own_range(a,stackBase,h.samples,bytes)||!read(h.samples,a->first,bytes)||!read(h.samples,a->second,bytes)){++readfail;continue;}
   Node h2{};Layout l2{};
   if(!get(entry,p2)||p2!=p||!node_header(p,h2)||!same(h,h2)||!layout(mod,l2)||!same(l,l2)||memcmp(a->first,a->second,bytes)){++changed;continue;}
   ++valid;++lods[h.lod];
   for(size_t i=0;i<count;i++){uint32_t r=a->first[i];weights+=bool(r&0xff000);badweights+=((r>>12)&15)+((r>>16)&15)>15;}
   Quality q=compare_node(h,l,x,y,a->first);
   if(q.pass(h.step)){
      bool unique=true;for(unsigned i=0;i<matched;i++)if(a->verifiedNode[i]==p||a->verifiedSamples[i]==h.samples){unique=false;break;}
      if(unique){a->verifiedNode[matched]=p;a->verifiedSamples[matched]=h.samples;++matched;}
      if(matched<=32&&unique)fprintf(f,"REFERENCE MATCH sector=%d,%d node=%p samples=%p lod=%u n=%u max_error=%.4f rmse=%.4f candidate_only=1\n",x,y,(void*)p,(void*)h.samples,unsigned(h.lod),q.n,q.maxerr,std::sqrt(q.sumsq/q.n));
   }
 }
 Layout end{};bool stable=layout(mod,end)&&same(l,end);
 // Require independent reachable nodes and consistent geometry; there is still no atomic engine lock.
 bool evidence=stable&&geometry&&matched>=3;
 fprintf(f,"SUMMARY examined=%u/%u next_sector=%u valid=%u independent_matches=%u empty=%u rejected=%u readfail=%u changed=%u geometry=%d stable=%d active_evidence=%d material_nonzero=%llu material_invalid=%llu | NO HEIGHT API\n",seen,sectors,cursor,valid,matched,empty,rejected,readfail,changed,geometry,stable,evidence,(unsigned long long)weights,(unsigned long long)badweights);
 for(unsigned i=0;i<9;i++)if(lods[i])fprintf(f,"LOD %u sectors=%u\n",i,lods[i]);
 fflush(f);return evidence?matched:0;
}
struct ScanState {uintptr_t cursor=0;uint64_t total=0;unsigned hits=0,passes=0;};
static void init_index(Arena* a){
 std::fill_n(a->head,Buckets,-1);
 for(unsigned i=0;i<FingerCount;i++){unsigned b=fingerprints[i].first&(Buckets-1);a->next[i]=a->head[b];a->head[b]=int(i);}
}
static bool readable_private(const MEMORY_BASIC_INFORMATION& m){
 DWORD p=m.Protect&255;
 return m.State==MEM_COMMIT&&m.Type==MEM_PRIVATE&&!(m.Protect&PAGE_GUARD)&&
 (p==PAGE_READONLY||p==PAGE_READWRITE||p==PAGE_WRITECOPY||p==PAGE_EXECUTE_READ||p==PAGE_EXECUTE_READWRITE||p==PAGE_EXECUTE_WRITECOPY);
}
static void scan_slice(FILE*f, const Layout& l,Arena* a,uintptr_t stackBase,ScanState& s){
 SYSTEM_INFO si{};GetSystemInfo(&si);
 uintptr_t lo=(uintptr_t)si.lpMinimumApplicationAddress,hi=(uintptr_t)si.lpMaximumApplicationAddress;
 if(!s.cursor)s.cursor=lo;
 const uint64_t deadline=GetTickCount64()+1000, budget=64ull*Chunk;
 uint64_t bytesRead=0, successBytes=0;unsigned logged=0, failedReads=0;uint32_t power=1;for(int i=0;i<7;i++)power*=16777619u;
 while(s.cursor<hi&&bytesRead<budget&&GetTickCount64()<deadline){
   MEMORY_BASIC_INFORMATION m{};if(!VirtualQuery((void*)s.cursor,&m,sizeof m)){s.cursor=hi;break;}
   uintptr_t start=(uintptr_t)m.BaseAddress,end=start+m.RegionSize;if(end<=s.cursor){s.cursor=hi;break;}
   if(!readable_private(m)||(uintptr_t)m.AllocationBase==stackBase||
      intersects(start,m.RegionSize,(uintptr_t)a,sizeof(Arena))){s.cursor=end;continue;}
   uintptr_t p=s.cursor;size_t n=(std::min)(size_t(Chunk),size_t(end-p));
   size_t bytes=(std::min)(n+Overlap,size_t(end-p));
   s.cursor+=n;bytesRead+=bytes;s.total+=bytes;
   if(!read(p,a->scan,bytes)){++failedReads;continue;}
   successBytes+=bytes;
   auto buf=a->scan;size_t words=bytes/4, stop=(std::min)(n/4,words>=8?words-7:0);
   if(!stop)continue;
   uint32_t h=code_hash(buf);
   for(size_t i=0;i<stop;i++){
     for(int k=a->head[h&(Buckets-1)];k>=0;k=a->next[k]){
       const Finger& r=fingerprints[k];if(r.first!=h)continue;
       for(unsigned lod=0;lod<=8;lod++){
         unsigned side=(1u<<l.shift)>>lod,sz=side+1;
         if(side<7||unsigned(l.unit)*(1u<<lod)!=r.stride||i+2ull*sz+8>words)continue;
         if(code_hash(buf+i+sz)!=r.second||code_hash(buf+i+2ull*sz)!=r.third)continue;
         if(!read(p+4*i,a->first,(2ull*sz+8)*4)||code_hash(a->first)!=r.first||code_hash(a->first+sz)!=r.second||code_hash(a->first+2ull*sz)!=r.third)continue;
         if(logged<12)fprintf(f,"MEMORY FINGERPRINT file_origin=%u,%u stride=%u size=%u address=%p (COPY OR LIVE UNKNOWN)\n",unsigned(r.x),unsigned(r.y),unsigned(r.stride),sz,(void*)(p+4*i));
         if(logged<12)++logged;
         if(s.hits<0xffffffffu)++s.hits;
       }
     }
     if(i+1<stop)h=(h-(buf[i]>>20)*power)*16777619u+(buf[i+8]>>20);
   }
 }
 if(s.cursor>=hi){++s.passes;fprintf(f,"SCAN PASS FINISHED passes=%u cumulative_bytes=%llu hits=%u\n",s.passes,(unsigned long long)s.total,s.hits);s.cursor=lo;}
 fprintf(f,"SCAN PROGRESS cursor=%p attempted=%llu successful=%llu failed_reads=%u cumulative=%llu hits=%u passes=%u own_arena_excluded=1 own_stack_excluded=1\n",(void*)s.cursor,(unsigned long long)bytesRead,(unsigned long long)successBytes,failedReads,(unsigned long long)s.total,s.hits,s.passes);fflush(f);
}
