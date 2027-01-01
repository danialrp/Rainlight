"""Check named details in delivered frames, independently of Swift/Metal constants."""
import sys,subprocess
from pathlib import Path
base=Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).parent/'Rainlight.app'
exe=base/'Contents/MacOS/Rainlight'
w,h=1672,941
def frame(n,t):
    f=subprocess.check_output([str(exe),'--akatsuki',str(w),str(h),'1',str(t),'0','63',str(n)])
    assert len(f)==w*h*4 and min(f[3::4])==255
    return f
def pixels(f,x,y,r,b):
    for row in range(y,b):
        d=f[4*(row*w+x):4*(row*w+r)]
        yield from zip(d[2::4],d[1::4],d[::4])
def diff(a,b,box):
    return sum(max(abs(r-s) for r,s in zip(x,y))>8 for x,y in zip(pixels(a,*box),pixels(b,*box)))
for t in (1.8,2.7,3.52):
    a=frame(110,t)
    counts=[]
    for x in (237,605,1080,1450):
        samples=list(pixels(a,x-49,12,x+49,135))
        counts.append(sum(min(px)>122 and max(px)-min(px)<65 for px in samples))
    assert min(counts)>370, (t,counts)
    print('Kakuzu, four independently visible masks',t,counts)
    if t==2.7:
        red=sum(r>g+45 and r>b+31 for r,g,b in pixels(a,572,74,638,112))
        yellow=sum(r>b+64 and g>b+28 for r,g,b in pixels(a,1065,70,1095,102))
        blue=sum(b>r+42 and b>g+19 for r,g,b in pixels(a,1415,45,1485,92))
        assert min(red,yellow,blue)>12,(red,yellow,blue)
        print('Mask pigments',red,yellow,blue)
for t in (1.8,2.1,2.32):
    a=frame(18,t);b=frame(23,t)
    assert diff(a,b,(1010,303,1060,337))==0
    assert diff(a,b,(1078,248,1200,385))>500
    print('Orochimaru regular cue, coat and moving neck',t)
for n in (34,107):
    for t in (1.95,2.9,3.34):
        a=frame(n,t); b=frame(23,t)
        # The moon and strings should not cover Tobi's mask or Zetsu's face.
        for box in [(1206,202,1242,240),(1427,236,1454,262)]:
            changed=diff(a,b,box)
            if n==34: assert changed<10,(n,t,box,changed)
            else:
                orig=list(pixels(b,*box)); now=list(pixels(a,*box))
                leak=sum(max(abs(x*.79-y) for x,y in zip(src,dst))>25 for src,dst in zip(orig,now))
                assert leak<15,(n,t,box,leak)
    print('Sasori face occlusion',n)
for n in (30,32,34,35,103,105,107,109,110,111):
    assert frame(n,6)==frame(23,6)
print('Illustrated cue checks passed')
