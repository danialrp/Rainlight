#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
bundle="${1:-$PWD/Rainlight.app}"
bin="$bundle/Contents/MacOS/Rainlight"
tmp=../scratch/live/v63
mkdir -p "$tmp" preview
verify_film(){
 test "$(ffprobe -v error -select_streams v:0 -show_entries stream=nb_frames -of csv=p=0 "$1")" = "$2"
 ffmpeg -v error -xerror -i "$1" -f null -
}
if [[ "${2:-}" == reactions ]];then
 {
   "$bin" --akatsuki 1920 1080 720 0 0 63 0
   for i in 80 81 2 33 83 86 89;do
      "$bin" --akatsuki 1920 1080 180 0 0 63 "$i"
   done
 } | ffmpeg -nostdin -v error -y -f rawvideo -pix_fmt bgra -video_size 1920x1080 -framerate 30 -i pipe:0 -an -vf scale=out_color_matrix=bt709 -colorspace bt709 -color_primaries bt709 -color_trc bt709 -c:v libx264 -threads 4 -crf 17 -preset veryfast -pix_fmt yuv420p -movflags +faststart "$tmp/signature.mp4"
 verify_film "$tmp/signature.mp4" 1980
 mv "$tmp/signature.mp4" preview/Akatsuki-v6.3-Reactions.mp4
 exit
fi
"$bin" --akatsuki 3840 2160 2160 0 0 63 120 | ffmpeg -nostdin -v error -y -f rawvideo -pix_fmt bgra -video_size 3840x2160 -framerate 30 -i pipe:0 -an -vf scale=out_color_matrix=bt709 -colorspace bt709 -color_primaries bt709 -color_trc bt709 -c:v hevc_videotoolbox -tag:v hvc1 -b:v 50M -pix_fmt yuv420p -movflags +faststart "$tmp/secrets4K.mp4"
verify_film "$tmp/secrets4K.mp4" 2160
ffmpeg -nostdin -v error -y -i "$tmp/secrets4K.mp4" -an -vf scale=1920:1080:flags=lanczos -c:v libx264 -crf 17 -preset veryfast -threads 6 -pix_fmt yuv420p -movflags +faststart "$tmp/secrets.mp4"
verify_film "$tmp/secrets.mp4" 2160
mv "$tmp/secrets4K.mp4" preview/Akatsuki-v6.3-4K.mp4
mv "$tmp/secrets.mp4" preview/Akatsuki-v6.3-Secrets.mp4
