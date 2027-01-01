"""Drive the same picker, Director and Metal passes used by Desktop.draw."""
from pathlib import Path
import re,subprocess as sp,sys,statistics
exe=(Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).parent/'Rainlight.app')/'Contents/MacOS/Rainlight'
anchors=[(460,456),(425,147),(745,205),(144,702),(790,391),(1439,249),
         (1222,222),(1290,697),(1089,259),(1505,441),(261,205),(1071,449)]
w,h=640,360
for i,(x,y) in enumerate(anchors):
    # Crop around the actor. A full-frame average hides local cutbacks.
    x=min(w-116,max(0,round(w*x/1672)-58))
    y=min(h-98,max(0,round(h*y/941)-49))
    filt=f'crop=116:98:{x}:{y},format=yuv420p,signalstats,metadata=mode=print:key=lavfi.signalstats.YDIF:file=-'
    with sp.Popen([str(exe),'--akatsuki',str(w),str(h),'300','0','0','63',str(160+i)],stdout=sp.PIPE) as p:
        stats=sp.check_output(['ffmpeg','-nostdin','-v','error','-filter_threads','1','-f','rawvideo','-video_size','640x360','-framerate','30','-pix_fmt','bgra','-i','pipe:0','-vf',filt,'-f','null','-'],stdin=p.stdout)
        assert p.wait()==0
    d=[float(v) for v in re.findall(rb'YDIF=([^\s]+)',stats)]
    assert len(d)==300
    print(i,'handoff, tail, peak',*[round(n,3) for n in (max(d[88:94]),max(d[268:274]),max(d))],flush=True)
    for n in [90,270]:
        near=d[n-12:n-3]+d[n+4:n+13]
        assert max(d[n-2:n+4])<2.5*statistics.median(near)+1.2,(i,n,near,d[n-2:n+4])
print("PASS 3600 Metal frames at 30 Hz, local handoffs and endings")
