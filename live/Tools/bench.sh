#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
src=${1:-Sources}
app=${2:-Rainlight.app}
dest=${3:-../scratch/live/v611/bench}
mkdir -p "$dest"
mkdir -p "$dest/Bench.app"
cp -R "$app/." "$dest/Bench.app/"
cp "$src"/*.metal "$dest/Bench.app/Contents/Resources/"
sed '/let engine = try Engine()/a\
    if args.contains("--memory") {try engine.inspectMemory();exit(0)}\
    if args.contains("--bench") {try engine.benchmark();exit(0)}
' "$src/main.swift" >"$dest/main.swift"
units=()
for file in "$src"/*.swift; do [[ "$file" == */main.swift ]] || units+=("$file");done
if [[ -f "$src/Playback.swift" ]]; then
    # The benchmark workload is shared. Preference assertions belong to the tested version.
    units+=("$src/../Tools/ResourceChecks.swift")
    sed -i '' '/let engine = try Engine()/a\
    if args.contains("--resources") {try engine.checkResources();exit(0)}
' "$dest/main.swift"
fi
xcrun swiftc -swift-version 5 -O -j 5 -module-cache-path ../scratch/live/v611/Modules "${units[@]}" "$dest/main.swift" Tools/Bench.swift Tools/Memory.swift -o "$dest/Bench.app/Contents/MacOS/Rainlight"
codesign --force --sign - "$dest/Bench.app"
"$dest/Bench.app/Contents/MacOS/Rainlight" "${4:---bench}"
