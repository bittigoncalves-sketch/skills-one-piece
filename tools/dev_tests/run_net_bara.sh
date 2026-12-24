#!/bin/sh
# Co-op da Bara Bara: host + convidado em loopback. Uso (da raiz): sh tools/dev_tests/run_net_bara.sh
G="$(./find_godot.sh)"
export SOP_FRUTA=bara_bara SOP_TECLA=Z SOP_PORTA=24593
timeout 260 "$G" --headless --path . --script tools/dev_tests/net_bara_host_probe.gd > /tmp/bara_host.log 2>&1 & H=$!
sleep 6
timeout 240 "$G" --headless --path . --script tools/dev_tests/net_bara_client_probe.gd > /tmp/bara_cli.log 2>&1
C=$?
wait $H; R=$?
grep -hE "PASS|FALHA|===|SCRIPT ERROR" /tmp/bara_host.log /tmp/bara_cli.log
exit $((R + C))
