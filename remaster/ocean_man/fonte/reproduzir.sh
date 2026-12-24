#!/usr/bin/env bash
# Executar no repositório original. A etapa escolhida substitui suas próprias saídas.
set -eu
cd "$(dirname "$0")/.."
export OM_TMP="${OM_TMP:-/tmp/ocean_man_$USER}"
mkdir -p "$OM_TMP" previas
export XDG_CACHE_HOME="$OM_TMP/cache"
blender_arte() {
    blender -b -noaudio --factory-startup "$1" --python-exit-code 1 -P "$2" -- "${@:3}"
}
case "${1:-ajuda}" in
    montar)
        for id in pirata stand; do
            blender -b -noaudio --factory-startup --python-exit-code 1 -P fonte/modelos.py -- "$id"
        done
        blender -b -noaudio --factory-startup --python-exit-code 1 -P fonte/gerar.py
        ;;
    retrato)
        blender_arte ocean_man.blend fonte/retrato.py
        ;;
    exportar)
        blender_arte ocean_man.blend fonte/exportar.py
        ;;
    render)
        blender_arte ocean_man.blend fonte/render.py filme "${2:-1}" "${3:-1281}"
        ;;
    video)
        python3 fonte/video.py
        ;;
    validar)
        for a in modelos/capitao modelos/stand ocean_man; do
            blender_arte "$a.blend" fonte/medir.py
        done
        blender_arte ocean_man.blend fonte/conferir_movimento.py
        mkdir -p "$OM_TMP/godot"
        printf 'config_version=5\n' > "$OM_TMP/godot/project.godot"
        export XDG_DATA_HOME="$OM_TMP/dados" XDG_CONFIG_HOME="$OM_TMP/config"
        for direcao in --direta --inverter; do
            "${GODOT:-$HOME/Downloads/Godot_v4.6.3-stable_linux.x86_64}" --headless --path "$OM_TMP/godot" -s "$PWD/fonte/conferir.gd" -- "$PWD" "$direcao"
        done
        ;;
    *) echo 'bash fonte/reproduzir.sh {montar|retrato|exportar|render [início fim]|video|validar}' ;;
esac
