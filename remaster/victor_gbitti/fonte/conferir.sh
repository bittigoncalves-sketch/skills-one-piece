#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
ffmpeg -nostdin -v error -xerror -i duelo.mp4 -map 0:v -map 0:a -f null -
ffmpeg -v error -y -i duelo.mp4 -vf "select='eq(n,64)+eq(n,194)+eq(n,257)+eq(n,346)+eq(n,450)+eq(n,553)+eq(n,623)+eq(n,703)+eq(n,842)+eq(n,936)+eq(n,1041)+eq(n,1175)+eq(n,1228)+eq(n,1468)+eq(n,1953)+eq(n,2589)+eq(n,2645)+eq(n,2688)',scale=480:-2,tile=3x6" -frames:v 1 -q:v 2 quadros.jpg
sha256sum duelo.blend duelo.glb duelo.mp4 duelo.wav ROTEIRO.md quadros.jpg percurso.svg validacao/posicoes.json >validacao/sha256.txt
sha256sum -c validacao/sha256.txt
