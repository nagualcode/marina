#!/bin/bash
# Records the songs again: ./gravar.sh [song song ...]      needs node, ffmpeg and python3 with numpy and scipy
cd "$(dirname "$0")" || exit 1
notes=$(mktemp -d)
node exportar.mjs "$notes" "$@" > /dev/null || exit 1
python3 gravar.py "$notes" ../../audio/musicas "$@"
rm -r "$notes"
