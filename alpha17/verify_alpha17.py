"""Offline byte and RVA verification against the exact supported game build."""
import hashlib, pathlib, re, struct, sys
p=pathlib.Path(sys.argv[1]); d=p.read_bytes()
sha=hashlib.sha256(d).hexdigest()
assert sha=="b5c529279c73950b5f53a30b5554f94ebe176a5a551823bfdfd6fd74425148a2",sha
pe=struct.unpack_from('<I',d,0x3c)[0]
assert d[pe:pe+4]==b'PE\0\0'
assert struct.unpack_from('<I',d,pe+8)[0]==0x699c44d3
assert struct.unpack_from('<I',d,pe+24+56)[0]==0x5b2b000
n=struct.unpack_from('<H',d,pe+6)[0]
off=pe+24+struct.unpack_from('<H',d,pe+20)[0]
sections=[struct.unpack_from('<8sIIII',d,off+i*40) for i in range(n)]
def read_rva(r,n):
    for name,vsize,va,rawsize,raw in sections:
        if va<=r and r+n<=va+rawsize:return d[raw+r-va:raw+r-va+n]
    raise ValueError(f'not file-backed: {r:x}')
s=pathlib.Path(__file__).with_name('flight_win.hpp').read_text()
matches=re.findall(r'\{(0x[0-9a-f]+),"([0-9a-f]+)"\}',s)
assert len(matches)>=16
for addr,h in matches:
    expected=bytes.fromhex(h)
    assert read_rva(int(addr,16),len(expected))==expected,addr
for addr,wanted in [(0x3dc1888+0x428,0x7f76a0),(0x3dc1888+0x430,0x5d7a40),
                    (0x3dc1888+0x2d8,0x5a1490),(0x4077eb8+13*8,0x862b78),
                    (0x4077eb8+14*8,0x38374f4),(0x4077eb8+37*8,0x860b28),
                    (0x4077eb8+38*8,0x860de0)]:
    assert struct.unpack('<Q',read_rva(addr,8))[0]==0x180000000+wanted,hex(addr)
def relative(r,opcode,target):
    assert read_rva(r,1)==bytes([opcode])
    assert r+5+struct.unpack('<i',read_rva(r+1,4))[0]==target
relative(0x669fd7,0xe8,0x7f6de0)
relative(0x7f74d4,0xe8,0x537e04)
relative(0x7f76a7,0xe9,0x4270e0)
relative(0x53905a,0xe9,0x5e9ae0)
assert read_rva(0x7f7512,6)==bytes.fromhex('ff9028040000')
assert read_rva(0x8627cc,3)==bytes.fromhex('ff5068')
assert read_rva(0x479e9c8,33).startswith(b'InputDebug: EnableEventPosting')
assert read_rva(0x407a2c0,26).startswith(b'InputDebug: ClearKeyState')
assert read_rva(0x407a278,31).startswith(b'InputDebug: ClearAnalogKeyState')
print(f'PASS SHA256 {sha}: {len(matches)} byte anchors, 7 vtable slots, 4 call/jump targets, 2 call encodings, 3 native input labels')
