#!/usr/bin/env bash
set -eu
projeto="$(cd "$(dirname "$0")/../.." && pwd)"
godot="${SOP_GODOT:-/home/gabriel-bitti/Downloads/Godot_v4.6.3-stable_linux.x86_64}"
host_log=/tmp/seiryu_net_host_final.log
client_log=/tmp/seiryu_net_client_final.log
XDG_CONFIG_HOME=/tmp/seiryu-net-host-config XDG_DATA_HOME=/tmp/seiryu-net-host-data \
  "$godot" --headless --path "$projeto" --script res://tools/dev_tests/net_seiryu_kanabo_host.gd >"$host_log" 2>&1 &
host_pid=$!
trap 'kill "$host_pid" 2>/dev/null || true' EXIT
for i in {1..200}; do
  if rg -q '\[Server\] hospedando' "$host_log"; then break; fi
  if ! kill -0 "$host_pid" 2>/dev/null; then cat "$host_log"; exit 1; fi
  sleep 0.1
done
XDG_CONFIG_HOME=/tmp/seiryu-net-client-config XDG_DATA_HOME=/tmp/seiryu-net-client-data \
  "$godot" --headless --path "$projeto" --script res://tools/dev_tests/net_seiryu_kanabo_client.gd >"$client_log" 2>&1
wait "$host_pid"
rg -n 'SEIRYU_REDE|SCRIPT ERROR|Parse Error' "$host_log" "$client_log" || true
