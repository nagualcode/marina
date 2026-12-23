#!/bin/bash
# Instala o APK no emulador ligado, abre o jogo, fotografa a tela e guarda o que o Godot disse.
# emulador.sh arquivo.apk pasta
apk="$1"
pasta="${2:-capturas}"
pacote=com.nagualcode.marina
mkdir -p "$pasta"
adb install -r "$apk" || exit 1
adb logcat -c
adb shell monkey -p "$pacote" -c android.intent.category.LAUNCHER 1 > /dev/null
foto() { adb exec-out screencap -p > "$pasta/$1.png"; }
sleep 45
foto 1-abertura
# toca no meio da tela, como quem quer jogar
read -r larg alt < <(adb shell wm size | tail -1 | sed 's/.*: //; s/x/ /')
adb shell input tap $((larg / 2)) $((alt * 3 / 4))
sleep 30
foto 2-depois-do-toque
adb logcat -d -s godot:V AndroidRuntime:E DEBUG:F > "$pasta/godot.log"
adb shell pidof "$pacote" > /dev/null && echo "O jogo continua aberto." || echo "O jogo fechou!"
grep -E "SCRIPT ERROR|SHADER ERROR|ERROR|FATAL" "$pasta/godot.log" | sort | uniq -c | head -20
