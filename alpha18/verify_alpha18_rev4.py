"""Offline byte checks for the exact Lua numeric CVar transport in Rev4."""
exec(open(__file__.replace('verify_alpha18_rev4.py','verify_alpha17.py')).read().split("s=pathlib.Path(__file__)")[0])
anchors={
    0x41c666:"488b03488bcbff5020488d542448488bcff30f11442448e82a000000",
    0x39aa997:"488b07488bcff30f104c2448ff5040",
    0x39aa9cb:"488b07488bcf488b542448ff5048",
    0xb97dc0:"4883ec28488b01ff5010660f6ec00f5bc04883c428c3",
    0x2481d84:"488b01f30f2cd148ff6038",
    0xb97438:"40534883ec20448b4118488bc248635148488bd9",
}
for r,h in anchors.items():
    expected=bytes.fromhex(h)
    assert read_rva(r,len(expected))==expected,hex(r)
for i,r in [(4,0xb97dc0),(8,0x2481d84),(9,0xb97438)]:
    assert struct.unpack('<Q',read_rva(0x3a7e638+i*8,8))[0]==0x180000000+r
for i in [-500000,0,1,4095999,16000000]:
    assert struct.unpack('<f',struct.pack('<f',i))[0]==i
print("PASS: exact WHGame SHA256; Lua GetCVar float read, SetCVar number/string branches; 6 byte anchors, 3 integer CVar slots; exact float wire range")
