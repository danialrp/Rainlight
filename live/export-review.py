"""Render every cue in the motion suite, keep true 30 fps and a seek index."""
from pathlib import Path
import subprocess as sp,sys,json
d=Path(__file__).resolve().parent
exe=(Path(sys.argv[1]).resolve() if len(sys.argv)>1 else d/'Rainlight.app')/'Contents/MacOS/Rainlight'
out=d/'preview'/'v611'
out.mkdir(parents=True,exist_ok=True)
temp=d.parent/'scratch/live/v611/reel'
temp.mkdir(parents=True,exist_ok=True)
newest=max([exe.stat().st_mtime]+[p.stat().st_mtime for p in (exe.parents[1]/"Resources").iterdir()])
clips=[*range(10,22),*range(100,112),*range(1,6),*range(30,38),80,81,83,6,7,*range(84,88),89,91,92,8,93]
index=[]
frames=0
for e in clips:
    sec=4 if 10<=e<=21 else {6:1.6,7:3.1,37:11,85:2.3,87:18}.get(e,6)
    n=round(30*sec)
    dest=temp/f'{e}.mp4'
    index.append([e,frames/30,sec])
    frames+=n
    w,h=(1600,900)
    def count(f):
        return int(sp.check_output(['ffprobe','-v','error','-select_streams','v:0','-show_entries','stream=nb_frames','-of','csv=p=0',str(f)]))
    print(e,sec,frames,flush=True)
    if dest.exists() and dest.stat().st_mtime>newest and count(dest)==n: continue
    with sp.Popen([str(exe),'--akatsuki',str(w),str(h),str(n),'0','0','63',str(e)],stdout=sp.PIPE) as p:
        sp.run(['ffmpeg','-nostdin','-y','-loglevel','error','-f','rawvideo','-framerate','30','-pix_fmt','bgra','-video_size',f'{w}x{h}','-i','pipe:0','-vf','scale=out_color_matrix=bt709','-pix_fmt','yuv420p','-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709','-an','-c:v','libx264','-threads','4','-preset','veryfast','-crf','18','-g','30',str(dest)],stdin=p.stdout,check=True)
        assert p.wait()==0 and count(dest)==n
(temp/'files.txt').write_text(''.join(f"file '{e}.mp4'\n" for e in clips))
sp.run(['ffmpeg','-loglevel','error','-y','-f','concat','-safe','1','-i',str(temp/'files.txt'),'-c','copy','-movflags','+faststart',str(temp/'review.mp4')],check=True)
assert count(temp/'review.mp4')==frames
sp.run(['ffmpeg','-v','error','-xerror','-i',str(temp/'review.mp4'),'-f','null','-'],check=True)
(temp/'review.mp4').replace(out/'Rainlight.mp4')
(out/'index.json').write_text(json.dumps(index))
print('OK',len(index),frames,frames/30,flush=True)
