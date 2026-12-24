#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
ffmpeg -nostdin -v error -xerror -i duelo.mp4 -map 0:v -map 0:a -f null -
ffmpeg -v error -y -i duelo.mp4 -vf "select='eq(n,64)+eq(n,194)+eq(n,259)+eq(n,346)+eq(n,460)+eq(n,637)+eq(n,768)+eq(n,1002)+eq(n,1044)+eq(n,1105)+eq(n,1185)+eq(n,1390)+eq(n,1578)+eq(n,1615)+eq(n,1766)+eq(n,1825)+eq(n,1934)+eq(n,1986)+eq(n,2009)+eq(n,2029)+eq(n,2073)+eq(n,2199)+eq(n,2320)+eq(n,2432)+eq(n,2589)+eq(n,2644)+eq(n,2688)',scale=480:-2,tile=3x9" -frames:v 1 -q:v 2 quadros.jpg
# TRECHO
# Destaque contínuo com fogo, mana, pousos e o cruzamento final.
ffmpeg -nostdin -y -v error -ss 55.8 -i duelo.mp4 -t 16.5 -map 0:v:0 -map 0:a:0 -map_chapters -1 -map_metadata -1 -vf 'fade=in:d=0.12,fade=out:st=16.3:d=0.2' -af 'afade=t=in:d=0.10,afade=t=out:st=16.25:d=0.25' -c:v libx264 -crf 15 -preset fast -threads 8 -pix_fmt yuv420p -c:a aac -aac_coder fast -b:a 320k -movflags +faststart paredes.mp4
ffmpeg -nostdin -v error -xerror -i paredes.mp4 -map 0:v -map 0:a -f null -
ffmpeg -nostdin -loglevel info -i duelo.mp4 -vn -af ebur128=peak=true -f null - 2>&1 |tail -13 >validacao/nivel.txt
sha256sum paredes.mp4 validacao/energia.json duelo.blend duelo.glb duelo.mp4 duelo.wav ROTEIRO.md quadros.jpg percurso.svg validacao/posicoes.json >validacao/sha256.txt
sha256sum -c validacao/sha256.txt
