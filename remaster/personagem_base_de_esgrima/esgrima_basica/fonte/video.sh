#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp="$(mktemp -d)"
g++ -O3 -std=c++17 -fopenmp fonte/estudio.cpp -o "$tmp/estudio"
font=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf
filtro="drawbox=x=54:y=42:w=6:h=40:color=0x17ebdf:t=fill"
titulos=("01    DIREITA" "02    ESQUERDA" "03    DE CIMA  •  DUAS MÃOS" "04    DE BAIXO" "Z    CORTE À DISTÂNCIA" "X    SEQUÊNCIA DE CORTES" "C    CORTE GIGANTE  •  DUAS MÃOS" "V    COMBO RELÂMPAGO")
cortes=(0 29 58 87 116 164 226 289 362)
for i in 0 1 2 3 4 5 6 7; do
    filtro+=",drawtext=fontfile=$font:text='${titulos[i]}':x=80:y=46:fontsize=33:fontcolor=0xefffff:enable='between(n,${cortes[i]},$((cortes[i+1]-1)))'"
done
OMP_NUM_THREADS=6 "$tmp/estudio" /tmp/esgrima_pranchas.bin | ffmpeg -nostdin -y -hide_banner -loglevel error -f rawvideo -pix_fmt rgb24 -s:v 1600x900 -framerate 45 -i - -vf "$filtro,scale=1280:720:flags=lanczos" -an -c:v libx264 -threads 5 -crf 15 -preset veryfast -pix_fmt yuv420p -movflags +faststart esgrima.mp4
# O vídeo de revisão usa os mesmos quadros a um terço da velocidade, sem interpolar o fio.
ffmpeg -v error -y -i esgrima.mp4 -vf 'setpts=3*PTS' -an -fps_mode vfr -c:v libx264 -preset veryfast -threads 5 -crf 15 -movflags +faststart esgrima_lenta.mp4
ffmpeg -v error -y -i esgrima.mp4 -vf "select='eq(n,14)+eq(n,16)+eq(n,43)+eq(n,71)+eq(n,103)+eq(n,147)+eq(n,196)+eq(n,201)+eq(n,267)+eq(n,305)+eq(n,328)+eq(n,339)',scale=520:-2,tile=3x4" -frames:v 1 previa.png
