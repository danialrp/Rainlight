"""Compare the silhouette to an identical frame with no character power.
The secret wings grade red and green, but retain the plate's blue channel.
"""
from pathlib import Path
from subprocess import check_output
import sys
exe=(Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).parent/'Rainlight.app')/'Contents/MacOS/Rainlight'
w,h=1672,941
def frame(event,t):
    f=check_output([str(exe),'--akatsuki',str(w),str(h),'1',str(t),'0','63',str(event)])
    assert len(f)==w*h*4
    return f
matte=frame(71,0)
areas={'bun':(963,395,1002,452),'collar':(965,552,1160,625),
       'coat':(966,627,1205,842),'loose sheets':(1139,435,1190,656)}
samples={}
for name,(x0,y0,x1,y1) in areas.items():
    pts=[4*(w*j+i) for j in range(y0,y1) for i in range(x0,x1) if matte[4*(w*j+i)+3]==255]
    assert len(pts)>150
    samples[name]=pts
fail=[]
for event,t in [(21,.74),(21,2.25),(21,3.18),(111,1.7),(111,2.8),(111,4.45)]:
    a,b=frame(event,t),frame(23,t)
    for name,pts in samples.items():
        # Only count pixels that turn dark when a sheet leaves, or turn
        # blue as the wall replaces black cloth. Ignore overlaid bright paper.
        # The bun sits in front of a dark cloak. The flower glow can
        # brighten it, whereas a cut into the cloak only darkens it.
        if name=='bun':
            lost=sum(b[i]-a[i]>12 for i in pts)
        else:
            lost=sum(abs(a[i]-b[i])>12 and a[i]<108 for i in pts)
        print(event,t,name,lost,len(pts),flush=True)
        if lost>max(5,len(pts)*.01): fail.append((event,t,name,lost))
assert not fail,fail
assert frame(4,5.96)==frame(23,5.96)
print('Konan silhouette and cinematic return passed')
