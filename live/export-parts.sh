#!/bin/bash
set -eo pipefail
cd "$(dirname "$0")"
b="${1:-$PWD/Rainlight.app}"
dir=../base/v05/layers
mkdir -p "$dir"
i=60
for name in Itachi Kisame Nagato Hidan Pain Zetsu Tobi Sasori Orochimaru Deidara Kakuzu Konan Environment; do
 "$b/Contents/MacOS/Rainlight" --akatsuki 3840 2161 1 0 0 0 "$i" | ffmpeg -v error -nostdin -y -f rawvideo -pix_fmt bgra -video_size 3840x2161 -i pipe:0 -frames:v 1 -pix_fmt rgba "$dir/$name.png"
 i=$((i+1))
done
ffmpeg -v error -y -pattern_type glob -i "$dir/*.png" -vf 'scale=324:182,tile=4x4:padding=4:color=0x29434a' -frames:v 1 ../scratch/live/v5/atlas.png
