#!/usr/bin/env bash
set -u
godot_bin="${SOP_GODOT:-/home/gabriel-bitti/Downloads/Godot_v4.6.3-stable_linux.x86_64}"
projeto="$(cd "$(dirname "$0")/../.." && pwd)"
host_log=/tmp/sop-gura-historia-repor-host.log
client_log=/tmp/sop-gura-historia-repor-client.log
SOP_TECLA=V SOP_PORTA=24642 XDG_DATA_HOME=/tmp/sop-gura-historia-host-data XDG_CONFIG_HOME=/tmp/sop-gura-historia-host-config XDG_CACHE_HOME=/tmp/sop-gura-historia-host-cache \
	timeout 180 "$godot_bin" --headless --path "$projeto" --script tools/dev_tests/net_historia_gura_host_probe.gd > "$host_log" 2>&1 &
host_pid=$!
trap 'kill "$host_pid" 2>/dev/null || true' EXIT
for i in {1..200}; do
	if rg -q '\[Server\] hospedando na porta' "$host_log"; then break; fi
	if ! kill -0 "$host_pid" 2>/dev/null; then cat "$host_log"; wait "$host_pid"; exit 1; fi
	sleep 0.1
done
SOP_TECLA=V SOP_PORTA=24642 XDG_DATA_HOME=/tmp/sop-gura-historia-client-data XDG_CONFIG_HOME=/tmp/sop-gura-historia-client-config XDG_CACHE_HOME=/tmp/sop-gura-historia-client-cache \
	timeout 180 "$godot_bin" --headless --path "$projeto" --script tools/dev_tests/net_historia_gura_client_probe.gd > "$client_log" 2>&1
client_status=$?
wait "$host_pid"
host_status=$?
rg '^(PASS|FALHA|SCRIPT ERROR|ERROR:|net_historia_gura|HOST:|CONVIDADO:)' "$host_log" "$client_log" || true
if rg -q 'SCRIPT ERROR|Parse Error|FALHA' "$host_log" "$client_log"; then exit 1; fi
if [ "$host_status" -ne 0 ] || [ "$client_status" -ne 0 ]; then exit 1; fi
