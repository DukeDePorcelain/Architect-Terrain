"""Verify every new vegetation signature against a supplied WHGame.dll."""
import pathlib, re, struct, sys
d=pathlib.Path(sys.argv[1]).read_bytes()
pe=struct.unpack_from('<I',d,0x3c)[0]
assert d[pe:pe+4]==b'PE\0\0'
assert struct.unpack_from('<I',d,pe+8)[0]==0x699c44d3
assert struct.unpack_from('<I',d,pe+24+56)[0]==0x5b2b000
n=struct.unpack_from('<H',d,pe+6)[0]
off=pe+24+struct.unpack_from('<H',d,pe+20)[0]
sections=[struct.unpack_from('<8sIIII',d,off+i*40) for i in range(n)]
def read_rva(r,n):
    for name,vsize,va,rawsize,raw in sections:
        if va<=r and r+n<=va+rawsize:
            return d[raw+r-va:raw+r-va+n]
    raise ValueError(f'not file-backed: {r:x}')
s=pathlib.Path(__file__).with_name('proc_sync_win.hpp').read_text()
matches=re.findall(r'match\(b\+(0x[0-9a-f]+),"([0-9a-f]+)"\)',s)
assert len(matches)==13
for addr,h in matches:
    expected=bytes.fromhex(h)
    assert read_rva(int(addr,16),len(expected))==expected, addr
    print(addr, 'PASS')
print('PASS: all', len(matches), 'vegetation anchors')
