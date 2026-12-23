#!/usr/bin/env bash
# Fotografa o jogo sem abrir janela (Xvfb + Mesa llvmpipe). Tudo o que vier depois vai para a ferramenta:
#   ./tools/capture_screenshots.sh                                  todas as telas, em screenshots/
#   ./tools/capture_screenshots.sh only=lugares size=1600x900       só os cenários, deitado
#   ./tools/capture_screenshots.sh only=pausa,mapa-1 points=360     como num celular estreito
# GODOT=/caminho/do/godot se ele não estiver no PATH.
set -euo pipefail
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT="${GODOT:-$(command -v godot || echo /home/antigravity/.local/bin/godot)}"
xvfb-run -a -s "-screen 0 2560x2560x24 +extension GLX +render" env LIBGL_ALWAYS_SOFTWARE=1 \
  "$GODOT" --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 30 --path "$PROJECT_DIR" \
  --resolution 720x1280 res://tools/capture_screenshots.tscn -- "$@"
