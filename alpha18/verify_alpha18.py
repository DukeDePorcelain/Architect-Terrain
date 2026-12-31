"""Static verification, requires user's exact WHGame.dll. Never invokes game."""
exec(open(__file__.replace('verify_alpha18.py','verify_alpha17.py')).read().split("s=pathlib.Path(__file__)")[0])
source=pathlib.Path(__file__).with_name("construction_win.hpp").read_text()
anchors=re.findall(r'\{(0x[0-9a-f]+),"([0-9a-f]+)"\}',source)
assert len(anchors)==7
for address,h in anchors:assert read_rva(int(address,16),len(bytes.fromhex(h)))==bytes.fromhex(h),address
for vt,slot,target in [(0x3dc1888,79,0x9ae640),(0x3dce830,3,0xb9baa4),(0x3dce830,23,0x9df788),(0x3a7e638,2,0x1a723b0),(0x3a7e638,3,0x1a73610),
 (0x407e520,4,0x852ae0),(0x4075fc8,14,0x4b51f8),(0x4071c08,79,0x8ab58c),(0x3a56d40,29,0x6025b0),(0x3a56e40,8,0x851e64),(0x407e860,14,0x982de0),(0x407e860,9,0x8514e4)]:
 assert struct.unpack('<Q',read_rva(vt+slot*8,8))[0]==0x180000000+target,hex(vt)
print("PASS: DLL hash, 7 console byte anchors, 5 console slots, 7 prior CGF slots (not invoked)")
