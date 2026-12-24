#!/bin/bash
# Abre o jogo num iPhone e num iPad simulados e fotografa a tela. O toque é dado na janela do simulador.
set -euo pipefail
pasta="$1"
mkdir -p capturas
fotos="$PWD/capturas"
cd "$pasta"
xcodebuild -project Marina.xcodeproj -scheme Marina -configuration Debug -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' ARCHS=arm64 ONLY_ACTIVE_ARCH=NO \
  -derivedDataPath /tmp/ds CODE_SIGNING_ALLOWED=NO build > /tmp/simula.log 2>&1 \
  || { grep -E "error|fatal|Undefined|ld:" /tmp/simula.log | head -40; tail -20 /tmp/simula.log; exit 1; }
app="$(find /tmp/ds/Build/Products -maxdepth 2 -name '*.app' | head -1)"
echo "pronto: $app"
xcrun simctl list devices available | grep -E "iPhone|iPad" | head -30

abre() {  # nome do aparelho, apelido das fotos
  local id
  id="$(xcrun simctl list devices available | grep -E "$1" | head -1 | grep -oE '[0-9A-F-]{36}' || true)"
  [ -n "$id" ] || { echo "sem $1"; return 0; }
  echo "== $1 ($id)"
  xcrun simctl boot "$id" || true
  xcrun simctl bootstatus "$id" -b > /dev/null
  xcrun simctl install "$id" "$app"
  xcrun simctl launch --terminate-running-process --stdout="$fotos/$2.log" --stderr="$fotos/$2.err" "$id" com.nagualcode.marina
  for s in 1 2 3 4 5 6; do
    sleep 15
    xcrun simctl io "$id" screenshot "$fotos/$2-$s.png" > /dev/null 2>&1 || true
  done
  xcrun simctl spawn "$id" launchctl list | grep -c nagualcode || echo "o jogo fechou sozinho"
  xcrun simctl terminate "$id" com.nagualcode.marina || true
  xcrun simctl shutdown "$id" || true
}

abre "iPhone 1[5-9] Pro \(" iphone
abre "iPad (Pro|Air)" ipad
ls -la "$fotos"
head -30 "$fotos"/iphone.log || true
grep -iE "error|fail" "$fotos"/*.log "$fotos"/*.err | head -20 || true
