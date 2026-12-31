"""Conservative offline analysis of CDB observations; never authorizes rebuild."""
import argparse
import collections
import json
import math
import re
import struct
from pathlib import Path

FIELDS = {
    'ASSIGNED': 'seq tid main sp node disp job ret',
    'ASYNC1': 'seq tid main sp node disp job ret',
    'PUBLISHED': 'seq tid main sp node disp job ret',
    'FRAME': 'seq tid main disp',
    'CALLER': 'seq from', 'BOX': 'seq x0 y0 x1 y1',
    'QUEUE': 'seq wb we wc rb re rc', 'PASS': 'seq p1 p2 p2d',
}
MAIN = {'ASSIGNED', 'ASYNC1', 'PUBLISHED', 'FRAME'}

def qcount(b,e,c):
    if b==e==c==0: return 0
    if b < 0x10000 or not b<=e<=c or (b|e|c)&7 or (c-b)//8>8192: return None
    return (e-b)//8

def box(data):
    try: v=[struct.unpack('<f',struct.pack('<I',data[k]))[0] for k in ('x0','y0','x1','y1')]
    except (struct.error, OverflowError): return None
    if not all(math.isfinite(x) and abs(x)<100000 for x in v) or v[0]>=v[2] or v[1]>=v[3]: return None
    return v

def normalize_cdb(text):
    # CDB redirected .printf output can concatenate thousands of events on
    # one physical line. Only trust actual output after the exact BEGIN line.
    lines=text.splitlines()
    starts=[i for i,line in enumerate(lines) if line.strip()=='AT12 BEGIN']
    if not starts: return text
    start=starts[0]
    prefix='AT12 LIVE_BYTES_PASS\n' if any(x.strip()=='AT12 LIVE_BYTES_PASS' for x in lines[:start]) else ''
    body='\n'.join(lines[start:])
    marks=list(re.finditer(r'(?<![A-Za-z0-9_])AT12 (?=[A-Z])',body))
    # Keep only expected record tokens; a partial last record remains malformed.
    result=[]
    for i,m in enumerate(marks):
        part=body[m.start():marks[i+1].start() if i+1<len(marks) else len(body)]
        # Debugger prompts and unrelated lines are not part of event payload.
        part=part.splitlines()[0].strip()
        result.append(part)
    return prefix+'\n'.join(result)

