"""Compare identical Metal frames with the pointer at opposite screen edges."""
import subprocess,sys
from pathlib import Path
exe=(Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).parent/'Rainlight.app')/'Contents/MacOS/Rainlight'
eyes=[(413,460),(464,450),(488,138),(525,150),(751,206),(120,465),(163,448),
      (764,389),(818,392),(1423,247),(1454,251),(1301,519),(1343,532),(1007,211),
      (1042,210),(1509,474),(243,206),(282,205),(1072,468),(1117,479)]
for w,h in [(3840,2160),(3456,2234)]:
    def render(code):
        raw=subprocess.check_output([str(exe),'--akatsuki',str(w),str(h),'1','1.85','0','63',str(code)])
        assert len(raw)==w*h*4
        return raw
    a,b=render(152),render(153)
    scale=min(w/h*9/16/.990,1)
    changed=0
    for j in range(h):
        lo=j*w*4
        xrow,yrow=a[lo:lo+w*4],b[lo:lo+w*4]
        if xrow==yrow: continue
        y=(j+.5)*941/(scale*h)
        for i in range(w):
            if xrow[4*i:4*i+4]==yrow[4*i:4*i+4]: continue
            x=836+(i+.5-w/2)*940.5/(scale*h)
            assert any(abs(x-u)<14 and abs(y-v)<10 for u,v in eyes),(x,y)
            changed+=1
    assert changed>10
    assert render(154)==render(155)
    print(w,h,'changed eye pixels:',changed,'outside eyes: 0; gaze disabled: identical',flush=True)
