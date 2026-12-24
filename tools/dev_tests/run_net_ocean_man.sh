#!/bin/sh
# Co-op do OCEAN MAN: host + convidado em loopback, dentro da fila única do Godot. Uso (da raiz): sh tools/dev_tests/run_net_ocean_man.sh
[ -z "$SOP_NA_FILA" ] && exec env SOP_NA_FILA=1 flock /tmp/sop_godot.lock systemd-run --user --scope -q -p MemoryMax=5000M -p MemorySwapMax=0 sh "$0"
G="$(./find_godot.sh)"
export SOP_FRUTA=ocean_man SOP_PORTA=24593
timeout 260 "$G" --headless --path . --script tools/dev_tests/net_ocean_man_host_probe.gd > /tmp/ocean_host.log 2>&1 & H=$!
sleep 6
timeout 240 "$G" --headless --path . --script tools/dev_tests/net_ocean_man_client_probe.gd > /tmp/ocean_cli.log 2>&1
C=$?
wait $H; R=$?
grep -hE "PASS|FALHA|===|SCRIPT ERROR" /tmp/ocean_host.log /tmp/ocean_cli.log
exit $((R + C))
