#!/bin/bash
set -eo pipefail
cd "$(dirname "$0")"
bundle="${1:-$PWD/Rainlight.app}"
export bundle
codesign --verify --strict "$bundle"
cmp ../base/v05/Plate-3840.png "$bundle/Contents/Resources/Plate.png"
python3 - <<'PY'
import os, subprocess
def render(mode,t=0,light=0,w=960,h=540):
    f=subprocess.check_output([os.environ["bundle"]+"/Contents/MacOS/Rainlight",mode,str(w),str(h),"1",str(t),str(light)])
    assert len(f)==w*h*4
    return f
a=render("--akatsuki")
def diff(x,y):
    return sum(abs(p-q) for p,q in zip(x[::4],y[::4]))/(len(x)//4)
assert min(a[3::4]) == 255
assert a==render("--akatsuki")==render("--akatsuki",0,1)
for name,f in [("motion",render("--akatsuki",1.5)),("later",render("--akatsuki",6)),("city",render("--demo"))]:
    delta=diff(a,f)
    assert delta > .2
    print(name,round(delta,3))
alpha=render("--alpha")[3::4]
assert min(alpha)==0 and max(alpha)>50
for w,h in [(3456,2234),(3840,2160)]:
    f=render("--akatsuki",2,0,w,h)
    assert min(f[3::4])==255
    print(w,h,"ok")
PY
"$bundle/Contents/MacOS/Rainlight" --test-window
