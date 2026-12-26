#!/bin/bash
# Abre o jogo muitas vezes, também logo depois de o sistema mudar de tamanho ou de tema, e conta as que não deram certo. ensaio_teima.sh antes.apk depois.apk pasta
pasta="$3"; pacote=com.nagualcode.marina; mkdir -p "$pasta"
adb shell settings put secure immersive_mode_confirmations confirmed
uma() {  # nome como
  adb shell am force-stop $pacote; sleep 1; adb logcat -c
  case "$2" in
    tamanho) adb shell wm size 540x1200; adb shell wm density $((205 + RANDOM % 20)) ;;
    letra) adb shell settings put system font_scale 1.$((RANDOM % 3))5 ;;
    instala) adb install -r "$3" > /dev/null; adb shell wm density $((205 + RANDOM % 20)) ;;
  esac
  adb shell monkey -p $pacote -c android.intent.category.LAUNCHER 1 > /dev/null
  [ "$2" = depois ] && { sleep 1.2; adb shell settings put system font_scale 1.$((RANDOM % 3))0; }
  for _ in $(seq 40); do adb logcat -d -s godot:V | grep -q "abertura acabou" && break; sleep 1; done
  if adb logcat -d -s godot:V | grep -q "abertura acabou" && [ -n "$(adb shell pidof $pacote)" ]; then echo "$1 $2: abriu" >> "$pasta/teima.txt"; else
    echo "$1 $2: NAO ABRIU" >> "$pasta/teima.txt"; adb logcat -d -v threadtime | grep -i "nagualcode\|godot\|ActivityTaskManager\|relaunch\|config" | cut -c1-260 | head -80 > "$pasta/falha-$1-$2-$RANDOM.txt"; fi
}
adb logcat -d -v threadtime | grep -i "ActivityTaskManager\|overlay" | tail -5
n=0
for apk in "$2" "$1" "$2"; do n=$((n + 1)); nome=$([ "$apk" = "$1" ] && echo antes || echo depois)$n
  [ -s "$apk" ] || continue
  adb uninstall $pacote > /dev/null 2>&1; adb install -r "$apk" > /dev/null || exit 1
  for k in 1 2 3; do uma $nome tamanho; done; for k in 1 2; do uma $nome letra; done; for k in 1 2 3; do uma $nome instala "$apk"; done; for k in 1 2 3; do uma $nome normal; done; for k in 1 2; do uma $nome depois; done
done
sort "$pasta/teima.txt" | uniq -c
exit 0
