#!/bin/bash
set -eo pipefail
cd "$(dirname "$0")"
mkdir -p preview ../scratch/live/akatsuki
bundle="${1:-$PWD/Rainlight.app}"
"$bundle/Contents/MacOS/Rainlight" --akatsuki 3840 2160 720 |
  ffmpeg -nostdin -v error -y -f rawvideo -pix_fmt bgra -video_size 3840x2160 -framerate 30 -i pipe:0 \
    -an -vf scale=out_color_matrix=bt709 -colorspace bt709 -color_primaries bt709 -color_trc bt709 \
    -c:v hevc_videotoolbox -tag:v hvc1 -b:v 48M -pix_fmt yuv420p -movflags +faststart ../scratch/live/akatsuki/master.mp4
ffmpeg -nostdin -v error -y -i ../scratch/live/akatsuki/master.mp4 -an -vf scale=1920:1080:flags=lanczos -c:v libx264 -crf 15 -preset veryfast -threads 6 -pix_fmt yuv420p -movflags +faststart ../scratch/live/akatsuki/review.mp4
for name in master review; do
 file=../scratch/live/akatsuki/$name.mp4
 count=$(ffprobe -v error -select_streams v:0 -show_entries stream=nb_frames -of csv=p=0 "$file")
 test "$count" = 720
 ffmpeg -v error -xerror -i "$file" -f null -
done
mv ../scratch/live/akatsuki/master.mp4 preview/Akatsuki-Base-v6-4K.mp4
mv ../scratch/live/akatsuki/review.mp4 preview/Akatsuki-Base-v6-preview.mp4
