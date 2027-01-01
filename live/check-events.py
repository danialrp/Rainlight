"""Test the actual Metal output against a neutral frame at the same instant."""
import pathlib,sys,subprocess
app=pathlib.Path(sys.argv[1]) if len(sys.argv)>1 else pathlib.Path(__file__).parent/'Rainlight.app'
exe=app/'Contents/MacOS/Rainlight'
def render(kind,t):
    f=subprocess.check_output([str(exe),'--akatsuki','1672','941','1',str(t),'0','63',str(kind)])
    assert len(f)==1672*941*4 and min(f[3::4])==255
    return f
def area(f,box):
    x,y,x2,y2=box
    return b''.join(f[(1672*j+x)*4:(1672*j+x2)*4] for j in range(y,y2))
def changed(a,b,box):
    return sum(abs(v-w)>8 for v,w in zip(area(a,box),area(b,box)))
for k,t,box in [(1,2.81,(392,414,480,498)),(2,1.1,(735,371,849,413)),(3,2.8,(1181,191,1255,271)),
              (4,2.9,(1022,412,1129,522)),(5,2.8,(779,76,892,164)),(6,0.47,(336,24,600,810)),
              (7,0.37,(392,428,478,477)),(8,1.6,(51,26,1570,836))]:
    a=render(k,t); b=render(23,t)
    count=changed(a,b,box)
    print('event',k,'changed channels',count)
    assert count>50
    if k==3: assert changed(a,b,(1016,419,1128,521))==0
    if k==5: assert changed(a,b,(716,188,759,240))==0
# Subjects must return to the plate after the event fades.
b=render(23,5.96)
for k in (1,3,4,5):
    a=render(k,5.96)
    assert a==b
print("Stories, occlusion, reassembly, charger, unlock, and gaze passed")

# Solo powers should leave the opposite partner's distinctive areas untouched.
boxes=[(401,440,479,469),(316,66,426,224),(732,194,768,219),(100,690,154,739),
       (744,380,836,402),(1317,111,1510,292),(1176,181,1271,273),(1191,660,1317,768),
       (996,199,1052,219),(1540,404,1668,606),(228,196,298,215),(1003,398,1061,450)]
ref=render(23,1.85)
for i,box in enumerate(boxes):
    solo=render(10+i,1.85)
    assert changed(solo,ref,box)>10,i
    if i!=4: assert changed(solo,ref,boxes[i^1])==0,i
    if i==5: assert changed(solo,ref,(650,905,920,934))==0
print("12 individual hover powers passed")
