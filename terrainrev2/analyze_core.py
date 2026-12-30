"""Alpha 11 address-only lifecycle analysis. No proof of lifetime or safe reset."""
from pathlib import Path
from collections import defaultdict, Counter
import sys
def analyze(lines):
    frames=[]; builds=defaultdict(list); releases=defaultdict(list); deletes=defaultdict(list); leaves={}; counts=Counter()
    for line in lines:
        if not line.startswith("EVENT "): continue
        e=dict(x.split("=",1) for x in line.split()[2:] if "=" in x)
        kind=int(e["kind"]); counts[kind]+=1
        e["begin"]=int(e["begin"]); e["end"]=int(e["end"])
        if kind in (0,1) and e.get("targetValid")=="1":
            frames.append(e)
        if kind==6 and e.get("bboxMatch")=="1": builds[e["self"]].append(e)
        if e.get("baseMatch")=="1":
            if kind==2: releases[e["self"]].append(e)
            elif kind==3: deletes[e["self"]].append(e)
            elif kind==4: leaves[(e["id"],e["self"],e["tid"],e["flags"])]=e["end"]
    frames.sort(key=lambda e:e["begin"])
    transitions=[]; old=None; last_seen=None; seen_null=False; null_time=None
    def ptr(e):
        v=e["targetMesh"];return None if v in ("0","0000000000000000","(nil)") else v
    for e in frames:
        p=ptr(e)
        if p is None:
            if old and not seen_null: seen_null=True; null_time=e["begin"]
            continue
        if old is not None and (p!=old or seen_null):
            r=[r for r in releases[old] if last_seen<=r["begin"]<=e["begin"]]
            d=[d for d in deletes[old] if last_seen<=d["begin"]<=e["begin"] and leaves.get((d["id"],d["self"],d["tid"],d["flags"]),e["begin"]+1)<=e["begin"]]
            consistent=len(r)==len(d)==1 and r[0]["end"]<=d[0]["begin"] and d[0]["callerRVA"].lower()=="57f5ec"
            matching_builds=[b for b in builds[p] if last_seen<=b["begin"]<=e["begin"]]
            transitions.append(dict(build_bbox_candidates=len(matching_builds),old=old,new=p,null_observed=seen_null,first_null=null_time,release_candidates=len(r),
                delete_candidates=len(d),ordered_candidate=consistent,same_address=p==old))
        old=p;last_seen=e["begin"];seen_null=False;null_time=None
    return dict(counts=dict(counts),valid_frames=len(frames),transitions=transitions,
        max_camera_distance=max((float(e.get("cameraDistance",-1)) for e in frames),default=-1))
if __name__=="__main__":
    print(analyze(Path(sys.argv[1]).read_text(errors="replace").splitlines()))
    print("Candidate only: sampled addresses, not ownership, job exclusion, GPU fence, or confirmed visual rebuild.")
