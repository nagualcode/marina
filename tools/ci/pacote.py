#!/usr/bin/env python3
"""Diz quanto pesa cada parte de um .aab, e se ele cabe nos limites da Google Play:
200 MB para o módulo base (com as bibliotecas de um só processador) e 1,5 GB para cada pacote de arquivos."""
import collections
import sys
import zipfile

LIMITE = {'base': 200, None: 1536}
z = zipfile.ZipFile(sys.argv[1])
pesos, libs = collections.Counter(), collections.Counter()
for i in z.infolist():
    parte = i.filename.split('/')[0]
    if parte.startswith(('META-INF', 'BUNDLE-METADATA', 'Bundle')) or '/' not in i.filename:
        continue
    if '/lib/' in i.filename:
        libs[parte, i.filename.split('/')[2]] += i.compress_size
    else:
        pesos[parte] += i.compress_size
print('### %s' % sys.argv[1].split('/')[-1])
ok = True
for parte in sorted(set(pesos) | {p for p, _ in libs}):
    maior = max([v for (p, _), v in libs.items() if p == parte] or [0])
    total = (pesos[parte] + maior) / 1e6
    limite = LIMITE.get(parte, LIMITE[None])
    ok = ok and total < limite
    print('- %s: %.0f MB por aparelho (limite %d MB)%s' % (parte, total, limite, '' if total < limite else ' **passou do limite**'))
for (parte, arq), v in sorted(libs.items()):
    print('  - %s, %s: %.0f MB' % (parte, arq, v / 1e6))
sys.exit(0 if ok else 1)
