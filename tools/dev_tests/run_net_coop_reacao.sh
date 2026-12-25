#!/usr/bin/env bash
# Co-op em 2 processos (loopback, headless, fila única): reação ao golpe, OCEAN MAN em todas as teclas, golpe de chefe que prende, vila destruída.
# Uso (da raiz do projeto ou de uma cópia do copia_de_base.sh): tools/dev_tests/run_net_coop_reacao.sh reacao|ocean|stands (com SOP_STAND=the_world ou hierophant_green)|chefe|corpos|feras|vila|kaya|mapa [antes|durante]
# mapa = censo no mapa real: que entidades o convidado ainda vê como cápsula
cd "$(dirname "$0")/../.." || exit 1
set -o pipefail          # logs com teto de 20 MB: o disco tem ~3 GB
[ -z "$SOP_NA_FILA" ] && exec env SOP_NA_FILA=1 flock "/tmp/sop_godot${SOP_PISTA:-}.lock" systemd-run --user --scope -q -p MemoryMax="${SOP_TETO_M:-5000}M" -p MemorySwapMax=0 bash "$0" "$@"
export SOP_CASO="${1:?caso}" SOP_QUANDO="${2:-antes}" SOP_PORTA="${SOP_PORTA:-24597}"
SOP_SINC="$(mktemp -d /tmp/desempenho-e-rede.XXXXXX)"; export SOP_SINC
G="$(./find_godot.sh)"; L="${SOP_LOG:-/tmp/desempenho-e-rede_$SOP_CASO}"
timeout 420 "$G" --headless --path . -s res://tools/dev_tests/net_coop_host_probe.gd 2>&1 | head -c 20000000 > "$L.host.log" & H=$!
[[ "$SOP_CASO" = vila || "$SOP_CASO" = mapa || "$SOP_CASO" = kaya ]] && sleep 45 || sleep 6
timeout 400 "$G" --headless --path . -s res://tools/dev_tests/net_coop_client_probe.gd 2>&1 | head -c 20000000 > "$L.cli.log"; C=$?
wait $H; R=$?
rm -rf "$SOP_SINC"
grep -haE "^PASS|^FALHA|^MEDIDA|^===|SCRIPT ERROR|Parse Error" "$L.host.log" "$L.cli.log"
echo "erros de motor no log: host=$(grep -ac "^ERROR" "$L.host.log") convidado=$(grep -ac "^ERROR" "$L.cli.log")"
echo "saida host=$R convidado=$C logs=$L.{host,cli}.log"
exit $((R + C))
