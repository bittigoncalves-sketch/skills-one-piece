#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
export XDG_CACHE_HOME=/tmp/katcache
run_blender(){
 blender -b --factory-startup -t 5 --python-exit-code 1 -P "fonte/$1.py" --python-expr 'import os,sys;sys.stdout.flush();os._exit(0)' -- "$2"
}
if [[ $1 == mosquete ]];then run_blender animar mosquete;else run_blender morgan morgan;fi
run_blender exportar "$1"
python3 fonte/unir.py "$1"
