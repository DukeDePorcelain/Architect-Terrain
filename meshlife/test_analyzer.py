from analyze_log import analyze
def evt(k,i,t0,t1,ptr="AB",tid=5,render=5,caller="57f5ec",flags=1):
    return f"EVENT 0 kind={k} id={i} begin={t0} end={t1} self={ptr} tid={tid} main=2 render={render} callerRVA={caller} flags={flags}"
a=analyze([evt(2,1,1,2),evt(3,2,3,3),evt(4,2,3,4)])
assert a["addressOnlyCandidates"]==1 and a["deferredOnObservedRender"]==1
a=analyze([evt(2,1,1,4),evt(3,2,3,3),evt(4,2,3,5)])
assert a["addressOnlyCandidates"]==0 and a["overlappingReleaseDelete"]==1
a=analyze([evt(2,1,1,2),evt(2,3,2,3),evt(3,2,4,4),evt(4,2,4,5)])
assert a["addressOnlyCandidates"]==0
print("PASS analyzer: unique candidate, in-flight overlap, ambiguous address reuse")
