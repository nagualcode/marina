#!/bin/bash
# Instala o APK no emulador ligado, abre o jogo, brinca um pouco só com o controle (setas, OK, Voltar), fotografa cada
# passo e guarda o que o Godot disse.
# emulador.sh arquivo.apk pasta          (TV=1 quando é uma televisão)
apk="$1"
pasta="${2:-capturas}"
pacote=com.nagualcode.marina
mkdir -p "$pasta"
touch "$pasta/.gdignore"          # não são figuras do jogo
adb install -r "$apk" || exit 1
# sem o aviso de tela cheia do Android por cima do jogo
adb shell settings put secure immersive_mode_confirmations confirmed
# o emulador do GitHub desenha com o processador: tela menor
adb shell wm size "${TELA:-540x1200}"
adb shell wm density "${DENSIDADE:-210}"
adb logcat -c
abre() { adb shell monkey -p "$pacote" -c "${CATEGORIA:-android.intent.category.LAUNCHER}" 1 > /dev/null; sleep 4; }
abre
foto() { adb exec-out screencap -p > "$pasta/$1.png"; }
tecla() { for k in "$@"; do adb shell input keyevent "$k"; sleep "${PAUSA:-2}"; done; }
# a seta fica apertada um instante, várias vezes: a Marina anda
anda() { for _ in $(seq "$2"); do adb shell input keyevent --longpress "$1"; done; }
disse() { adb logcat -d -s godot:V | grep -q "$1"; }
# até a marca da abertura sair da frente (ou dois minutos): sem placa de vídeo, preparar os shaders demora
# (num emulador que acabou de ligar, o Android ainda arruma o tema da casa, e fecha quem estiver abrindo: então é abrir de novo)
espera_o_livro() {
  for _ in $(seq 60); do
    disse "abertura acabou" && return
    if [ -z "$(adb shell pidof "$pacote")" ]; then
      echo "O Android fechou o jogo enquanto ele abria; abrindo de novo."
      adb logcat -d -s ActivityTaskManager:I ActivityManager:I | grep "$pacote" | tail -8
      abre
    fi
    sleep 2
  done
}
espera_o_livro
sleep 2
foto 1-abertura
# 20 baixo, 19 cima, 21 esquerda, 22 direita, 23 OK, 4 voltar
# no celular a primeira seta só mostra onde está o anel; na televisão ele já está aceso
[ -n "$TV" ] || tecla 20
# OK abre o livro; o capítulo 1 é a primeira página
tecla 23
sleep 6
foto 2-livro-aberto
tecla 23
sleep 25
foto 3-primeira-pagina
tecla 23
sleep 5
tecla 23
sleep 8
PAUSA=3 tecla 23 23
foto 4-conversa
# OK até o fim da conversa com o Vovô, quando a Marina pode andar
for _ in $(seq 160); do
  disse "pode andar" && break
  PAUSA=1 tecla 23
done
sleep 4
foto 5-estrelinha-no-vovo
anda 20 7
sleep 1
foto 6-andou-com-as-setas
tecla 4
sleep 3
tecla 22 20
foto 7-menu-pelo-voltar
tecla 4
if [ -z "$TV" ]; then
  # agora com o dedo: a Marina anda até onde se toca, e a estrelinha das teclas some
  read -r larg alt < <(adb shell wm size | tail -1 | sed 's/.*: //; s/x/ /')
  adb shell input tap $((larg / 2)) $((alt * 66 / 100))
  sleep 7
  foto 8-andou-com-o-toque
fi
# o jogo de novo, agora pelo capítulo 5: a casa da Marina
adb logcat -d -s godot:V AndroidRuntime:E DEBUG:F > "$pasta/godot.log"
adb shell am force-stop "$pacote"
adb logcat -c
abre
espera_o_livro
sleep 2
[ -n "$TV" ] || tecla 20
# o livro abre onde se jogou por último, no botão Continuar: a primeira seta vai ao botão de recomeçar, as outras viram as páginas
tecla 23
sleep 5
PAUSA=8 tecla 22 22 22 22 22
sleep 4
foto 9-pagina-do-capitulo-5
tecla 23
sleep 25
foto 10-o-dia-dos-cochichos
tecla 23
sleep 6
foto 11-bua
tecla 23
sleep 8
for _ in $(seq 60); do
  disse "casa, pode andar" && break
  PAUSA=1 tecla 23
done
sleep 4
foto 12-casa-da-marina
anda 21 4
sleep 1
tecla 23
foto 13-na-sala
adb logcat -d -s godot:V AndroidRuntime:E DEBUG:F >> "$pasta/godot.log"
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
im.thumbnail((640, 900) if im.width > im.height else (420, 900))
b = io.BytesIO(); im.save(b, 'JPEG', quality=62)
s = base64.b64encode(b.getvalue()).decode()
for k in range(0, len(s), 160): print('FOTO', s[k:k+160])
PY
    echo "::endgroup::"
  done
fi
exit 0
