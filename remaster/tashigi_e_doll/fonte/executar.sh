#!/usr/bin/env bash
# Reconstrução local. Execute com bash a partir de qualquer diretório.
set -euo pipefail
cd "$(dirname "$0")/.."
temp=$(mktemp -d)
export FICHA="$temp/ficha" ESTUDIO="$temp/estudio" XDG_CACHE_HOME="$temp/cache"
export XDG_CONFIG_HOME="$temp/config" XDG_DATA_HOME="$temp/data"
export PYTHONDONTWRITEBYTECODE=1
export OFICIAL
g++ -std=c++17 -O3 -fopenmp fonte/ficha.cpp -o "$FICHA"
g++ -std=c++17 -O3 -fopenmp fonte/estudio.cpp -o "$ESTUDIO"
gerar_com_blender() {
    blender -b --factory-startup -t 5 -noaudio --python-exit-code 1 "$@" --python-expr 'import os,sys;sys.stdout.flush();sys.stderr.flush();os._exit(0)'
}
gerar_com_blender -P fonte/modelar.py
gerar_com_blender -P fonte/ficha.py
for OFICIAL in tashigi doll; do
    cena="$OFICIAL/combate_$OFICIAL.blend"
    gerar_com_blender -P fonte/combate.py
    gerar_com_blender "$cena" -P fonte/exportar.py
    gerar_com_blender "$cena" -P fonte/previas.py
    VIDEO=1 gerar_com_blender "$cena" -P fonte/previas.py
    if [[ "$OFICIAL" == tashigi ]]; then
        gerar_com_blender "$cena" -P fonte/pegada.py
        OMBRO=1 gerar_com_blender "$cena" -P fonte/previas.py
        OMBRO=1 VIDEO=1 gerar_com_blender "$cena" -P fonte/previas.py
    fi
done
gerar_com_blender -P fonte/conferir.py
python3 fonte/sessao.py
echo 'config_version=5' > "$temp/project.godot"
"${GODOT:-$HOME/Downloads/Godot_v4.6.3-stable_linux.x86_64}" --headless --path "$temp" -s "$PWD/fonte/verificar.gd" -- "$PWD/tashigi" "$PWD/doll"
