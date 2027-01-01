"""Exact supported DLL; no calls to the game."""
exec(open(__file__.replace('verify_alpha18_rev2.py','verify_alpha17.py')).read().split("s=pathlib.Path(__file__)")[0])
source=pathlib.Path(__file__).with_name("merged_sync_win.hpp").read_text().split("static bool mask_anchors(")[1].split("static bool eligible_group")[0]
anchors=re.findall(r'match\(b\+(0x[0-9a-f]+),"([0-9a-f]+)"\)',source)
assert len(anchors)==7
for addr,h in anchors:assert read_rva(int(addr,16),len(bytes.fromhex(h)))==bytes.fromhex(h),addr
assert struct.unpack('<Q',read_rva(0x3a2e888+41*8,8))[0]==0x180000000+0x1a81a30
assert struct.unpack('<Q',read_rva(0x3a2e888+69*8,8))[0]==0x180000000+0x4aa9a4
assert struct.unpack('<f',read_rva(0x40993e4,4))[0]==1/64
for vt,target in [(0x4029630+16,0x76e678),(0x4029630+24,0x43ac18)]:
 assert struct.unpack('<Q',read_rva(vt,8))[0]==0x180000000+target
assert 0x76ef48+0x4d26190==0x54950d8
print("PASS: exact WHGame SHA256; 7 asset-table/scale/physics anchors, statobj path slot, 1/64 scale, 2 stream slots")
