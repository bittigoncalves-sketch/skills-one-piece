#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
export XDG_CACHE_HOME=/tmp/katcache
fazer(){
 blender -b --factory-startup -t 6 --python-exit-code 1 -P "$1" --python-expr 'import sys,os;sys.stdout.flush();os._exit(0)' -- glb
}
fazer fonte/animar.py
fazer fonte/separar_idle.py
(fazer fonte/exportar.py && python3 fonte/unir.py) &
proc=$!
fazer fonte/prever.py
fazer fonte/validar_katana.py
bash fonte/video.sh
wait "$proc"
