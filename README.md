# Marina Está de Férias

![A Marina e a Safira num morro, com o farol, o moinho, a torre e o avião ao fundo](docs/capa.jpg)

Uma aventura em diorama 3D de brinquedo, por [jardimsonoro.com](https://jardimsonoro.com). Feita em Godot 4.8 (GL Compatibility / GLES3), a partir do protótipo HTML. Android primeiro (celular, tablet e Android TV), pronta para iOS, Steam e consoles.

- **5 capítulos, 31 lugares**: *A gatinha e o vento*, *O sonho das estrelas*, *O colar do tempo* (Paris, 1906), *O mar da Bahia* (Salvador) e *O dia dos cochichos* (o bairro da Marina)
- **Menu em forma de livro**: cada capítulo é uma página, com marcadores para ir direto a qualquer uma
- **135 personagens, bichos e figurinos** animados, com expressões e fala
- **26 desafios** de memória musical e visual, uma prova de natação no ritmo da música, uma dança das estátuas, 50 segredos, mapas com viagem rápida
- **44 músicas** tocadas com o soundfont `nostalgia.sf2`, e efeitos sempre no tom da música que está tocando
- **4 idiomas** completos (PT, EN, FR, JA)
- **Qualidade automática**: o jogo mede os quadros e escolhe sozinho o que o aparelho aguenta

| | |
|---|---|
| ![O menu é um livro sobre uma toalha de piquenique](docs/livro.jpg) | ![A vila do capítulo 1](docs/capitulo-1.jpg) |
| ![A feira do planeta do sonho](docs/capitulo-2.jpg) | ![O 14-bis em Bagatelle](docs/capitulo-3.jpg) |
| ![O Farol da Barra](docs/capitulo-4.jpg) | ![O trio de jazz na praça](docs/capitulo-5.jpg) |

## Controles

| | Andar | Interagir | Menu / voltar | Mapa | Mochila | Zoom |
|---|---|---|---|---|---|---|
| **Toque / mouse** | tocar no chão ou segurar o dedo | tocar na pessoa ou na coisa | botão ☰ | botão do mapa | tocar no item | pinça ou roda do mouse |
| **Teclado** | setas ou WASD | Espaço ou Enter | Esc ou Backspace | M | Tab ou I | + e − |
| **Joystick** | d-pad ou analógico esquerdo | A | B, Start ou Select | Y | X | ombros e gatilhos (ou analógico direito) |
| **Controle de TV** | setas | OK | Voltar ou Menu | pelo menu | pelo menu | não tem |

- O zoom volta ao normal quando a Marina muda de lugar.
- **Diagonais no controle de TV**, que só tem quatro setas: quem anda para a direita e aperta *baixo* desce em diagonal enquanto segura; soltou e apertou *baixo* outra vez, desce reto. A seta oposta sempre vira na hora.
- No teclado vale a seta mais nova: apertar o lado oposto desfaz o anterior, então uma tecla que "ficou presa" (acontece em emuladores) nunca impede a Marina de virar.
- Andando com teclas, uma **estrelinha** aparece sobre a pessoa ou a coisa que está ao alcance. Com toque ou mouse ela não aparece por aproximação.
- Em menus, mapa, diálogos e desafios, as setas movem um **anel dourado**. O botão de voltar fecha, recusa ou abre o menu, conforme o momento.
- Longe de qualquer estrelinha, o botão de interagir faz a Marina pensar no próximo passo.
- As teclas ficam em *Projeto > Configurações > Mapa de Entrada* (`go_left/right/up/down`, `act`, `back`, `open_map`, `open_bag`).

`scripts/core/pilot.gd` cuida de tudo isso. Uma tela nova só precisa entrar no grupo `pilot` e responder `pilot_level()`, `pilot_choices()` e `pilot_back()`.

## De onde vem a arte

Nenhuma imagem ou modelo foi feito à mão, e nenhum vem pronto no aplicativo: **tudo é desenhado por código, no próprio aparelho**, com a mesma mão que desenha a versão HTML.

1. **Os desenhos** ficam em `html/fonte/` (`people3.js`, `prop3.js`, `urb3.js`, `land3.js`…). É ali que se muda uma árvore, um rosto, uma rua: a página e o aplicativo mudam juntos.
2. **O conversor** (`nativo/conversor/`) transforma esses desenhos em C++ (`nativo/gerado/`, que ninguém edita à mão). `nativo/cenas.js` e `nativo/mundo.js` dizem o que o aplicativo pede: um personagem numa pose, um objeto, uma página, um lugar inteiro.
3. **A biblioteca** (`nativo/src/`) junta isso com a caneta 3D e conversa com o Godot. O que se move vira uma malha só por pessoa, redesenhada a cada quadro; o que está parado é juntado uma vez, na chegada ao lugar.
4. **No jogo**, `scripts/art/easel.gd` (o cavalete) pede os desenhos à biblioteca, e `shaders/toy/` dá a luz de brinquedo, o vinil, as texturas, a água, as sombras macias e a lente de miniatura.

Mudou um desenho? Converta, confira e compile (precisa de Node, `clang++` e, para o Android, do NDK):

```bash
(cd nativo/conversor && npm install)      # só na primeira vez
node nativo/conversor/conversor.mjs       # html/fonte → nativo/gerado
nativo/conversor/prova.sh                 # desenha tudo em JavaScript e em C++ e compara número por número
nativo/compila.sh                         # a biblioteca do editor, no Mac ou no Linux
nativo/compila.sh android                 # as dos aparelhos (arm64 e arm32)
```

As bibliotecas prontas ficam em `nativo/bin/`, então quem só clona o projeto não precisa compilar nada. **Actions > Biblioteca de desenho** compila todas de uma vez, inclusive a do Mac.

As únicas imagens guardadas são fotografias que o próprio jogo tira dos seus desenhos (`tools/photos/`): os retratos dos diálogos, os itens da mochila, as maquetes do mapa, a toalha e as páginas do livro (`art/photos/`, `art/tex/`, `art/pages/`) e a folha única de onde saem os sinais, painéis e botões da interface. Para tirar de novo:

```bash
# precisa de uma tela; num servidor, com xvfb-run na frente. Os .py usam numpy, OpenCV e Pillow
godot --rendering-driver opengl3 --path . res://tools/photos/photos.tscn && python3 tools/photos/photos.py   # retratos, itens e maquetes
godot --rendering-driver opengl3 --path . res://tools/photos/mesa.tscn && python3 tools/photos/mesa.py       # a toalha do livro
godot --rendering-driver opengl3 --path . res://tools/photos/signs.tscn                                      # sinais, painéis e botões
godot --rendering-driver opengl3 --path . res://tools/photos/paginas.tscn                                    # as páginas do livro e a logo da abertura
```

## Como ele se mantém leve

- O mundo é pintado numa janela própria (`scripts/world/world_view.gd`), com tantos pontos quantos o aparelho aguenta; a interface fica sempre na resolução da tela. A lente de miniatura trabalha em duas imagens minúsculas e a tela é pintada de uma vez só (`shaders/lens/`).
- `scripts/core/pace_manager.gd` escolhe a qualidade sozinho, por uma **escada** em que cada coisa sai na ordem de quanto valia pelo que custa (medido por `tools/html/multiplicadores.py`). Quando sobra tempo, ela sobe até o capricho: sombra onde as peças se tocam, moldes mais redondos, sombras mais finas e mais pontos do que a tela tem. Quando falta, desce; se quem atrasa é o processador ou o driver, corta trabalho (`spare`) em vez de pontos. Um aperto passageiro é esperado, e só fica guardado o degrau que já se sustentou. A página faz o mesmo em `html/fonte/pace.js`.
- **O chão é guardado** (`scripts/art/carpet.gd`): é pintado uma vez, visto de cima e já com a cor final, numa folha um pouco maior que a tela; em cada quadro ele só é consultado, e quando a câmera anda só o que entra em cena é pintado. As praias e as beiras da terra usam a mesma folha (`shaders/toy/ground_rim`).
- **As tintas já vêm iluminadas** (`nativo/src/tintas.cpp`): cada cor de um lugar é calculada uma vez para todos os lados em que uma peça pode olhar, ao sol e à sombra. O que está parado usa a cartela do lugar; quem se move, o tinteiro. A placa de vídeo só consulta.
- **A luz do que tem desenho é calculada nos cantos das peças**: casas, pedras, beiras, lâmpadas e névoa. Tijolos, ardósia e folhas estão prontos em figuras pequenas de `art/tex/`, feitas por `tools/paredes.gd` e `tools/folhas.gd` (rode de novo se mudar o desenho deles).
- **Água e céu do sonho**: o que não se mexe é pintado uma vez (`scripts/art/water.gd`, `scripts/art/night_sky.gd`); as ondas vêm numa figura pequena, e as estrelas são quadradinhos soltos.
- **Só existe o que a câmera pode ver** (`nativo/src/celas.cpp`): como ela nunca gira, as costas das coisas paradas são descartadas quando o lugar abre. O resto vira células do tamanho da tela, e só as que a tela toca são desenhadas; vistas de longe, têm cortes mais leves.
- As sombras do que está parado são tiradas e amaciadas uma vez por lugar. As do que se move usam malhas bem mais simples, só são amaciadas onde alguém pode mesmo fazer sombra (`Easel.hand.veil`) e vão numa figura só com as das nuvens.
- **Quem se move é desenhado em outro núcleo do processador** (`nativo/src/mao.cpp`), enquanto o quadro anterior vai para a tela. Ninguém espera por ele: se atrasar, o gesto para por um quadro e o jogo não.
- **Abre direto no livro**: a logo aparece já na tela de abertura do Android, as patinhas da gatinha mostram que algo está sendo preparado (`scripts/ui/veil.gd`, `loading_sign.gd`), e o livro abre com fotografias das páginas. O mundo, as histórias e os shaders são preparados depois, enquanto se olha o livro (`scripts/core/warm_up.gd`); num aparelho que aguenta, a página então ganha vida por cima da fotografia. Quem entra num capítulo antes disso espera com as patinhas.
- **Atrás da pausa e do mapa ninguém se mexe** (`WorldView.rest`): o mundo vira uma fotografia desfocada, os personagens param, e a tela só é pintada de novo quando algo nela muda (`PaceManager.calm`). O livro faz o mesmo nos aparelhos em que as páginas são só fotografias.
- **O motor é compilado para o jogo** (`nativo/motor/`): o mesmo Godot, com um remendo pequeno (`marina.patch`): sem duas conversões de cor por ponto da tela, com o som em duas faixas, cada programa da placa de vídeo compilado só quando é usado (eram 388, são uns 115), shaders lidos mais depressa e 18 MB a menos de tabelas. E só com o que o jogo usa: `perfil.py` lê os scripts, as cenas e o C++ e deixa de fora todas as outras classes. O GitHub compila uma vez e guarda; quando um script passa a usar uma classe nova, ele percebe e compila de novo. Com o Godot oficial o jogo é igual, só mais pesado.
- Cada painel e cada botão é recortado da mesma imagem dos sinais (`scripts/ui/paper_box.gd`), e tudo fica numa folha só: uma tela cheia custa dois ou três desenhos.
- Um shader só entra em cena depois de ter sido preparado atrás da abertura (`scripts/core/warm_up.gd`). Shader novo precisa entrar na lista de lá; a suíte de testes avisa se faltar.
- Um shader declara só as imagens que consulta (`STILL`, `MOVES`, `SOFT`, `GRAIN`, `CELLS` em `shaders/toy/light.gdshaderinc`).

## A versão HTML

[`html/index.html`](html/index.html) é o jogo inteiro numa página só (3,4 MB, sem nada para baixar depois): os cinco capítulos, o livro, os mapas, os desafios, as quatro línguas, toque, teclado, joystick e **controle remoto de TV** (LG, Samsung e outras: setas, OK e Voltar, com as mesmas diagonais do aplicativo). Basta abrir no navegador ou colocar em qualquer site.

Ela nasce de `html/fonte/`:

- os **desenhos** (`people3.js`, `prop3.js`, `urb3.js`…) são os mesmos que o conversor transforma na biblioteca do aplicativo;
- as **histórias dos capítulos 4 e 5**, os mapas, os nomes e as traduções vêm direto dos scripts do Godot (`gerar.py` e `gd2js.py`): quem muda uma fala lá muda aqui também;
- as **músicas** são tocadas ao vivo, das mesmas partituras, com os mesmos sons do `nostalgia.sf2` e a mesma banda do aplicativo (`audio.js`, OFICINA, é a versão em JavaScript de `nativo/src/banda.cpp`), meio segundo de cada vez, numa linha de trabalho separada da imagem.

```bash
python3 html/fonte/build.py            # monta a página (Python 3 com fonttools e brotli; npm na primeira vez)
python3 html/fonte/fotos.py            # só quando uma página do livro ou a toalha mudar: as fotografias da abertura (Pillow, playwright e Chrome)

# só depois de mexer nas músicas ou nos músicos: veja "De onde vem o som"
```

## De onde vem o som

As músicas estão escritas como partituras em `tools/musica/partituras/` e são **tocadas ao vivo** por uma banda pequena (`nativo/src/banda.cpp`), com os sons de `tools/musica/nostalgia.sf2`. As 44 músicas, com os sons delas, cabem em 1,4 MB (`audio/banda.bin`); gravadas, ocupavam 38 MB.

- **Quase não pesa**: o que uma música precisa é aberto antes, fora da linha que toca; depois é só somar e multiplicar. Custa em média 0,7% de um núcleo de 2,1 GHz com todos os efeitos.
- **O estúdio se adapta** (`_weigh`, em `scripts/audio/synth_audio.gd`): sem efeitos; com a sala de ecos de números primos; ou com a sala, o eco cruzado e os colchões abertos. Os efeitos só entram quando a imagem está folgada e a música custa pouco; ao primeiro sinal de esforço, saem aos poucos.
- **Volume da música**: cinco marcas no menu de pausa; começa na quarta, um pouco abaixo dos efeitos.
- **Duas faixas no Android** (`audio_driver_track` em `nativo/motor/marina.patch`): a música vai mais de meio segundo adiantada, e nem um aparelho engasgado consegue interrompê-la; os efeitos e as notas dos desafios saem numa faixa curta, para responder ao dedo na hora. Se a faixa curta falha, ela mesma pede um pouco mais de folga.
- **O reverb é uma sala leve** (`nativo/src/sala.cpp`): ecos com tempos de números primos, que nunca caem juntos e por isso soam aveludados. Custa um sétimo do reverb do Godot, e nada quando está em silêncio.
- As músicas em que o tempo precisa ser exato (a natação e a dança das estátuas) ficam em `CLOSE`, em `scripts/audio/synth_audio.gd`, e saem pela faixa curta.

```bash
# depois de mudar uma partitura ou um músico:
python3 tools/musica/pagina.py            # escolhe e espreme os sons que a banda usa
node tools/musica/embalar.mjs             # junta sons, tabelas e partituras em audio/banda.bin
python3 tools/musica/volume.py vila       # acerta o volume e a cor desta música; depois, embalar.mjs outra vez
python3 html/fonte/build.py               # e a página
```

O guia dos sons, com o que combina com cada coisa e o passo a passo de uma música nova, está em [`tools/musica/SONS.md`](tools/musica/SONS.md).

## Testes e verificação

```bash
# suíte automática
godot --headless --path . --script res://tests/run_tests.gd

# um robô joga o capítulo inteiro (ch=1..5); hand=keys usa só o teclado, hand=remote só as setas de um controle
godot --headless --fixed-fps 30 --path . res://tools/art_viewer/bot.tscn -- ch=1 most=9000 hand=remote

# fotografa todas as telas (Xvfb + Mesa), em qualquer tamanho e língua
./tools/capture_screenshots.sh
./tools/capture_screenshots.sh only=lugares size=1600x900 lang=ja
./tools/capture_screenshots.sh only=telas points=360 keys=remote
```

## APK pelo GitHub Actions

A cada push em `main` ou `graficos-ricos`, o workflow **APK Android** roda os testes, compila o APK de release, assina, e joga um pouco num emulador Android 14 usando só o controle. O APK fica em **Actions > última execução > Artifacts**.

Um APK só serve para celular, tablet e televisão: `arm64-v8a` e `armeabi-v7a`. O emulador leva um APK só dele (`x86_64`), que não é guardado.

A biblioteca de desenho é compilada ali mesmo, da fonte, e as notas soltas são comprimidas de novo, sem perda (`tools/ci/espreme.py`). A pasta `publish_assets/` (material da loja) tem um `.gdignore`, para não entrar no jogo.

**Assinatura.** Sem configuração, cada APK sai com uma chave de teste nova: desinstale a versão anterior antes de instalar a seguinte. Para usar a sua chave, crie estes segredos em *Settings > Secrets and variables > Actions*:

| Segredo | Conteúdo |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | o arquivo da chave em base64 (`base64 -w0 minha.keystore`) |
| `ANDROID_KEYSTORE_USER` | o alias da chave |
| `ANDROID_KEYSTORE_PASSWORD` | a senha |

## Exportação no seu computador

### APK rápido (celular)
```bash
godot --headless --path . --export-debug "Android" builds/marina-debug.apk
```

### APK para celular e Android TV
Aparecer na tela inicial da TV pede a compilação com Gradle. O script instala o modelo de projeto Android e põe nele a faixa do lançador:
```bash
tools/ci/android_tv.sh
godot --headless --path . --export-release "Android (celular e TV)" builds/marina-release.apk
```

### AAB Release (Google Play Store)
1. Configure sua *upload keystore* fora do repositório (nunca faça commit de arquivos `.keystore`/`.jks` ou `export_credentials.cfg`).
2. Preencha as credenciais no preset `Android Play AAB` (via Editor Godot ou variáveis de ambiente / `export_credentials.cfg` ignorado pelo git).
3. Rode `tools/ci/android_tv.sh` e exporte:
```bash
godot --headless --path . --export-release "Android Play AAB" builds/marina-play-release.aab
```

O pacote também sai do GitHub Actions: no botão *Run workflow* (opção da Google Play), com `[loja]` na mensagem do commit, ou sempre que a sua chave estiver nos segredos. Sem a sua chave ele se chama `...-CHAVE-DE-TESTE.aab`: serve para conferir o tamanho, não para enviar.

### Imagens e vídeos da loja
O jeito fácil: **Actions > Material da loja > Run workflow**. Em uns 10 minutos o arquivo `material-da-loja` fica em *Artifacts*.

`tools/loja/` faz o material da Google Play nas quatro línguas: fotos do jogo com legenda, imagem de destaque, faixa da TV, ícone e vídeos. O resultado fica em `tools/loja/pronto/`, fora do repositório.
```bash
tools/loja/vitrine.sh 1080x1920 out=/tmp/loja/cel langs=pt,en,fr,ja     # as fotos (tab: 2560x1440, tv: 1920x1080 keys=remote)
python3 tools/loja/moldura.py /tmp/loja tools/loja/pronto                # as legendas e as molduras
tools/loja/cena.sh 1920x1080 vila pt /tmp/cenas                          # uma cena dos vídeos (a lista está em filme.gd)
python3 tools/loja/monta.py /tmp/cenas tools/loja/pronto                 # os vídeos, com todas as cenas gravadas
```

## Estrutura
- `html/fonte/`: os desenhos, e o resto da versão HTML
- `nativo/`: o conversor dos desenhos para C++, a biblioteca, as versões compiladas e o motor do jogo (`nativo/motor/`)
- `art/`: as fotografias e texturas que o jogo guarda
- `scripts/art/`: o cavalete, lugares, elenco, objetos, páginas e o estúdio que fotografa retratos e desafios
- `scripts/core/`: `game_state.gd`, `i18n.gd`, `pace_manager.gd` (qualidade adaptativa e medidas da tela), `pilot.gd` (controles)
- `scripts/world/`: `world_scene.gd`, a janela do mundo com a lente de miniatura, câmera, elenco e objetos de cada lugar, efeitos
- `scripts/story/`: `ch1_story.gd`, `ch2_story.gd`, `ch3_story.gd`, `ch4_story.gd` (a prova de natação está em `scripts/world/swim_race.gd`), `ch5_story.gd` (a dança das estátuas está em `scripts/world/statue_dance.gd`)
- `scripts/ui/`: interface, mapa, desafios, o livro da abertura
- `scripts/audio/`: `synth_audio.gd` (músicas, efeitos e notas), `note_bank.gd`
- `scripts/characters/`, `scripts/data/`, `scripts/proc3d/`
- `audio/`: músicas e notas gravadas
- `shaders/toy/`, `shaders/lens/` e `shaders/ui/`
- `data/i18n/translations.json`: as quatro línguas
- `LICENCAS.txt`: licenças do motor e das letras, que vão dentro do aplicativo (`tools/licencas.gd` refaz o arquivo)
- `tests/`: suíte automática
- `tools/`: fotografias, visualizadores, robô, capturas e scripts do GitHub Actions
