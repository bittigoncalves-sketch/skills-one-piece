#!/usr/bin/env bash
set -u
godot_bin="${SOP_GODOT:-/home/gabriel-bitti/Downloads/Godot_v4.6.3-stable_linux.x86_64}"
projeto="$(cd "$(dirname "$0")/../.." && pwd)"
host_log=/tmp/sop-repor-rede-host.log
client_log=/tmp/sop-repor-rede-cliente.log
SOP_REPOR_ROLE=host XDG_DATA_HOME=/tmp/sop-repor-host-data XDG_CONFIG_HOME=/tmp/sop-repor-host-config XDG_CACHE_HOME=/tmp/sop-repor-host-cache \
	"$godot_bin" --headless --path "$projeto" --script tools/dev_tests/net_repor_grade_probe.gd > "$host_log" 2>&1 &
host_pid=$!
for i in {1..100}; do
	if rg -q 'REPOR_REDE_HOST_PRONTO' "$host_log"; then break; fi
	if ! kill -0 "$host_pid" 2>/dev/null; then cat "$host_log"; wait "$host_pid"; exit 1; fi
	sleep 0.1
done
SOP_REPOR_ROLE=client XDG_DATA_HOME=/tmp/sop-repor-client-data XDG_CONFIG_HOME=/tmp/sop-repor-client-config XDG_CACHE_HOME=/tmp/sop-repor-client-cache \
	"$godot_bin" --headless --path "$projeto" --script tools/dev_tests/net_repor_grade_probe.gd > "$client_log" 2>&1
client_status=$?
wait "$host_pid"
host_status=$?
cat "$host_log" "$client_log"
if rg -q 'SCRIPT ERROR|Parse Error|^ERROR:|FALHA' "$host_log" "$client_log"; then exit 1; fi
if [ "$host_status" -ne 0 ] || [ "$client_status" -ne 0 ]; then exit 1; fi
