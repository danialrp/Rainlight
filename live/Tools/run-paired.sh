#!/bin/bash
# Both benchmark executables use the same Swift driver. Keep the desktop active throughout.
set -euo pipefail
d=$1
out=$2
for key in before1 final1 final2 before2 before3 final3; do
    "$d/${key%?}/Bench.app/Contents/MacOS/Rainlight" --bench >"$out/$key.log"
    echo "$key $(date -u)"
done
