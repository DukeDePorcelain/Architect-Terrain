"""PE-only validation of build, RTTI, slot targets and captured anchor ranges."""
import argparse, hashlib, re, struct
from pathlib import Path
EXPECTED='b5c529279c73950b5f53a30b5554f94ebe176a5a551823bfdfd6fd74425148a2'
class PE:
 def __init__(self,path):
    self.b=Path(path).read_bytes(); self.u=lambda p:struct.unpack_from('<I',self.b,p)[0]
    self.pe=self.u(60); self.opt=self.pe+24
    assert self.b[:2]==b'MZ' and self.b[self.pe:self.pe+4]==b'PE\0\0'
    assert struct.unpack_from('<H',self.b,self.pe+4)[0]==0x8664
    self.base=struct.unpack_from('<Q',self.b,self.opt+24)[0]
    self.sections=[]
    sec=self.opt+struct.unpack_from('<H',self.b,self.pe+20)[0]
    for i in range(struct.unpack_from('<H',self.b,self.pe+6)[0]):
       p=sec+i*40; name=self.b[p:p+8].rstrip(b'\0'); vs,va,sz,raw=struct.unpack_from('<IIII',self.b,p+8)
       self.sections.append((name,va,sz,raw))
 def read(self,rva,n):
    for _,v,s,r in self.sections:
       if v<=rva and rva+n<=v+s:return self.b[r+rva-v:r+rva-v+n]
    raise ValueError(hex(rva))
 def q(self,r):return struct.unpack('<Q',self.read(r,8))[0]
 def u32(self,r):return struct.unpack('<I',self.read(r,4))[0]
RTTI=[
 (0x3dbd2c0,0x4183f58,0x4a40f58,'.?AVCJobManager@JobManager@@',2,0x3d766c),
 (0x3dfb0f8,0x419dd00,0x4a50ec8,'.?AVCD3D9Renderer@@',165,0xa62e24),
 (0x3a51de8,0x4172bf8,0x4a4b9f0,'.?AVCRenderMesh@@',36,0x521c00),
 (0x4031b50,0x45e5180,0x501b250,'.?AVCTerrain@@',19,0xc75958),
 (0x3b023a0,0x40c6420,0x501b520,'.?AUCTerrainNode@@',3,0x35567dc),
 (0x3dbd2c0,0x4183f58,0x4a40f58,'.?AVCJobManager@JobManager@@',3,0x1ddb720),
 (0x3a51de8,0x4172bf8,0x4a4b9f0,'.?AVCRenderMesh@@',2,0x793428),
 (0x3a51de8,0x4172bf8,0x4a4b9f0,'.?AVCRenderMesh@@',0,0x57f6b4),
]
RANGES=[
 ('AddJob_prologue',0x9f2d1c,64),('AddJob_capture_node',0x9f2e71,12),
 ('dispatch_one',0x9f2eaf,43),('dispatch_two',0x9f2eda,84),
 ('publish',0x9f2f2e,39),('direct_alternative',0x9f2f55,18),
 ('descriptor_one',0x9f2fe1,32),('QueueJob_frame',0x9f2a50,40),
 ('QueueJob_call',0x9f2a81,13),('draw_caller',0x794fe2,5),
 ('virtual_caller',0x3556a39,5),('sync_prologue',0x9f2b6c,44),('sync_caller',0x9f2bdd,9),
 ('sync_completion',0x9f2c27,48),('sync_finish',0x9f2c51,40),
 ('JobManager_entry',0x3d766c,37),('JobManager_args',0x3d76e4,60),
 ('JobManager_exit',0x3d77f5,57),('frame_sync',0x4e660e,17),
 ('frame_call',0x4e6649,32),('frame_callee',0xa62e24,42),
 ('bbox_site',0x523efb,24),('bbox_impl',0x521c00,47),
 ('finalize_call',0x52158f,24),('main_tid',0x7a6c5d,16),
 ('system_state',0x8672d0,12),('reset_thunk',0xc75958,22),
 ('finalize_saved_frame',0x5214b4,43),
 ('wait_virtual_calls',0x5214db,50),
 ('finalize_build_call',0x521588,31),
 ('build_saved_frame',0x523bec,52),
 ('build_owner_transfer',0x523ede,50),
 ('smart_move_release',0x521bb4,64),
 ('wait_native_entry',0x1ddb720,64),
 ('wait_native_end',0x1ddb7ea,27),
 ('wait_helper',0x3d8fb8,40),
 ('release_count',0x793428,44),
 ('release_queue',0x793452,128),
 ('delete_native',0x57f6b4,58),
 ('deferred_delete_call',0x57f5d4,24),
 ('sync_temp_cleanup',0x9f2c56,58),
 ('render_tid_store',0x19dcfb8,34),
 ('worker_indices_wrapper',0x9f301c,108),
 ('worker_vertices_wrapper',0x9f3088,111),
]
def main():
 p=argparse.ArgumentParser();p.add_argument('dll');p.add_argument('--cdb');a=p.parse_args()
 pe=PE(a.dll); assert hashlib.sha256(pe.b).hexdigest()==EXPECTED
 assert pe.u(pe.pe+8)==0x699c44d3 and pe.u(pe.opt+56)==0x5b2b000
 print('PASS SHA256 + PE build')
 for vt,col,td,name,slot,fn in RTTI:
    assert pe.q(vt-8)==pe.base+col and pe.u32(col)==1 and pe.u32(col+4)==0
    assert pe.u32(col+12)==td and pe.u32(col+20)==col
    assert pe.read(td+16,len(name)+1)==name.encode()+b'\0'
    assert pe.q(vt+slot*8)==pe.base+fn
    print('PASS RTTI',name,hex(vt),slot,hex(fn))
 src=(Path(__file__).parent/'build_anchors.hpp').read_text()
 found=re.findall(r'\{"(\w+)",0x([0-9a-f]+),"([0-9a-f]+)"\}',src)
 assert len(found)==len(RANGES)
 for (name,r,n),(name2,r2,h) in zip(RANGES,found):
    assert name==name2 and r==int(r2,16) and pe.read(r,n)==bytes.fromhex(h)
    print('PASS anchor',name,hex(r),n)
 # These are direct/internal sites, not validated virtual entry points.
 for r in (0x3d77f5,0x9f2c27,0x9f2c51,0x52158f,0x5214b4,0x523bec):
    assert not any((pe.base+r).to_bytes(8,'little') in pe.b[raw:raw+sz] for name,va,sz,raw in pe.sections if name==b'.rdata')
    print('PASS no absolute .rdata pointer to internal site',hex(r))
 if a.cdb:
    t=Path(a.cdb).read_text(); bp=re.findall(r'^ba\d+ e 1 (0x[0-9a-f]+)',t,re.M)
    assert len(bp)==4
    base=int(bp[0],16)-0x9f2e78
    assert [int(x,16)-base for x in bp]==[0x9f2e78,0x9f2eda,0x9f2f45,0x4e6669]
    checks=re.findall(r'by\((0x[0-9a-f]+)\) != (0x[0-9a-f]+)',t)
    assert len(checks)>40
    for addr,val in checks:assert pe.read(int(addr,16)-base,1)==bytes([int(val,16)])
    print('PASS CDB four sites and',len(checks),'literal byte checks')
 print('STATIC PASS; does not establish runtime safety; rebuild BLOCKED')
if __name__=='__main__':main()
