#!/bin/bash
set -eo pipefail
cd "$(dirname "$0")"
b="${1:-$PWD/Rainlight.app}/Contents/MacOS/Rainlight"
d=../scratch/live/v65
mkdir -p "$d" preview
for e in 21 111; do
    "$b" --akatsuki 3840 2160 1 2.25 0 63 "$e" | ffmpeg -v error -y -f rawvideo -pix_fmt bgra -video_size 3840x2160 -i pipe:0 -vf 'crop=654:1184:2114:812' -frames:v 1 "$d/still$e.png"
done
ffmpeg -v error -y -i "$d/still21.png" -i "$d/still111.png" -filter_complex '[0:v]pad=iw+6:ih:0:0:color=0x111222[l];[l][1:v]hstack,scale=820:-2:flags=lanczos' -frames:v 1 preview/Konan-v6.5.png
{
    "$b" --akatsuki 2560 1440 120 0 0 63 21
    for e in 111 4; do "$b" --akatsuki 2560 1440 180 0 0 63 "$e"; done
} | ffmpeg -nostdin -v error -y -f rawvideo -pix_fmt bgra -framerate 30 -video_size 2560x1440 -i pipe:0 -an -vf 'crop=816:816:1210:532,scale=out_color_matrix=bt709' -pix_fmt yuv420p -colorspace bt709 -color_primaries bt709 -color_trc bt709 -c:v libx264 -threads 4 -preset veryfast -crf 15 -movflags +faststart "$d/konan.mp4"
test "$(ffprobe -v error -select_streams v:0 -show_entries stream=nb_frames -of csv=p=0 "$d/konan.mp4")" = 480
ffmpeg -v error -xerror -i "$d/konan.mp4" -f null -
mv "$d/konan.mp4" preview/Konan-v6.5.mp4
