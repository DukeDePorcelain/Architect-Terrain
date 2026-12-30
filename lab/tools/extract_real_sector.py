"""Optional local fixture from user-owned terrain.dat, no game file modification."""
import argparse, struct
from pathlib import Path
p=argparse.ArgumentParser()
p.add_argument('terrain_dat',type=Path)
p.add_argument('fixture',type=Path)
a=p.parse_args()
if a.fixture.resolve()==a.terrain_dat.resolve() or a.fixture.exists():
    raise SystemExit('Choose a new fixture path')
b=a.terrain_dat.read_bytes()
header=struct.unpack_from('<IIIfII',b)
if header!=(0x0106001d,len(b),4096,1.,64,64):raise SystemExit('Unsupported terrain.dat')
pos=0; marker=struct.pack('<fI',.05,65)
while (pos:=b.find(marker,pos))>=0:
    v,x,y,z,X,Y,Z,base,step,size,count=struct.unpack_from('<I8f2I',b,pos-32)
    if (x,y)==(1984,1856) and size==65 and (X-x,Y-y)==(64,64) and v&0xffff==8:
        raw=b[pos+12:pos+12+4225*4]
        if len(raw)!=4225*4:raise SystemExit('Truncated leaf')
        a.fixture.write_bytes(struct.pack('<ff',base,step)+raw)
        print('Fixture sector 31,29, 4225 samples')
        break
    pos+=1
else:raise SystemExit('Sector missing')
