"""Offline diagnostic summary; no game calls. Optional kcd.log gives unaligned Henry range."""
import sys, re, math
from collections import Counter
from pathlib import Path
def fields(line):
    return dict(item.split("=",1) for item in line.split() if "=" in item)
def finite_num(e,k,default=-1):
    try:
        v=float(e[k]);return v if math.isfinite(v) else default
    except (ValueError, KeyError): return default
def coords(e,k):
    try:
        p=tuple(map(float,e[k].split(",")))
        return p if len(p)==3 and all(map(math.isfinite,p)) else None
    except (ValueError,KeyError):return None
def analyze(lines, game_lines=()):
    after=[]; before=[]; summary={};stop="MISSING"; target=None
    for line in lines:
        if line.startswith("TARGET camera sector"):
            f=fields(line);target=(int(f["sx"]),int(f["sy"]))
        if line.startswith("RECORD END "):stop=line.strip().split()[-1]
        if line.startswith("SUMMARY "):summary=fields(line)
        if line.startswith("UNLOAD "):
            f=fields(line)
            if f.get("kind")=="1":after.append(f)
            elif f.get("kind")=="0":before.append(f)
    valid=[e for e in after if e.get("passValid")=="1" and e.get("boxValid")=="1" and finite_num(e,"effective")>=0]
    windows=[e for e in after if e.get("window")=="1" and e.get("scanValid")=="1"]
    advances=[e for e in before if e.get("priorAdvance")=="1"]
    maxdist=lambda rows,k:max((finite_num(e,k) for e in rows),default=-1)
    camera_diffs=[]
    for e in valid:
        if e.get("systemValid")!="1":continue
        p,q=coords(e,"pass"),coords(e,"system")
        if p and q:camera_diffs.append(math.dist(p,q))
    henry=[]
    for line in game_lines:
        m=re.search(r"ARCHT8 P (\w+) (-?\d+) (-?\d+) (-?\d+)",line)
        if m:henry.append((m[1],tuple(int(m[i])/1000 for i in (2,3,4))))
    henry_range={}
    for world in sorted({p[0] for p in henry}):
        pts=[p[1] for p in henry if p[0]==world]
        henry_range[world]={"count":len(pts),"first":pts[0],"last":pts[-1],"min":tuple(map(min,zip(*pts))),"max":tuple(map(max,zip(*pts)))}
    reasons=Counter(e.get("reason","MISSING") for e in after)
    return dict(target=target,stop=stop,complete_buffer=bool(summary and summary.get("dropped")=="0" and summary.get("uncommitted")=="0"),
      snapshots=len(after),valid=len(valid),max_raw=maxdist(valid,"raw"),max_effective=maxdist(valid,"effective"),max_age=maxdist(after,"age"),
      both_thresholds=sum(finite_num(e,"effective")>512 and finite_num(e,"age")>16 for e in valid),
      predicted_windows=len(windows),candidate_advances=len(advances),window_reasons=dict(Counter(e.get("reason","MISSING") for e in windows)),
      max_pass_system_difference=max(camera_diffs,default=-1),reasons=dict(reasons),henry_unaligned_range=henry_range)
if __name__=="__main__":
    import json
    read=lambda p:Path(p).read_text(errors="replace").splitlines()
    print(json.dumps(analyze(read(sys.argv[1]),read(sys.argv[2]) if len(sys.argv)>2 else []),indent=2))
    print("Snapshot/predicted traversal only; Henry log has no shared clock. No proof of exact visit or safe reset.")
