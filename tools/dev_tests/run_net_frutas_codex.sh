#!/bin/sh
# Co-op das frutas do Codex: host + convidado em loopback. Uso (da raiz): sh tools/dev_tests/run_net_frutas_codex.sh
G="$(./find_godot.sh)"
export SOP_FRUTA=atsu_atsu SOP_TECLA=Z SOP_PORTA=24591
timeout 260 "$G" --headless --path . --script tools/dev_tests/net_frutas_codex_host_probe.gd > /tmp/codex_host.log 2>&1 & H=$!
sleep 6
timeout 240 "$G" --headless --path . --script tools/dev_tests/net_frutas_codex_client_probe.gd > /tmp/codex_cli.log 2>&1
C=$?
wait $H; R=$?
grep -hE "PASS|FALHA|===|SCRIPT ERROR" /tmp/codex_host.log /tmp/codex_cli.log
exit $((R + C))
