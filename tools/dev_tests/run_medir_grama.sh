#!/usr/bin/env bash
set -eu
projeto="$(cd "$(dirname "$0")/../.." && pwd)"
godot_bin="${SOP_GODOT:-/home/gabriel-bitti/Downloads/Godot_v4.6.3-stable_linux.x86_64}"
export XDG_RUNTIME_DIR=/tmp/sop-medgrama-runtime
export XDG_DATA_HOME=/tmp/sop-medgrama-data
export XDG_CONFIG_HOME=/tmp/sop-medgrama-config
export XDG_CACHE_HOME=/tmp/sop-medgrama-cache
mkdir -p "$XDG_RUNTIME_DIR"
chmod 700 "$XDG_RUNTIME_DIR"
export WAYLAND_DISPLAY=sop-medgrama
weston --backend=headless --renderer=gl --socket="$WAYLAND_DISPLAY" --width=1280 --height=720 --no-config --idle-time=0 --log=/tmp/sop-medgrama-weston.log &
weston_pid=$!
trap 'kill "$weston_pid" 2>/dev/null || true' EXIT
for i in {1..100}; do
	if [ -S "$XDG_RUNTIME_DIR/$WAYLAND_DISPLAY" ]; then break; fi
	if ! kill -0 "$weston_pid" 2>/dev/null; then cat /tmp/sop-medgrama-weston.log; exit 1; fi
	sleep 0.1
done
timeout 420 "$godot_bin" --path "$projeto" --display-driver wayland --rendering-method forward_plus --audio-driver Dummy --resolution 1280x720 --script tools/dev_tests/medir_grama_interativa.gd > /tmp/sop-medgrama-captura.log 2>&1
rg 'MEDIR_GRAMA|SCRIPT ERROR|SHADER ERROR|Parse Error' /tmp/sop-medgrama-captura.log || true
