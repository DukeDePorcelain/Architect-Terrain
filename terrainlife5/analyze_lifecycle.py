"""Conservative offline correlation; a positive observation never opens the rebuild gate."""
import argparse, collections, json, math
from pathlib import Path
NUM = ('n','qpc','qpcEnd','id','tid','main','stage','boxValid','context','statesValid','raw0','raw1','queueValid','waiting','running','flags','result')
RESTORE='RESTORE job=PASS bbox=PASS frame=PASS wait=PASS release=PASS delete=PASS'
PAIRS={'SUBMIT_ENTER':'SUBMIT_RETURN','WAIT_ENTER':'WAIT_RETURN','RELEASE_ENTER':'RELEASE_RETURN','DELETE_ENTER':'DELETE_RETURN'}
def ptr(s):
    return int(s,16) if s.lower() not in ('(nil)','null') else 0
def analyze(text):
    events=[]; errors=[]; summary={}; restored=False; checks=set(); stop=0; end=None; render_tid=0
    rev5='ALPHA12 REV5 ' in text; lanes={}; totals={}; stats={}; elapsed=None
    for line in text.splitlines():
        try:
            if line.startswith('EVENT '):
                e=dict(x.split('=',1) for x in line.split()[1:])
                for k in NUM:e[k]=int(e[k])
                for k in ('node','temp','object','owner','ownerMesh','state0','state1','dispatcher'):e[k]=ptr(e[k])
                e['site']=ptr(e['site'])
                e['box']=tuple(float(x) for x in e['box'].split(','))
                if not 0<=e['n']<(10240 if rev5 else 2048) or not e['id'] or not e['qpc'] or len(e['box'])!=6 or not all(math.isfinite(x) for x in e['box']):raise ValueError()
                events.append(e)
            elif line.startswith('LANES '):lanes={k:int(v) for k,v in (x.split('=',1) for x in line.split()[1:])}
            elif line.startswith('LIFE_TOTAL '):totals={k:int(v) for k,v in (x.split('=',1) for x in line.split()[1:])}
            elif line.startswith('MESH_STATS '):
                d=dict(x.split('=',1) for x in line.split()[1:]); address=ptr(d.pop('addr'))
                if not address or address in stats or len(stats)>=4096:raise ValueError()
                stats[address]={k:int(v) for k,v in d.items()}
            elif line.startswith('CAPTURE elapsedMs='):elapsed=int(line.split('=')[1])
            elif line.startswith('SUMMARY '):summary={k:int(v) for k,v in (x.split('=',1) for x in line.split()[1:])}
            elif line.startswith('RESTORE job='):restored=line==RESTORE
            elif line.startswith('RESTORE_CHECK '):
                _,name,status=line.split()
                if status=='PASS':checks.add(name)
            elif line.startswith('NATIVE_RENDER_TID_SNAPSHOT '):render_tid=int(line.split()[1].split('=')[1])
            elif line.startswith('STOP_CAPTURE qpc='):stop=int(line.split('=')[1])
            elif line.startswith('END reason='):end=line.split('=',1)[1]
        except (ValueError,KeyError):errors.append('Malformed record')
    if len(set(e['n'] for e in events))!=len(events):errors.append('Duplicate event index')
    byid=collections.defaultdict(list)
    for e in events:byid[e['id']].append(e)
    pairs={};orphans=0
    ident=('tid','main','stage','site','node','temp','object','owner','ownerMesh','dispatcher','context')
    for records in byid.values():
        a=min(records,key=lambda e:(e['qpc'],e['n']))
        if a['type'] in PAIRS:
            if len(records)==2:
                b=max(records,key=lambda e:(e['qpc'],e['n']))
                if b['type']==PAIRS[a['type']] and a['qpc']<=b['qpc'] and all(a[k]==b[k] for k in ident):
                    pairs[a['id']]=b;continue
            orphans+=len(records)
        elif any(e['type'] in PAIRS.values() for e in records):orphans+=len(records)
    # Node+temp+XY extent, plus stage-1 creates a new generation (including address reuse).
    # All links require a matched submission pair, same thread and copied dispatcher.
    # An unobserved stage 1 is not assigned to a previously completed generation.
    def key(e):
        return (e['dispatcher'],e['node'],e['temp'],e['box'][0],e['box'][1],e['box'][3],e['box'][4])
    def ctx(e):return e['context']==1 and e['boxValid']==1 and e['node'] and e['temp'] and e['dispatcher'] and e['tid']==e['main']
    gens=[]; current={}; owner_history={}; publications=collections.defaultdict(list); release_records=[]; deletes=[]; ambiguous=0
    events.sort(key=lambda e:(e['qpc'],e['n']))
    for e in events:
        typ=e['type']; k=key(e); b=pairs.get(e['id'])
        if typ=='SUBMIT_ENTER' and b and e['boxValid'] and e['node'] and e['temp'] and e['dispatcher']:
            if e['stage']==1:
                if k in current and not current[k]['pub']:current[k]['ambiguous']=True
                g={'generation':len(gens)+1,'node':hex(e['node']),'temp':hex(e['temp']),'sector_xy':list(k[3:]),'stage1_end':b['qpc'],'stage2_end':0,'waits':{},'pub':None,'old':None,'ambiguous':False}
                gens.append(g);current[k]=g
            elif e['stage']==2 and k in current:
                g=current[k]
                if g['stage2_end'] or e['qpc']<g['stage1_end']:g['ambiguous']=True
                g['stage2_end']=b['qpc']
        elif typ=='WAIT_ENTER' and b and ctx(e):
            g=current.get(k)
            if g and not g['pub'] and g['stage2_end'] and g['stage2_end']<e['qpc']:
                if e['stage'] in g['waits']:g['ambiguous']=True
                g['waits'][e['stage']]={'enter':e['qpc'],'return':b['qpc'],'tid':e['tid'],'native_result':b['result'],
                 'state_same':bool(e['statesValid'] and b['statesValid'] and e['state0'] and e['state1'] and e['state0']==b['state0'] and e['state1']==b['state1']),
                 'raw_before':[e['raw0'],e['raw1']],'raw_after':[b['raw0'],b['raw1']],'queue_at_return':[b['waiting'],b['running']] if b['queueValid'] else None}
        elif typ=='RELEASE_ENTER' and b:
            rec={'mesh':e['object'],'enter':e['qpc'],'return':b['qpc'],'result':b['result'],'tid':e['tid'],'site':hex(e['site']),'id':e['id'],'owner':e['owner'],'prior_generation':None}
            if ctx(e) and e['owner'] and e['ownerMesh']==e['object'] and e['site']==0x521bf2:
                g=current.get(k); prior=owner_history.get(e['owner'])
                if prior and prior['mesh']==e['object']:rec['prior_generation']=prior['generation']
                if g and not g['pub'] and g['stage2_end'] and g['stage2_end']<e['qpc']:
                    if g['old']:g['ambiguous']=True
                    g['old']=rec
            release_records.append(rec)
        elif typ=='NATIVE_BBOX' and ctx(e) and e['owner'] and e['object'] and e['ownerMesh']==e['object'] and e['result']==1 and e['qpcEnd']>=e['qpc']:
            g=current.get(k)
            rec={'mesh':e['object'],'owner':e['owner'],'qpc':e['qpc'],'end':e['qpcEnd'],'tid':e['tid'],'generation':None,
                 'raw_counters':[e['raw0'],e['raw1']] if e['statesValid'] else None,
                 'queues':[e['waiting'],e['running']] if e['queueValid'] else None}
            if g and not g['pub'] and g['stage2_end'] and g['stage2_end']<e['qpc']:
                rec['generation']=g['generation'];g['pub']=rec
                if g['old'] and (g['old']['return']>e['qpc'] or g['old']['owner']!=e['owner'] or g['old']['mesh']==e['object']):g['ambiguous']=True
            else:ambiguous+=1
            owner_history[e['owner']]=rec;publications[e['object']].append(rec)
        elif typ=='DELETE_ENTER' and b:
            deletes.append({'mesh':e['object'],'qpc':e['qpc'],'return':b['qpc'],'tid':e['tid'],'flags':e['flags'],'site':hex(e['site'])})
    # Link only unique release-to-delete sequence within the observed address epoch.
    # Reuse of an address anywhere in observation is conservatively ambiguous.
    links=[]
    for d in deletes:
        pub=publications[d['mesh']]
        z=[r for r in release_records if r['mesh']==d['mesh'] and r['result']==0 and r['return']<d['qpc']]
        same_addr_deletes=[x for x in deletes if x['mesh']==d['mesh']]
        overlap=any(r['mesh']==d['mesh'] and r['enter']<=d['qpc']<=r['return'] for r in release_records)
        after_zero_publish=any(z and p['qpc']>=z[0]['return'] for p in pub)
        known_transfer=any(g['old'] and g['old']['mesh']==d['mesh'] and g['pub'] and not g['ambiguous'] for g in gens)
        if len(z)==1 and len(pub)<=1 and len(same_addr_deletes)==1 and not overlap and not after_zero_publish and known_transfer and d['site']=='0x57f5ec' and d['flags']==1:
            links.append({'release':z[0],'delete':d,'publication_generation':pub[0]['generation'] if pub else None,'identity':'OBSERVED_ADDRESS_NOT_ALLOCATION_ID'})
    good=[]
    for g in gens:
        w=g['waits'];p=g['pub']
        if not g['ambiguous'] and p and len(w)==2 and all(x['native_result']==1 and x['state_same'] and all((v&0xffffffff)==0 for v in x['raw_after']) for x in w.values()) and w[1]['return']<w[2]['enter']<w[2]['return']<p['qpc']:
            good.append(g['generation'])
    gaps=not summary or any(summary.get(k,1) for k in ('incomplete','dropped','rejected','inflight','registryOverflow')) or summary.get('committed')!=len(events) or summary.get('reserved')!=len(events) or orphans
    if rev5:
        keys=('pub','releaseEnter','releaseReturn','positive','zero','negative','contextual','suppressed','deleteEnter','deleteReturn','deleteFreeRequested','nonMainRelease','nonMainDelete')
        try:
            if not lanes or not totals or elapsed is None:raise ValueError()
            if totals['addresses']!=len(stats) or any(totals[k]!=sum(d[k] for d in stats.values()) for k in keys):raise ValueError()
            if any(d[k]<0 for d in stats.values() for k in keys):raise ValueError()
            for d in stats.values():
                if d['releaseReturn']!=d['positive']+d['zero']+d['negative'] or d['releaseEnter']!=d['releaseReturn'] or d['deleteEnter']!=d['deleteReturn'] or d['suppressed']>d['positive'] or d['contextual']>d['releaseEnter'] or d['deleteFreeRequested']>d['deleteEnter']:gaps=True
            if (lanes['normalReserved']+lanes['lifeReserved']!=summary.get('reserved') or lanes['normalDropped']+lanes['lifeDropped']!=summary.get('dropped')):gaps=True
            if not (0<=lanes['normalReserved']<=8192 and 0<=lanes['lifeReserved']<=2048 and lanes['normalDropped']>=0 and lanes['lifeDropped']>=0):raise ValueError()
            for e in events:
                life=e['type'].startswith(('RELEASE_','DELETE_'))
                if life!=(e['n']>=8192):raise ValueError()
            # Aggregate counts must reconcile with detailed records unless explicit gaps.
            if totals['releaseReturn']-totals['suppressed']!=sum(e['type']=='RELEASE_RETURN' for e in events) or totals['deleteReturn']!=sum(e['type']=='DELETE_RETURN' for e in events):gaps=True
            if totals['pub']!=sum(e['type']=='NATIVE_BBOX' for e in events):gaps=True
            detail=collections.defaultdict(collections.Counter)
            for e in events:
                if e['type'] in ('RELEASE_RETURN','DELETE_RETURN','NATIVE_BBOX'):
                    detail[e['object']][e['type']]+=1
            if set(detail)-set(stats):gaps=True
            for addr,d in stats.items():
                c=detail[addr]
                if (d['releaseReturn']-d['suppressed']!=c['RELEASE_RETURN'] or
                    d['deleteReturn']!=c['DELETE_RETURN'] or d['pub']!=c['NATIVE_BBOX']):gaps=True
        except (ValueError,KeyError):errors.append('Malformed or inconsistent Rev5 statistics')
    if not end or not restored or checks!={'job','bbox','frame','wait','release','delete'} or not stop or errors:quality='INCOMPLETE_OR_CONFLICT'
    elif gaps or end=='BUFFER_FULL' or any(e['qpc']>stop for e in events):quality='BOUNDED_WITH_GAPS'
    else:quality='BOUNDED_SESSION_NOT_PROOF'
    # Missing capture data cannot strengthen an address-lifetime correlation.
    if quality!='BOUNDED_SESSION_NOT_PROOF':
        tentative=links;links=[]
    else:tentative=[]
    return {'rebuild':'BLOCKED','quality':quality,'errors':errors,'events':len(events),'types':dict(collections.Counter(e['type'] for e in events)),
      'threads_by_event':{t:sorted({e['tid'] for e in events if e['type']==t}) for t in sorted({e['type'] for e in events})},
      'native_render_tid_snapshot':render_tid or None,'generations':gens,'two_native_waits_before_cpu_owner':good,'unmatched_publications':ambiguous,'unpaired_records':orphans,
      'release_records':release_records,'delete_records':deletes,'conservative_release_delete_links':links,
      'elapsed_ms':elapsed,'lanes':lanes,'lifecycle_totals':totals,'mesh_address_statistics':{hex(k):v for k,v in stats.items()},'tentative_links_in_incomplete_capture':tentative,
      'worker_execution':'UNVERIFIED','gpu_publication':'UNVERIFIED','forced_rebuild':'BLOCKED'}
def main():
    p=argparse.ArgumentParser();p.add_argument('log',type=Path);a=p.parse_args()
    print(json.dumps(analyze(a.log.read_text(encoding='utf-8-sig',errors='replace')),indent=2))
if __name__=='__main__':main()
