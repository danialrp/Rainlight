"""Compare every sky layer with an identical render of the base plate and cues."""
from pathlib import Path
from subprocess import check_output
import sys
here=Path(__file__).resolve().parent
bundle=Path(sys.argv[1]).resolve() if len(sys.argv)>1 else here/'Rainlight.app'
def frame(time,mask):
    data=check_output([str(bundle/'Contents/MacOS/Rainlight'),'--akatsuki','1672','941','1',str(time),'0',str(mask)])
    assert len(data)==1672*941*4 and min(data[3::4])==255
    return data
def roi(data,box):
    x,y,x2,y2=box
    return b''.join(data[4*(j*1672+x):4*(j*1672+x2)] for j in range(y,y2))
def changed(a,b,box):
    return sum(abs(x-y)>6 for x,y in zip(roi(a,box),roi(b,box)))
areas=[('moon',(694,10,979,175)),('windows',(23,161,151,409)),('fog',(5,228,120,417)),
       ('wind',(320,581,731,834)),('spray',(26,834,1646,931)),('flock',(570,12,1136,150))]
for t in (1.18,4.8,14.8):
    ref=frame(t,0)
    allOn=frame(t,63)
    assert roi(ref,(409,457,418,463))==roi(allOn,(409,457,418,463))
    assert roi(ref,(460,446,469,453))==roi(allOn,(460,446,469,453))
    if t!=4.8: continue
    for i,(name,r) in enumerate(areas):
        active=frame(t,1<<i)
        count=changed(ref,active,r)
        print(name,count)
        assert count>40, name
        if i!=3:
            # A sliver of skyline between the collars at x=888 extends to y=431.
            for protected in [(604,400,878,765),(907,400,1110,765),(878,432,907,765),
                              (703,185,755,257),(738,376,839,407),(1193,192,1250,250)]:
                assert roi(ref,protected)==roi(active,protected),(name,protected)
assert frame(14.8,32)==frame(14.8,0)
print('Six isolated layers, both irises and the clear sky interval passed')
