#!/bin/bash
# Mede a mesma coisa com dois APKs: quanto demora para abrir (primeira vez e depois), entrar no capítulo, e quanta memória usa.
# ensaio_abre.sh antes.apk depois.apk pasta
pasta="$3"; pacote=com.nagualcode.marina; mkdir -p "$pasta"
adb root; sleep 3
adb shell settings put secure immersive_mode_confirmations confirmed
adb shell wm size "${TELA:-540x1200}"; adb shell wm density "${DENSIDADE:-210}"
disse() { adb logcat -d -s godot:V | grep -c "$1"; }
tecla() { for k in "$@"; do adb shell input keyevent "$k"; sleep "${PAUSA:-2}"; done; }
abre() {   # nome
  adb shell am force-stop $pacote; sleep 2; adb shell "echo 3 > /proc/sys/vm/drop_caches"; adb logcat -c
  t0=$(adb shell date +%s.%N)
  adb shell monkey -p $pacote -c "${CATEGORIA:-android.intent.category.LAUNCHER}" 1 > /dev/null
  if [ -n "$FOTOS" ]; then for k in $(seq -w 14); do echo "$k $(adb shell date +%s.%N)" >> "$pasta/$1-horas.txt"; adb exec-out screencap -p > "$pasta/$1-$k.png"; done; fi
  for _ in $(seq 120); do [ "$(disse 'abertura acabou')" -gt 0 ] && break; sleep 1; done
  t1=$(adb logcat -d -v epoch -s godot:V | grep "abertura acabou" | head -1 | awk '{print $1}')
  echo "$1: livro em $(echo "$t1 - $t0" | bc) s" | tee -a "$pasta/tempos.txt"
}
entra() {  # nome: do livro até a primeira página do capítulo 1, e até poder andar
  sleep "${ESPERA:-3}"
  [ -n "$TV" ] || tecla 20
  tecla 23; sleep 4
  adb shell dumpsys meminfo $pacote > "$pasta/$1-mem-livro.txt"
  t0=$(adb shell date +%s.%N); adb shell input keyevent 23
  for _ in $(seq 160); do [ "$(disse 'pode andar')" -gt 0 ] && break; sleep 1; adb shell input keyevent 23; done
  t1=$(adb logcat -d -v epoch -s godot:V | grep "pode andar" | head -1 | awk '{print $1}')
  echo "$1: do botão até poder andar (com as falas) em $(echo "$t1 - $t0" | bc) s" | tee -a "$pasta/tempos.txt"
  sleep 6
  adb shell dumpsys meminfo $pacote > "$pasta/$1-mem-vila.txt"
  adb exec-out screencap -p > "$pasta/$1-vila.png"
  adb shell "top -H -b -n 2 -d 4 -m 12 -p \$(pidof $pacote)" > "$pasta/$1-top.txt"
  tecla 4; sleep 3; adb exec-out screencap -p > "$pasta/$1-menu.png"
  adb shell "top -H -b -n 2 -d 4 -m 12 -p \$(pidof $pacote)" > "$pasta/$1-top-menu.txt"
  tecla 4; sleep 2; adb exec-out screencap -p > "$pasta/$1-volta.png"
  adb logcat -d -v epoch -s godot:V AndroidRuntime:E DEBUG:F ActivityTaskManager:I > "$pasta/$1.log"
}
n=0
for apk in "$1" "$2"; do
  n=$((n + 1)); nome=$([ $n = 1 ] && echo antes || echo depois)
  [ -s "$apk" ] || continue
  adb uninstall $pacote > /dev/null 2>&1
  adb install -r "$apk" || exit 1
  FOTOS=1 abre "$nome-1"; entra "$nome-1"
  FOTOS=1 abre "$nome-2"; ESPERA=1 entra "$nome-2"
done
cat "$pasta/tempos.txt"
grep -H "TOTAL PSS\|Native Heap\|Graphics:\|GL mtrack\|Code:" "$pasta"/*-mem-*.txt | sed 's#.*/##' | cut -c1-140
exit 0
