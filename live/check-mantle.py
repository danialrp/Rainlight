"""Compare the cue and the same instant with no cue, in plate coordinates."""
import sys, subprocess as sp
from pathlib import Path
app=Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).parent/'Rainlight.app'
exe=app/'Contents/MacOS/Rainlight'
w,h=1672,941
def frame(t,cue):
    buf=sp.check_output([str(exe),'--akatsuki',str(w),str(h),'1',str(t),'0','63',str(cue)])
    assert len(buf)==4*w*h and min(buf[3::4])==255
    return buf
def patch(a,x,y,r,b):
    return b''.join(a[4*(i*w+x):4*(i*w+r)] for i in range(y,b))
def amber(a,*box):
    p=patch(a,*box)
    return sum(r>218 and g>153 and b<160 for b,g,r in zip(p[::4],p[1::4],p[2::4]))
def red(a,b,*box):
    return sum(v-u>25 for v,u in zip(patch(a,*box)[2::4],patch(b,*box)[2::4]))
eyes=[(231,195,292,216),(477,131,535,157),(740,194,761,211),(746,379,838,405)]
for t in [0.,.83,1.61,2.5,2.9,3.3,4.32,5.12,5.99,6.]:
    a,b=frame(t,30),frame(t,23)
    if t==0 or t>=5.99: assert a==b,t
    for box in eyes:
        assert patch(a,*box)==patch(b,*box),(t,box)
    if 2.5<=t<=3.3:
        values=[amber(a,335,137,371,176),amber(a,377,137,421,176),
                amber(a,18,19,169,254),red(a,b,536,242,613,362),
                red(a,b,293,271,405,374),red(a,b,300,895,620,940)]
        print(t,'eyes, blade, shield, armour, water',values,flush=True)
        assert all(x>y for x,y in zip(values,[45,45,900,1200,1200,250])),(t,values)
print('PASS 10 instants, 4 protected eye regions, opacity, neutral endpoints and peak coverage')
# The manual shot transitions the rest of the group to the empty city.
# Check both boots separately so a clipped or occluded stance cannot pass.
for t in (0,2.68,3.05,3.48,5.99,6):
    a,b=frame(t,93),frame(t,23)
    if t==0 or t>=5.99:
        assert a==b,t
        continue
    both=[red(a,b,*box) for box in ((555,155,720,307),(1450,167,1593,315),
           (683,788,802,836),(1276,788,1397,823),(1192,380,1323,524),(760,873,1290,925))]
    sword=amber(a,525,95,794,363)
    # Sample the core at eight points from the tip to the guard.
    for step in range(8):
        x,y=543+34*step,115+32*step
        assert amber(a,x-6,y-6,x+7,y+7)>35,(t,x,y)
    cuff=patch(a,561,749,614,816)
    print(t,'wings, boots, shield, water',both,'sword',sword,flush=True)
    assert min(both)>1020 and sword>850,(t,both,sword)
    assert sum(cuff[2::4])/len(cuff[2::4])<53,'sleeve lost'
print('PASS full figure, left and right wings, boots, shield, blade, sleeve, reflection, return')
