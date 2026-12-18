#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
export XDG_CACHE_HOME="$(mktemp -d)"
blender -b --factory-startup -t 8 --python-exit-code 1 -P "fonte/$1.py" --python-expr "import os,sys;sys.stdout.flush();os._exit(0)" -- "${@:2}"
