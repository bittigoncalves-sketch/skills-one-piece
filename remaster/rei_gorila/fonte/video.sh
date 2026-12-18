#!/usr/bin/env bash
# Gerar a prévia com as malhas animadas do .blend, sem alterar o arquivo editável.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp="$(mktemp -d)"
geom="${1:-$tmp/posicoes.bin}"
if [ "$#" -eq 0 ]; then
    blender -b --factory-startup --python-exit-code 1 -P fonte/amostras.py -- "$geom"
fi
g++ -O3 -std=c++17 -fopenmp fonte/estudio.cpp -o "$tmp/estudio"
font=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf
filtro="drawbox=x=56:y=49:w=7:h=41:color=0xffb12b:t=fill"
titulos=("REI GORILA" "01    INVESTIDA" "02    LANÇAMENTO DE ROCHA" "03    PULO" "04    TERREMOTO")
cortes=(0 61 118 182 248 312)
for i in 0 1 2 3 4; do
    filtro+=",drawtext=fontfile=$font:text='${titulos[i]}':x=82:y=54:fontsize=34:fontcolor=0xfff4de:enable='between(n,${cortes[i]},$((cortes[i+1]-1)))'"
done
OMP_NUM_THREADS=6 "$tmp/estudio" "$geom" | ffmpeg -nostdin -y -hide_banner -loglevel warning -f rawvideo -pix_fmt rgb24 -s:v 1600x900 -framerate 30 -i - -vf "$filtro,scale=1280:720:flags=lanczos" -an -c:v libx264 -threads 5 -crf 15 -preset veryfast -pix_fmt yuv420p -movflags +faststart ataques.mp4
