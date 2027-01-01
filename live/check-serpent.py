"""Regression checks for the cinematic and secret white serpent on Metal."""
from pathlib import Path
from subprocess import check_output
import sys

app = Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).parent/'Rainlight.app'
w,h = 1672,941
def frame(code,t):
    data=check_output([str(app/'Contents/MacOS/Rainlight'),'--akatsuki',str(w),str(h),'1',str(t),'0','63',str(code)])
    assert len(data)==4*w*h
    return data

def crop(data,x,y,r,b):
    return b''.join(data[4*(j*w+x):4*(j*w+r)] for j in range(y,b))

for t in (0,5.98):
    neutral=frame(23,t)
    assert frame(35,t)==neutral and frame(108,t)==neutral

for t in (1.65,2.36,3.22,4.04,4.7):
    neutral=frame(23,t)
    cinema=frame(35,t)
    # Keep Konan's face, Orochimaru's eyes and the fabric below the lip fixed.
    for box in [(1010,430,1125,542),(990,195,1060,226),(1014,299,1063,350)]:
        assert crop(cinema,*box)==crop(neutral,*box),(t,box)
    for code,render in [(35,cinema),(108,frame(108,t))]:
        region=crop(render,1040,237,1305,414)
        pale=sum(min(b,g,r)>180 for b,g,r in zip(region[::4],region[1::4],region[2::4]))
        assert pale>240,(code,t,pale)
        if t==3.22:
            eye=crop(render,1210,331,1237,356)
            gold=sum(b<110 and g>98 and r>196 for b,g,r in zip(eye[::4],eye[1::4],eye[2::4]))
            assert gold>=4,(code,gold)
        print(code,t,pale)
print('Serpent strokes, gold iris, collar, faces and returns passed')
