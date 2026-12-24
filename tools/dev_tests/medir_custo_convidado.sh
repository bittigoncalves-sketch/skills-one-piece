#!/usr/bin/env bash
# Custo dos fantoches no convidado, duas cópias do projeto ALTERNADAS. Uso: medir_custo_convidado.sh <rodadas> <saida.txt> <copia_antes> <copia_depois>
n="${1:?rodadas}"; s="${2:?saida}"; a="${3:?antes}"; d="${4:?depois}"
for ((r=1; r<=n; r++)); do
  o=("$a" "$d"); [ $((r % 2)) = 0 ] && o=("$d" "$a")
  for p in "${o[@]}"; do
    [ "$p" = "$a" ] && x=tudo || x=nada          # mesmos rótulos do medir_custo_npcs.sh: tudo = antes, nada = depois
    echo "RODADA $r VARIANTE $x carga=$(cut -d' ' -f1 /proc/loadavg)" >> "$s"
    (cd "$p" && TETO_S=120 tools/dev_tests/godot_seguro.sh --fixed-fps 60 -s res://tools/dev_tests/medir_custo_convidado.gd 2>&1) | grep -aE "^CENA|^QUADRO|^FUNCAO|SCRIPT ERROR|Parse Error" >> "$s"
  done
done
