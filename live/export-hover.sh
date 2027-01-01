#!/bin/bash
set -eo pipefail
cd "$(dirname "$0")"
b="${1:-$PWD/Rainlight.app}/Contents/MacOS/Rainlight"
d=../scratch/live/v68/render
out=preview/v68
mkdir -p "$d" "$out"
draw() { "$b" --akatsuki "$1" "$2" "$3" "$4" 0 63 "$5"; }
clip() {
  draw "$2" "$3" "$4" "$5" "$1" | ffmpeg -nostdin -y -v error -f rawvideo -framerate 30 -video_size "$2x$3" -pix_fmt bgra -i pipe:0 -vf "$6,scale=1920:1080:out_color_matrix=bt709" -an -pix_fmt yuv420p -color_primaries bt709 -colorspace bt709 -color_trc bt709 -c:v libx264 -crf 16 -preset veryfast -threads 4 -g 30 "$d/$1.mp4"
  echo "file '$1.mp4'" >>"$d/sequence.txt"
}
: > "$d/sequence.txt"
for e in 171 160 170 165; do clip "$e" 1920 1080 300 0 null; done
clip 150 1080 1080 47 1.72 'crop=1080:608:0:285'
clip 83 1920 1080 180 0 null
ffmpeg -v error -nostdin -y -f concat -safe 1 -i "$d/sequence.txt" -c copy -movflags +faststart "$out/Hover.mp4"
ffmpeg -nostdin -v error -xerror -i "$out/Hover.mp4" -f null -
test "$(ffprobe -v error -show_entries stream=nb_frames -of csv=p=0 "$out/Hover.mp4")" = 1427
