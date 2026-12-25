#!/usr/bin/env bash
# Godot headless UM POR VEZ e com teto de RAM (regra do dono, 18/12/2026: a máquina travou por falta de memória).
# Uso: tools/dev_tests/godot_seguro.sh [args do godot]   ex.: -s res://tools/dev_tests/test_x.gd
# Vários agentes podem chamar ao mesmo tempo: o flock faz a fila.
# VIGIA (22/12/2026): erro de script no meio de um `await` deixa o Godot vivo sem fazer nada até o limite, segurando a fila de todos.
# Houve SCRIPT ERROR e passaram PRESO_S segundos (padrão 45) sem saída nova → encerra com código 125.
cd "$(dirname "$0")/../.." || exit 1
if [ "$1" != "--na-vez" ]; then
  exec flock "/tmp/sop_godot${SOP_PISTA:-}.lock" "$PWD/tools/dev_tests/godot_seguro.sh" --na-vez "$@"
fi
shift
# SOP_PISTA=2: segunda fila, só com o dono fora do PC (24/12/2026). Espera haver 5,5 GB livres; nunca o MESMO teste nas duas (dividem o save de teste).
if [ -n "$SOP_PISTA" ]; then
  for _ in $(seq 240); do (( $(awk '/MemAvailable/ {print int($2/1024)}' /proc/meminfo) > 5500 )) && break; sleep 5; done
fi
disp=$(awk '/MemAvailable/ {print int($2/1024)}' /proc/meminfo)      # medida na hora de rodar, não ao entrar na fila
teto=$(( disp - 700 )); (( teto > 5000 )) && teto=5000; (( teto < 1500 )) && teto=1500
log=$(mktemp /tmp/sop_godot.XXXXXX)
systemd-run --user --scope -q -p MemoryMax=${teto}M -p MemorySwapMax=0 \
  timeout "${TETO_S:-570}" "$(./find_godot.sh)" --headless --path . "$@" > "$log" 2>&1 9>&- &
filho=$!
trap 'kill "$filho" 2>/dev/null; rm -f "$log"' EXIT
trap 'exit 143' TERM INT HUP
tail -n +1 -f --pid="$filho" -s 0.3 "$log" &
cauda=$!
preso=0
while kill -0 "$filho" 2>/dev/null; do
  sleep 0.5
  if (( $(stat -c %s "$log") > ${TETO_MB:-50} * 1048576 )); then      # 23/12/2026: um teste em erro repetido escreveu 1 GB e encheu o disco
    echo "[vigia] SAÍDA ENORME: passou de ${TETO_MB:-50} MB; encerrado para não encher o disco" >> "$log"
    preso=1; kill "$filho"; break
  fi
  if (( $(date +%s) - $(stat -c %Y "$log") >= ${PRESO_S:-45} )) && grep -qa "SCRIPT ERROR" "$log"; then
    echo "[vigia] PRESO: houve SCRIPT ERROR e nenhuma saída há ${PRESO_S:-45} s; encerrado para liberar a fila" >> "$log"
    preso=1; kill "$filho"; break
  fi
done
wait "$filho"; saida=$?
wait "$cauda" 2>/dev/null
(( preso )) && saida=125
exit "$saida"
