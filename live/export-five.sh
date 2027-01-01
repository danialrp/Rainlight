#!/bin/bash
set -eo pipefail
cd "$(dirname "$0")"
bundle="${1:-$PWD/Rainlight.app}"
bin="$bundle/Contents/MacOS/Rainlight"
dir=../scratch/live/v5
mkdir -p preview "$dir"
verify_movie(){
  test "$(ffprobe -v error -select_streams v:0 -show_entries stream=nb_frames -of csv=p=0 "$1")" = "$2"
  ffmpeg -v error -xerror -i "$1" -f null -
}
{
 "$bin" --akatsuki 3840 2160 1260 0 0 63 38
 "$bin" --akatsuki 3840 2160 330 0 0 63 39
} | ffmpeg -nostdin -v error -y -f rawvideo -pix_fmt bgra -video_size 3840x2160 -framerate 30 -i pipe:0 -an -vf scale=out_color_matrix=bt709 -colorspace bt709 -color_primaries bt709 -color_trc bt709 -c:v hevc_videotoolbox -tag:v hvc1 -b:v 52M -pix_fmt yuv420p -movflags +faststart "$dir/master.mp4"
verify_movie "$dir/master.mp4" 1590
ffmpeg -nostdin -v error -y -i "$dir/master.mp4" -an -vf scale=1920:1080:flags=lanczos -c:v libx264 -crf 17 -preset veryfast -threads 6 -pix_fmt yuv420p -movflags +faststart "$dir/tour.mp4"
verify_movie "$dir/tour.mp4" 1590
mv "$dir/master.mp4" preview/Akatsuki-Legacy-v6-4K.mp4
mv "$dir/tour.mp4" preview/Akatsuki-Legacy-v6-Tour.mp4
