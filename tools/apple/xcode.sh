#!/bin/bash
# Gera o projeto do Xcode e o abre, pronto para rodar no iPhone ou enviar ao TestFlight. Rode no seu Mac, na pasta do jogo:
#
#     bash tools/apple/xcode.sh              pergunta o Team ID na primeira vez e o guarda só no seu Mac
#     bash tools/apple/xcode.sh ABCDE12345   já com o Team ID
#
# Precisa só do Xcode. O Godot e os modelos da Apple são baixados na primeira vez, se faltarem (1,4 GB).
set -euo pipefail
cd "$(dirname "$0")/../.."
V=4.8
guardado="$HOME/.marina-apple"                       # fora do repositório, que é público
modelos="$HOME/Library/Application Support/Godot/export_templates/$V.stable"
base="https://github.com/godotengine/godot/releases/download/$V-stable"

[ "$(uname)" = Darwin ] || { echo "Este script é para o Mac."; exit 1; }
xcodebuild -version > /dev/null 2>&1 || { echo "Instale o Xcode pela App Store, abra uma vez e aceite os termos."; exit 1; }

# ---- o Godot, na versão do projeto ----
godot=""
for g in "${GODOT:-}" /Applications/Godot.app/Contents/MacOS/Godot "$HOME/Applications/Godot.app/Contents/MacOS/Godot" "$(command -v godot || true)" "$HOME/.marina-godot/Godot.app/Contents/MacOS/Godot"; do
  if [ -n "$g" ] && [ -x "$g" ] && "$g" --version 2> /dev/null | grep -q "^$V\.stable"; then godot="$g"; break; fi
done
if [ -z "$godot" ]; then
  echo "Baixando o Godot $V..."
  mkdir -p "$HOME/.marina-godot"
  curl -fL --retry 3 -o /tmp/godot-mac.zip "$base/Godot_v$V-stable_macos.universal.zip"
  unzip -qo /tmp/godot-mac.zip -d "$HOME/.marina-godot" && rm /tmp/godot-mac.zip
  godot="$HOME/.marina-godot/Godot.app/Contents/MacOS/Godot"
fi
if [ ! -f "$modelos/ios.zip" ]; then
  echo "Baixando os modelos de exportação (1,4 GB, só desta vez)..."
  mkdir -p "$modelos"
  curl -fL --retry 3 -o /tmp/modelos.tpz "$base/Godot_v$V-stable_export_templates.tpz"
  unzip -qjo /tmp/modelos.tpz 'templates/ios.zip' 'templates/macos.zip' 'templates/version.txt' -d "$modelos" && rm /tmp/modelos.tpz
fi

# ---- a sua equipe na Apple ----
time_id="${1:-}"
[ -n "$time_id" ] || { [ -f "$guardado" ] && time_id="$(cat "$guardado")"; }
if [ -z "$time_id" ]; then
  echo "O Team ID tem 10 letras e números. Fica em developer.apple.com/account, na parte Membership details."
  read -r -p "Team ID: " time_id
fi
[[ "$time_id" =~ ^[A-Z0-9]{10}$ ]] || { echo "\"$time_id\" não parece um Team ID (10 letras maiúsculas e números)."; exit 1; }
echo "$time_id" > "$guardado"

# ---- o projeto ----
echo "Lendo a arte e as músicas (a primeira vez demora uns minutos)..."
"$godot" --headless --path . --import > /tmp/marina-import.log 2>&1 || { tail -20 /tmp/marina-import.log; exit 1; }
mkdir -p builds/ios
echo "Gerando o projeto do Xcode..."
"$godot" --headless --path . --export-release "iOS" builds/ios/Marina.ipa > /tmp/marina-ios.log 2>&1 || true
[ -f builds/ios/Marina.pck ] && [ -d builds/ios/Marina.xcodeproj ] || { grep -iE "error" /tmp/marina-ios.log | head; exit 1; }
sed -i '' "s/DEVELOPMENT_TEAM = [A-Z0-9]*;/DEVELOPMENT_TEAM = $time_id;/" builds/ios/Marina.xcodeproj/project.pbxproj
versao="$(sed -n 's/^config\/version="\(.*\)"/\1/p' project.godot)"
echo
echo "Pronto: builds/ios/Marina.xcodeproj (versão $versao). Abrindo o Xcode."
echo "  Para testar no iPhone: ligue o aparelho, escolha-o no alto da janela e aperte o botão de tocar."
echo "  Para o TestFlight:     escolha \"Any iOS Device\", menu Product > Archive, depois Distribute App > App Store Connect."
open builds/ios/Marina.xcodeproj
