"""Compare raw BGRA from two app bundles. Keep only statistics, never screen content."""
from pathlib import Path
import json,subprocess,sys
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
source=Path(__file__).resolve().parents[1]
apps=[Path(arg).resolve()/'Contents/MacOS/Rainlight' for arg in sys.argv[1:]]
assert len(apps)==2
cues=json.loads((source/'Tools/reference-cues.json').read_text())
def frame(cmd):
    return subprocess.check_output(cmd)
def compare(pool,e,t,w=960,h=540,mode="--akatsuki"):
    args=[mode,str(w),str(h),'1',str(t),'0','63',str(e)]
    a,b=pool.map(frame,([exe,*args] for exe in apps))
    assert len(a)==len(b)==w*h*4
    counts=Counter()
    if a!=b:
        for i in range(0,len(a),512):
            x,y=a[i:i+512],b[i:i+512]
            if x!=y: counts.update(abs(r-s) for r,s in zip(x,y) if r!=s)
    total=sum(v*k for k,v in counts.items())
    peak=max(counts,default=0)
    print(mode,e,t,w,h,sum(counts.values()),peak,total,flush=True)
    # Some frames vary between launches of the original renderer (see event31.log).
    # Do not reroll the candidate or raise the tolerance. Require its entire frame
    # to match one real reference rendering if any channel differs by more than one.
    if peak>1:
        for attempt in range(1,13):
            if frame([apps[0],*args])==b:
                print('reference variation confirmed',mode,e,t,'repeat',attempt,flush=True)
                return 0
    return peak
print('mode event seconds width height changed_channels max_delta total_delta')
with ThreadPoolExecutor(max_workers=2) as pool:
    high=[]
    for e in (0,30,93,111):
        high.append(compare(pool,e,2.84,3456,2234))
    for e,pos,secs in cues:
        # These older previews changed the grade or stopped/reversed rain.
        if e in (22,44,88,90,100,104): continue
        t={2:1.3,33:3.45,37:6.2,87:14,89:2.4,109:3.42}.get(e,round(.47*secs,3))
        high.append(compare(pool,e,t))
    for mode in ('--alpha','--demo','--baseline'):
        high.append(compare(pool,0,2.32,mode=mode))
    for e in (0,93):
        high.append(compare(pool,e,3.2,3840,2160))
    assert max(high)<=1,high
    print('PASS',len(high),'comparisons')
