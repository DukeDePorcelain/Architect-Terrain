import numpy as np,sys,bisect,struct
from pathlib import Path
d=Path('inputs/WHGame(7).dll').read_bytes()
t=d[0x400:0x400+0x3a00c1a]; x=np.frombuffer(t,np.uint8); b=np.ndarray((len(t)-4,),'<i4',buffer=t,offset=1,strides=(1,))
e=np.flatnonzero(x[:-4]==0xe8); dest=e+0x1005+b[e]
p=np.frombuffer(d[0x506b000:0x506b000+0x356e14],'<u4').reshape(-1,3)
starts=p[:,0]
def fn(r):
 i=np.searchsorted(starts,r,side="right")-1
 a,z,u=p[i];return f'{a:x}-{z:x}'
for arg in sys.argv[1:]:
 if arg.startswith('@'):
  s=arg[1:].encode(); off=d.find(s); r=off-0x3a01200+0x3a02000
  print(arg,hex(off),hex(r))
  e2=np.flatnonzero((x[:-5]==0x8d)&((x[1:-4]&0xc7)==5)); b2=np.ndarray((len(t)-6,),'<i4',buffer=t,offset=2,strides=(1,))
  e2=e2[e2<len(b2)]
  for o in e2[e2+0x1006+b2[e2]==r]:print(hex(o+0x1000),fn(o+0x1000))
 else:
  r=int(arg,16); print(arg,fn(r))
  for o in e[dest==r]: print(hex(o+0x1000),fn(o+0x1000))
