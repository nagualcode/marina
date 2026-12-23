# Marina Está de Férias (Godot 4.8)

Port procedural em 3D mobile-first do protótipo **Marina Está de Férias** para **Godot 4.8 (GL Compatibility / GLES3)**, focado em Android primeiro (e pronto para port iOS/Metal).

## Destaques da versão v0.2.0 — Capítulo 1 Completo: *"O gatinho e o vento"*

- **5 cenários 3D procedurais em diorama**:
  1. **Vila Ventania** (dia ensolarado e festival ao entardecer com iluminação quente e lâmpadas `OmniLight3D`).
  2. **Bosque dos Sussurros** (carvalho milenar, tronco seco cortável, altar, roda de cogumelos, lago com ilha da árvore anciã e Luminhos).
  3. **Praia dos Búzios** (farol listrado com feixe giratório, casa da Dona Maré, trapiche sobre o mar, barcos, castelo de areia em 3 fases, concha cantante e boca da mina).
  4. **Túnel da Velha Mina** (caverna escura iluminada pela lanterna dourada da Marina, cristais coloridos, morcegos, alavanca de desvio e passeio de **Trolinho**).
  5. **Colina dos Ventos** (ilha flutuante acima das nuvens, moinhos giratórios, cabras, ponte de cordas com rajadas de vento, sinos de vento e **Pico do Vento**).
- **Elenco e criaturas em vinil (`VinylCharacter`)**:
  - Marina, Vovô, Tito, Lia, Dona Broa, Seu Prego, Mestre Cepilho, Dona Flor, Seu Anzol, Dona Maré (com papagaio Capitão), Zeca, Mochibu, Biscoito, galinhas, Raposo, Dona Tartaruga (com arvorezinha no casco e travessia do lago), sapos, Luminhos, caranguejos, morcegos, cabras, Mingau e Sopro (voo nas nuvens para casa!).
- **Minigames, segredos e navegação**:
  - **5 minigames táteis**: Caixinha de Música, Receita da Dona Broa, Coral dos Sapos, Sinos de Vento e Lanterna de Luminhos.
  - **10 segredos colecionáveis** (`poco`, `moinho`, `mochibu`, `biscoito`, `sapos`, `raposa`, `bota`, `castelo`, `cristais`, `cabras`).
  - **Mapa da Região** com viagem rápida entre locais descobertos e contador `★ X/10`.
  - Abertura ilustrada em 2 páginas, final no festival ao entardecer, entrega da carta da mamãe e cartão de fim do Capítulo 1.
- **Heurística Mobile-First (`PaceManager`)**:
  - 6 níveis adaptativos (`ULTRA` → `BATTERY`) ajustando `scaling_3d_scale`, `MSAA`, sombras, LOD e partículas em tempo real.
  - Layout responsivo com leitura de *safe area* real (Android/iOS), adaptação dinâmica retrato/paisagem/tablet e `Auto` / `Alto` / `Médio` / `Leve`.
- **Áudio 100% sintetizado (`SynthAudio`)**:
  - Síntese aditiva PCM 16-bit (`bell`, `kal`, `pno`, `vibe`, `bass`, `ep`, `rub`, `wood`, `pan`), 15+ efeitos sonoros e **7 músicas** (`title`, `vila`, `festa`, `bosque`, `praia`, `tunel`, `colina`).
- **4 Idiomas (`I18n`)**:
  - Português (`PT`), Inglês (`EN`), Francês (`FR`) e Japonês (`JA`) com **1.484 entradas** e fonte `M PLUS Rounded 1c` (fallback CJK incluso).

## Testes e Verificação

```bash
# Testes automatizados headless (120/120)
godot --headless --path . --script res://tests/run_tests.gd

# Captura visual dos 7 quadros do Capítulo 1 (Xvfb + Mesa llvmpipe)
./tools/capture_screenshots.sh
```

## Exportação Android

### APK Debug (Capítulo 1 v0.2.0)
```bash
godot --headless --path . --export-debug "Android" builds/marina-cap1-v0.2.0-debug.apk
```

### AAB Release (Google Play Store)
1. Configure sua *upload keystore* fora do repositório (nunca faça commit de arquivos `.keystore`/`.jks` ou `export_credentials.cfg`).
2. Preencha as credenciais no preset `Android Play AAB` (via Editor Godot ou variáveis de ambiente / `export_credentials.cfg` ignorado pelo git).
3. Exporte:
```bash
godot --headless --path . --export-release "Android Play AAB" builds/marina-play-release.aab
```

## Estrutura
- `scripts/core/` — `pace_manager.gd`, `i18n.gd`, `game_state.gd`
- `scripts/data/` — `ch1_places.gd`
- `scripts/audio/` — `synth_audio.gd`
- `scripts/proc3d/` — `proc_mesh.gd`, `toy_material.gd`, `diorama_terrain.gd`
- `scripts/characters/` — `vinyl_character.gd`
- `scripts/world/` — `vila_props.gd`, `ch1_props.gd`, `diorama_camera.gd`, `world_scene.gd`
- `scripts/story/` — `ch1_story.gd`
- `scripts/ui/` — `ui_theme.gd`, `game_hud.gd`, `minigame_overlay.gd`, `region_map.gd`, `title_screen.gd`
- `shaders/` — shaders GLES3
- `data/i18n/` — `translations.json` (1.484 entradas)
- `assets/` — fontes `M PLUS Rounded 1c` e ícones procedurais
- `tests/` — suíte headless (120 asserções)
- `tools/` — gerador de ícones e harness de screenshots
