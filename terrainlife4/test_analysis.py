import unittest
from analyze_cdb import analyze as old
from analyze_live import analyze as live
class Tests(unittest.TestCase):
 def test_collapsed(self):
    s='AT12 LIVE_BYTES_PASS\n0:1> .echo AT12 BEGIN\nAT12 BEGIN\n0:1> g\nAT12 FRAME seq=1 tid=1 main=1 disp=10000 AT12 PASS seq=1 p1=0 p2=0 p2d=0 AT12 QUEUE seq=1 wb=0 we=0 wc=0 rb=0 re=0 rc=0 AT12 FRAME seq='
    r=old(s);self.assertEqual(r['valid_queue_frames'],1);self.assertEqual(r['quality'],'INCOMPLETE');self.assertEqual(r['rebuild'],'BLOCKED')
 def test_finished(self):
    s='AT12 LIVE_BYTES_PASS\nAT12 BEGIN\nAT12 FRAME seq=1 tid=1 main=1 disp=10000\nAT12 PASS seq=1 p1=0 p2=0 p2d=0\nAT12 QUEUE seq=1 wb=0 we=0 wc=0 rb=0 re=0 rc=0\nAT12 END CAP\n'
    r=old(s);self.assertEqual(r['quality'],'CAPTURED');self.assertEqual(r['result'],'NO_POSITIVE_OBSERVATION_NOT_PROOF')
 def test_empty(self):
    self.assertEqual(live('READY')['quality'],'INCOMPLETE_OR_CONFLICT')
 def test_overlap(self):
    def row(n,id,kind,tid,qpc,stage=1):
       return f'EVENT n={n} time=1 qpc={qpc} qpcEnd={qpc} id={id} type={kind} tid={tid} main=1 stage={stage} site=9f2eda parent=9f2a8c grand=794fe7 node=10 temp=20 object=30 dispatcher=40 reason=0 boxValid=1 box=0,0,0,1,1,1 queueValid=1 waiting=0 running=0 passValid=1 general=1 listValid=1 nodes=\n'
    text=row(0,1,'SUBMIT_ENTER',2,100)+row(1,2,'FRAME_SAMPLE',1,110)+row(2,1,'SUBMIT_RETURN',2,120)+'END reason=TIMEOUT\nRESTORE job=PASS bbox=PASS frame=PASS\nSUMMARY reserved=3 committed=3 incomplete=0 dropped=0 rejected=0 inflight=0\n'
    r=live(text);self.assertEqual(r['paired_submissions'],1);self.assertEqual(r['observed_nonmain_submit_interval_overlaps'][0]['empty_queues'],True);self.assertEqual(r['rebuild'],'BLOCKED')
 def test_no_equal_timestamp_overlap(self):
    self.assertEqual(live('END reason=TIMEOUT\nRESTORE job=FAIL bbox=PASS frame=PASS\nSUMMARY reserved=0')['quality'],'INCOMPLETE_OR_CONFLICT')
if __name__=='__main__':unittest.main()
