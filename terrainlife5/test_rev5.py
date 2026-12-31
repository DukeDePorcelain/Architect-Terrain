import json,unittest
from pathlib import Path
from collections import Counter
from analyze_lifecycle import analyze
from test_lifecycle import log
class Rev5(unittest.TestCase):
 def test_rev4_replay(self):
    r=json.loads(Path(__file__).with_name('rev4_replay.json').read_text())['events']
    c=Counter(x['type'] for x in r)
    self.assertEqual(len(r),2048)
    self.assertEqual(c['RELEASE_ENTER'],879)
    returns=[x for x in r if x['type']=='RELEASE_RETURN']
    suppressed=[x for x in returns if x['context']==0 and x['result']>0]
    self.assertEqual(len(suppressed),878)
    normal=[x for x in r if not x['type'].startswith(('RELEASE_','DELETE_'))]
    self.assertEqual(len(normal),291)
    self.assertEqual(c['NATIVE_BBOX'],29)
    self.assertFalse(any(x['result']==0 for x in returns))
 def test_rev5_missing_stats(self):
    self.assertEqual(analyze('ALPHA12 REV5 test\n'+log())['quality'],'INCOMPLETE_OR_CONFLICT')
 def test_rev5_empty_valid(self):
    text='ALPHA12 REV5 test\nEND reason=TIMEOUT\nCAPTURE elapsedMs=60000\nSTOP_CAPTURE qpc=1000\n'
    text+='RESTORE job=PASS bbox=PASS frame=PASS wait=PASS release=PASS delete=PASS\n'
    text+=''.join('RESTORE_CHECK '+x+' PASS\n' for x in ('job','bbox','frame','wait','release','delete'))
    text+='SUMMARY reserved=0 committed=0 incomplete=0 dropped=0 rejected=0 inflight=0 registryOverflow=0\nLANES normalReserved=0 normalDropped=0 lifeReserved=0 lifeDropped=0\n'
    text+='LIFE_TOTAL addresses=0 '+ ' '.join(x+'=0' for x in ('pub','releaseEnter','releaseReturn','positive','zero','negative','contextual','suppressed','deleteEnter','deleteReturn','deleteFreeRequested','nonMainRelease','nonMainDelete'))
    self.assertEqual(analyze(text)['quality'],'BOUNDED_SESSION_NOT_PROOF')
    self.assertEqual(analyze(text.replace('positive=0','positive=1'))['quality'],'INCOMPLETE_OR_CONFLICT')
 def test_rev5_full_lifecycle(self):
    lines=log().splitlines();life=0;normal=0;out=['ALPHA12 REV5 test']
    for line in lines:
        if line.startswith('EVENT '):
            d=dict(x.split('=',1) for x in line.split()[1:])
            if d['type'].startswith(('RELEASE_','DELETE_')):
                d['n']=str(8192+life);life+=1
            else:
                d['n']=str(normal);normal+=1
            line='EVENT '+' '.join(k+'='+v for k,v in d.items())
        out.append(line)
    out+=['CAPTURE elapsedMs=60000',f'LANES normalReserved={normal} normalDropped=0 lifeReserved={life} lifeDropped=0']
    keys=('pub','releaseEnter','releaseReturn','positive','zero','negative','contextual','suppressed','deleteEnter','deleteReturn','deleteFreeRequested','nonMainRelease','nonMainDelete')
    old=[0,5,5,4,1,0,1,4,1,1,1,0,1];new=[1,0,0,0,0,0,0,0,0,0,0,0,0]
    def fields(a):return ' '.join(k+'='+str(v) for k,v in zip(keys,a))
    out+=['MESH_STATS addr=90000 '+fields(old),'MESH_STATS addr=91000 '+fields(new),
          'LIFE_TOTAL addresses=2 '+fields([a+b for a,b in zip(old,new)])]
    text='\n'.join(out)
    r=analyze(text)
    self.assertEqual(r['quality'],'BOUNDED_SESSION_NOT_PROOF')
    self.assertEqual(r['lifecycle_totals']['suppressed'],4)
    self.assertEqual(len(r['conservative_release_delete_links']),1)
    self.assertEqual(r['rebuild'],'BLOCKED')
    r=analyze(text.replace('lifeDropped=0','lifeDropped=2'))
    self.assertEqual(r['quality'],'BOUNDED_WITH_GAPS')
    self.assertFalse(r['conservative_release_delete_links'])
if __name__=='__main__':unittest.main()
