#!/bin/bash
set -eo pipefail
cd "$(dirname "$0")"
mkdir -p ../scratch/live/atmosphere
out=../scratch/live/atmosphere/sky.mp4
ffmpeg -v error -nostdin -y -t 12 -i preview/Akatsuki-Base-v6-4K.mp4 -filter_complex \
"[0:v]split=4[l][m][r][w];[l]crop=420:924:0:76,scale=270:594,setsar=1,pad=274:594:0:0:0x090f18[L];[m]crop=1100:726:1370:0,scale=900:594,setsar=1,pad=904:594:0:0:0x090f18[M];[r]crop=420:924:3420:70,scale=270:594,setsar=1[R];[L][M][R]hstack=3,pad=1448:598:0:0:0x090f18[sky];[w]crop=2058:256:1672:1904,scale=1448:180,setsar=1[splash];[sky][splash]vstack=2[detail]" \
-map '[detail]' -an -c:v libx264 -threads 5 -pix_fmt yuv420p -crf 15 -preset veryfast -movflags +faststart "$out"
test "$(ffprobe -v error -select_streams v:0 -show_entries stream=nb_frames -of csv=p=0 "$out")" = 360
ffmpeg -v error -xerror -i "$out" -f null -
mv "$out" preview/Akatsuki-Environment-v6.mp4
