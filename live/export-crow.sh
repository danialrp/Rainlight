#!/bin/bash
set -eo pipefail
cd "$(dirname "$0")"
b="${1:-$PWD/Rainlight.app}/Contents/MacOS/Rainlight"
d=../scratch/live/v63
mkdir -p "$d" preview
draw() { "$b" --akatsuki "$1" "$2" "$3" "$4" 0 63 "$5"; }
encode() {
  ffmpeg -v error -nostdin -y -f rawvideo -pix_fmt bgra -framerate 30 -video_size "$1" -i pipe:0 -an -vf "$2,scale=out_color_matrix=bt709" -pix_fmt yuv420p -colorspace bt709 -color_primaries bt709 -color_trc bt709 -c:v libx264 -preset veryfast -threads 4 -crf 14 "$d/$3.mp4"
}
draw 768 768 1 3.94 151 | ffmpeg -v error -y -f rawvideo -pix_fmt bgra -video_size 768x768 -i pipe:0 -frames:v 1 preview/Crow-v6.3.png
draw 3840 2160 120 0 10 | encode 3840x2160 'crop=1280:720:570:762' coat
draw 1280 1280 90 2.13 151 | encode 1280x1280 'crop=1280:720:0:310' close
draw 1280 720 180 0 83 | encode 1280x720 'null' sky
printf "file 'coat.mp4'\nfile 'close.mp4'\nfile 'sky.mp4'\n" >"$d/list.txt"
ffmpeg -v error -y -f concat -safe 1 -i "$d/list.txt" -c copy -movflags +faststart "$d/crow.mp4"
test "$(ffprobe -v error -select_streams v:0 -show_entries stream=nb_frames -of csv=p=0 "$d/crow.mp4")" = 390
ffmpeg -v error -xerror -i "$d/crow.mp4" -f null -
mv "$d/crow.mp4" preview/Crow-v6.3.mp4
