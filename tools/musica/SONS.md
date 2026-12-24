# Os sons da Marina

Tudo o que se ouve no jogo é tocado com `nostalgia.sf2` (4,2 MB, 114 sons e 2 baterias, de jardimsonoro). O arquivo inteiro fica nesta pasta, para as próximas músicas e fases. Ele não vai dentro do aplicativo: as músicas são gravadas antes, com eco, sala e fita, e o jogo só toca o arquivo pronto.

| O que o jogo usa | Onde está | Formato |
|---|---|---|
| 35 músicas em volta contínua (55 min, 27 MB) | `audio/musicas/*.ogg` | Ogg Vorbis estéreo, 44,1 kHz, −18 LUFS |
| 168 notas soltas para a interface e os desafios (2 MB) | `audio/notas.res` | QOA mono, 32 kHz (a taxa do próprio soundfont) |

Por que gravar antes: um sintetizador de soundfont calcula dezenas de vozes durante o jogo. A gravação pronta gasta só a leitura do arquivo, cabe reverb e coro sem custo, e a música nunca tropeça quando a imagem fica lenta.

## Fazer uma música nova

1. Escreva a partitura em `partituras/` (acordes e melodias por extenso; copie uma parecida e mude).
2. Se quiser outro músico numa das partes, escolha em `SONGS`, no `banda.py`.
3. Grave: `./gravar.sh nome` (precisa de `node`, `ffmpeg` e Python 3 com `numpy` e `scipy`).
4. Em `scripts/audio/synth_audio.gd`, acrescente o nome em `SONGS`, com o tom (0 = dó) e se é menor. Os efeitos da interface passam a tocar nesse tom.
5. Diga onde ela toca em `get_music_for_place`, no `scripts/core/game_state.gd`.

O gravador deixa todas as músicas com o mesmo volume e a volta sem emenda (o tamanho exato fica escrito no arquivo, em `LOOPLENGTH`).

Para ouvir um som antes de escolher: `python3 provar.py 75 teste.wav` (número do programa) ou `python3 provar.py trompa teste.wav C3 E3 G3` (músico do `banda.py`).

Notas novas para a interface: mude a lista em `notas.py`, depois `python3 notas.py pasta` e, na raiz do projeto, `godot --headless --path . --script tools/musica/juntar.gd -- pasta`.

## Os melhores sons, por função

Escolhidos medindo cada amostra do banco: afinação, firmeza do trecho que se repete e brilho.

**Melodia**

| Som | Programa | Serve para | Já toca em |
|---|---|---|---|
| Trompa | 60 | canto quente, noturno, mistério | Bosque, Jardim, Cais, Alvorada, Mercado, Porto |
| Pan Flute | 75 | ar, altura, infância | Colina, Torres, Alvorada, Pelourinho, Dunas |
| Gaita | 22 | rua, sol, saudade | Praia, Festa, Farol da Barra, voo sobre a baía |
| Corne inglês (Oboé) | 68 | caverna, melancolia | Mina, Torres |
| Flauta | 73 | leveza por cima de tudo | quase todas |
| Trompete com surdina | 56 | cabaré, madrugada | Montmartre |
| Pungi | 107 | deserto, encantamento | Deserto |
| Violino (cordas) | 48 | valsa, voo | Place Dauphine, voo do 14-bis |
| Voz sintética | 53 | sonho, espaço, robô | Cratera, voo da nave, Pirâmide |
| Onda quadrada | 80 | solo de brinquedo, sequências | capítulo 2 |
| Metais | 61 | funk, festa | Feira, Pirâmide, Olodum, prova de natação |

**Harmonia**

| Som | Programa | Serve para |
|---|---|---|
| Piano | 0 | base de quase tudo; abafado, soa a feltro |
| Piano elétrico | 4 | capítulo 2, momentos de calma |
| Violão de náilon | 24 | praia, arpejos de harpa |
| Cravo | 6 | jardim, corte, relógio |
| Acordeão + Tango Accordion | 21 e 23 | juntos e um pouco desafinados fazem a sanfona de Paris |
| Órgão de igreja | 19 | Notre-Dame |
| Órgão de tubos leve | 18 | realejo do carrossel |
| Coro (Aahs) | 52 | colchão macio, com as cordas (48) por baixo |

**Brilho:** Music Box (10) é a voz da caixinha de música e, uma ou duas oitavas abaixo e com filtro, vira as marimbas de borracha da interface. Vibrafone (11), Steel Drums (114) e Agogô (113) completam.

**Baixo:** contrabaixo (32) com o corpo do 87 por baixo, slap (36) para o funk.

**Bateria:** kit 0 para jazz, bossa e valsa; kit 16 (*Powerful*) para funk e pista.

**Bahia:** o banco não tem surdo, mas o tímpano (47) abafado com a mão vira um, e afinado: os três surdos do samba-reggae tocam as notas do baixo da música (`surdo`, no `banda.py`). O repique é o bongô, o timbal é a conga, o agogô (113) faz o ijexá. O triângulo do baião (`tri`: 60 aberto, 72 preso na mão) é calculado, e o pandeiro (`pand`) é a tecla 54 do kit 0. Na partitura do capítulo 4, `olodum()`, `ijexa()`, `baiao()`, `bossa()` e `choro()` já trazem a levada pronta.

**Música de compasso com o jogo:** `SynthAudio.song_clock()` diz em que segundo da música o ouvido está. A prova de natação usa isso: a 100 batidas por minuto, o anel da braçada (1,2 s) fecha no primeiro e no terceiro tempo.

## Cuidados

- **Afinação.** Algumas amostras são um pouco altas ou baixas (contrabaixo −11 centésimos, pizzicato −18, tímpano −24). `medir.py` mede tudo e `afinacao.json` corrige na gravação. Rode de novo se trocar o `.sf2`.
- **Whistle (78)** oscila meio semitom sozinho: serve como efeito, não como melodia.
- **Orchestra Hit (55), Seashore (122) e Reverse Cymbal (119)** não têm nota definida.
- Abaixo de lá 2, prefira o contrabaixo ou o slap: as cordas e o coro perdem definição.
