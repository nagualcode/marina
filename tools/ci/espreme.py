#!/usr/bin/env python3
"""Encolhe a arte antes de empacotar, sem mudar um byte do conteúdo.
O Godot grava os recursos comprimidos em blocos de 4 KB, pequenos demais para render. Aqui cada arquivo é comprimido
de novo num bloco só, no nível mais alto do zstd. O jogo lê igual: o tamanho do bloco está escrito no próprio arquivo
(core/io/file_access_compressed.cpp). Roda no GitHub Actions; no repositório a arte fica como o importador gravou.

  python3 tools/ci/espreme.py art        (precisa do programa zstd)"""
import os
import pathlib
import struct
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

MAGICA, ZSTD = b'RSCC', 2


def zstd(dados, *opcoes):
    return subprocess.run(['zstd', '-q', '-c', *opcoes], input=dados, stdout=subprocess.PIPE, check=True).stdout


def abre(b):
    modo, bloco, total = struct.unpack('<III', b[4:16])
    assert modo == ZSTD, 'compressão desconhecida: %d' % modo
    n = total // bloco + 1
    tamanhos = struct.unpack('<%dI' % n, b[16:16 + 4 * n])
    inicio = 16 + 4 * n
    dados = zstd(b[inicio:inicio + sum(tamanhos)], '-d')
    assert len(dados) == total, 'tamanho errado'
    return dados


def espreme(p):
    antes = p.read_bytes()
    if antes[:4] != MAGICA:
        return len(antes), len(antes)
    dados = abre(antes)
    feito = zstd(dados, '--ultra', '-22', '--no-check')
    # um byte a mais que o conteúdo: assim o Godot conta exatamente um bloco
    depois = MAGICA + struct.pack('<IIII', ZSTD, len(dados) + 1, len(dados), len(feito)) + feito + MAGICA
    assert abre(depois) == dados, 'não voltou igual: %s' % p
    if len(depois) >= len(antes):
        return len(antes), len(antes)
    p.write_bytes(depois)
    return len(antes), len(depois)


arquivos = [p for raiz in sys.argv[1:] for p in sorted(pathlib.Path(raiz).rglob('*')) if p.suffix in ('.res', '.scn')]
assert arquivos, 'nenhum arquivo encontrado'
with ThreadPoolExecutor(os.cpu_count()) as fila:
    contas = list(fila.map(espreme, arquivos))
print('- arte: %.0f MB viraram %.0f MB, em %d arquivos, sem perda' % (sum(a for a, _ in contas) / 1e6, sum(d for _, d in contas) / 1e6, len(arquivos)))
