#!/bin/bash
# O aplicativo do Mac assinado para a Mac App Store (ou para o TestFlight do Mac). Rode no seu Mac, na pasta do jogo:
#
#     bash tools/apple/mac-loja.sh ABCDE12345 perfil.provisionprofile
#
# Antes, na sua conta: o identificador com.nagualcode.marina, os certificados "Apple Distribution" e "Mac Installer Distribution"
# (Xcode > Settings > Accounts > Manage Certificates) e um perfil "Mac App Store Connect" para esse identificador.
set -euo pipefail
cd "$(dirname "$0")/../.."
equipe="${1:?falta o Team ID}"; perfil="${2:?falta o arquivo .provisionprofile}"
godot="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
[ -x "$godot" ] || godot="$HOME/.marina-godot/Godot.app/Contents/MacOS/Godot"
[ -x "$godot" ] || { echo "Rode antes tools/apple/xcode.sh, que baixa o Godot."; exit 1; }
quem() { security find-identity -v $2 | grep "$1" | grep "($equipe)" | head -1 | sed 's/.*"\(.*\)"/\1/'; }
app_cert="$(quem "Apple Distribution" "-p codesigning")"; pkg_cert="$(quem "Mac Developer Installer" "")"
[ -n "$app_cert" ] || { echo "Não achei o certificado Apple Distribution desta equipe."; exit 1; }
[ -n "$pkg_cert" ] || { echo "Não achei o certificado Mac Installer Distribution desta equipe."; exit 1; }
rm -rf /tmp/marina-mac && mkdir -p /tmp/marina-mac builds/mac
"$godot" --headless --path . --export-release "macOS" /tmp/marina-mac/Marina.zip > /tmp/marina-mac.log 2>&1 || true
unzip -q /tmp/marina-mac/Marina.zip -d /tmp/marina-mac
app="$(find /tmp/marina-mac -maxdepth 1 -name '*.app' | head -1)"
xattr -cr "$app"
cp "$perfil" "$app/Contents/embedded.provisionprofile"
cat > /tmp/marina-mac/direitos.plist <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>com.apple.security.app-sandbox</key><true/>
<key>com.apple.application-identifier</key><string>$equipe.com.nagualcode.marina</string>
<key>com.apple.developer.team-identifier</key><string>$equipe</string>
</dict></plist>
PLIST
codesign --force --options runtime --entitlements /tmp/marina-mac/direitos.plist --sign "$app_cert" "$app"
codesign --verify --deep --strict "$app"
productbuild --component "$app" /Applications --sign "$pkg_cert" builds/mac/Marina.pkg
echo "Pronto: builds/mac/Marina.pkg. Abra o aplicativo Transporter (App Store) e arraste o arquivo para enviar."
