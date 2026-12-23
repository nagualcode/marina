#!/bin/bash
# Instala o APK no emulador ligado, abre o jogo, fotografa a tela e guarda o que o Godot disse.
# emulador.sh arquivo.apk pasta
apk="$1"
pasta="${2:-capturas}"
pacote=com.nagualcode.marina
mkdir -p "$pasta"
adb install -r "$apk" || exit 1
# sem o aviso de tela cheia do Android por cima do jogo
adb shell settings put secure immersive_mode_confirmations confirmed
# o emulador do GitHub desenha com o processador: tela menor
adb shell wm size 540x1200
adb shell wm density 210
adb logcat -c
adb shell monkey -p "$pacote" -c android.intent.category.LAUNCHER 1 > /dev/null
foto() { adb exec-out screencap -p > "$pasta/$1.png"; }
sleep 100
foto 1-abertura
# toca em "Começar" do primeiro capítulo
read -r larg alt < <(adb shell wm size | tail -1 | sed 's/.*: //; s/x/ /')
adb shell input tap $((larg * 3 / 4)) $((alt * 72 / 100))
sleep 60
foto 2-depois-do-toque
adb logcat -d -s godot:V AndroidRuntime:E DEBUG:F > "$pasta/godot.log"
adb shell pidof "$pacote" > /dev/null && echo "O jogo continua aberto." || echo "O jogo fechou!"
adb shell dumpsys SurfaceFlinger | grep -i "GLES:" | head -2
echo "::group::O que o Godot disse"
cut -c7-400 "$pasta/godot.log" | awk '{q=$0; sub(/^[0-9:.]+ +[0-9]+ +[0-9]+ /,"",q); if (visto[q]++ < 3) print} END {for (q in visto) if (visto[q] > 3) print visto[q] "x " q}' | head -${LINHAS:-160}
echo "::endgroup::"
if [ -n "$FOTO_NO_LOG" ]; then
  python3 -m pip install -q --break-system-packages pillow
  for f in "$pasta"/*.png; do
    echo "::group::$(basename "$f")"
    python3 - "$f" <<'PY'
import base64, io, sys
from PIL import Image
im = Image.open(sys.argv[1]).convert('RGB')
im.thumbnail((420, 900))
b = io.BytesIO(); im.save(b, 'JPEG', quality=62)
s = base64.b64encode(b.getvalue()).decode()
for k in range(0, len(s), 160): print('FOTO', s[k:k+160])
PY
    echo "::endgroup::"
  done
fi
exit 0
