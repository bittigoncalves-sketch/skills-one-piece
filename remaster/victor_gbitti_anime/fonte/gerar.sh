#!/bin/bash
# Recria o duelo no diretório de origem, sem alterar a cena da Mochi.
set -euo pipefail
cd "$(dirname "$0")/.."
export VG="${VG:-$(mktemp -d)}"
mkdir -p validacao "$VG/godot"
export XDG_CACHE_HOME="$VG/cache" XDG_DATA_HOME="$VG/dados" XDG_CONFIG_HOME="$VG/config"
printf 'config_version=5\n' > "$VG/godot/project.godot"
executar_blender() {
    blender -b -noaudio --factory-startup --python-exit-code 1 "$@" --python-expr 'import sys,os;sys.stdout.flush();os._exit(0)'
}
"${PYTHON_SOM:-$HOME/opt/blender/5.2/python/bin/python3.13}" fonte/som.py
executar_blender -P fonte/montar.py
executar_blender duelo.blend -P fonte/apoios.py
executar_blender duelo.blend -P fonte/contatos.py | tee validacao/contatos.txt
executar_blender duelo.blend -P fonte/exportar.py
executar_blender duelo.blend -P fonte/percorrer.py
executar_blender duelo.blend -P fonte/auditar_energia.py
executar_blender duelo.blend -P fonte/testar.py | tee validacao/blender.txt
"${GODOT:-$HOME/Downloads/Godot_v4.6.3-stable_linux.x86_64}" --headless --path "$VG/godot" -s "$PWD/fonte/validar.gd" -- "$PWD/duelo.glb" "$VG/amostras.json" 2>&1 | tee validacao/godot.txt
if grep -q "ERROR:" validacao/godot.txt; then exit 1; fi
bash fonte/luz.sh
executar_blender duelo.blend -P fonte/filmar.py
python3 fonte/video.py
bash fonte/conferir.sh
