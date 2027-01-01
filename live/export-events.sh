#!/bin/bash
set -eo pipefail
cd "$(dirname "$0")"
bundle="${1:-$PWD/Rainlight.app}"
mkdir -p preview ../scratch/live/v4
out="../scratch/live/v4/stories.mp4"
"$bundle/Contents/MacOS/Rainlight" --akatsuki 1920 1080 900 0 0 63 9 |
 ffmpeg -nostdin -v error -y -f rawvideo -pix_fmt bgra -video_size 1920x1080 -framerate 30 -i pipe:0 -an -vf scale=out_color_matrix=bt709 -colorspace bt709 -color_primaries bt709 -color_trc bt709 -c:v libx264 -crf 15 -threads 6 -preset veryfast -pix_fmt yuv420p -movflags +faststart "$out"
test "$(ffprobe -v error -select_streams v:0 -show_entries stream=nb_frames -of csv=p=0 "$out")" = 900
ffmpeg -v error -xerror -i "$out" -f null -
mv "$out" preview/Akatsuki-Events-v6.mp4
