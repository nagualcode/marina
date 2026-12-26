#!/usr/bin/env bash
# Compila o motor do jogo para um tipo de aparelho: o mesmo Godot de sempre, com estas diferenças (marina.patch):
#  - as cores do nosso desenho vão para a tela como estão (o Godot leva cada ponto para "linear" e traz de volta);
#  - a profundidade de cada imagem não é guardada na memória depois de usada;
#  - o som do Android sai em duas faixas: a música bem adiantada, o que responde ao dedo com pouca espera;
#  - cada programa da placa de vídeo só é compilado quando alguma coisa é pintada com ele (antes eram todos, usados ou não),
#    e o texto de onde ele veio sai da memória;
#  - os shaders são lidos mais depressa, e as classes não guardam mais, cada uma, uma cópia de tudo o que herdaram (18 MB);
#  - o que o jogo não usa (física, navegação, realidade virtual, vídeo…) fica de fora (modulos.py, e perfil.py para as classes).
# O jogo funciona igual com o Godot oficial, só que cada ponto da tela custa um pouco mais e tudo demora mais para abrir.
#
#   nativo/motor/compila.sh arm64 pasta/de/saida        (arm64, arm32, x86_64 ou x86_32; linux: para os testes, sem Android)
#
# Precisa de python com scons e zstandard e, menos no linux, do Java 17 e do Android SDK (ANDROID_HOME). Leva uns 30 minutos.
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
python3 "$aqui/perfil.py" "$aqui/../.." "$fonte/perfil.json"
cd "$fonte"
if [ "$arq" = linux ]; then
  scons platform=linuxbsd target=template_release arch=x86_64 use_llvm=yes linker=lld production=no debug_symbols=no lto=none "profile=$aqui/modulos.py" "build_profile=$fonte/perfil.json" disable_path_overrides=no accesskit=no
  cp bin/godot.linuxbsd.template_release.x86_64.llvm "$saida/"
  exit
fi
leitor=no
python3 misc/scripts/install_accesskit.py >/dev/null && leitor=yes      # o leitor de tela do aparelho continua funcionando
mais=""
[ "$arq" = arm32 ] && mais="ccflags=-mthumb"          # instruções de dois bytes: um quarto menor, na mesma velocidade
scons platform=android target=template_release "arch=$arq" production=yes lto=thin "profile=$aqui/modulos.py" "build_profile=$fonte/perfil.json" "accesskit=$leitor" swappy=no $mais
case "$arq" in arm64) abi=arm64-v8a ;; arm32) abi=armeabi-v7a ;; x86_64) abi=x86_64 ;; x86_32) abi=x86 ;; esac
mkdir -p "$saida/$abi"
cp "platform/android/java/lib/libs/release/$abi/libgodot_android.so" "$saida/$abi/"
raspa="$(ls "$ANDROID_HOME"/ndk/*/toolchains/llvm/prebuilt/*/bin/llvm-strip | sort -V | tail -1)"
"$raspa" --strip-unneeded "$saida/$abi/libgodot_android.so"
ls -l "$saida/$abi" | awk 'NF > 8 {printf "%s  %.1f MB\n", $NF, $5 / 1048576}'
