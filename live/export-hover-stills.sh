#!/bin/bash
set -eo pipefail
cd "$(dirname "$0")/.."
out=live/preview/v68
b="${1:-$PWD/live/Rainlight.app}/Contents/MacOS/Rainlight"
still() {
 "$b" --akatsuki "$1" "$2" 1 "$3" 0 63 "$4" | ffmpeg -v error -nostdin -y -f rawvideo -pix_fmt bgra -video_size "$1x$2" -i pipe:0 -vf "$5" -q:v 1 -frames:v 1 "$out/$6.jpg"
}
still 3840 2160 5.94 171 null Konan-4K
still 1080 1080 2.31 150 crop=936:780:72:170 Crow
still 3840 2160 2.45 170 crop=620:670:255:302 Kakuzu
still 3840 2160 2.55 165 crop=620:670:2940:186 Zetsu
ffmpeg -v error -nostdin -y -i "$out/Konan-4K.jpg" -i "$out/Crow.jpg" -i "$out/Kakuzu.jpg" -i "$out/Zetsu.jpg" -filter_complex '[0:v]crop=2496:1440:1192:20,scale=1500:866[top];[1:v]scale=600:500[a];[2:v]crop=600:666,scale=450:500[b];[3:v]crop=600:666,scale=450:500[c];[a][b][c]hstack=inputs=3[bottom];[top][bottom]vstack=inputs=2' -q:v 1 -frames:v 1 "$out/Review.jpg"
