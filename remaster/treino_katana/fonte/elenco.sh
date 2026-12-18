#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
export XDG_CACHE_HOME=/tmp/katcache OMP_NUM_THREADS=4
mkdir -p /tmp/katrefs
g++ -O3 -fopenmp -std=c++17 ../mercado_fauna_e_bandos/fonte/estudio.cpp -o /tmp/katrefs/ficha
for op in aldeoes ver_aldeoes; do
 blender -b --factory-startup -t 5 --python-exit-code 1 -P fonte/$op.py --python-expr 'import os,sys;sys.stdout.flush();os._exit(0)'
done
ffmpeg -loglevel error -y -pattern_type glob -i 'aldeoes/[0-9]*.png' -vf 'select=not(mod(n\,2)),crop=580:900,scale=360:-2,tile=4x2' -frames:v 1 aldeoes/elenco.png
