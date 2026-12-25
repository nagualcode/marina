#!/usr/bin/env bash
# Compila o motor do jogo para um tipo de aparelho Android: o mesmo Godot de sempre, com três diferenças (marina.patch):
#  - as cores do nosso desenho vão para a tela como estão (o Godot leva cada ponto para "linear" e traz de volta);
#  - a profundidade de cada imagem não é guardada na memória depois de usada;
#  - o que o jogo não usa (física, navegação, realidade virtual, vídeo…) fica de fora (modulos.py).
# O jogo funciona igual com o Godot oficial, só que cada ponto da tela custa um pouco mais.
#
#   nativo/motor/compila.sh arm64 pasta/de/saida        (arm64, arm32, x86_64 ou x86_32)
#
# Precisa de python com scons e zstandard, do Java 17 e do Android SDK (ANDROID_HOME). Leva uns 30 minutos.
set -euo pipefail
aqui="$(cd "$(dirname "$0")" && pwd)"
arq="$1"
saida="$(mkdir -p "$2" && cd "$2" && pwd)"
versao="$(cat "$aqui/VERSAO")"
fonte="${GODOT_FONTE:-${TMPDIR:-/tmp}/godot-$versao}"
if [ ! -d "$fonte" ]; then
  git clone -q --depth 1 --branch "$versao" https://github.com/godotengine/godot "$fonte"
  git -C "$fonte" apply "$aqui/marina.patch"
fi
cd "$fonte"
leitor=no
python3 misc/scripts/install_accesskit.py >/dev/null && leitor=yes      # o leitor de tela do aparelho continua funcionando
scons platform=android target=template_release "arch=$arq" production=yes lto=thin "profile=$aqui/modulos.py" "accesskit=$leitor" swappy=no
case "$arq" in arm64) abi=arm64-v8a ;; arm32) abi=armeabi-v7a ;; x86_64) abi=x86_64 ;; x86_32) abi=x86 ;; esac
mkdir -p "$saida/$abi"
cp "platform/android/java/lib/libs/release/$abi/libgodot_android.so" "$saida/$abi/"
raspa="$(ls "$ANDROID_HOME"/ndk/*/toolchains/llvm/prebuilt/*/bin/llvm-strip | sort -V | tail -1)"
"$raspa" --strip-unneeded "$saida/$abi/libgodot_android.so"
ls -l "$saida/$abi" | awk 'NF > 8 {printf "%s  %.1f MB\n", $NF, $5 / 1048576}'
