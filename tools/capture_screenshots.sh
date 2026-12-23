#!/usr/bin/env bash
set -euo pipefail
PROJECT_DIR="/home/antigravity/nagualcode/marina"
GODOT="/home/antigravity/.local/bin/godot"

# Start Xvfb if :99 is not listening
STARTED_XVFB=0
if ! xdpyinfo -display :99 >/dev/null 2>&1; then
  Xvfb :99 -screen 0 1440x1440x24 -ac +extension GLX +render -noreset >/tmp/xvfb.log 2>&1 &
  XVFB_PID=$!
  STARTED_XVFB=1
  sleep 1
fi

cleanup() {
  if [ "$STARTED_XVFB" -eq 1 ]; then
    kill "$XVFB_PID" >/dev/null 2>&1 || true
  fi
}
trap cleanup EXIT

DISPLAY=:99 LIBGL_ALWAYS_SOFTWARE=1 MESA_GL_VERSION_OVERRIDE=3.3 timeout 120 "$GODOT" \
  --rendering-driver opengl3 \
  --audio-driver Dummy \
  --fixed-fps 30 \
  --path "$PROJECT_DIR" \
  res://tools/capture_screenshots.tscn 2>&1
