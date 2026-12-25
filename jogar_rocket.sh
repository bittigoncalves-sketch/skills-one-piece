#!/usr/bin/env bash
set -e
ROCKET_PROJECT="$(cd "$(dirname "$0")" && pwd)"
ROCKET_GODOT="$("$ROCKET_PROJECT/find_godot.sh")"
GODOT="$ROCKET_GODOT" "$ROCKET_PROJECT/checar_cache.sh"
# Sem isto o alocador do Linux guarda ~500 MB de memória já liberada pelas threads da carga (24/12/2026).
export MALLOC_ARENA_MAX="${MALLOC_ARENA_MAX:-2}"
exec "$ROCKET_GODOT" --path "$ROCKET_PROJECT" --script tools/rocket_preview.gd "$@"
