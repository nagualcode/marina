# Os sons da Marina

Tudo o que se ouve no jogo é tocado com `nostalgia.sf2` (4,2 MB, 114 sons e 2 baterias, de jardimsonoro). O arquivo inteiro fica nesta pasta, para as próximas músicas e fases. Ele não vai dentro do aplicativo: vão só os sons que as músicas usam, espremidos, e as partituras, que uma banda toca ao vivo.

| O que o jogo usa | Onde está | Formato |
|---|---|---|
| 44 músicas em volta contínua (70 min) | `audio/banda.bin` (1,4 MB) | partituras, tabelas e 51 sons em QOA, 32 kHz |
| 181 notas soltas para a interface e os desafios | `audio/notas.res` (2 MB) | QOA mono, 32 kHz |

Quem toca é `nativo/src/banda.cpp` no aplicativo e `html/fonte/audio.js` na página: a mesma banda, escrita duas vezes. O estúdio é leve e se adapta ao aparelho: nada, a sala de ecos, ou a sala com o eco cruzado e os colchões abertos.

## Fazer uma música nova

1. Escreva a partitura em `partituras/` (acordes e melodias por extenso; copie uma parecida e mude).
2. Se quiser outro músico numa das partes, escolha em `SONGS`, no `banda.py`.
3. Grave uma vez no estúdio grande, que é a referência de volume e de cor: `./gravar.sh nome` (precisa de `node`, `ffmpeg` e Python 3 com `numpy` e `scipy`), e anote como ela soa: `python3 volume.py --referencia ../../audio/musicas`. A gravação não vai para o repositório.
4. `python3 pagina.py`, `node embalar.mjs`, `python3 volume.py nome`, `node embalar.mjs` outra vez.
5. Em `scripts/audio/synth_audio.gd`, acrescente o nome em `SONGS`, com o tom (0 = dó) e se é menor. Os efeitos da interface passam a tocar nesse tom.
6. Diga onde ela toca em `get_music_for_place`, no `scripts/core/game_state.gd`.

Para ouvir ou medir sem abrir o jogo: `g++ -std=c++17 -O3 -ffast-math nativo/src/prova_banda.cpp nativo/src/banda.cpp -o prova && ./prova audio/banda.bin vila 60 vila.f32 2`.

## A mesa de som

A referência de cada música passa por três etapas dentro do `gravar.py`, para que nenhuma soe mais alta, mais escura ou mais magra do que a outra:

1. **Mesa** (`desk()`): cada músico tem uma janela de volume em relação ao conjunto (melodia, harmonia, baixo, bateria, brilho). Quem está fora da janela sobe ou desce até entrar nela. A bateria de vassourinha do jazz, por exemplo, sumia; o baixo de algumas músicas tapava o piano.
2. **Cor** (`same_colour()`): o equilíbrio entre graves, médios e agudos é medido em 25 faixas e levado para perto de uma mesma curva. `LEAN` diz quanto cada estilo pode se afastar dela: a pista de dança tem mais grave, o impressionismo menos.
3. **Volume**: −18 LUFS para todas, com os picos abaixo de −1,5 dB.

`MESA=1 python3 gravar.py …` mostra o que mudou em cada músico e em cada faixa.

Para ouvir um som antes de escolher: `python3 provar.py 75 teste.wav` (número do programa) ou `python3 provar.py trompa teste.wav C3 E3 G3` (músico do `banda.py`).

Notas novas para a interface: mude a lista em `notas.py`, depois `python3 notas.py pasta` e, na raiz do projeto, `godot --headless --path . --script tools/musica/juntar.gd -- pasta`.

## Os melhores sons, por função

Escolhidos medindo cada amostra do banco: afinação, firmeza do trecho que se repete e brilho.

**Melodia**

