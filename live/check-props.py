"""Smoke tests of the handoff between painted and animated props."""
import subprocess,sys
from pathlib import Path
bin=(Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).parent/'Rainlight.app')/'Contents/MacOS/Rainlight'
def frame(e,t):
    return subprocess.check_output([str(bin),'--akatsuki','1672','941','1',str(t),'0','63',str(e)])
def score(f,x,y,w,h,threshold):
    return sum(min(f[k:k+3])>threshold for j in range(y,y+h)
               for k in range((1672*j+x)*4,(1672*j+x+w)*4,4))
for code in (33,109):
    values=[]
    for time in (0,1.25,2.65,5.95):
        f=frame(code,time)
        values.append((score(f,1562,565,96,44,50),score(f,1578,383,64,78,135),score(f,1535,320,104,69,140)))
    print(code,values,flush=True)
    # Painted bird at both ends. Mid-flight the hand is clear and a single
    # bird is visible in the launch corridor, away from the second old path.
    assert min(values[0][0],values[-1][0])>1300,code
    assert max(values[1][0],values[2][0])<160,code
    assert values[1][1]>300 and values[2][2]<100,code
