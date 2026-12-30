"""Offline-only signature and PE audit. Usage: python verify_whgame.py WHGame.dll."""
import hashlib
from pathlib import Path
import re
import struct
import sys
ROOT=Path(__file__).resolve().parent
EXPECTED="b5c529279c73950b5f53a30b5554f94ebe176a5a551823bfdfd6fd74425148a2"
def verify(b):
    def req(test,msg):
        if not test: raise ValueError(msg)
    def u16(p): return struct.unpack_from("<H",b,p)[0]
    def u32(p): return struct.unpack_from("<I",b,p)[0]
    def u64(p): return struct.unpack_from("<Q",b,p)[0]
    req(hashlib.sha256(b).hexdigest()==EXPECTED,"SHA256 mismatch (unsupported executable)")
    pe=u32(0x3c); opt=pe+24
    req(b[pe:pe+4]==b"PE\0\0" and u16(pe+4)==0x8664 and u16(opt)==0x20b,"not PE x64")
    req(u32(pe+8)==0x699c44d3 and u32(opt+56)==0x5b2b000,"PE version mismatch")
    image=u64(opt+24); sec=opt+u16(pe+20)
    sections=[]
    for s in range(sec,sec+40*u16(pe+6),40):
        sections.append((b[s:s+8].rstrip(b"\x00"),u32(s+12),u32(s+16),u32(s+20)))
    def off(r,n=1):
        for _,va,size,pos in sections:
            if va<=r and r+n<=va+size:return pos+r-va
        raise ValueError(f"unmapped RVA {r:x}")
    _,va,size,start=next(s for s in sections if s[0]==b".text")
    code=b[start:start+size]
    for name,rva,h in re.findall(r'\{"([^"]+)",0x([0-9a-f]+),0,"([0-9a-f]+)"\}',(ROOT/"plan_anchors.hpp").read_text()+(ROOT/"phase_anchors.hpp").read_text()+(ROOT/"frame_anchors.hpp").read_text()+(ROOT/"life_anchors.hpp").read_text()+(ROOT/"core_anchors.hpp").read_text()):
        r=int(rva,16); seq=bytes.fromhex(h)
        req(b[off(r,len(seq)):off(r,len(seq))+len(seq)]==seq and (len(seq)<12 or (code.count(seq)==1 and code.find(seq)+va==r)),"anchor "+name)
        print(f"PASS {name} RVA={r:08X} bytes match" + ("; unique" if len(seq)>=12 else "; exact RVA only"))
    for pc,dst in [(0xc7596a,0x740fa0),(0x741074,0x740fa0),(0x222d6dd,0x524008),(0x741096,0x3c8b2c),(0x74109d,0x129d5b4),(0x74005f,0x3555fe0),(0x3541458,0x740fa0),(0x9f30ed,0x486960),(0x486bb0,0x48771c),(0x9f296c,0x9f2b6c),(0x9f2b99,0x3d928c),(0x9f2baa,0x3d928c),(0x9f2cf9,0x42deb4),(0x4e661a,0x23c9b24),(0x8676ac,0x57f4fc),(0x509c97,0x509cd0),(0x4e6680,0x42f1cc),(0x4e6695,0x509b94),(0x509d8b,0x509ec8),(0x5215a2,0x523bec),(0x523ee1,0x521bb4)]:
        p=off(pc,5)
        req(b[p]==0xe8 and pc+5+struct.unpack_from("<i",b,p+1)[0]==dst,f"branch {pc:x}")
        print(f"PASS call {pc:08X} -> {dst:08X}")
    for pc,dst in [(0x23c9b37,0x9f2b6c),(0x9f2d15,0x42deb4)]:
        p=off(pc,5)
        req(b[p]==0xe9 and pc+5+struct.unpack_from("<i",b,p+1)[0]==dst,f"jump {pc:x}")
        print(f"PASS jump {pc:08X} -> {dst:08X}")
    for vt,slot,target,name in [(0x3a6c250,3,0x509eb0,b".?AVCTimer@@"),(0x4031b50,19,0xc75958,b".?AVCTerrain@@"),(0x3b023a0,4,0x524008,b".?AUCTerrainNode@@"),(0x4045dc8,10,0x6676c0,b".?AVCCryAction@@"),(0x3dfb0f8,165,0xa62e24,b".?AVCD3D9Renderer@@"),(0x3dc1888,5,0x667ac4,b".?AVCSystem@@"),(0x3a51de8,0,0x57f6b4,b".?AVCRenderMesh@@"),(0x3a51de8,1,0x793420,b".?AVCRenderMesh@@"),(0x3a51de8,2,0x793428,b".?AVCRenderMesh@@"),(0x3a51de8,36,0x521c00,b".?AVCRenderMesh@@"),(0x3dfb0f8,191,0x792ae4,b".?AVCD3D9Renderer@@")]:
        req(u64(off(vt+8*slot))==image+target,"vtable slot")
        col=u64(off(vt-8))-image
        req(u32(off(col))==1 and u32(off(col+20))==col,"COL mismatch")
        td=u32(off(col+12)); p=off(td+16,len(name)+1)
        req(b[p:p+len(name)+1]==name+b"\x00","RTTI mismatch")
        print(f"PASS RTTI {name.decode()} vtable {vt:08X} slot {slot} -> {target:08X}")
    for pc,disp,n,dst in [(0x7a6c68,2,6,0x492b9a8),(0x245cf18,2,6,0x492b9a8),
       (0xb8cbd7,3,7,0x54960d0),(0x23c9b24,3,7,0x54950a0),
       (0x4e660e,3,7,0x54950a0),(0x4e6649,3,7,0x5495108),(0x509dc9,3,7,0x40990b0),(0x509d90,3,7,0x492b880),(0x509ebd,4,8,0x4098ea0),(0x509bd1,3,7,0x491e0ec),(0x509bdd,3,7,0x491e0f4),(0x509be4,3,7,0x491e0f8),(0x509c04,2,6,0x491e0f0),(0x509ba8,3,7,0x5495100)]:
        req(pc+n+struct.unpack_from("<i",b,off(pc+disp,4))[0]==dst,f"RIP {pc:x}")
        print(f"PASS RIP {pc:08X} -> {dst:08X}")
    for slot in [0x4045dc8+80,0x3dfb0f8+165*8,0x3a51de8,0x3a51de8+16,0x3a51de8+0x120]:
        req(any(name==b".rdata" and va<=slot and slot+8<=va+size for name,va,size,_ in sections),"slot not rdata")
    req(struct.unpack_from("<f",b,off(0x40990b0,4))[0]==512.0,"unload distance")
    req(b[off(0x403f4f0,14):off(0x403f4f0,14)+14]==b"TerrainSector\0","terrain mesh label")
    print("PASS unload distance 512.0; TerrainSector creation label")
    # Resolve exact import thunk used by distance helper; no dependency on symbol guesses.
    req(b[off(0x1d939d3,6):off(0x1d939d3,6)+2]==b"\xff\x25","sqrt thunk")
    req(0x1d939d3+6+struct.unpack_from("<i",b,off(0x1d939d5,4))[0]==0x3a03968,"sqrt IAT")
    imp=off(u32(opt+120)); found=None
    while any(b[imp:imp+20]):
        orig,_,_,_,first=struct.unpack_from("<IIIII",b,imp)
        q=off(orig or first);j=0
        while u64(q+8*j):
            if first+8*j==0x3a03968:
                n=off(u64(q+8*j)+2);found=b[n:b.index(b"\x00",n)]
            j+=1
        imp+=20
    req(found==b"sqrtf","distance helper import")
    print("PASS point-AABB distance sqrtf import thunk")
    print("PASS exact-build static audit; NOT permission to invoke the engine")
if __name__=="__main__":
    try: verify(Path(sys.argv[1]).read_bytes())
    except (ValueError,IndexError,struct.error,OSError) as exc: sys.exit("FAIL: "+str(exc))
