#!/usr/bin/env bash
# ANTES x DEPOIS do custo dos NPCs, variantes ALTERNADAS por rodada. Uso, da raiz de uma cópia do copia_de_base.sh com os ganchos de SOP_SEM:
#   tools/dev_tests/medir_custo_npcs.sh <rodadas> <saida.txt> [variantes...]     variante = o que se DESLIGA ("nada" = depois; "tudo" = antes)
cd "$(dirname "$0")/../.." || exit 1
n="${1:?rodadas}"; s="${2:?saida}"; shift 2
v=("$@"); [ $# = 0 ] && v=(nada tudo)
for ((r=1; r<=n; r++)); do
  for x in "${v[@]}"; do
    e="$x"; [ "$x" = nada ] && e=""
    echo "RODADA $r VARIANTE $x carga=$(cut -d' ' -f1 /proc/loadavg)" >> "$s"
    SOP_SEM="$e" TETO_S=120 tools/dev_tests/godot_seguro.sh --fixed-fps 60 -s res://tools/dev_tests/medir_custo_npcs.gd 2>&1 | grep -aE "^CENA|^QUADRO|^FUNCAO|SCRIPT ERROR|Parse Error" >> "$s"
  done
  v=("${v[@]:1}" "${v[0]}")      # roda a ordem: nenhuma variante é sempre a primeira
done
