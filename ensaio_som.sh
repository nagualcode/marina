#!/bin/bash
apk="$1"; pasta="$2"; pacote=com.nagualcode.marina
mkdir -p "$pasta"
"$ANDROID_HOME/emulator/emulator" -help-audio 2>&1 | head -30
ps aux | grep -m1 qemu-system | cut -c1-600
adb root; sleep 3
adb install -r "$apk" || exit 1
adb shell settings put secure immersive_mode_confirmations confirmed
adb shell wm size 540x1200; adb shell wm density 210
adb shell getevent -pl > "$pasta/teclados.txt"
adb shell cmd media_session volume --stream 3 --set 15
adb logcat -c
marca() { echo "$(date +%s.%N) $1" | tee -a "$pasta/marcas.txt"; }
adb shell dumpsys media.audio_flinger > "$pasta/flinger0.txt"
marca abre
adb shell monkey -p "$pacote" -c android.intent.category.LAUNCHER 1 > /dev/null
disse() { adb logcat -d -s godot:V | grep -q "$1"; }
for _ in $(seq 60); do disse "abertura acabou" && break; sleep 2; done
marca titulo
sleep 20
tecla() { for k in "$@"; do adb shell input keyevent "$k"; sleep "${PAUSA:-2}"; done; }
tecla 20
tecla 23; sleep 5
tecla 23; sleep 20
tecla 23; sleep 5; tecla 23; sleep 8
for _ in $(seq 160); do disse "pode andar" && break; PAUSA=1 tecla 23; done
marca anda
adb shell dumpsys media.audio_flinger > "$pasta/flinger1.txt"
adb exec-out screencap -p > "$pasta/1.png"
# o teclado do emulador: a tecla fica mesmo apertada
ev=$(awk '/^add device/ {d=$4} /KEY_DOWN / {if (!f) {f=1; print d}}' "$pasta/teclados.txt")
echo "teclado: $ev"
segura() { adb shell "sendevent $ev 1 $1 1; sendevent $ev 0 0 0; sleep $2; sendevent $ev 1 $1 0; sendevent $ev 0 0 0"; }
(sleep 30; adb shell "top -H -b -n 3 -d 3 -m 14" > "$pasta/top_andando.txt") &
for r in $(seq 14); do segura 108 1.4; segura 106 1.2; segura 103 1.4; segura 105 1.2; done   # baixo, direita, cima, esquerda
marca parou
adb shell dumpsys media.audio_flinger > "$pasta/flinger2.txt"
adb exec-out screencap -p > "$pasta/2.png"
adb shell "top -H -b -n 1 -m 25" > "$pasta/top.txt"
sleep 10
marca fim
adb logcat -d -s godot:V AndroidRuntime:E DEBUG:F AudioTrack:V AudioFlinger:V > "$pasta/godot.log"
ls -la "$pasta"
exit 0
