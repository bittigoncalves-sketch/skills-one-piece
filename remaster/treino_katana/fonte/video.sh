#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp="$(mktemp -d)"
g++ -O3 -std=c++17 -fopenmp fonte/estudio.cpp -o "$tmp/estudio"
font=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf
filtro="drawbox=x=54:y=42:w=6:h=40:color=0x17ebdf:t=fill"
titulos=("CLIQUE    COMBO BÁSICO" "Z    CORTE À DISTÂNCIA" "X    RAJADA DE CORTES" "C    CORTE GIGANTE" "V    DANÇA RELÂMPAGO" "GUARDA    10 SEGUNDOS" "IDLE    FLOREIO" "IDLE    APOIO" "IDLE    DESCANSO")
cortes=(0 72 126 180 248 336 636 762 912 1123)
for i in 0 1 2 3 4 5 6 7 8; do
    filtro+=",drawtext=fontfile=$font:text='${titulos[i]}':x=80:y=46:fontsize=33:fontcolor=0xefffff:enable='between(n,${cortes[i]},$((cortes[i+1]-1)))'"
done
OMP_NUM_THREADS=6 "$tmp/estudio" /tmp/katana_pranchas.bin | ffmpeg -nostdin -y -hide_banner -loglevel error -f rawvideo -pix_fmt rgb24 -s:v 1600x900 -framerate 30 -i - -vf "$filtro,scale=1280:720:flags=lanczos" -an -c:v libx264 -threads 5 -crf 15 -preset veryfast -pix_fmt yuv420p -movflags +faststart katana.mp4
# O vídeo de revisão usa os mesmos quadros a um terço da velocidade, sem interpolar o fio.
ffmpeg -v error -y -i katana.mp4 -vf 'setpts=3*PTS' -an -fps_mode vfr -c:v libx264 -preset veryfast -threads 5 -crf 15 -movflags +faststart katana_lenta.mp4
ffmpeg -v error -y -i katana.mp4 -vf "select='eq(n,0)+eq(n,15)+eq(n,29)+eq(n,52)+eq(n,95)+eq(n,104)+eq(n,143)+eq(n,169)+eq(n,213)+eq(n,226)+eq(n,315)+eq(n,304)',scale=500:-2,tile=3x4" -frames:v 1 previa.png
ffmpeg -v error -y -ss 21.2 -i katana.mp4 -an -c:v libx264 -crf 15 -threads 5 -preset veryfast -movflags +faststart idle.mp4
ffmpeg -v error -y -i katana.mp4 -vf "select='eq(n,425)+eq(n,658)+eq(n,680)+eq(n,720)+eq(n,789)+eq(n,837)+eq(n,875)+eq(n,944)+eq(n,972)+eq(n,1030)+eq(n,1080)+eq(n,1112)',scale=500:-2,tile=3x4" -frames:v 1 idle.png
