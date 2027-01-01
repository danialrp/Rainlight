#!/bin/bash
set -eo pipefail
cd "$(dirname "$0")"
b="${1:-$PWD/Rainlight.app}/Contents/MacOS/Rainlight"
d=../scratch/live/v66
mkdir -p "$d" preview
"$b" --akatsuki 5016 2823 1 3.22 0 63 35 | ffmpeg -v error -y -f rawvideo -pix_fmt bgra -video_size 5016x2823 -i pipe:0 -vf 'crop=1152:648:2784:552' -frames:v 1 preview/Serpent-v6.6.png
{
    for e in 35 108; do "$b" --akatsuki 5016 2823 180 0 0 63 "$e"; done
} | ffmpeg -nostdin -v error -y -f rawvideo -pix_fmt bgra -framerate 30 -video_size 5016x2823 -i pipe:0 -an -vf 'crop=1440:810:2634:489,scale=out_color_matrix=bt709' -pix_fmt yuv420p -colorspace bt709 -color_primaries bt709 -color_trc bt709 -c:v libx264 -threads 4 -preset veryfast -crf 14 -movflags +faststart "$d/serpent.mp4"
test "$(ffprobe -v error -select_streams v:0 -show_entries stream=nb_frames -of csv=p=0 "$d/serpent.mp4")" = 360
ffmpeg -v error -xerror -i "$d/serpent.mp4" -f null -
mv "$d/serpent.mp4" preview/Serpent-v6.6.mp4
