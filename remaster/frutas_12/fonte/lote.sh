#!/bin/bash
# Um processo independente por lote. A base nunca é salva por cima.
set -eu
cd "$(dirname "$0")"
export PYTHONDONTWRITEBYTECODE=1 OPENBLAS_NUM_THREADS=1
exec blender -b --factory-startup -noaudio -t 3 --python gerar.py -- "$@"
