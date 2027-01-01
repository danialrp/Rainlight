"""Regression tests for the rainy Blood Moon look using the release Metal renderer."""
from pathlib import Path
import subprocess as sp
import sys

app = Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).parent/'Rainlight.app'
exe = app/'Contents/MacOS/Rainlight'
w, h = 960, 540

def render(mode, t, cue=23, legacy_light=0, frames=1):
    result = sp.check_output([exe, mode, str(w), str(h), str(frames), str(t),
                              str(legacy_light), '63', str(cue)])
    assert len(result)==4*w*h*frames
    return result

for token in [b'open-meteo', b'URLSession', b'weatherTown', b'skyMode', b'Follow Mac Clock', b'distantLightning']:
    assert token not in exe.read_bytes(), token
# Reference counts from 6.10 Blood Moon with moving clouds, including the dark cloud at 24 s.
for t, expected in [(0,4510), (2.84,4548), (6,4415), (12,4472), (18,4241), (24,3346)]:

    ref=render('--akatsuki', t)
    # Inner lunar disc, no skyline or heads.
    samples=[4*(y*w+x) for y in range(26,95) for x in range(446,512)]
    red=sum(ref[i+2]>ref[i]+60 and ref[i+2]>ref[i+1]+60 for i in samples)
    assert abs(red-expected)<len(samples)*0.01, (t, red)
    # Retired dry, day/night, midnight and dimming overrides must be inert.
    cue={0:22, 2.84:41, 6:40, 12:44, 18:42, 24:88}[t]
    assert render('--akatsuki', t, cue, 1)==ref, (t, cue)
    if t==2.84:
        assert render('--akatsuki', t, 43)==ref
        assert render('--akatsuki', t, 90)==ref
    print('red moon samples', red, '/', len(samples), 'at', t, 'legacy cue', cue, 'inert')
for t in (0, 2.84, 6, 12, 18, 24, 30.37, 43200):
    alpha=render('--alpha', t, frames=2)[3::4]
    a,b=alpha[:w*h],alpha[w*h:]
    # Upper field, above the thick mist. Detect both streaks and their movement.
    assert min(sum(x>35 for x in f[:w*h//2]) for f in (a,b))>150, t
    assert sum(abs(x-y)>35 for x,y in zip(a[:w*h//2],b[:w*h//2]))>150, t
print("PASS fixed grade, red moon, moving rain and no weather client")
