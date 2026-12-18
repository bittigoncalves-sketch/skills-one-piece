#!/usr/bin/env bash
set -eu
projeto="$(cd "$(dirname "$0")/../.." && pwd)"
godot_bin="${SOP_GODOT:-/home/gabriel-bitti/Downloads/Godot_v4.6.3-stable_linux.x86_64}"
export XDG_RUNTIME_DIR=/tmp/sop-golpes-visual-runtime
export XDG_DATA_HOME=/tmp/sop-golpes-visual-data
export XDG_CONFIG_HOME=/tmp/sop-golpes-visual-config
export XDG_CACHE_HOME=/tmp/sop-golpes-visual-cache
mkdir -p "$XDG_RUNTIME_DIR"
chmod 700 "$XDG_RUNTIME_DIR"
export WAYLAND_DISPLAY=sop-golpes-visual
weston --backend=headless --renderer=gl --socket="$WAYLAND_DISPLAY" --width=1280 --height=720 --no-config --idle-time=0 --log=/tmp/sop-golpes-visual-weston.log &
weston_pid=$!
trap 'kill "$weston_pid" 2>/dev/null || true' EXIT
for i in {1..100}; do
	if [ -S "$XDG_RUNTIME_DIR/$WAYLAND_DISPLAY" ]; then break; fi
	if ! kill -0 "$weston_pid" 2>/dev/null; then cat /tmp/sop-golpes-visual-weston.log; exit 1; fi
	sleep 0.1
done
timeout "${SOP_LIMITE:-300}" "$godot_bin" --path "$projeto" --display-driver wayland --rendering-method forward_plus --audio-driver Dummy --resolution 1280x720 ${SOP_FILME:+--write-movie "$SOP_FILME" --fixed-fps 30} --script "tools/dev_tests/${SOP_SCRIPT:-captura_golpes_proprios.gd}" -- "$@" > /tmp/sop-golpes-visual.log 2>&1 || grep -q "CAPTURA_GOLPES OK" /tmp/sop-golpes-visual.log   # o Godot às vezes não sai sozinho depois de salvar
grep -aE 'FOTO|CAPTURA_GOLPES|SCRIPT ERROR|SHADER ERROR|Parse Error' /tmp/sop-golpes-visual.log || true
