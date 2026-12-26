#!/usr/bin/env bash
# Compila a mão que desenha (a biblioteca que o jogo usa para desenhar no próprio aparelho).
#   nativo/compila.sh              para este computador (Mac ou Linux)
#   nativo/compila.sh android      para celulares, tablets e televisões (precisa do NDK: ANDROID_NDK_HOME ou ANDROID_HOME)
#   nativo/compila.sh emulador     para o emulador de Android em computadores Intel (o de Mac com chip da Apple usa a de cima)
# O que sai vai para nativo/bin. Só é preciso compilar de novo quando nativo/src ou nativo/gerado mudam.
set -euo pipefail
aqui="$(cd "$(dirname "$0")" && pwd)"
alvo="${1:-}"
[ -n "$alvo" ] || case "$(uname -s)" in Darwin) alvo=macos ;; *) alvo=linux ;; esac
obras="${OBRAS:-$aqui/build}"
nucleos="$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 2)"
comuns=(-std=c++17 -O2 -DNDEBUG -ffp-contract=off -fsigned-char -fPIC -fno-exceptions -fno-rtti -fvisibility=hidden -fvisibility-inlines-hidden -ffunction-sections -fdata-sections -w "-I$aqui/gerado" "-I$aqui/src")
mkdir -p "$aqui/bin"

# compila tudo que mudou com o compilador e as opções dadas, e junta em "saida"
faz() { # nome, saida, compilador, opções para compilar… -- opções para juntar…
  local nome="$1" saida="$2" cxx="$3"; shift 3
  local antes=() depois=() lado=0
  for q in "$@"; do if [ "$q" = "--" ]; then lado=1; elif [ $lado = 0 ]; then antes+=("$q"); else depois+=("$q"); fi; done
  local pasta="$obras/$nome" f o
  mkdir -p "$pasta"
  local lista=()
  for f in "$aqui"/gerado/*.cpp "$aqui"/src/{base,terra,caneta,formas,bandeja,parado,tintas,celas,chao,gd,mao,sala,banda,banda_godot,godot}.cpp; do
    o="$pasta/$(basename "$f" .cpp).o"
    lista+=("$o")
    if [ ! -f "$o" ] || [ "$f" -nt "$o" ] || [ -n "$(find "$aqui/src" "$aqui/gerado" -name '*.hpp' -newer "$o" -print -quit)" ]; then printf '%s\0%s\0' "$f" "$o"; fi
  done > "$pasta/falta"
  export CXX_="$cxx" OPC_="$(printf '%q ' "${comuns[@]}" ${antes[@]+"${antes[@]}"})"
  if [ -s "$pasta/falta" ]; then xargs -0 -P "$nucleos" -n 2 bash -c 'eval "$CXX_ $OPC_ -c \"\$1\" -o \"\$2.tmp\"" && mv "$2.tmp" "$2"' _ < "$pasta/falta"; fi
  # troca o arquivo de uma vez: quem está com a biblioteca aberta (o editor, um jogo rodando) continua com a antiga
  "$cxx" "${lista[@]}" ${antes[@]+"${antes[@]}"} -shared -o "$pasta/pronta" ${depois[@]+"${depois[@]}"}
  mv -f "$pasta/pronta" "$saida"
  ls -l "$saida" | awk '{printf "%s  %.1f MB\n", $NF, $5 / 1048576}'
}

case "$alvo" in
  linux) faz linux "$aqui/bin/libmarina.linux.x86_64.so" "${CXX:-clang++}" -- -static-libstdc++ -static-libgcc -Wl,--gc-sections -Wl,-s ;;
  macos) for a in arm64 x86_64; do faz "macos-$a" "$obras/libmarina.$a.dylib" "${CXX:-clang++}" -arch "$a" -mmacosx-version-min=11.0 -- -Wl,-dead_strip -Wl,-x -install_name @rpath/libmarina.macos.dylib; done
    lipo -create "$obras/libmarina.arm64.dylib" "$obras/libmarina.x86_64.dylib" -output "$obras/libmarina.macos.dylib"; codesign --force -s - "$obras/libmarina.macos.dylib"; mv -f "$obras/libmarina.macos.dylib" "$aqui/bin/"; ls -l "$aqui/bin/libmarina.macos.dylib" ;;
  android | emulador)
    ndk="${ANDROID_NDK_HOME:-}"; [ -n "$ndk" ] || ndk="$(ls -d "${ANDROID_HOME:-$HOME/Library/Android/sdk}"/ndk/* 2>/dev/null | sort -V | tail -1)"
    [ -d "$ndk" ] || { echo "Não achei o NDK do Android (ANDROID_NDK_HOME)" >&2; exit 1; }
    caixa="$(ls -d "$ndk"/toolchains/llvm/prebuilt/*/bin | head -1)"
    if [ "$alvo" = android ]; then quais=("arm64 aarch64-linux-android24" "arm32 armv7a-linux-androideabi24"); else quais=("x86_64 x86_64-linux-android24" "x86_32 i686-linux-android24"); fi
    for q in "${quais[@]}"; do set -- $q
      faz "android-$1" "$aqui/bin/libmarina.android.$1.so" "$caixa/clang++" "--target=$2" -- -static-libstdc++ -Wl,--gc-sections -Wl,-s -Wl,-z,max-page-size=16384 -llog; done ;;
  *) echo "Não conheço o alvo $alvo" >&2; exit 1 ;;
esac
