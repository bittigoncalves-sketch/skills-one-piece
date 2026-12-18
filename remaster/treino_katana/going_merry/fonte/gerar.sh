#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
export XDG_CACHE_HOME=/tmp/katcache
rodar(){
 blender -b -t 7 --factory-startup --python-exit-code 1 -P "fonte/$1.py" --python-expr 'import os,sys;sys.stdout.flush();os._exit(0)' -- "$2"
}
rodar modelar navio
for vista in perspectiva corte planta;do rodar conferir "$vista";done
