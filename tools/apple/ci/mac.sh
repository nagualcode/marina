#!/bin/bash
# Abre o aplicativo num Mac de verdade, fotografa a janela e o embrulha num .dmg (com assinatura local, sem conta da Apple).
set -euo pipefail
zip="$1"; dmg="$2"
mkdir -p capturas /tmp/mac
unzip -q "$zip" -d /tmp/mac && rm "$zip"
app="$(find /tmp/mac -maxdepth 1 -name '*.app' | head -1)"
xattr -cr "$app"
codesign --force --deep --sign - "$app"
codesign --verify --deep --strict "$app" && echo "assinatura local em ordem"
bin="$app/Contents/MacOS/$(plutil -extract CFBundleExecutable raw "$app/Contents/Info.plist")"
file "$bin"
"$bin" --verbose --resolution 1280x800 > capturas/mac.log 2>&1 &
pid=$!
for s in 1 2 3 4; do
  sleep 10
  screencapture -x "capturas/mac-$s.png" || true
done
if kill -0 "$pid" 2> /dev/null; then echo "aberto e vivo depois de 40 s"; else echo "o jogo fechou sozinho"; tail -40 capturas/mac.log; exit 1; fi
kill "$pid" || true
grep -E "OpenGL|Metal|ANGLE|Marina:|ERROR" capturas/mac.log | head -20 || true
mkdir -p /tmp/dmg && cp -R "$app" /tmp/dmg/ && ln -s /Applications /tmp/dmg/Applications
hdiutil create -volname "Marina" -srcfolder /tmp/dmg -ov -format UDZO "$dmg" > /dev/null
ls -la "$dmg"
