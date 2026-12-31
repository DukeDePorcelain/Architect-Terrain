"""Conservative PE import checks; VirtualProtect is required for six vtable slots.
Does not prove absence of writes; source audit is also needed."""
import struct,sys
from pathlib import Path
b=Path(sys.argv[1]).read_bytes()
u=lambda p:struct.unpack_from('<I',b,p)[0]
q=lambda p:struct.unpack_from('<Q',b,p)[0]
pe=u(60);opt=pe+24
assert b[:2]==b'MZ' and b[pe:pe+4]==b'PE\0\0'
assert struct.unpack_from('<H',b,pe+4)[0]==0x8664
assert struct.unpack_from('<H',b,opt)[0]==0x20b
sec=opt+struct.unpack_from('<H',b,pe+20)[0]
sections=[struct.unpack_from('<IIII',b,sec+i*40+8) for i in range(struct.unpack_from('<H',b,pe+6)[0])]
def off(r):
 for vs,va,size,raw in sections:
    if va<=r<va+size:return raw+r-va
 raise ValueError(f'not mapped {r:x}')
def string(p):
 return b[p:b.index(b'\0',p)].decode('ascii').lower()
p=off(u(opt+120)); names=set(); modules=set()
for _ in range(128):
 ilt,t1,t2,name,iat=struct.unpack_from('<IIIII',b,p);p+=20
 if not any((ilt,t1,t2,name,iat)):break
 module=string(off(name));modules.add(module)
 t=off(ilt or iat)
 for _ in range(16384):
    v=q(t);t+=8
    if not v:break
    assert not v>>63,'ordinal import unreviewed'
    names.add(string(off(v)+2))
 else:raise ValueError('thunk cap')
else:raise ValueError('descriptor cap')
bad=names&{'writeprocessmemory','ntwritevirtualmemory','createremotethread','setthreadcontext','debugactiveprocess','debugbreakprocess','suspendthread','resumeThread'.lower()}
assert not bad,bad
assert 'virtualprotect' in names and 'readprocessmemory' in names, 'expected callback protection/read imports missing'
assert not any(x.startswith(('wininet','winhttp','ws2_32','urlmon')) for x in modules)
print('IMPORT PASS; VirtualProtect expected; no debugger or WriteProcessMemory imports')
