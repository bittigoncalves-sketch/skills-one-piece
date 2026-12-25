#!/bin/sh
# Co-op da Susu Susu: host + convidado em loopback. Uso (da raiz): sh tools/dev_tests/run_net_susu.sh
G="$(./find_godot.sh)"
export SOP_FRUTA=susu_susu SOP_TECLA=Z SOP_PORTA=24595
timeout 260 "$G" --headless --path . --script tools/dev_tests/net_susu_host_probe.gd > /tmp/susu_host.log 2>&1 & H=$!
sleep 6
timeout 240 "$G" --headless --path . --script tools/dev_tests/net_susu_client_probe.gd > /tmp/susu_cli.log 2>&1
C=$?
wait $H; R=$?
grep -hE "PASS|FALHA|===|SCRIPT ERROR" /tmp/susu_host.log /tmp/susu_cli.log
exit $((R + C))
