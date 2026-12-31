"""Summarize Rev3 observations; never upgrades the write/rebuild gate."""
import argparse, json, collections
from pathlib import Path
def analyze(text):
    events=[]; errors=[]; end=None; restored=False; summary=None
    for line in text.splitlines():
        if line.startswith('END reason='): end=line.split('=',1)[1]
        elif line.startswith('RESTORE job='): restored=line=='RESTORE job=PASS bbox=PASS frame=PASS'
        elif line.startswith('SUMMARY '): summary=line
        elif line.startswith('EVENT '):
            try:
                d=dict(x.split('=',1) for x in line.split()[1:])
                for k in ('n','time','qpc','qpcEnd','id','tid','main','stage','boxValid','queueValid','waiting','running','passValid','general','listValid'):d[k]=int(d[k])
                if d['n']<0 or d['n']>=2048 or not d['id']:raise ValueError()
                events.append(d)
            except (KeyError,ValueError):errors.append('malformed EVENT')
    if len({x['n'] for x in events})!=len(events):errors.append('duplicate index')
    gaps=True
    if summary:
        try:
            s=dict(x.split('=',1) for x in summary.split()[1:])
            gaps=any(int(s[k]) for k in ('incomplete','dropped','rejected','inflight')) or int(s['committed'])!=len(events)
        except (ValueError,KeyError):errors.append('malformed SUMMARY')
    byid=collections.defaultdict(list)
    for e in events:
        if e['type'] in ('SUBMIT_ENTER','SUBMIT_RETURN'):byid[e['id']].append(e)
    pairs=[];orphan=0
    for seq in byid.values():
        enters=[x for x in seq if x['type']=='SUBMIT_ENTER'];leaves=[x for x in seq if x['type']=='SUBMIT_RETURN']
        if len(enters)==len(leaves)==1:
            a,b=enters[0],leaves[0]
            if all(a[k]==b[k] for k in ('tid','main','stage','site','node','temp','object','dispatcher')) and 0<a['qpc']<=b['qpc']:
                pairs.append((a,b));continue
        orphan+=len(seq)
    frames=[e for e in events if e['type']=='FRAME_SAMPLE' and e['tid']==e['main'] and e['main'] and e['queueValid'] and e['passValid'] and e['general']]
    nonmain=[e for e in events if e['type']=='SUBMIT_ENTER' and e['main'] and e['tid']!=e['main']]
    overlaps=[]
    for a,b in pairs:
        if a['tid']==a['main']:continue
        for f in frames:
            if a['dispatcher']==f['dispatcher'] and a['qpc']<f['qpc']<=f['qpcEnd']<b['qpc']:
                overlaps.append({'id':a['id'],'frame':f['n'],'empty_queues':not(f['waiting'] or f['running'])})
    return {'rebuild':'BLOCKED','quality':('BOUNDED_WITH_GAPS' if gaps or orphan else 'BOUNDED_SESSION') if end and restored and summary and not errors else 'INCOMPLETE_OR_CONFLICT',
            'end':end,'restored':restored,'events':len(events),'types':dict(collections.Counter(e['type'] for e in events)),
            'paired_submissions':len(pairs),'unpaired_records':orphan,'nonmain_enter':len(nonmain),
            'general_queue_samples':len(frames),'observed_nonmain_submit_interval_overlaps':overlaps[:32],
            'interpretation':'SUBMIT_INTERVAL_NOT_PUBLICATION_OR_WORKER_COMPLETION' if overlaps else 'NO_POSITIVE_OVERLAP_NOT_PROOF',
            'errors':errors}
def main():
 p=argparse.ArgumentParser();p.add_argument('log',type=Path);a=p.parse_args()
 print(json.dumps(analyze(a.log.read_text(encoding='utf-8-sig',errors='replace')),indent=2))
if __name__=='__main__':main()
