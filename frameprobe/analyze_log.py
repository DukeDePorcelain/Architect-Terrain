"""Correlate callback boundaries from a completed recording. Never grants mesh permission."""
import sys
from pathlib import Path
from collections import Counter, defaultdict
groups=defaultdict(list)
for line in Path(sys.argv[1]).read_text(errors="replace").splitlines():
    if not line.startswith("EVENT "): continue
    e=dict(token.split("=",1) for token in line.split()[2:] if "=" in token)
    groups[e["call"]].append(e)
paired=Counter(); busy=Counter(); unmatched=0; native_main_nested=0
for g in groups.values():
    if len(g)!=2 or (g[0]["kind"],g[1]["kind"]) not in (("0","1"),("2","3")) or g[0]["tid"]!=g[1]["tid"]:
        unmatched+=1; continue
    a,b=g
    paired["action" if a["kind"]=="0" else "render"]+=1
    if a["kind"]=="2" and a["nativePath"]=="1" and a["tid"]==a["main"] and a["tid"]!="0":
        paired["native_main"]+=1
        if a["action"]!="0": native_main_nested+=1
        for e,label in ((a,"enter"),(b,"leave")):
            if e["snapshot"]=="1":
                busy[label+"_valid"]+=1
                if int(e["waiting"]) or int(e["active"]): busy[label+"_busy"]+=1
print("paired:",dict(paired),"unmatched:",unmatched,"native_main_nested:",native_main_nested)
print("queue observations:",dict(busy))
print("GATE BLOCKED: queue snapshots and render dispatch are not worker/render ownership")
