#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
export XDG_CACHE_HOME=/tmp/katcache OMP_NUM_THREADS=6
g++ -O3 -fopenmp -std=c++17 fonte/outros.cpp -o /tmp/katcache/ver
for i in "$@";do
 blender -b --factory-startup -t 5 --python-exit-code 1 -P fonte/prever_extras.py --python-expr 'import os,sys;sys.stdout.flush();os._exit(0)' -- "$i"
 /tmp/katcache/ver /tmp/${i}_pranchas.bin | ffmpeg -nostdin -y -loglevel error -f rawvideo -pix_fmt rgb24 -s:v 1600x900 -framerate 30 -i - -vf scale=1152:648 -an -c:v libx264 -threads 4 -crf 15 -preset veryfast -pix_fmt yuv420p -movflags +faststart $i.mp4
 f="5 24 29 69 77 84 117 125 142 189 201 210"
 if [[ $i == morgan ]];then f="12 24 32 71 81 88 134 143 147 180 209 235";fi
 filter=$(printf 'eq(n,%s)+' $f)
 ffmpeg -v error -y -i $i.mp4 -vf "select='${filter%+}',scale=400:-2,tile=3x4" -frames:v 1 $i.png
done
