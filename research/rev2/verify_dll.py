"""Run only the offline test against the exact user-provided DLL. No DLL included."""
import hashlib, pathlib, struct, subprocess, sys
if len(sys.argv) not in (2,3):
    raise SystemExit('usage: verify_dll.py WHGame.dll [test_native_surface_rebuild]')
p=pathlib.Path(sys.argv[1]); d=p.read_bytes()
assert hashlib.sha256(d).hexdigest()=='b5c529279c73950b5f53a30b5554f94ebe176a5a551823bfdfd6fd74425148a2', 'Wrong build'
pe=struct.unpack_from('<I',d,0x3c)[0]; n=struct.unpack_from('<H',d,pe+6)[0]; opt=struct.unpack_from('<H',d,pe+20)[0]
sections=[]
for i in range(n):
    s=pe+24+opt+40*i
    name=d[s:s+8].rstrip(b'\0'); vs,va,rs,ra=struct.unpack_from('<IIII',d,s+8)
    sections.append((name,va,rs,ra))
def read(a,n):
    for _,v,s,r in sections:
        if v<=a and a+n<=v+s:return d[r+a-v:r+a-v+n]
    raise ValueError(hex(a))
def q(a):return struct.unpack('<Q',read(a,8))[0]
def u(a):return struct.unpack('<I',read(a,4))[0]
base=0x180000000
assert q(0x4031b48)==base+0x45e5180
assert u(0x45e5180)==1 and u(0x45e5180+12)==0x501b250 and u(0x45e5180+20)==0x45e5180
assert b'.?AVCTerrain@@' in read(0x501b250,48)
for i,r in [(14,0x3550758),(21,0x3556aa4),(22,0x3557724)]:assert q(0x4031b50+i*8)==base+r
for _,va,rs,ra in sections:
    if _==b'.pdata':
        entries={a:b for a,b,c in struct.iter_unpack('<III',d[ra:ra+rs-rs%12])}
        assert entries[0x3556aa4]==0x3557724 and entries[0x35582fc]==0x35588fc
for src,dst in [(0x3541458,0x740fa0),(0x740ff3,0x7410a4),(0xf6c8b6,0x486814),(0x34937d4,0x35582fc),(0x742fe0,0x20dfa50),(0x355864c,0xf6c760),(0x5e54da,0x48686c),(0x34937e0,0x962164)]:
    b=read(src,5);assert b[0]==0xe8 and src+5+struct.unpack('<i',b[1:])[0]==dst,(hex(src),hex(dst))
assert read(0x486814,1)==b'\x8a'
print('PASS: DLL hash, CTerrain RTTI/vtable, function ranges and call edges.',flush=True)
if len(sys.argv)==3:subprocess.run([str(pathlib.Path(sys.argv[2]).resolve()),str(p.resolve())],check=True)
