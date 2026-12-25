#!/bin/bash
# Executar no repositório de origem. Cada operação substitui só suas saídas.
set -eu
cd "$(dirname "$0")/.."
export OM_TMP="${OM_TMP:-/tmp/ocean_trailer_$USER}"
mkdir -p "$OM_TMP" validacao
export XDG_CACHE_HOME="$OM_TMP/cache"
export XDG_DATA_HOME="$OM_TMP/dados" XDG_CONFIG_HOME="$OM_TMP/config"
case "${1:-ajuda}" in
  montar)
    "${PYTHON_BLENDER:-$HOME/opt/blender/5.2/python/bin/python3.13}" fonte/som.py
    blender -b -noaudio --factory-startup --python-exit-code 1 -P fonte/montar.py
    ;;
  exportar)
    blender -b -noaudio --factory-startup trailer.blend --python-exit-code 1 -P fonte/exportar.py
    ;;
  render)
    blender -b -noaudio --factory-startup trailer.blend --python-exit-code 1 -P ../fonte/render.py -- filme "${2:-1}" "${3:-818}"
    ;;
  video)
    python3 fonte/video.py
    ;;
  validar)
    blender -b -noaudio --factory-startup trailer.blend --python-exit-code 1 -P fonte/verificar.py
    mkdir -p "$OM_TMP/godot"
    printf 'config_version=5\n' > "$OM_TMP/godot/project.godot"
    "${GODOT:-$HOME/Downloads/Godot_v4.6.3-stable_linux.x86_64}" --headless --path "$OM_TMP/godot" -s "$PWD/fonte/validar.gd" -- "$PWD"
    ;;
  *) echo 'bash fonte/reproduzir.sh {montar|exportar|render [início fim]|video|validar}' ;;
esac
