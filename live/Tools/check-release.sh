#!/bin/bash
# Usage: bash Tools/check-release.sh /absolute/path/Rainlight.app output-directory
set -euo pipefail
app="$(cd "$1" && pwd)"
mkdir -p "$2/logs"
out="$(cd "$2" && pwd)"
cd "$(dirname "$0")/.."
run() {
    local name=$1
    shift
    if "$@" >"$out/logs/$name.log" 2>&1; then
        echo "$name PASS"
    else
        echo "$name ERROR"
        tail -8 "$out/logs/$name.log"
        return 1
    fi
}
suite() {
    for name in "$@"; do run "$name" python3 -u "check-$name.py" "$app"; done
}
run director "$app/Contents/MacOS/Rainlight" --test-director
suite fixed
run desktop bash check.sh "$app"
suite art serpent cast konan props faces layers & a=$!
suite events six five pointer windows transitions environment & b=$!
suite motion mantle & c=$!
suite hover & d=$!
failure=0
for pid in $a $b $c $d; do wait "$pid" || failure=1; done
exit "$failure"
