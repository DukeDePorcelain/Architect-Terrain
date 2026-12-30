from analyze_rev2 import analyze
r=analyze(["TARGET camera sector valid=1 sx=32 sy=28","UNLOAD id=1 kind=1 passValid=1 boxValid=1 scanValid=1 window=1 effective=513 raw=520 age=17 systemValid=1 pass=1,2,3 system=1,2,4 reason=ELIGIBLE_SNAPSHOT","UNLOAD id=2 kind=0 priorAdvance=1","UNLOAD id=2 kind=1 passValid=1 boxValid=1 effective=510 raw=510 age=25 reason=DIST_LE_512","SUMMARY dropped=0 uncommitted=0","RECORD END CANCEL"],["ARCHT8 P trosecko 1000 2000 3000"])
assert r["target"]==(32,28) and r["both_thresholds"]==1 and r["candidate_advances"]==1
assert r["max_effective"]==513 and r["max_pass_system_difference"]==1 and r["complete_buffer"]
assert r["henry_unaligned_range"]["trosecko"]["first"]==(1,2,3)
assert analyze([])["complete_buffer"] is False
print("Rev2 analyzer PASS")
