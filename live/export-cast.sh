#!/bin/bash
set -eo pipefail
cd "$(dirname "$0")"
bundle="${1:-$PWD/Rainlight.app}"
bin="$bundle/Contents/MacOS/Rainlight"
tmp=../scratch/live/v67/portraits
mkdir -p "$tmp" preview
# Every cue is a four-second shot. Render the geometry directly into a square
# viewport instead of magnifying a compressed desktop video.
for i in {0..11}; do
 "$bin" --detail 720 720 120 "$i" | ffmpeg -nostdin -v error -y -f rawvideo -pixel_format bgra -video_size 720x720 -framerate 30 -i pipe:0 -an -vf scale=out_color_matrix=bt709 -colorspace bt709 -color_primaries bt709 -color_trc bt709 -c:v libx264 -pix_fmt yuv420p -preset veryfast -crf 13 -threads 4 "$tmp/c$i.mp4"
done
: >"$tmp/join.txt"
for i in {0..5}; do
 ffmpeg -nostdin -v error -y -i "$tmp/c$((2*i)).mp4" -i "$tmp/c$((2*i+1)).mp4" -filter_complex '[0:v]pad=724:720:0:0:color=0x0b0e13[left];[left][1:v]hstack=inputs=2' -c:v libx264 -crf 14 -preset veryfast -threads 5 -an -pix_fmt yuv420p "$tmp/p$i.mp4"
 echo "file 'p$i.mp4'" >>"$tmp/join.txt"
done
ffmpeg -nostdin -v error -y -f concat -safe 1 -i "$tmp/join.txt" -c copy -movflags +faststart "$tmp/Characters.mp4"
test "$(ffprobe -v error -select_streams v:0 -show_entries stream=nb_frames -of csv=p=0 "$tmp/Characters.mp4")" = "720"
ffmpeg -v error -xerror -i "$tmp/Characters.mp4" -f null -
mv "$tmp/Characters.mp4" preview/Akatsuki-Characters-v6.7.mp4
