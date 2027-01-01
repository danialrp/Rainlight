"""GPU checks for clean handoffs, without changing the user's settings."""
from pathlib import Path
import sys,subprocess
bin=(Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).parent/'Rainlight.app')/'Contents/MacOS/Rainlight'
w,h=640,360
def render(e,t,n=1):
    f=subprocess.check_output([str(bin),'--akatsuki',str(w),str(h),str(n),str(t),'0','63',str(e)])
    assert len(f)==4*w*h*n
    return f
errors=[]
for t,events in [(4,range(10,22)),(6,[1,2,3,4,5,*range(30,37),80,81,83,84,86,89,*range(100,112)]),(2.3,[85]),(1.6,[6]),(3.1,[7]),(11,[37]),(18,[87])]:
    ref=render(23,t)
    for e in events:
        f=render(e,t)
        if f!=ref:
            delta=[abs(x-y) for x,y in zip(ref,f)]
            print('tail',e,max(delta),sum(d>2 for d in delta),flush=True)
            if max(delta)>2: errors.append(e)
print('tails',errors,flush=True)
assert not errors
