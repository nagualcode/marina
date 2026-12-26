#!/bin/bash
# Põe o motor do jogo (nativo/motor) no lugar do oficial, no projeto Android que tools/ci/android_tv.sh acabou de preparar.
#
#   tools/ci/motor.sh pasta        (a pasta que nativo/motor/compila.sh encheu: arm64-v8a/libgodot_android.so…)
#
# Sem a pasta, ou sem um dos tipos de aparelho, fica o motor oficial: o jogo funciona com os dois.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."
pasta="${1:-motor}"
python3 - "$pasta" <<'PY'
import glob, os, sys, zipfile
pasta = sys.argv[1]
novos = {a: os.path.join(pasta, a, 'libgodot_android.so') for a in ('arm64-v8a', 'armeabi-v7a', 'x86_64', 'x86')}
novos = {'jni/%s/libgodot_android.so' % a: p for a, p in novos.items() if os.path.isfile(p)}
if not novos:
    sys.exit('Motor do jogo: não veio nenhum; fica o oficial')
for aar in glob.glob('android/build/libs/release/*.aar'):
    trocados = []
    with zipfile.ZipFile(aar) as de, zipfile.ZipFile(aar + '.novo', 'w', zipfile.ZIP_DEFLATED) as para:
        for i in de.infolist():
            if i.filename in novos:
                antes = i.file_size
                para.write(novos[i.filename], i.filename)
                trocados.append('%s %.1f MB (era %.1f)' % (i.filename.split('/')[1], os.path.getsize(novos[i.filename]) / 1048576, antes / 1048576))
            else:
                para.writestr(i, de.read(i.filename))
    os.replace(aar + '.novo', aar)
    print('Motor do jogo em %s: %s' % (os.path.basename(aar), ', '.join(trocados) or 'nada trocado'))
PY