def analyze(text):
    text=normalize_cdb(text)
    begun=False; ended=False; verified=False; errors=[]; rows={}; supplements={}; count=collections.Counter();
    last=0
    for line in text.splitlines():
        line=line.strip()
        if line=='AT12 LIVE_BYTES_PASS': verified=True; continue
        if line=='AT12 BEGIN':
            if begun: errors.append('duplicate BEGIN')
            begun=True; continue
        if line=='AT12 END CAP': ended=True; continue
        if line.startswith('AT12 FAIL'): errors.append(line); continue
        if not line.startswith('AT12 '): continue
        toks=line.split(); kind=toks[1] if len(toks)>1 else ''
        if kind not in FIELDS: continue
        row={}
        try:
            for field in toks[2:]:
                k,v=field.split('=',1)
                if k in row or not re.fullmatch(r'(?:0x)?[0-9a-fA-F`]+',v): raise ValueError()
                row[k]=int(v.replace('`',''),16)
            if set(row)!=set(FIELDS[kind].split()): raise ValueError()
        except ValueError:
            errors.append('malformed '+kind); continue
        seq=row['seq']
        if not begun or ended: errors.append('event outside capture')
        if kind in MAIN:
            if seq != last+1 or seq in rows: errors.append('sequence gap/order')
            last=seq; rows[seq]=(kind,row)
        else:
            if (seq,kind) in supplements or seq!=last: errors.append('duplicate/unattached '+kind)
            supplements[seq,kind]=row
    pending={}; complete=[]; overlap=[]; orphans=0; others=[]; producers=collections.Counter(); caller=collections.Counter(); framevalid=0; queuevalid=0; general=0
    for seq,(kind,d) in sorted(rows.items()):
        count[kind]+=1
        if kind=='FRAME':
            if d['tid']!=d['main'] or not d['main'] or not d['disp']: continue
            framevalid+=1
            p=supplements.get((seq,'PASS')); is_general=p is not None and not any(p[k] for k in ('p1','p2','p2d'))
            general+=int(is_general)
            q=supplements.get((seq,'QUEUE')); waiting=running=None
            if q:
                waiting=qcount(q['wb'],q['we'],q['wc']); running=qcount(q['rb'],q['re'],q['rc'])
                queuevalid+=int(waiting is not None and running is not None)
            for job in pending.values():
                if job['disp']==d['disp'] and job['tid']!=d['tid'] and job['main']==d['main']:
                    job['frames'].append({'seq':seq,'general':is_general,'waiting':waiting,'running':running,'after_async1':job['async'] is not None})
            continue
        if not all(d[k] for k in ('tid','sp','node','disp','job')): errors.append('invalid identity'); continue
        key=tuple(d[k] for k in ('tid','sp','node','disp','job'))
        if kind=='ASSIGNED':
            if key in pending: errors.append('reused pending identity'); continue
            c=supplements.get((seq,'CALLER'),{}).get('from'); b=box(supplements[seq,'BOX']) if (seq,'BOX') in supplements else None
            label={0x794fe7:'draw',0x3556a3e:'node_virtual'}.get(c, 'sync' if d['ret']==0x9f2be2 else 'other')
            if c is not None and d['ret']!=0x9f2a8c: errors.append('unexpected caller stack')
            caller[label]+=1; producers[f"{d['tid']:x}/"+('main' if d['tid']==d['main'] and d['main'] else 'other/unknown')]+=1
            pending[key]=dict(d, caller=label, caller_rva=c, box=b, frames=[], **{'async':None})
        elif key not in pending: orphans+=1
        elif kind=='ASYNC1':
            if pending[key]['async'] is not None: errors.append('duplicate ASYNC1')
            pending[key]['async']=seq
        else:
            job=pending.pop(key)
            if job['main']!=d['main'] or job['ret']!=d['ret']: errors.append('identity changed'); continue
            job['published']=seq; complete.append(job)
            if job['main'] and job['tid']!=job['main']: others.append(job)
            for f in job['frames']:
                overlap.append(dict(f, assigned=job['seq'], async1=job['async'], published=seq, tid=job['tid'], node=job['node'], box=job['box'], caller=job['caller']))
    quality='CAPTURED' if begun and verified and ended and not errors else 'INCOMPLETE'
    strong=[x for x in overlap if x['after_async1'] and x['general']]
    empty=[x for x in strong if x['waiting']==0 and x['running']==0]
    if errors or not begun or not verified: result='INVALID_OR_TRUNCATED_TRACE'
    elif empty: result='OBSERVED_ASYNC_BEFORE_PUBLICATION_WITH_EMPTY_QUEUES'
    elif strong: result='OBSERVED_ASYNC_BEFORE_PUBLICATION_AT_GENERAL_FRAME'
    elif overlap: result='OBSERVED_PRODUCER_WINDOW_AT_FRAME'
    elif others: result='OBSERVED_NON_MAIN_PRODUCER'
    else: result='NO_POSITIVE_OBSERVATION_NOT_PROOF'
    return {'quality':quality,'result':result,'rebuild':'BLOCKED','counts':dict(count),'valid_main_frames':framevalid,'general_frames':general,'valid_queue_frames':queuevalid,'completed':len(complete),'completed_async':sum(j['async'] is not None for j in complete),'completed_non_main':len(others),'orphan_events':orphans,'unfinished':len(pending),'producer_threads':dict(producers),'callers':dict(caller),'overlap_count':len(overlap),'general_async_overlap_count':len(strong),'empty_queue_overlap_count':len(empty),'overlap_examples':overlap[:30],'errors':errors[:25]}

def main():
    p=argparse.ArgumentParser(); p.add_argument('log',type=Path); p.add_argument('--out',type=Path); a=p.parse_args()
    raw=a.log.read_bytes(); text=raw.decode('utf-16' if raw[:2] in (b'\xff\xfe',b'\xfe\xff') else 'utf-8-sig',errors='replace')
    result=analyze(text); report=json.dumps(result,indent=2,ensure_ascii=True)
    if a.out: a.out.write_text(report+'\n',encoding='utf-8')
    print(report)
if __name__=='__main__': main()
