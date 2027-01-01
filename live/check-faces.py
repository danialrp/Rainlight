"""Measure displacement in screen pixels after projection and rasterization."""
import pathlib,subprocess,sys
exe=pathlib.Path(sys.argv[1])/'Contents/MacOS/Rainlight'
heads=[(438,455),(506,145),(745,205),(144,455),(790,391),(1439,249),
       (1222,222),(1321,525),(1024,210),(1514,475),(261,205),(1092,472)]
def check(w,h):
    scale=min((w/h)/(16/9)/.990,1)
    def area(x,y):
        return 4*(round(y/941*scale*h)*w+round(w/2+(x-836)/1672*scale*16/9*h))
    results=[0]*len(heads)
    other=0
    for event,t in [(24,0.2),(24,2.3),(25,1.4),(25,3.75),(140,1.9),(141,2.3)]:
        raw=subprocess.check_output([str(exe),'--akatsuki',str(w),str(h),'1',str(t),'0','63',str(event)])
        assert len(raw)==w*h*4
        for i,(x,y) in enumerate(heads):
            results[i]=max(results[i],max(raw[area(x+dx,y+dy)+2] for dx in range(-48,49,2) for dy in range(-42,65,2)))
        other=max(other,max(raw[area(x,740)+2] for x in range(75,1600,4)))
    print(w,h,"face peaks in px",[r/16 for r in results],"fabric",other/16,flush=True)
    return max(results)<=1 and other>4
ok=[check(w,h) for w,h in [(1672,941),(3456,2234),(3840,2160)]]
if not all(ok): sys.exit(1)
