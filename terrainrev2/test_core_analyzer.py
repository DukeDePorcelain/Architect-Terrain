from analyze_core import analyze
def frame(t,mesh):
 return f"EVENT 0 kind=0 begin={t} end={t} targetValid=1 targetMesh={mesh} cameraDistance=800 baseMatch=0"
def lifecycle(kind,t,id,ptr="AB"):
 return f"EVENT 0 kind={kind} begin={t} end={t} baseMatch=1 self={ptr} id={id} tid=5 flags=1 callerRVA=57f5ec"
seq=[frame(1,"AB"),lifecycle(2,2,1),lifecycle(3,3,2),lifecycle(4,4,2),frame(5,"0000000000000000"),"EVENT 0 kind=6 begin=5 end=5 bboxMatch=1 self=CD",frame(6,"CD")]
r=analyze(seq);assert len(r["transitions"])==1 and r["transitions"][0]["ordered_candidate"] and r["transitions"][0]["null_observed"] and r["transitions"][0]["build_bbox_candidates"]==1
r=analyze([frame(1,"AB"),frame(2,"0000000000000000"),frame(3,"AB")]);assert r["transitions"][0]["same_address"] and not r["transitions"][0]["ordered_candidate"]
r=analyze([frame(1,"AB"),lifecycle(3,3,2),frame(6,"CD")]);assert not r["transitions"][0]["ordered_candidate"]
print("PASS core analyzer: ordered candidate, address reuse, missing destructor completion")
