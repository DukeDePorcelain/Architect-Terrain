"""Match observed lifecycle events conservatively; numeric addresses can be reused."""
import sys
from pathlib import Path
from collections import Counter, defaultdict
def analyze(lines):
    events=[]
    for line in lines:
        if not line.startswith("EVENT "): continue
        a=dict(x.split("=",1) for x in line.split()[2:] if "=" in x)
        for k in ("kind","id","begin","end","tid","main","render","flags"): a[k]=int(a[k])
        a["callerRVA"]=int(a["callerRVA"],16)
        events.append(a)
    c=Counter(e["kind"] for e in events)
    target={e.get("targetMesh") for e in events if e.get("targetValid")=="1"}-{None,"0","0000000000000000","(nil)"}
    r=defaultdict(list); d=defaultdict(list)
    for e in events:
        if e["kind"]==2:r[e["self"]].append(e)
        if e["kind"]==3:d[e["self"]].append(e)
    completed=Counter((e["id"],e["self"],e["tid"],e["flags"]) for e in events if e["kind"]==4)
    candidates=0; overlap=0; deferred=0; render=0
    for ptr,des in d.items():
        for e in des:
            if e["callerRVA"]==0x57f5ec and e["flags"]&1:
                deferred+=1
                render+=bool(e["render"] and e["render"]==e["tid"])
            if len(des)==1 and len(r[ptr])==1:
                z=r[ptr][0]
                if z["begin"] and e["begin"] and z["end"]<=e["begin"] and completed[e["id"],ptr,e["tid"],e["flags"]]==1:
                    candidates+=1
                elif z["begin"]<=e["begin"]<z["end"]:overlap+=1
    return dict(targetObservedAddresses=len(target),targetReleaseZero=sum(len(r[p]) for p in target),targetDeleteEnter=sum(len(d[p]) for p in target),counts=dict(c),deferred=deferred,deferredOnObservedRender=render,addressOnlyCandidates=candidates,overlappingReleaseDelete=overlap)
if __name__=="__main__":
    print(analyze(Path(sys.argv[1]).read_text(errors="replace").splitlines()))
    print("Address-only correlations are NOT lifetime proof (ABA/direct calls/unobserved events).")
