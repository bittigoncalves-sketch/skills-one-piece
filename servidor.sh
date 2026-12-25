#!/usr/bin/env bash
set -e
# SERVIDOR DEDICADO (Fase 10): roda o jogo headless como servidor puro (sem player
# local). Clientes conectam pelo IP desta máquina (porta 24565). Para nuvem, é só
# rodar isto numa VPS e apontar o cliente pro IP — a lógica do jogo é a mesma.
# O "-- --server" passa o argumento de usuário que o GameFlow lê p/ subir dedicado.

PROJ="$(cd "$(dirname "$0")" && pwd)"
GODOT="$("$PROJ/find_godot.sh" || true)"

if [ -z "$GODOT" ]; then
    echo "Godot 4.6 não encontrado. Rode: GODOT=/caminho/do/godot ./servidor.sh" >&2
    exit 1
fi

# Mesma checagem do jogar.sh: cache de class_name ausente OU defasado derruba a
# compilação do mundo inteiro. Ver checar_cache.sh.
GODOT="$GODOT" "$PROJ/checar_cache.sh"

# Sem isto o alocador do Linux guarda ~500 MB de memória já liberada pelas threads da carga (24/12/2026).
export MALLOC_ARENA_MAX="${MALLOC_ARENA_MAX:-2}"
exec "$GODOT" --headless --path "$PROJ" -- --server
