#include "reader_core.hpp"
#include <cstdio>
#include <vector>
#include <limits>
#define CHECK(v) do { if(!(v)){std::fprintf(stderr,"FAIL line %d: %s\n",__LINE__,#v);return 1;} }while(0)
static float expected(int x,int y){
 int fx=(std::min)(x/file_side,file_width-1),fy=(std::min)(y/file_side,file_width-1);
 return refs[fx*file_width+fy][((x-fx*file_side)/ref_spacing)*5+(y-fy*file_side)/ref_spacing]*file_quant;
}
static bool synthetic(int unit,int lod,int ox,int oy,bool corrupt,bool transpose=false){
 Layout l{};l.shift=6;l.unit=float(unit);l.inv=1.f/unit;l.sectorMetres=64*unit;
 Node n{};n.size=uint16_t((64>>lod)+1);n.lod=uint8_t(lod);n.samples=0x10000;n.base=0;n.step=.1f;
 // Apply a different base/quantization. Fill only the sparse reference intersections.
 std::vector<uint32_t> raw(size_t(n.size)*n.size);
 int stride=unit*(1<<lod),span=64*unit;
 for(int x=ox;x<=ox+span;x+=stride)for(int y=oy;y<=oy+span;y+=stride){
   if(x%16||y%16)continue;
   size_t i=0;if(!index_at(x,y,ox,oy,stride,n.size,i))return false;
   if(transpose)i=(i%n.size)*n.size+i/n.size;
   raw[i]=(uint32_t(std::lround(expected(x,y)/n.step))<<20)|0x23u;
 }
 if(corrupt)raw[0]+=100u<<20;
 return node_shape(n,l)&&compare_node(n,l,ox/span,oy/span,raw.data()).pass(n.step);
}
int main(){
 float h=0;Sample s{};
 CHECK(valid_grid(64,65,0)&&valid_grid(64,33,1)&&valid_grid(64,17,2));
 CHECK(!valid_grid(64,65,1)&&!valid_grid(64,1,7)&&!valid_grid(64,65,255));
 CHECK(decode_height((100u<<20)|0xff000,10,.5f,h)&&h==60);
 CHECK(!decode_sample((100u<<20)|0xff000,10,.5f,s));
 CHECK(decode_sample((100u<<20)|0x23021,10,.5f,s)&&s.height==60&&s.weight[0]==10);
 CHECK(!decode_height(0,0,-1,h)&&!decode_height(0,0,0,h)&&!decode_height(0,0,std::numeric_limits<float>::quiet_NaN(),h));
 CHECK(sizeof(refs)/sizeof(refs[0])==4096&&file_weight_nonzero==0);
 CHECK(synthetic(1,0,0,0,false));
 CHECK(synthetic(1,1,0,0,false));
 CHECK(synthetic(2,0,0,0,false));
 CHECK(synthetic(2,1,128,128,false));
 CHECK(synthetic(2,2,128,128,false));
 CHECK(!synthetic(2,1,128,128,true));
 CHECK(!synthetic(1,0,0,0,false,true));
 size_t i=0;CHECK(index_at(20,24,16,16,2,65,i)&&i==134);
 CHECK(!index_at(21,24,16,16,2,65,i)&&!index_at(146,24,16,16,2,65,i));
 CHECK(intersects(100,50,149,10)&&!intersects(100,50,150,10)&&intersects(100,50,90,11)&&!intersects(100,50,90,10));
 Quality q;for(int j=0;j<20;j++)q.add(10,10);CHECK(!q.pass(.05f));
 uint32_t v[12]={0x12300000,0x12600001,0x12000002,0x12200000,0x12100000,0x13000000,0x13500000,0x14500000,0x14700000,0x15000000,0x14900000,0x15200000};
 uint32_t p=1;for(int j=0;j<7;j++)p*=16777619u;
 uint32_t hash=code_hash(v);for(int j=0;j<4;j++){hash=(hash-(v[j]>>20)*p)*16777619u+(v[j+8]>>20);CHECK(hash==code_hash(v+j+1));}
 std::puts("PASS: decode, LOD, 2D stride, requantization, swapped-axis rejection, corruption, flat rejection, range exclusion, rolling fingerprint");
}
