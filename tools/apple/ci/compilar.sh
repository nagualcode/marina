#!/bin/bash
# Compila o projeto do Xcode para um aparelho de verdade, sem assinar: se isto passa, no Mac de quem publica só falta a assinatura.
set -euo pipefail
pasta="$1"
cd "$pasta"
xcodebuild -project Marina.xcodeproj -scheme Marina -configuration Release -sdk iphoneos -destination 'generic/platform=iOS' \
  -derivedDataPath /tmp/dd CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" build > /tmp/compila.log 2>&1 \
  || { grep -E "error|fatal|Undefined|ld:" /tmp/compila.log | head -40; tail -20 /tmp/compila.log; exit 1; }
grep -E "warning:" /tmp/compila.log | sort -u | head -10 || true
app="$(find /tmp/dd/Build/Products -maxdepth 2 -name '*.app' | head -1)"
echo "pronto: $app"
du -sh "$app"
plutil -p "$app/Info.plist" | grep -E "Identifier|Version|DisplayName|MinimumOS|DTXcode|DTSDKName" || true
