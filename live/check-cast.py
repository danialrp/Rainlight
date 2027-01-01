"""Render pairs at identical time, day, weather and compare named areas with FX toggled."""
import pathlib, subprocess, sys
app=pathlib.Path(sys.argv[1]) if len(sys.argv)>1 else pathlib.Path(__file__).parent/'Rainlight.app'
exe=app/'Contents/MacOS/Rainlight'
def render(on,t):
    raw=subprocess.check_output([str(exe),'--akatsuki' if on else '--baseline','1672','941','1',str(t)])
    assert len(raw)==1672*941*4
    return raw
def differences(a,b,rect):
    x0,y0,x1,y1=rect
    count=peak=0
    for y in range(y0,y1):
        for x in range(x0,x1):
            j=4*(1672*y+x)
            v=max(abs(a[j+k]-b[j+k]) for k in range(3))
            count+=int(v>12)
            peak=max(v,peak)
    return (count,peak)
areas=[
('Itachi',(401,440,479,469)),('Kisame',(316,66,426,224)),
('Nagato',(732,194,768,219)),('Hidan',(100,690,154,739)),
('Pain',(744,380,836,402)),('Zetsu',(1317,111,1510,292)),
('Tobi',(1176,181,1271,273)),('Sasori',(1191,660,1317,768)),
('Orochimaru',(996,199,1052,219)),('Deidara',(1540,404,1668,606)),
('Kakuzu',(228,196,298,215)),('Konan',(902,347,1080,564))]
for i in range(6):
    t=i*4+1.85
    a=render(True,t)
    b=render(False,t)
    for name,rect in areas[2*i:2*i+2]:
        count,peak=differences(a,b,rect)
        print(name,count,peak)
        assert count>10 and peak>24, name
    assert differences(a,b,(60,25,160,90))==(0,0)
    # At 1.85 s the radial wave reaches 560 px, i.e. y=910 at the centre.
    water=differences(a,b,(650,905,920,934))
    print("water",i,water)
    if i==2:
        assert water[0]>10
        assert differences(a,b,(650,668,920,693))==(0,0)
    else:
        assert water==(0,0)
for t in [.02,4,8,12,16,20,24]:
    a=render(True,t)
    b=render(False,t)
    assert differences(a,b,(390,430,492,472))==(0,0)
print('12 cues, neutral transitions and unaffected regions passed')
