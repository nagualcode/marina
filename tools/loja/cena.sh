#!/bin/bash
# Grava uma cena dos vídeos da loja, quadro a quadro, com o som do jogo:
#   tools/loja/cena.sh 1920x1080 vila pt /tmp/filme     ->  /tmp/filme/1920x1080/vila_pt.mp4 (imagem) e vila_pt.wav (som)
# Não precisa de placa de vídeo (Xvfb + Mesa). TIER=3 e um tamanho menor servem para experimentar.
set -euo pipefail
tam="$1"; cena="$2"; lingua="$3"; pasta="$4/$1"
cd "$(dirname "${BASH_SOURCE[0]}")/../.."
mkdir -p "$pasta"
nome="$pasta/${cena}_$lingua"
# o gravador do motor usa o tamanho que está escrito no projeto
printf '[display]\nwindow/size/viewport_width=%d\nwindow/size/viewport_height=%d\n[editor]\nmovie_writer/mjpeg_quality=0.96\n' "${tam%x*}" "${tam#*x}" > override.cfg
trap 'rm -f override.cfg "$nome.avi"' EXIT
xvfb-run -a -s "-screen 0 2560x2560x24 +extension GLX +render" env LIBGL_ALWAYS_SOFTWARE=1 \
  "${GODOT:-godot}" --rendering-driver opengl3 --path . --write-movie "$nome.avi" --fixed-fps 30 --resolution "$tam" \
  res://tools/loja/filme.tscn -- "scene=$cena" "lang=$lingua" "tier=${TIER:-1}" > "$nome.log" 2>&1
grep -E "SCRIPT ERROR|frames at" "$nome.log" || true
ini="$(sed -n 's/^AÇÃO \([0-9]*\).*/\1/p' "$nome.log" | head -1)"
fim="$(sed -n 's/^CORTA \([0-9]*\).*/\1/p' "$nome.log" | head -1)"
ffmpeg -v error -y -i "$nome.avi" -an -vf "trim=start_frame=$ini:end_frame=$fim,setpts=PTS-STARTPTS,scale=out_color_matrix=bt709:out_range=tv,format=yuv420p" -r 30 \
  -c:v libx264 -preset medium -crf 16 -g 30 -colorspace bt709 -color_primaries bt709 -color_trc bt709 -video_track_timescale 30000 "$nome.parte.mp4"
mv "$nome.parte.mp4" "$nome.mp4"
ffmpeg -v error -y -ss "$(python3 -c "print($ini / 30)")" -i "$nome.avi" -vn -ar 48000 -ac 2 "$nome.wav"
echo "$cena $lingua: $((fim - ini)) quadros"
