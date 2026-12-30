"""Generate sparse diagnostic references locally; does not modify the PAK."""
import argparse, hashlib, re, struct, zipfile, math
from pathlib import Path
P=16777619
MASK=0xffffffff
def h(seq):
    v=0
    for q in seq: v=(v*P+q)&MASK
    return v
def main():
    ap=argparse.ArgumentParser()
    ap.add_argument("pak",type=Path);ap.add_argument("--out",type=Path,default=Path("reference.hpp"))
    args=ap.parse_args()
    with zipfile.ZipFile(args.pak) as z:
        info=z.getinfo("terrain/terrain.dat")
        z.fp.seek(info.header_offset)
        header=z.fp.read(30)
        n=struct.unpack_from("<H",header,26)[0]
        local=z.fp.read(n).decode("ascii")
        if local.replace("\\","/")!="terrain/terrain.dat": raise ValueError("unexpected local name")
        info.filename=info.orig_filename=local
        b=z.read(info)
    version,length,extent,unit,side,width=struct.unpack_from("<IIIfII",b)
    if (version,length,extent,unit,side,width)!=(0x0106001d,len(b),4096,1.,64,64): raise ValueError("unsupported header")
    a={};p=0;weights=0;bad=0;marker=struct.pack("<fI",.05,65)
    while (p:=b.find(marker,p))>=0:
        v,x,y,z,X,Y,Z,base,step,size,count=struct.unpack_from("<I8f2I",b,p-32)
        if v&0xffff!=8 or X-x!=64 or Y-y!=64 or x%64 or y%64 or not 0<=x<4096 or not 0<=y<4096: raise ValueError("invalid leaf")
        raw=struct.unpack_from("<4225I",b,p+12); p+=1
        key=(int(x),int(y))
        if key in a: raise ValueError("duplicate leaf")
        a[key]=(base,raw)
        weights+=sum(bool(q&0xff000) for q in raw)
        bad+=sum(((q>>12)&15)+((q>>16)&15)>15 for q in raw)
    if len(a)!=4096: raise ValueError("incomplete grid")
    def height(x,y,i,j):
        base,raw=a[x,y];return base+(raw[i*65+j]>>20)*.05
    errors=[]
    for x,y in a:
        if x<4032: errors.extend(abs(height(x,y,64,k)-height(x+64,y,0,k)) for k in range(0,65,8))
        if y<4032: errors.extend(abs(height(x,y,k,64)-height(x,y+64,k,0)) for k in range(0,65,8))
    if max(errors)>.051: raise ValueError("edge check failed")
    out=["#pragma once","#include <cstdint>","// Sparse diagnostic heights, 5x5 per leaf; signed 0.05 m units.",
         "inline constexpr int file_extent=4096, file_side=64, file_width=64, ref_spacing=16;",
         "inline constexpr float file_unit=1.f, file_quant=.05f;",
         f"inline constexpr unsigned long long file_weight_nonzero={weights}ull, file_weight_invalid={bad}ull;",
         "inline constexpr int16_t refs[4096][25]={"]
    for x in range(0,4096,64):
        for y in range(0,4096,64):
            q=[round(height(x,y,i,j)/.05) for i in range(0,65,16) for j in range(0,65,16)]
            if not all(-32768<=v<=32767 for v in q): raise ValueError("height overflow")
            out.append("{"+",".join(map(str,q))+"},")
    out += ["};","struct Finger { uint32_t first,second,third; uint16_t x,y; uint8_t stride; };",
            "inline constexpr Finger fingerprints[]={"]
    # Fingerprints are just hashes, not copied raw rows. Three separate rows.
    for x in range(0,4096,256):
        for y in range(0,4096,256):
            base,raw=a[x,y]
            for d in (1,2,4,8):
                rows=[[raw[i*d*65+j*d]>>20 for j in range(8)] for i in range(3)]
                if max(rows[0])-min(rows[0])<4:continue
                out.append("{%du,%du,%du,%d,%d,%d},"%(h(rows[0]),h(rows[1]),h(rows[2]),x,y,d))
    out.append("};")
    args.out.write_text("\n".join(out)+"\n",encoding="ascii")
    print("leaves",len(a),"samples",len(a)*4225,"nonzero weights",weights,"invalid weights",bad,"max edge delta",max(errors))
    print("terrain.dat SHA256",hashlib.sha256(b).hexdigest())
if __name__=="__main__":main()
