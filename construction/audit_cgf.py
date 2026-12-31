"""Read-only audit of a locally supplied CGF. No asset bytes shipped."""
import hashlib,sys,struct,math
from pathlib import Path
d=Path(sys.argv[1]).read_bytes()
u=lambda p:struct.unpack_from('<I',d,p)[0]
i=lambda p:struct.unpack_from('<i',d,p)[0]
f=lambda p:struct.unpack_from('<f',d,p)[0]
assert d[:4]==b'CrCh' and u(4)==0x746
n,t=u(8),u(12);assert 0<n<=250000 and t+16*n<=len(d)
ch={}
for j in range(n):
 ty,ver,k,s,o=struct.unpack_from('<HHIII',d,t+16*j)
 assert k not in ch and s+o<=len(d);ch[k]=(ty,ver,s,o)
def identity(k):
 seen=set()
 while k!=-1:
  if k in seen or k not in ch or len(seen)>=64:return False
  seen.add(k);ty,ve,s,o=ch[k]
  if ty!=0x100b or s<148:return False
  for j in range(16):
   v=f(o+84+j*4)
   if not math.isfinite(v) or (min(abs(v),abs(v-1)) if j==15 else abs(v-(j in (0,5,10))))>.0001:return False
  k=i(o+68)
 return True
linked=0;boxes=[]
for k,(ty,ve,s,o) in ch.items():
 if ty!=0x100b or s<148:continue
 m=ch.get(u(o+64))
 if not m or m[0]!=0x1000 or m[2]<96:continue
 p=ch.get(u(m[3]+92))
 if not p or p[0]!=0x1018 or p[2]<=24 or not 0<u(p[3])<=p[2]-24:continue
 linked+=1
 if not d[o:o+64].split(b'\0')[0].lower().startswith(b'$physics_proxy') or u(p[3])!=140 or p[1]!=0x800 or not identity(k):continue
 q=p[3]+24
 if u(q)!=1 or u(q+68)!=0:continue
 mat=[[f(q+72+4*(r*3+c)) for c in range(3)] for r in range(3)]
 axes=[max(range(3),key=lambda c:abs(row[c])) for row in mat]
 if len(set(axes))!=3 or any(abs(sum(v*v for v in row)-1)>.005 or abs(row[a])<.999 for row,a in zip(mat,axes)):continue
 center=[f(q+112+4*j) for j in range(3)];half=[f(q+124+4*j) for j in range(3)]
 if any(not math.isfinite(v) or abs(v)>32 for v in center) or any(not math.isfinite(v) or not .015<=v<=16 for v in half):continue
 ext=[sum(abs(mat[j][c])*half[j] for j in range(3)) for c in range(3)]
 if any(not .03<=2*v<=32 or abs(c)+v>36 for c,v in zip(center,ext)):continue
 box=tuple(round(x,5) for x in center+[2*x for x in ext])
 if box not in boxes:boxes.append(box)
walls=sum(b[5]>=1.2 and min(b[3:5])<=.8 and b[2]-b[5]/2<1.2 for b in boxes)
floors=sum(-1<=b[2]<=.8 and b[3]>=1 and b[4]>=1 and b[5]<=.75 for b in boxes)
print("SHA256",hashlib.sha256(d).hexdigest(),"linked",linked,"axis_boxes",len(boxes),"walls",walls,"floors",floors)
if len(sys.argv)>2:
 import re
 lua=Path(sys.argv[2]).read_text()
 old=lua.split("local arch133Boxes={",1)[1].split("\n}",1)[0]
 expected=[tuple(float(x) for x in m.split(",")) for m in re.findall(r"\{([^{}]+)\}",old)]
 assert len(boxes)==len(expected)==21 and all(any(max(abs(a-b) for a,b in zip(x,y))<.00003 for y in expected) for x in boxes)
 assert linked==36
 print("PASS: all 21 deployed fallback boxes match the supplied CGF geometry; 15 other linked proxies are not represented")
