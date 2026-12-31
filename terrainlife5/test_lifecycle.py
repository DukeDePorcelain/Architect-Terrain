import unittest
from analyze_lifecycle import analyze,RESTORE
def log(reuse=False,missing=False,late=False):
    rows=[]
    def add(typ,idem=None,stage=0,ctx=0,mesh='0',owner='0',site='0',result=0,flags=0,tid=1):
        n=len(rows);q=100+n*10
        rows.append(f'EVENT n={n} qpc={q} qpcEnd={q+1} id={idem if idem else n+1} tid={tid} main=1 type={typ} stage={stage} boxValid=1 box=0,0,0,64,64,2 context={ctx} statesValid=1 raw0=0 raw1=0 queueValid=1 waiting=0 running=1 flags={flags} result={result} node=20000 temp=30000 object={mesh} owner={owner} ownerMesh={mesh} state0=40000 state1=50000 dispatcher=60000 site={site}')
        return n+1
    for stage in (1,2):
        i=add('SUBMIT_ENTER',stage=stage);add('SUBMIT_RETURN',i,stage=stage)
    for stage in (1,2):
        i=add('WAIT_ENTER',stage=stage,ctx=1);add('WAIT_RETURN',i,stage=stage,ctx=1,result=1)
    i=add('RELEASE_ENTER',ctx=1,mesh='90000',owner='80000',site='521bf2')
    add('RELEASE_RETURN',i,ctx=1,mesh='90000',owner='80000',site='521bf2',result=0)
    add('NATIVE_BBOX',ctx=1,mesh='91000',owner='80000',result=1)
    i=add('DELETE_ENTER',mesh='90000',site='57f5ec',flags=1,tid=2)
    if not missing:add('DELETE_RETURN',i,mesh='90000',site='57f5ec',flags=1,tid=2)
    if reuse:add('NATIVE_BBOX',ctx=1,mesh='90000',owner='80000',result=1)
    n=len(rows)
    return '\n'.join(rows+['END reason=TIMEOUT',f'STOP_CAPTURE qpc={110 if late else 1000}',RESTORE]+[f'RESTORE_CHECK {x} PASS' for x in ('job','bbox','frame','wait','release','delete')]+[f'SUMMARY reserved={n} committed={n} incomplete=0 dropped=0 rejected=0 inflight=0 registryOverflow=0'])
class Tests(unittest.TestCase):
    def test_native_chain(self):
        r=analyze(log());self.assertEqual(r['two_native_waits_before_cpu_owner'],[1]);self.assertEqual(len(r['conservative_release_delete_links']),1);self.assertEqual(r['rebuild'],'BLOCKED')
    def test_reuse(self):self.assertFalse(analyze(log(reuse=True))['conservative_release_delete_links'])
    def test_missing(self):
        r=analyze(log(missing=True));self.assertFalse(r['conservative_release_delete_links']);self.assertEqual(r['quality'],'BOUNDED_WITH_GAPS')
    def test_restore(self):self.assertEqual(analyze(log().replace('RESTORE_CHECK wait PASS','RESTORE_CHECK wait FAIL'))['quality'],'INCOMPLETE_OR_CONFLICT')
    def test_late(self):self.assertEqual(analyze(log(late=True))['quality'],'BOUNDED_WITH_GAPS')
    def test_empty(self):self.assertEqual(analyze('')['rebuild'],'BLOCKED')
if __name__=='__main__':unittest.main()
