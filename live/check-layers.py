"""Pixel checks on protected garments, eyes and foreground silhouettes."""
from pathlib import Path
import subprocess as sp,sys
exe=(Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).parent/'Rainlight.app')/'Contents/MacOS/Rainlight'
w,h=1672,941
def frame(code,t):
    return sp.check_output([str(exe),'--akatsuki',str(w),str(h),'1',str(t),'0','63',str(code)])
def region(img,x,y,right,bottom,channel=0):
    return b''.join(img[4*(j*w+x)+channel:4*(j*w+right):4] for j in range(y,bottom))
def compare(a,b,box):
    return sum(abs(x-y)>6 for x,y in zip(region(a,*box),region(b,*box)))
for t in [.85,1.85,2.55,3.22]:
    plain=frame(23,t)
    ka=frame(20,t)
    ze=frame(15,t)
    assert compare(ka,plain,(172,255,320,398))==0
    assert compare(ka,plain,(230,199,295,213))>10
    assert compare(ze,plain,(1411,239,1464,258,1))>10
    # Clear sky and roof adjacent to the flytrap. The opening blades used to cross these patches.
    for box in [(1296,234,1319,314),(1527,203,1550,299)]:
        assert compare(ze,plain,box)==0,(t,box)
    print(t,'still Kakuzu cloak and Zetsu outline, both eye cues active')
rear_peak=[0,0,0]
for t in [1.78,2.7,2.94,3.49,4.1]:
    scene=frame(111,t)
    plain=frame(23,t)
    # The paper is between the rows. It cannot cover the foreground
    # faces or piercings, but must pass over the rear faces as it opens.
    # Sample the cheek below Konan's animated eyes.
    for box in [(844,423,852,444),(750,380,830,412),(1060,483,1104,511),(1282,494,1340,561)]:
        assert compare(scene,plain,box)<5,(t,box,compare(scene,plain,box))
    for i,box in enumerate([(1199,200,1258,258),(723,195,768,248),(1420,235,1455,276)]):
        covered=sum(x>135 and x-y>65 for x,y in zip(region(scene,*box),region(plain,*box)))
        rear_peak[i]=max(rear_peak[i],covered)
    wing=[sum(n>115 for n in region(scene,*box)) for box in [(793,260,863,307),(1230,286,1315,340)]]
    print(t,'paper over coats',wing)
    assert min(wing)>150
print("Peak paper coverage over Tobi, Nagato and Zetsu",rear_peak)
assert min(rear_peak)>100,rear_peak
print("PASS 4 idle poses and 5 wing poses")

# Track the red iris through the change of pose. A full-screen average
# cannot detect a one-frame gap or a displaced head at shoulder contact.
side=384
for start in (51,94):
    frames=sp.check_output([str(exe),'--akatsuki',str(side),str(side),'5',str(start/30),'0','63','150'])
    assert len(frames)==5*side*side*4
    previous=None
    for i in range(5):
        points=[]
        for y in range(135,181):
            for x in range(290,320):
                k=4*((i*side+y)*side+x)
                b,g,r=frames[k:k+3]
                if r>210 and g<85 and b<95:
                    points.append((x,y))
        assert len(points)>=6,('missing iris',start+i,len(points))
        pos=tuple(sum(axis)/len(axis) for axis in zip(*points))
        if previous:
            assert max(abs(a-b) for a,b in zip(pos,previous))<9,('iris jump',start+i,previous,pos)
        previous=pos
print('PASS crow landing and takeoff, 10 contact frames')
