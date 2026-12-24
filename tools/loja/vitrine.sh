#!/bin/bash
# As fotos da loja, sem placa de vídeo (Xvfb + Mesa): tools/loja/vitrine.sh 1080x1920 out=/tmp/loja langs=pt,en,fr,ja
tam="$1"; shift
cd "$(dirname "${BASH_SOURCE[0]}")/../.."
xvfb-run -a -s "-screen 0 3840x3840x24 +extension GLX +render" env LIBGL_ALWAYS_SOFTWARE=1 \
  godot --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 30 --resolution "$tam" --path . res://tools/loja/vitrine.tscn -- "size=$tam" "$@" 2>&1 | grep -E "FOTO|SCRIPT ERROR|at: _"
