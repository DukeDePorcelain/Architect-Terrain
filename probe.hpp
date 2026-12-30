#pragma once
#include "decode.hpp"
static void probe(FILE* f,uintptr_t terrain,uintptr_t nodes,int width,int shift,int units,float unit){
 if(shift<1||shift>8||width>256||units!=width*(1<<shift)){fprintf(f,"STOP inconsistent grid\n");return;}
 uintptr_t types=0; unsigned names=0;
 if(get(terrain+200,types)&&types){
 for(unsigned id=0;id<127;++id){char name[128]={};if(!read(types+440ull*id,name,sizeof name))break;
 size_t n=0;while(n<sizeof name&&name[n])++n; if(!n||n==sizeof name)continue;
 bool valid=true;for(size_t j=0;j<n;++j)if((unsigned char)name[j]<32||(unsigned char)name[j]>126)valid=false;
 if(valid){fprintf(f,"SURFACE CANDIDATE id=%u name=%s\n",id,name);++names;}}
 }
 fprintf(f,"PALETTE candidate names=%u\n",names);
 unsigned good=0, rejected=0, empty=0, badHeader=0, badSize=0, badRead=0, badHeight=0, changed=0, blend=0, logged=0;
 unsigned lodCounts[9]={}; const int side=1<<shift;
 // Inspect every sector, but limit detailed output and accepted sample count.
 for(int sx=0;sx<width;++sx)for(int sy=0;sy<width;++sy){
 uintptr_t node=0,samples=0,table=0;float b=0,k=0;uint16_t size=0;uint8_t lod=255;
 const auto entry=nodes+8ull*(sy+width*sx);
 if(!get(entry,node)||!node){++empty;++rejected;continue;}
 if(!get(node+192,b)||!get(node+196,k)||!get(node+200,samples)||!get(node+208,size)||!get(node+210,lod)){++badHeader;++rejected;continue;}
 if(lod<=8)++lodCounts[lod];
 if(!samples||!valid_grid(side,size,lod)){
 if(badSize<16)fprintf(f,"REJECT GRID sector=%d,%d size=%u lod=%u samples=%p base=%g step=%g\n",sx,sy,unsigned(size),unsigned(lod),(void*)samples,b,k);
 ++badSize;++rejected;continue;}
 if(good>=192)continue;
 uint8_t ids[15]={};bool mapped=get(node+216,table)&&table&&read(table,ids,sizeof ids);
 if(mapped)for(auto id:ids)if(id>127)mapped=false;
 for(int d=0;d<3;++d){int x=(size-1)/2+d,y=(size-1)/2;uint32_t raw=0;Sample s{};
 if(x>=size)break;
 if(!get(samples+4ull*(y+size*x),raw)){++badRead;continue;}
 if(!decode_height(raw,b,k,s.height)){++badHeight;continue;}
 uintptr_t check=0,checkSamples=0;uint16_t checkSize=0;uint8_t checkLod=255;uint32_t checkRaw=0;float cb=0,ck=0;
 if(!get(entry,check)||check!=node||!get(node+200,checkSamples)||checkSamples!=samples||!get(node+208,checkSize)||checkSize!=size||!get(node+210,checkLod)||checkLod!=lod||!get(node+192,cb)||cb!=b||!get(node+196,ck)||ck!=k||!get(samples+4ull*(y+size*x),checkRaw)||checkRaw!=raw){++changed;continue;}
 bool weights=decode_sample(raw,b,k,s);if(weights)++blend;
 ++good;
 if(logged++<96){fprintf(f,"HEIGHT CANDIDATE sector=%d,%d lod=%u size=%u x=%.2f y=%.2f z=%.4f raw=%08X",sx,sy,unsigned(lod),unsigned(size),(sx*side+x*(1<<lod))*unit,(sy*side+y*(1<<lod))*unit,s.height,raw);
 if(weights){fprintf(f," slots=%u,%u,%u weights=%u,%u,%u",s.slot[0],s.slot[1],s.slot[2],s.weight[0],s.weight[1],s.weight[2]);if(mapped){fprintf(f," ids_candidate=");for(int j=0;j<3;++j)fprintf(f,"%s%d",j?",":"",s.slot[j]<15?ids[s.slot[j]]:-1);}}else fprintf(f," blend=REJECTED");fprintf(f,"\n");}
 }}
 for(unsigned i=0;i<9;++i)fprintf(f,"LOD %u sectors=%u\n",i,lodCounts[i]);
 fprintf(f,"REJECT COUNTS empty=%u header=%u size_or_lod=%u read=%u height=%u changed=%u\n",empty,badHeader,badSize,badRead,badHeight,changed);
 fprintf(f,"ALPHA3 SUMMARY heights=%u blend_candidates=%u rejected_sectors=%u names=%u | %s | no runtime ABI proof\n",good,blend,rejected,names,good&&names?"READ CANDIDATES FOUND":"INCOMPLETE");fflush(f);
}