| Som | Programa | Serve para | Já toca em |
|---|---|---|---|
| Trompa | 60 | canto quente, noturno, mistério | Bosque, Jardim, Alvorada, Montmartre, Mercado, Pelourinho, Porto |
| Sax tenor | 66 | jazz, conversa, abraço | Farmácia, Praça, Balada, Surpresa, Feira, Cratera |
| Clarinete | 71 | humor, segredo, colo | Casa, Quarto, canção de ninar |
| Harpa (calculada) | — | água, luz, impressionismo | todas de Paris |
| Oboé e violoncelo | 68 e 42 | canto simples, contracanto | Dauphine, Cais, Montmartre, Bagatelle, Alvorada, voo do 14-bis |
| Pan Flute | 75 | ar, altura, infância | Colina, Dunas (e as flautas do Bosque e do Pelourinho) |
| Gaita | 22 | rua, sol, saudade | Praia, Festa, Farol da Barra, voo sobre a baía |
| Corne inglês (Oboé) | 68 | caverna, melancolia | Mina, Torres, Aeroporto |
| Flauta | 73 | leveza por cima de tudo | quase todas |
| Trompete com surdina | 56 | cabaré, madrugada, rua molhada | Rua |
| Pungi | 107 | deserto, encantamento | Deserto |
| Violino (cordas) | 48 | valsa, voo, naipe de disco music | Pirâmide, voo sobre a baía |
| Voz sintética | 53 | sonho, espaço, robô | Cratera, voo da nave, Pirâmide |
| Onda quadrada | 80 | solo de brinquedo, sequências | capítulo 2 |
| Metais | 61 | funk, festa | Olodum, prova de natação; como big band, Feira e Surpresa |

**Harmonia**

| Som | Programa | Serve para |
|---|---|---|
| Piano | 0 | base de quase tudo; abafado, soa a feltro |
| Piano elétrico | 4 | capítulo 2, momentos de calma |
| Violão de náilon | 24 | praia, arpejos de harpa |
| Cravo | 6 | jardim, corte, relógio |
| Acordeão + Tango Accordion | 21 e 23 | juntos e um pouco desafinados fazem uma sanfona de rua (hoje livre: Paris passou para harpa, madeiras e piano) |
| Órgão de igreja | 19 | Notre-Dame |
| Órgão de tubos leve | 18 | realejo do carrossel |
| Coro (Aahs) | 52 | colchão macio, com as cordas (48) por baixo |

**Brilho:** Music Box (10) é a voz da caixinha de música e, uma ou duas oitavas abaixo e com filtro, vira as marimbas de borracha da interface. Vibrafone (11), Steel Drums (114) e Agogô (113) completam.

**Baixo:** contrabaixo (32) com o corpo do 87 por baixo, slap (36) para o funk.

**Bateria:** kit 0 para jazz, bossa e valsa; kit 16 (*Powerful*) para funk e pista.

**Bahia:** o banco não tem surdo, mas o tímpano (47) abafado com a mão vira um, e afinado: os três surdos do samba-reggae tocam as notas do baixo da música (`surdo`, no `banda.py`). O repique é o bongô, o timbal é a conga, o agogô (113) faz o ijexá. O triângulo do baião (`tri`: 60 aberto, 72 preso na mão) é calculado, e o pandeiro (`pand`) é a tecla 54 do kit 0. Na partitura do capítulo 4, `olodum()`, `ijexa()`, `baiao()`, `bossa()` e `choro()` já trazem a levada pronta.

**Espaço, anos 80:** a caixa de ritmos da Feira parada e da Cratera é a mesma ideia das máquinas da época: bumbo grave longo (`boom`), palma, sino de vaca (`cow8`) e o disco arranhado (`scratch`), calculados. Na Pirâmide, a pista francesa: bumbo em todos os tempos, um trecho de disco music que se repete com o filtro abrindo (`disco`) e a voz de robô (53).

**Jazz do capítulo 5:** piano, contrabaixo, vassourinha e um convidado por música. Casa é um passeio tranquilo; Farmácia anda em 5/4; Praça é um trio que procura a última nota (`praca0`) e depois a encontra (`praca`); Balada toca nas ruas vazias; Surpresa cita a melodia de 1893 que se canta em aniversários, em domínio público.

**Música de compasso com o jogo:** `SynthAudio.song_clock()` diz em que segundo da música o ouvido está. A prova de natação usa isso: a 100 batidas por minuto, o anel da braçada (1,2 s) fecha no primeiro e no terceiro tempo.

## Cuidados

- **Afinação.** Algumas amostras são um pouco altas ou baixas (contrabaixo −11 centésimos, pizzicato −18, tímpano −24). `medir.py` mede tudo e `afinacao.json` corrige na gravação. Rode de novo se trocar o `.sf2`.
- **Whistle (78)** oscila meio semitom sozinho: serve como efeito, não como melodia.
- **Orchestra Hit (55), Seashore (122) e Reverse Cymbal (119)** não têm nota definida.
- Abaixo de lá 2, prefira o contrabaixo ou o slap: as cordas e o coro perdem definição.
