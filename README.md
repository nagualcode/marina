# Marina Está de Férias (Godot 4.8)

Port procedural em 3D mobile-first do protótipo **Marina Está de Férias** para **Godot 4.8 (GL Compatibility / GLES3)**, focado em Android primeiro (e pronto para port iOS/Metal).

## Destaques desta Vertical Slice (v0.1.0 — Cap. 1: Vila Ventania)

- **Gráficos 100% procedurais por código**:
  - `scripts/proc3d/proc_mesh.gd`: biblioteca de moldes (`sphere`, `rounded_box`, `cylinder`, `tapered_capsule`, `torus`, `lathe`, `puff`, `blob` via SDF smooth-min) com orientação automática de winding e cache.
  - `shaders/toy_vinyl.gdshader`, `shaders/diorama_ground.gdshader`, `shaders/toy_water.gdshader`: visual de brinquedo em vinil com iluminação *wrapped*, sombras coloridas, padrões procedurais (folhagem, madeira, pedra, toldos listrados, telhas), vento e água com espuma na margem.
  - `scripts/proc3d/diorama_terrain.gd`: mapa em camadas (`paint()`), caminhos pintados e grade A* sub-tile (liberação dinâmica da ponte!).
- **Heurística Mobile-First (`PaceManager`)**:
  - 6 níveis adaptativos (`ULTRA` → `BATTERY`) ajustando `scaling_3d_scale`, `MSAA`, resolução de sombras, LOD e densidade de partículas em tempo real com *backoff* exponencial.
  - Layout responsivo com leitura de *safe area* real (Android/iOS), adaptação dinâmica retrato/paisagem/tablet e `Auto` / `Alto` / `Médio` / `Leve`.
- **Áudio 100% sintetizado (`SynthAudio`)**:
  - Síntese aditiva em PCM 16-bit (`bell`, `kal`, `pno`, `vibe`, `bass`, `ep`, `rub`, `wood`) com reverb/LPF e sequenciador tocando *Canção da Caixinha* e *Valsa com Dois Passos a Mais*.
- **4 Idiomas (`I18n`)**:
  - Português (`PT`), Inglês (`EN`), Francês (`FR`) e Japonês (`JA`) com 1.460 entradas e fonte `M PLUS Rounded 1c` (fallback CJK incluso).
- **Jogabilidade na Vila Ventania**:
  - Toque para caminhar (A*) e interagir, arrastar com 1 dedo para olhar o mapa, pinça/scroll para zoom, suporte a WASD/Setas.
  - Personagens em vinil: Marina, Vovô, Tito, Lia, Dona Broa, Seu Prego, Mestre Cepilho, Dona Flor e galinhas.
  - Minigames musicais jogáveis: **Caixinha de Música da Mamãe** e **Receita da Dona Broa** (3 rodadas).
  - Missões interativas: Vovô, Caixinha, Tito & Lia, Dona Broa (`bolinho`), Galinhas (`pena`), Ponte quebrada, Mestre Cepilho, Dona Flor & Dona Laranjona (`laranja` x3), Seu Prego (`machadinha`).

## Testes e Verificação

```bash
# Testes automatizados headless
godot --headless --path . --script res://tests/run_tests.gd

# Captura visual em múltiplos formatos (Xvfb + Mesa llvmpipe)
./tools/capture_screenshots.sh
```

## Exportação Android

### APK Debug
```bash
godot --headless --path . --export-debug "Android" builds/marina-android-debug.apk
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
- `scripts/audio/` — `synth_audio.gd`
- `scripts/proc3d/` — `proc_mesh.gd`, `toy_material.gd`, `diorama_terrain.gd`
- `scripts/characters/` — `vinyl_character.gd`
- `scripts/world/` — `vila_props.gd`, `diorama_camera.gd`, `vila_scene.gd`
- `scripts/story/` — `vila_story.gd`
- `scripts/ui/` — `ui_theme.gd`, `game_hud.gd`, `minigame_overlay.gd`, `title_screen.gd`
- `shaders/` — shaders GLES3
- `data/i18n/` — `translations.json`
- `assets/` — fontes `M PLUS Rounded 1c` e ícones procedurais
- `tests/` — suíte headless
- `tools/` — gerador de ícones e harness de screenshots
