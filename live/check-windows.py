"""Check 15 rows of glass in 4K against the static lit state at the same times."""
from pathlib import Path
from subprocess import check_output
import sys

bundle = Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).parent/'Rainlight.app'
w,h = 3840,2160

def frame(t,mask):
    data = check_output([str(bundle/'Contents/MacOS/Rainlight'),'--akatsuki',
                         str(w),str(h),'1',str(t),'0',str(mask),'23'])
    assert len(data)==w*h*4
    return data

# Fixed times when these rooms are dark, in plate coordinates.
rows = {
    0: [(62,429,20,7),(1564,297,6,11),(1613,404,6,10),(900,260,14,5),(638,263,16,8)],
    4.8: [(129,248,17,9),(1523,72,6,11),(596,267,6,8)],
    11: [(50,212,6,10),(67,375,20,8),(185,171,6,10),(1502,87,9,5),
         (1618,129,15,8),(1637,293,18,9)],
    13: [(633,226,7,5)],
}
failures = []
for t,boxes in rows.items():
    off,lit = frame(t,2),frame(t,0)
    for x,y,rx,ry in boxes:
        orange = bright = 0
        for j in range(int((y-ry)*h/941),round((y+ry)*h/941)):
            for i in range(int((x-rx)*w/1672),round((x+rx)*w/1672)):
                k=4*(j*w+i)
                b,g,r=off[k:k+3]
                orange+=r-b>38 and r-g>22
                bright+=lit[k+1]-g>50
        print((x,y),'warm residues',orange,'lit pane samples',bright,flush=True)
        if orange or bright<20:
            failures.append((x,y))
assert not failures,failures
