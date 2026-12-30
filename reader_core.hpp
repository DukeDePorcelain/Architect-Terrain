#pragma once
#include "decode.hpp"
#include "reference.hpp"
struct Layout {uintptr_t terrain=0,grid=0,nodes=0,root=0,system=0;int width=0,shift=0,units=0,sectorMetres=0,worldExtent=0;float unit=0,inv=0;};
inline bool same(const Layout&a,const Layout&b){
 return a.terrain==b.terrain&&a.grid==b.grid&&a.nodes==b.nodes&&a.root==b.root&&a.system==b.system&&a.width==b.width&&a.shift==b.shift&&a.units==b.units&&a.sectorMetres==b.sectorMetres&&a.worldExtent==b.worldExtent&&a.unit==b.unit&&a.inv==b.inv;
}
struct Node {uintptr_t samples=0;float base=0,step=0;uint16_t size=0;uint8_t lod=0,sectorShift=0;};
inline bool node_shape(const Node& h,const Layout& l){
 if(!h.samples||!valid_grid(1<<l.shift,h.size,h.lod)||h.sectorShift>8||
    !std::isfinite(h.base)||!std::isfinite(h.step)||h.step<=0||h.step>100||std::abs(h.base)>10000)return false;
 // Nonzero LOD branch uses (sectorMetres << sectorShift) * inverse unit.
 if(h.lod&&std::abs(float(l.sectorMetres*(1<<h.sectorShift))*l.inv-float(1<<l.shift))>.01f)return false;
 return true;
}
inline Quality compare_node(const Node& h,const Layout& l,int x,int y,const uint32_t* raw){
 Quality q;const int span=(1<<l.shift)*int(l.unit),stride=int(l.unit)*(1<<h.lod);
 const int ox=x*span,oy=y*span;
 for(int wx=((ox+ref_spacing-1)/ref_spacing)*ref_spacing;wx<=ox+span&&wx<=file_extent;wx+=ref_spacing)
 for(int wy=((oy+ref_spacing-1)/ref_spacing)*ref_spacing;wy<=oy+span&&wy<=file_extent;wy+=ref_spacing){
   size_t idx=0;if(!index_at(wx,wy,ox,oy,stride,h.size,idx))continue;
   int fx=(std::min)(wx/file_side,file_width-1),fy=(std::min)(wy/file_side,file_width-1);
   int i=(wx-fx*file_side)/ref_spacing,j=(wy-fy*file_side)/ref_spacing;
   float z=0;if(!decode_height(raw[idx],h.base,h.step,z)){q.n=0;return q;}
   q.add(z,refs[fx*file_width+fy][i*5+j]*file_quant);
 }
 return q;
}
