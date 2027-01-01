"""Render every frame of each cue. Measure consecutive luminance changes with
ffmpeg's signalstats. Each render is independent and starts at time zero."""
import re,sys,subprocess as sp
from pathlib import Path
exe=(Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).parent/'Rainlight.app')/'Contents/MacOS/Rainlight'
scenes=[*range(10,22),*range(100,112),*range(1,8),*range(30,38),80,81,83,*range(84,88),89,91,92,8,93]
print("cue frames avg_change peak_change peak_second end_change",flush=True)
for e in scenes:
    sec=4 if 10<=e<=21 else {6:1.6,7:3.1,37:11,85:2.3,87:18}.get(e,6)
    n=round(sec*30)+1
    with sp.Popen([str(exe),'--akatsuki','384','216',str(n),'0','0','63',str(e)],stdout=sp.PIPE) as p:
        data=sp.check_output(['ffmpeg','-v','error','-threads','2','-filter_threads','2','-f','rawvideo','-pix_fmt','bgra','-video_size','384x216','-framerate','30','-i','pipe:0','-vf','format=yuv420p,signalstats,metadata=mode=print:key=lavfi.signalstats.YDIF:file=-','-f','null','-'],stdin=p.stdout)
        assert p.wait()==0,e
    diffs=[float(v) for v in re.findall(rb'YDIF=([^\s]+)',data)]
    assert len(diffs)==n and all(0<d<80 for d in diffs[1:]),(e,len(diffs),min(diffs[1:]),max(diffs))
    print(e,n,round(sum(diffs)/(n-1),3),round(max(diffs),3),round(diffs.index(max(diffs))/30,2),round(diffs[-1],3),flush=True)
print('PASS',len(scenes),'sequences',flush=True)
