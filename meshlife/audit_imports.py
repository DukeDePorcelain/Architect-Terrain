"""CI: inspect PE64 imported names; this is a guardrail, not proof of safety."""
import struct,sys
from pathlib import Path
b=Path(sys.argv[1]).read_bytes()
u16=lambda p:struct.unpack_from('<H',b,p)[0]
u32=lambda p:struct.unpack_from('<I',b,p)[0]
u64=lambda p:struct.unpack_from('<Q',b,p)[0]
pe=u32(0x3c);assert b[pe:pe+4]==b'PE\x00\x00'
opt=pe+24;assert u16(opt)==0x20b and u16(pe+4)==0x8664
section=opt+u16(pe+20)
sections=[(u32(i+12),u32(i+16),u32(i+20)) for i in range(section,section+40*u16(pe+6),40)]
def off(r):
    for va,n,p in sections:
        if va<=r<va+n:return p+r-va
    raise ValueError(f'not file-backed RVA {r:x}')
def name(r):
    p=off(r); return b[p:b.index(b'\x00',p)].decode('ascii')
assert u32(opt+108)>=14
assert u32(opt+112+13*8)==0, 'delay imports unreviewed'
p=off(u32(opt+120)); names=[]
while any(b[p:p+20]):
    orig,_,_,dll,first=struct.unpack_from('<IIIII',b,p)
    print(name(dll))
    q=off(orig or first)
    while (v:=u64(q)):
        assert not(v>>63),'ordinal import unreviewed'
        s=name(v+2); names.append(s);q+=8
    p+=20
forbidden={'writeprocessmemory','ntwritevirtualmemory','virtualprotectex',
'ntprotectvirtualmemory','createremotethread','createremotethreadex','setthreadcontext','suspendthread',
'debugactiveprocess','setwindowshookexa','setwindowshookexw'}
bad=forbidden.intersection(s.lower() for s in names)
assert not bad,bad
assert 'ReadProcessMemory' in names
print('PASS import guard (local VirtualProtect allowed for vtable slots only); runtime behavior still requires game testing')
