"""Check independent render passes, lighting endpoints and the 11 second shot."""
from pathlib import Path
import subprocess as sp,sys
app=Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).parent/'Rainlight.app'
exe=app/'Contents/MacOS/Rainlight'
w,h=836,471
def render(code,t):
    f=sp.check_output([str(exe),'--akatsuki',str(w),str(h),'1',str(t),'0','63',str(code)])
    assert len(f)==w*h*4
    if code<60: assert min(f[3::4])==255
    return f
def delta(x,y,box):
    l,t,r,b=box
    return sum(abs(v-u)>7 for j in range(t//2,b//2) for u,v in zip(x[(w*j+l//2)*4:(w*j+r//2)*4],y[(w*j+l//2)*4:(w*j+r//2)*4]))
analytic=[(255,79,584,378),(721,37,959,204),(19,861,1600,937),(1092,23,1481,348),(1042,12,1629,255),(960,281,1260,460),(21,858,421,936)]
normal=render(23,5.99)
for i,box in enumerate(analytic):
    t=3.54 if i==3 else 3.15
    a=render(30+i,t)
    b=render(23,t)
    count=delta(a,b,box)
    print('power',30+i,count)
    assert count>100
    assert render(30+i,5.99)==normal,i
for t,box in [(1.5,(394,429,481,482)),(4,(724,44,919,193)),(6.9,(383,389,478,543))]:
    assert delta(render(37,t),render(23,t),box)>100
assert render(37,11)==render(23,11)
assert render(44,3)==render(43,3)==render(23,3)
print("seven scenes, transitions, eclipse and fixed lighting passed")
allAlpha=bytearray(w*h)
for i in range(60,73):
    alpha=render(i,0)[3::4]
    assert alpha.count(255)>2000
    for j,a in enumerate(alpha):
        if a:
            assert allAlpha[j]==0
            allAlpha[j]=a
assert min(allAlpha)==255
print('All 12 character masks plus environment partition the complete plate')
