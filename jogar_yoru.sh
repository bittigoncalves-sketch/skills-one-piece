#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
GODOT_BIN="${GODOT:-/home/gabriel-bitti/Downloads/Godot_v4.6.3-stable_linux.x86_64}"
# Menos memória retida pelo alocador do Linux (24/12/2026).
export MALLOC_ARENA_MAX="${MALLOC_ARENA_MAX:-2}"
exec "$GODOT_BIN" --path . --script tools/yoru_arena.gd "$@"
