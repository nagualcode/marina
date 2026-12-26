#!/usr/bin/env bash
# A prova dos nove: desenha tudo duas vezes, com o código da página (JavaScript) e com o código convertido (C++), e compara número por número.
#   (cd nativo/conversor && npm install)      # só na primeira vez
#   nativo/conversor/prova.sh                 # uns 3 minutos; precisa de node e clang++
set -euo pipefail
aqui="$(cd "$(dirname "$0")" && pwd)"; src="$aqui/../src"
obra="${OBRA:-${TMPDIR:-/tmp}/marina-prova}"; mkdir -p "$obra/obj"
export PROVA=1      # leva junto a lista do que se desenha (prova.js)
node "$aqui/conversor.mjs" "$obra/gerado"
nucleos="$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 2)"
for f in "$obra"/gerado/*.cpp "$src"/{base,terra,caneta,prova}.cpp; do
  o="$obra/obj/$(basename "$f" .cpp).o"
  if [ ! -f "$o" ] || [ -n "$(find "$f" "$src" "$obra/gerado" \( -name '*.hpp' -o -path "$f" \) -newer "$o" -print -quit)" ]; then printf '%s\0%s\0' "$f" "$o"; fi
done > "$obra/falta"
if [ -s "$obra/falta" ]; then
  xargs -0 -P "$nucleos" -n 2 bash -c "\"\${CXX:-clang++}\" -std=c++17 -O2 -ffp-contract=off -fsigned-char -fno-exceptions -fno-rtti -w -I\"$obra/gerado\" -I\"$src\" -c \"\$1\" -o \"\$2.tmp\" && mv \"\$2.tmp\" \"\$2\"" _ < "$obra/falta"
fi
"${CXX:-clang++}" "$obra"/obj/*.o -o "$obra/prova" -lpthread
prova() { node "$aqui/prova.mjs" "$@"; }
prova lista "$obra/lista.txt"
echo "Os moldes:"; "$obra/prova" moldes "$obra/moldes.bin" 2>/dev/null; prova moldes "$obra/moldes.bin"
echo "Personagens, bichos, objetos, páginas e desafios:"; "$obra/prova" cenas "$obra/cenas.bin" 2>/dev/null; prova cenas "$obra/cenas.bin"
echo "Os lugares:"; "$obra/prova" "$obra/lista.txt" "$obra/lugares.bin" 2>/dev/null; prova confere "$obra/lista.txt" "$obra/lugares.bin"
echo "O chão dos lugares:"; "$obra/prova" terra "$obra/lista.txt" "$obra/terra.bin" 2>/dev/null; prova terra "$obra/lista.txt" "$obra/terra.bin"
