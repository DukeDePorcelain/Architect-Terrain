"""Reproduce the *new* static evidence on the pinned DLL, without running it.
No renderer invocation, no memory writes, no generated textures."""
import hashlib, pathlib, struct, sys
if len(sys.argv)!=2: raise SystemExit("usage: verify_texture_paths.py WHGame.dll")
d=pathlib.Path(sys.argv[1]).read_bytes()
assert hashlib.sha256(d).hexdigest()=="b5c529279c73950b5f53a30b5554f94ebe176a5a551823bfdfd6fd74425148a2"
u16=lambda p:struct.unpack_from("<H",d,p)[0]
u32=lambda p:struct.unpack_from("<I",d,p)[0]
pe=u32(0x3c);n=u16(pe+6);opt=u16(pe+20)
sections=[]
for i in range(n):
    p=pe+24+opt+40*i
    name=d[p:p+8].rstrip(b"\0");_,va,sz,raw=struct.unpack_from("<IIII",d,p+8)
    sections.append((name,va,sz,raw))
def read(rva,n):
    for _,v,s,r in sections:
        if v<=rva and rva+n<=v+s:return d[r+rva-v:r+rva-v+n]
    raise ValueError(hex(rva))
def edge(a,b):
    v=read(a,5)
    assert v[0]==0xe8 and a+5+struct.unpack("<i",v[1:])[0]==b,(hex(a),hex(b))
def instruction(a,h):
    v=bytes.fromhex(h);assert read(a,len(v))==v,hex(a)
def rip(a,n,dest):
    v=read(a,n);assert a+n+struct.unpack("<i",v[-4:])[0]==dest,hex(a)
_,va,sz,raw=next(s for s in sections if s[0]==b".pdata")
entries={a:b for a,b,c in struct.iter_unpack("<III",d[raw:raw+sz-sz%12])}
for a,b in [(0x9f2b6c,0x9f2d1a),(0x741314,0x741912),(0x741980,0x741af3)]:
    assert entries[a]==b
for a,b in [(0x9f296c,0x9f2b6c),(0x9f2b99,0x3d928c),(0x9f2baa,0x3d928c),
            (0x9f2c51,0x5214b4),(0x52176c,0x52182c),(0x9f2cf9,0x42deb4),
            (0x741a73,0x7423e4)]+[(a,0x741980) for a in [0x7413eb,0x74140d,0x741471,0x7414ee]]:
    edge(a,b)
for a,h in [(0x9f2c39,"8b481085c97550"),(0x9f2c44,"8b481085c97545"),
    (0x9f2c6b,"49c785a000000000000000"),(0x5216c0,"0fb686b1010000"),
    (0x5216da,"488b87a8000000"),(0x521956,"ff90f8050000"),
    (0x5219c4,"ff90b8000000"),(0x74143c,"488bbaa8060000"),
    (0x741457,"ffd7"),(0x741466,"4c03456f"),(0x7414d9,"4c8b4308")]:
    instruction(a,h)
rip(0x5216cf,7,0x534ae80);rip(0x5218e6,7,0x403f4d8)
assert read(0x403f4d8,20).startswith(b"TerrainMaterialLayer")
for a,n,b in [(0x3d9299,6,0x3a02818),(0x3d92ae,6,0x3a02510),(0x42dec8,7,0x3a02508),
              (0x15c1724,7,0x40361d8),(0x15c16ed,7,0x4036230),(0x15c17e2,7,0x4036410)]:
    rip(a,n,b)
for a,s in [(0x40361d8,b"e_TerrainAutoGenerateBaseTextureTiling"),(0x4036230,b"e_TerrainAutoGenerateBaseTexture"),(0x4036410,b"e_TerrainEditPostponeTexturesUpdate")]:
    assert read(a,len(s))==s
print("PASS: new pinned DLL call edges, queue/lock guards, detail mesh creation and DDS stream upload, registered editor CVars. No live writes authorized.")
