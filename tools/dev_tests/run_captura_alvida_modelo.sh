#!/usr/bin/env bash
set -eu
projeto="$(cd "$(dirname "$0")/../.." && pwd)"
godot_bin="${SOP_GODOT:-/home/gabriel-bitti/Downloads/Godot_v4.6.3-stable_linux.x86_64}"
export XDG_RUNTIME_DIR=/tmp/sop-alvida-modelo-runtime
export XDG_DATA_HOME=/tmp/sop-alvida-modelo-data
export XDG_CONFIG_HOME=/tmp/sop-alvida-modelo-config
export XDG_CACHE_HOME=/tmp/sop-alvida-modelo-cache
mkdir -p "$XDG_RUNTIME_DIR"
chmod 700 "$XDG_RUNTIME_DIR"
export WAYLAND_DISPLAY=sop-alvida-modelo
weston --backend=headless --renderer=gl --socket="$WAYLAND_DISPLAY" --width=1280 --height=720 --no-config --idle-time=0 --log=/tmp/sop-alvida-modelo-weston.log &
weston_pid=$!
trap 'kill "$weston_pid" 2>/dev/null || true' EXIT
for i in {1..100}; do
 if [ -S "$XDG_RUNTIME_DIR/$WAYLAND_DISPLAY" ]; then break; fi
 if ! kill -0 "$weston_pid" 2>/dev/null; then cat /tmp/sop-alvida-modelo-weston.log; exit 1; fi
 sleep 0.1
done
timeout 150 "$godot_bin" --path "$projeto" --display-driver wayland --rendering-method forward_plus --audio-driver Dummy --resolution 1280x720 --fixed-fps 60 --script res://tools/dev_tests/captura_alvida_modelo_proprio.gd > /tmp/sop-alvida-modelo-captura.log 2>&1
rg 'CAPTURA_ALVIDA|SCRIPT ERROR|SHADER ERROR|Parse Error' /tmp/sop-alvida-modelo-captura.log || true
