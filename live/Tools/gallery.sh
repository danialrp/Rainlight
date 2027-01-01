#!/bin/bash
# Render the public gallery offscreen. Never capture the user's desktop.
set -euo pipefail
cd "$(dirname "$0")/../.."
exe="$PWD/live/Rainlight.app/Contents/MacOS/Rainlight"
out=docs/images
mkdir -p "$out" scratch/gallery
frame() {
  "$exe" --akatsuki 3840 2160 1 "$2" 0 63 "$3" |
    ffmpeg -nostdin -loglevel error -y -f rawvideo -pix_fmt bgra -video_size 3840x2160 -i pipe:0 \
      -vf "${4:-null}" -frames:v 1 -q:v 2 -pix_fmt yuvj444p "$out/$1.jpg"
}
frame blood-moon 2.84 23
frame konan 2.55 111
frame susanoo 2.85 93
frame shinra-tensei 1.47 2
# Use the original plate pixels for the close-ups. Keep the flock and
# Itachi's transformation separate so both stages are visible at page width.
frame crow-flight 2.67 83 'crop=1152:648:1376:0'
frame crows 2.633333 1 'crop=2304:1296:0:456'
frame itachi 1.87 1 'crop=1856:1044:96:658'
(cd scratch/gallery && "$exe" --studio-test)
for name in 0-cast 1-scene; do
  ffmpeg -nostdin -loglevel error -y -i "scratch/gallery/studio-${name%%-*}.png" \
    -vf scale=1000:-2 -frames:v 1 "$out/studio-${name#*-}.png"
done
