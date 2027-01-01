#!/bin/bash
# Render the README frames offscreen. Do not capture the user's desktop.
set -euo pipefail
cd "$(dirname "$0")/../.."
exe="$PWD/live/Rainlight.app/Contents/MacOS/Rainlight"
out=docs/images
mkdir -p "$out" scratch/gallery
frame() {
  "$exe" --akatsuki 1920 1080 1 "$2" 0 63 "$3" |
    ffmpeg -nostdin -loglevel error -y -f rawvideo -pix_fmt bgra -video_size 1920x1080 -i pipe:0 \
      -frames:v 1 -q:v 2 -pix_fmt yuvj444p "$out/$1.jpg"
}
frame blood-moon 2.84 23
frame konan 2.92 111
frame susanoo 2.85 93
frame crows 3.2 1
frame shinra-tensei 1.47 2
(cd scratch/gallery && "$exe" --studio-test)
for name in 0-cast 1-scene; do
  ffmpeg -nostdin -loglevel error -y -i "scratch/gallery/studio-${name%%-*}.png" \
    -vf scale=1000:-2 -frames:v 1 "$out/studio-${name#*-}.png"
done
