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
s=pathlib.Path(__file__).with_name('merged_sync_win.hpp').read_text()
matches=re.findall(r'match\(b\+(0x[0-9a-f]+),"([0-9a-f]+)"\)',s)
assert len(matches)==30, len(matches) # Rev4 also includes 7 mask anchors
for addr,h in matches:
    expected=bytes.fromhex(h)
    assert read_rva(int(addr,16),len(expected))==expected, addr
    print(addr, 'PASS')
for addr,wanted in [(0x4029630+16,0x76e678),(0x4029630+24,0x43ac18),(0x3dbd2c0+24,0x1ddb720)]:
    assert struct.unpack('<Q',read_rva(addr,8))[0]==0x180000000+wanted
for addr,wanted in [(0x409e458,.0625),(0x40993d4,65535.),(0x40993d8,16.)]:
    assert struct.unpack('<f',read_rva(addr,4))[0]==wanted
print('PASS: all', len(matches), 'merged + wait anchors, 3 vtable slots, 3 codec constants')
