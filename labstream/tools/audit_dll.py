"""Read-only static check against the supplied WHGame.dll. No engine execution."""
import argparse, hashlib, re, struct
from pathlib import Path
p=argparse.ArgumentParser();p.add_argument("dll",type=Path);args=p.parse_args()
b=args.dll.read_bytes()
def u16(o):return struct.unpack_from("<H",b,o)[0]
def u32(o):return struct.unpack_from("<I",b,o)[0]
pe=u32(60)
assert b[:2]==b"MZ" and b[pe:pe+4]==b"PE\0\0" and u16(pe+4)==0x8664
assert u32(pe+8)==0x699c44d3 and u32(pe+24+56)==0x5b2b000
sections=[]
for i in range(u16(pe+6)):
 o=pe+24+u16(pe+20)+40*i
 name=b[o:o+8].rstrip(b"\0").decode();vs,va,rs,ro=struct.unpack_from("<4I",b,o+8)
 sections.append((name,va,vs,ro,rs,u32(o+36)))
def section(r):return next(s for s in sections if s[1]<=r<s[1]+s[2])
def offset(r):
 name,va,vs,ro,rs,flags=section(r)
 if r-va>=rs:raise ValueError("uninitialized data")
 return ro+r-va
for name,r,_,h in re.findall(r'\{"(\w+)",0x([\da-f]+),0x([\da-f]+),"([\da-f]+)"',Path(__file__).resolve().parents[1].joinpath("anchors.hpp").read_text()):
 r=int(r,16);raw=bytes.fromhex(h);o=offset(r)
 assert b[o:o+len(raw)]==raw and b.count(raw)==1 and section(r)[0]==".text",name
 print("PASS unique anchor",name,hex(r))
for r,d,n,t in [(0x3493ca1,3,7,0x54950a0),(0x3493cb2,1,5,0x44538c),(0x354122c,5,9,0x491e100),(0x4453ae,4,8,0x491e0e8),(0x445459,1,5,0x4a231c),(0x21dd29a,2,6,0x491e0fc)]:
 assert r+n+struct.unpack_from("<i",b,offset(r)+d)[0]==t
 print("PASS RIP",hex(r),"->",hex(t))
for r,fmt in [(0x491e0e8,"f"),(0x491e0fc,"I"),(0x491e100,"f"),(0x491e104,"I"),(0x54950a0,None)]:
 s=section(r);assert s[0]==".data" and s[-1]&0x80000000
 print("PASS .data",hex(r),"file initializer",struct.unpack_from("<"+fmt,b,offset(r))[0] if fmt else "not runtime pointer")
print("SHA256",hashlib.sha256(b).hexdigest())
# Alpha 6-7: independently check the extra native camera/read-only state path.
src=Path(__file__).resolve().parents[1].joinpath("runtime_win.hpp").read_text()
for r,h in re.findall(r'match\(base\+0x([0-9a-f]+),"([0-9a-f]+)"\)',src):
    r=int(r,16);raw=bytes.fromhex(h);o=offset(r)
    assert b[o:o+len(raw)]==raw and b.count(raw)==1 and section(r)[0]==".text",hex(r)
    print("PASS unique camera/state anchor",hex(r))
assert 0x393dd6+7+struct.unpack_from("<i",b,offset(0x393dd6)+3)[0]==0x492b8c0
assert section(0x492b8c0)[0]==".data"
def ptr(r):return struct.unpack_from("<Q",b,offset(r))[0]-0x180000000
assert ptr(0x3dc1888+0x430)==0x5d7a40
assert ptr(0x3dc1888+196*8)==0x8672d0
assert ptr(0x409dfa8)==0x40a1838 and b[offset(0x40a1838):offset(0x40a1838)+8]==b"RUNNING\0"
print("PASS camera slot, state slot, RUNNING enum 13, near-frustum fields")
