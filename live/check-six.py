"""Compare identical timestamps on Metal. No image files or user settings are changed."""
from pathlib import Path
import subprocess as sp,sys
exe=(Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).parent/'Rainlight.app')/'Contents/MacOS/Rainlight'
w,h=836,471
def frame(event,t):
    p=sp.check_output([str(exe),'--akatsuki',str(w),str(h),'1',str(t),'0','63',str(event)])
    assert len(p)==4*w*h and min(p[3::4])==255
    return p
def diff(a,b,box=(0,0,1672,941)):
    x,y,x1,y1=(v//2 for v in box)
    return sum(abs(i-j)>9 for row in range(y,y1) for i,j in zip(a[(row*w+x)*4:(row*w+x1)*4],b[(row*w+x)*4:(row*w+x1)*4]))
base=frame(23,2.65)
end=frame(23,6.0)
seen=set()
for e in range(100,112):
    out=frame(e,2.65);n=diff(out,base)
    assert n>2500 and out not in seen,(e,n)
    seen.add(out)
    tail=frame(e,6.0)
    assert diff(tail,end)==0,(e,diff(tail,end))
    print(e,n)
for event,t,box in [
    (80,2.6,(1155,165,1290,267)),(81,1.83,(729,367,845,419)),(83,3.13,(990,36,1390,348)),
    (84,1.2,(746,362,853,418)),(85,1.05,(300,135,1460,550)),(86,2.64,(688,10,1030,278)),
    (87,3,(740,346,850,420)),(89,2.7,(573,60,1107,111)),
    (91,1.3,(0,0,185,425)),(92,1.3,(103,192,178,235)),
    (92,1.3,(1582,237,1658,275)),(92,1.3,(888,738,939,794))]:
    n=diff(frame(event,t),frame(23,t),box)
    print('cue',event,n)
    assert n>15,(event,n)
print("12 secrets, coupled effects, time, responses and personal mark verified")
