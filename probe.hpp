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
 unsigned good=0, rejected=0;const int side=1<<shift;
 // Bounded regular grid, not player coordinates. Read only resident full-detail sectors.
 for(int sx=0;sx<width;sx+=(width+7)/8)for(int sy=0;sy<width;sy+=(width+7)/8){
 uintptr_t node=0,samples=0,table=0;float b=0,k=0;uint16_t size=0;uint8_t lod=255;
 if(!get(nodes+8ull*(sy+width*sx),node)||!node||!get(node+192,b)||!get(node+196,k)||!get(node+200,samples)||!samples||!get(node+208,size)||!get(node+210,lod)||lod||size!=side+1){++rejected;continue;}
 uint8_t ids[15]={};bool mapped=get(node+216,table)&&table&&read(table,ids,sizeof ids);
 if(mapped)for(auto id:ids)if(id>127)mapped=false;
 for(int d=0;d<3;++d){int x=side/2+d,y=side/2;uint32_t raw=0;Sample s{};
 if(x>=side||!get(samples+4ull*(y+size*x),raw)||!decode_sample(raw,b,k,s)){++rejected;continue;}
 uintptr_t check=0,checkSamples=0;if(!get(nodes+8ull*(sy+width*sx),check)||check!=node||!get(node+200,checkSamples)||checkSamples!=samples){++rejected;continue;}
 fprintf(f,"SAMPLE CANDIDATE x=%.2f y=%.2f z=%.4f raw=%08X slots=%u,%u,%u weights=%u,%u,%u",(sx*side+x)*unit,(sy*side+y)*unit,s.height,raw,s.slot[0],s.slot[1],s.slot[2],s.weight[0],s.weight[1],s.weight[2]);
 if(mapped){fprintf(f," ids=");for(int j=0;j<3;++j)fprintf(f,"%s%d",j?",":"",s.slot[j]<15?ids[s.slot[j]]:-1);}else fprintf(f," ids=UNVERIFIED");fprintf(f,"\n");++good;
 }}
 fprintf(f,"ALPHA2 SUMMARY samples=%u rejected=%u names=%u | %s | layout candidates only; no ABI proof\n",good,rejected,names,good&&names?"READ CANDIDATES FOUND":"INCOMPLETE");fflush(f);
}
