class_name MinigameOverlay
extends CanvasLayer
## Playable Chapter 1 tactile minigames: Music Box, Dona Broa's Recipe, Frog Chorus, Wind Chimes & Luminhos.

signal _completed(won: bool)

const BOX_NOTES: Array[int] = [60, 62, 64, 67, 69] # C, D, E, G, A -> [2,3,4,3,2,1] plays E-G-A-G-E-D
const BOX_COLS: Array[String] = ["#f0584c", "#ff9a3a", "#ffd23f", "#5cc552", "#4f8ff0"]
const BOX_SYMS: Array[String] = ["♡", "♪", "★", "♬", "♫"]
const BOX_SEQ: Array[int] = [2, 3, 4, 3, 2, 1]

const COOK_NOTES: Array[int] = [60, 62, 64, 67, 69]
const COOK_COLS: Array[String] = ["#ffd98a", "#ff9fc0", "#7fc4f5", "#e8c48a", "#c9744a"]
const COOK_NAMES: Array[String] = ["Ovo", "Açúcar", "Leite", "Farinha", "Canela"]

const FROG_NOTES: Array[int] = [55, 60, 64, 67]
const FROG_COLS: Array[String] = ["#4fae74", "#7cc84a", "#b6d23e", "#f0b43a"]
const FROG_SYMS: Array[String] = ["Dó", "Sol", "Mi", "Ré"]

var _backdrop: ColorRect
var _card: PanelContainer
var _stage_panel: PanelContainer
var _stage_vp: SubViewport
var _stage_root: Node3D
var _stage_cam: Camera3D
var _stage_pieces: Array[Node3D] = []
var _stage_time: float = 0.0
var _title_lbl: Label
var _status_lbl: Label
var _dots_row: HBoxContainer
var _pads_row: GridContainer
var _pad_btns: Array[Button] = []
var _btn_replay: Button
var _btn_close: Button

var _active: bool = false
var _kind: String = "musicbox"
var _input_enabled: bool = false
var _rounds: Array = []
var _round_idx: int = 0
var _step: int = 0
var _notes: Array[int] = []
var _cols: Array[String] = []
var _syms: Array[String] = []
var _run_token: int = 0
var _lum_caught: int = 0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	layer = 20
	_rng.randomize()
	_build_ui()
	PaceManager.layout_changed.connect(_on_layout_changed)
	PaceManager.quality_changed.connect(_on_quality_changed)
	_on_quality_changed(PaceManager.tier, PaceManager.get_tier_settings())


func _exit_tree() -> void:
	if PaceManager.layout_changed.is_connected(_on_layout_changed):
		PaceManager.layout_changed.disconnect(_on_layout_changed)
	if PaceManager.quality_changed.is_connected(_on_quality_changed):
		PaceManager.quality_changed.disconnect(_on_quality_changed)


func _on_quality_changed(_tier: int, _cfg: Dictionary) -> void:
	if _stage_vp != null:
		_stage_vp.msaa_3d = PaceManager.get_subviewport_msaa()


func _build_ui() -> void:
	_backdrop = ColorRect.new()
	_backdrop.color = Color(0.14, 0.12, 0.24, 0.64)
	_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_backdrop.visible = false
	_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_backdrop)

	var cc: CenterContainer = CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_backdrop.add_child(cc)

	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(520, 0)
	_card.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.COL_CREAM, 30, UiTheme.COL_GOLD, 4, 24, 20, 16))
	cc.add_child(_card)

	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	_card.add_child(v)

	_title_lbl = Label.new()
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_label(_title_lbl, UiTheme.COL_COCOA, 26)
	v.add_child(_title_lbl)

	# Live Interactive 3D Minigame Stage (0% GPU when closed!)
	var sc_wrap: CenterContainer = CenterContainer.new()
	v.add_child(sc_wrap)
	_stage_panel = PanelContainer.new()
	_stage_panel.add_theme_stylebox_override("panel", UiTheme.box(Color("#fff2d8"), 20, UiTheme.COL_GOLD, 2, 0, 0, 4))
	var svc: SubViewportContainer = SubViewportContainer.new()
	svc.custom_minimum_size = Vector2(320, 140)
	svc.stretch = true
	svc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage_vp = SubViewport.new()
	_stage_vp.size = Vector2i(420, 184)
	_stage_vp.own_world_3d = true
	_stage_vp.world_3d = PortraitStudio.create_studio_world(Color("#fff2d8"), false)
	_stage_vp.msaa_3d = Viewport.MSAA_2X
	_stage_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	svc.add_child(_stage_vp)
	_stage_root = Node3D.new()
	_stage_vp.add_child(_stage_root)
	_stage_panel.add_child(svc)
	sc_wrap.add_child(_stage_panel)

	_status_lbl = Label.new()
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_label(_status_lbl, UiTheme.COL_CORAL, 20)
	v.add_child(_status_lbl)

	var dc: CenterContainer = CenterContainer.new()
	v.add_child(dc)
	_dots_row = HBoxContainer.new()
	_dots_row.add_theme_constant_override("separation", 10)
	dc.add_child(_dots_row)

	var pc: CenterContainer = CenterContainer.new()
	v.add_child(pc)
	_pads_row = GridContainer.new()
	_pads_row.columns = 5
	_pads_row.add_theme_constant_override("h_separation", 12)
	_pads_row.add_theme_constant_override("v_separation", 12)
	pc.add_child(_pads_row)

	var actions: HBoxContainer = HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 12)
	v.add_child(actions)

	_btn_replay = Button.new()
	_btn_replay.custom_minimum_size = Vector2(160, 48)
	UiTheme.style_button(_btn_replay, UiTheme.COL_GOLD, UiTheme.COL_COCOA, 20, UiTheme.COL_GOLD_DARK, 2, 18)
	_btn_replay.pressed.connect(func() -> void:
		if _active and _kind != "luminhos":
			_play_sequence()
	)
	actions.add_child(_btn_replay)

	_btn_close = Button.new()
	_btn_close.custom_minimum_size = Vector2(120, 48)
	UiTheme.style_button(_btn_close, Color("#efe5d8"), UiTheme.COL_COCOA, 20, Color("#decbb4"), 2, 18)
	_btn_close.pressed.connect(func() -> void: _finish(false))
	actions.add_child(_btn_close)


func _on_layout_changed(info: Dictionary) -> void:
	var sz: Vector2 = info.get("size", Vector2(720, 1280)) as Vector2
	var compact: bool = sz.x < 580.0
	_card.custom_minimum_size = Vector2(minf(sz.x - 32.0, 620.0), 0)
	if _kind == "frogs":
		_pads_row.columns = 2 if compact else 4
	elif _kind == "luminhos":
		_pads_row.columns = 3
	else:
		_pads_row.columns = 3 if compact else 5


func is_open() -> bool:
	return _active


func play_musicbox() -> bool:
	return await _start_memory("musicbox")


func play_cook() -> bool:
	return await _start_memory("cook")


func play_frogs() -> bool:
	return await _start_memory("frogs")


func play_chimes() -> bool:
	return await _start_memory("chimes")


# Chapter 2 minigames
func play_rhythm() -> bool:
	return await _start_memory("rhythm")


func play_dance() -> bool:
	return await _start_memory("dance")


func play_breathe() -> bool:
	return await _start_memory("breathe")


func play_dunes() -> bool:
	return await _start_memory("dunes")


func play_floor() -> bool:
	return await _start_memory("floor")


func play_crank() -> bool:
	return await _start_memory("crank")


# Chapter 3 minigames
func play_trunk() -> bool:
	return await _start_memory("trunk")


func play_bochas() -> bool:
	return await _start_memory("bochas")


func play_bell_chimes() -> bool:
	return await _start_memory("bell_chimes")


func play_rings() -> bool:
	return await _start_memory("rings")


func play_paints() -> bool:
	return await _start_memory("paints")


func play_varnish() -> bool:
	return await _start_memory("varnish")


func play_watch() -> bool:
	return await _start_memory("watch")



func _clear_children(container: Node) -> void:
	for ch in container.get_children():
		container.remove_child(ch)
		ch.queue_free()


func play_luminhos() -> bool:
	_active = true
	_kind = "luminhos"
	_lum_caught = 0
	_run_token += 1
	_card.add_theme_stylebox_override("panel", UiTheme.box(Color("#1e2842"), 30, Color("#dfff9a"), 4, 24, 22, 16))
	UiTheme.style_label(_title_lbl, Color("#f2ffbe"), 26)
	UiTheme.style_label(_status_lbl, Color("#ffe896"), 20)
	_title_lbl.text = I18n.t("Lanterna de luminhos")
	_status_lbl.text = I18n.t("Toque nos luminhos!")
	_btn_replay.visible = false
	_btn_close.text = I18n.t("Sair")

	_clear_children(_pads_row)
	_pad_btns.clear()
	_pads_row.columns = 3
	for i in 6:
		var b: Button = Button.new()
		b.custom_minimum_size = Vector2(104, 96)
		b.text = "✦"
		UiTheme.style_button(b, Color("#e8ff9c"), Color("#2c3820"), 48, Color("#fffbe0"), 3, 30, 8, 8)
		b.pressed.connect(func() -> void: _on_luminho_tap(i))
		_pads_row.add_child(b)
		_pad_btns.append(b)
	_update_lum_dots()
	_build_3d_stage("luminhos")
	_on_layout_changed(PaceManager.layout_info)
	_backdrop.visible = true
	SynthAudio.hush(true)
	var won: bool = await _completed
	return won


func _on_luminho_tap(idx: int) -> void:
	if not _active or _kind != "luminhos" or idx >= _pad_btns.size():
		return
	var b: Button = _pad_btns[idx]
	if b.disabled:
		return
	# Playful dodge ~25% of the time on early taps
	if _lum_caught < 4 and _rng.randf() < 0.25:
		SynthAudio.play_sfx("pop")
		b.text = I18n.t("hihi!")
		var tok: int = _run_token
		get_tree().create_timer(0.45).timeout.connect(func() -> void:
			if tok == _run_token and idx < _pad_btns.size() and not _pad_btns[idx].disabled:
				_pad_btns[idx].text = "✦"
		)
		return
	b.disabled = true
	b.text = "✓"
	UiTheme.style_button(b, Color("#40524c"), Color("#9ee09e"), 48, Color("#60786c"), 2, 24, 8, 8)
	_pulse_stage_piece(_lum_caught)
	_lum_caught += 1
	SynthAudio.play_sfx("catch")
	_update_lum_dots()
	if _lum_caught >= 5:
		_status_lbl.text = I18n.t("Muito bem!")
		SynthAudio.play_sfx("item")
		var tok: int = _run_token
		await get_tree().create_timer(0.75).timeout
		if tok == _run_token:
			_finish(true)


func _update_lum_dots() -> void:
	_clear_children(_dots_row)
	for k in 5:
		var dot: Panel = Panel.new()
		dot.custom_minimum_size = Vector2(22, 22)
		var lit: bool = k < _lum_caught
		dot.add_theme_stylebox_override("panel", UiTheme.box(Color("#e8ff96") if lit else Color("#38445c"), 11, Color("#fffde0") if lit else Color("#60708a"), 2, 0, 0, 0))
		_dots_row.add_child(dot)


func _setup_memory(kind: String) -> void:
	_kind = kind
	_round_idx = 0
	_step = 0
	_card.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.COL_CREAM, 30, UiTheme.COL_GOLD, 4, 24, 22, 16))
	UiTheme.style_label(_title_lbl, UiTheme.COL_COCOA, 26)
	UiTheme.style_label(_status_lbl, UiTheme.COL_CORAL, 20)
	_btn_replay.visible = true
	_btn_replay.text = I18n.t("Ouvir de novo")
	_btn_close.text = I18n.t("Sair")

	match kind:
		"musicbox":
			_title_lbl.text = I18n.t("Caixinha de Música")
			_notes = BOX_NOTES
			_cols = BOX_COLS
			_syms = BOX_SYMS
			_rounds = [BOX_SEQ]
		"chimes":
			_title_lbl.text = I18n.t("Sinos de vento")
			_notes = BOX_NOTES
			_cols = BOX_COLS
			_syms = BOX_SYMS
			_rounds = [BOX_SEQ]
		"frogs":
			_title_lbl.text = I18n.t("Coral dos sapos")
			_notes = FROG_NOTES
			_cols = FROG_COLS
			_syms = FROG_SYMS
			_rounds = [[0, 1, 2], [2, 1, 0, 3], [0, 2, 1, 3, 2]]
		"rhythm":
			_title_lbl.text = I18n.t("O ritmo da Feira Funk")
			_notes = [55, 60, 62, 67]
			_cols = ["#ff6ef0", "#6ef3ff", "#ffe066", "#8aff8a"]
			_syms = ["TUM", "TÁ", "BUM", "FUNK"]
			_rounds = [[0, 1, 2], [0, 2, 1, 3], [0, 1, 3, 2, 1]]
		"dance":
			_title_lbl.text = I18n.t("Passinho com a Vó Disco")
			_notes = [60, 64, 67, 72]
			_cols = ["#ff7fe8", "#ffd23f", "#6ef3ff", "#b88cff"]
			_syms = ["←", "↑", "→", "★"]
			_rounds = [[0, 2, 1, 3], [3, 1, 2, 0, 3]]
		"breathe":
			_title_lbl.text = I18n.t("Respirar com o Gigante")
			_notes = [55, 60, 64]
			_cols = ["#7fe8ff", "#9ef6c8", "#c8a8ff"]
			_syms = ["Inspira", "Segura", "Solta"]
			_rounds = [[0, 1, 2], [0, 1, 2, 0, 1, 2]]
		"dunes":
			_title_lbl.text = I18n.t("Dunas que cantam")
			_notes = [60, 62, 64, 67, 69]
			_cols = ["#ff7eb6", "#ffd25a", "#7ef2ff", "#b88cff", "#7ef2a6"]
			_syms = ["♪", "♫", "✦", "♡", "★"]
			_rounds = [[0, 2, 4], [1, 3, 2, 0], [0, 2, 4, 3, 1]]
		"floor":
			_title_lbl.text = I18n.t("Pista da Pirâmide")
			_notes = [57, 60, 64, 69]
			_cols = ["#ff6ef0", "#6ef3ff", "#ffe066", "#8aff8a"]
			_syms = ["◆", "●", "★", "▲"]
			_rounds = [[0, 1, 2, 3], [3, 2, 0, 1, 3]]
		"crank":
			_title_lbl.text = I18n.t("Dar corda na Nave")
			_notes = [60, 64, 67, 72]
			_cols = ["#ffd23f", "#ff8c66", "#7fe8ff", "#ff8cf2"]
			_syms = ["↻", "♪", "★", "✦"]
			_rounds = [[0, 1, 2, 3], [0, 1, 2, 3, 2, 3]]
		"trunk":
			_title_lbl.text = I18n.t("O baú da Vovó Celeste")
			_notes = [60, 62, 64, 67]
			_cols = ["#d8a86a", "#8ea8c8", "#e88a7a", "#9ac88a"]
			_syms = ["Xale", "Cartas", "Fita", "Estojo"]
			_rounds = [[0, 1, 2, 3]]
		"bochas":
			_title_lbl.text = I18n.t("Bochas na Place Dauphine")
			_notes = [58, 62, 65]
			_cols = ["#e8b85a", "#8ab8d8", "#d87a6a"]
			_syms = ["Perto", "Meio", "Alvo"]
			_rounds = [[0, 2, 1], [2, 1, 2, 0]]
		"bell_chimes":
			_title_lbl.text = I18n.t("Os sinos de Notre-Dame")
			_notes = [55, 59, 62, 67, 71]
			_cols = ["#e8c45a", "#d89c4a", "#c87e42", "#e8b468", "#f4d878"]
			_syms = ["I", "II", "III", "IV", "V"]
			_rounds = [[0, 2, 4], [4, 3, 1, 2, 0]]
		"rings":
			_title_lbl.text = I18n.t("Argolas do Carrossel")
			_notes = [60, 64, 67, 72]
			_cols = ["#ff6b6b", "#ffd23f", "#64c4a8", "#6898e8"]
			_syms = ["○", "◎", "★", "◇"]
			_rounds = [[0, 1, 2], [2, 0, 3, 1]]
		"paints":
			_title_lbl.text = I18n.t("O azul da hora azul")
			_notes = [60, 63, 67, 70]
			_cols = ["#2c4a9c", "#5a7ee0", "#9ac4ff", "#e8c878"]
			_syms = ["Anil", "Cobalto", "Céu", "Luz"]
			_rounds = [[0, 1, 2], [0, 2, 1, 3]]
		"varnish":
			_title_lbl.text = I18n.t("Envernizar o 14-bis")
			_notes = [60, 62, 64, 67]
			_cols = ["#f4d88a", "#e8b85a", "#fff2c4", "#d89c4a"]
			_syms = ["Asa E", "Centro", "Asa D", "Leme"]
			_rounds = [[0, 1, 2, 3], [3, 2, 1, 0]]
		"watch":
			_title_lbl.text = I18n.t("Acertar o relógio de pulso")
			_notes = [60, 64, 67, 72]
			_cols = ["#ffd24d", "#72b4e8", "#f0a068", "#82d498"]
			_syms = ["12h", "3h", "6h", "9h"]
			_rounds = [[0, 1, 2, 3], [0, 2, 1, 3, 0]]
		_:
			_title_lbl.text = I18n.t("Receita da Dona Broa")
			_notes = COOK_NOTES
			_cols = COOK_COLS
			_syms = COOK_NAMES
			_rounds = [[0, 1, 2], [0, 1, 2, 3], [0, 1, 2, 3, 4]]

	_clear_children(_pads_row)
	_pad_btns.clear()
	for i in _cols.size():
		var b: Button = Button.new()
		b.custom_minimum_size = Vector2(96, 108)
		b.text = I18n.t(_syms[i])
		var col: Color = Color.html(_cols[i])
		var fsz: int = 16 if _syms[i].length() > 3 else (22 if _syms[i].length() > 1 else 28)
		UiTheme.style_button(b, col.lightened(0.18), UiTheme.COL_COCOA, 24, col.darkened(0.22), 3, fsz, 10, 10)
		b.pressed.connect(func() -> void: _on_pad_pressed(i))
		_pads_row.add_child(b)
		_pad_btns.append(b)
	_update_dots(0)
	_build_3d_stage(kind)


func _start_memory(kind: String) -> bool:
	_active = true
	_run_token += 1
	_setup_memory(kind)
	_on_layout_changed(PaceManager.layout_info)
	_backdrop.visible = true
	SynthAudio.hush(true)
	if kind == "chimes":
		_status_lbl.text = I18n.t("Sua vez!")
		_input_enabled = true
	else:
		_play_sequence()
	var won: bool = await _completed
	return won


func _update_dots(filled: int) -> void:
	_clear_children(_dots_row)
	if _rounds.is_empty():
		return
	var seq: Array = _rounds[_round_idx] as Array
	for k in seq.size():
		var dot: Panel = Panel.new()
		dot.custom_minimum_size = Vector2(20, 20)
		var col: Color = Color.html(_cols[int(seq[k])]) if k < filled else Color("#e4d6c4")
		dot.add_theme_stylebox_override("panel", UiTheme.box(col, 10, UiTheme.COL_COCOA_SOFT if k >= filled else col.darkened(0.25), 2, 0, 0, 0))
		_dots_row.add_child(dot)


func _flash_pad(idx: int) -> void:
	if idx < 0 or idx >= _pad_btns.size():
		return
	_pulse_stage_piece(idx)
	var b: Button = _pad_btns[idx]
	var col: Color = Color.html(_cols[idx])
	var fsz: int = 16 if _kind == "cook" else (22 if _kind == "frogs" else 28)
	UiTheme.style_button(b, Color("#ffffff"), UiTheme.COL_COCOA, 24, col, 5, fsz, 10, 10)
	if _kind == "musicbox" or _kind == "chimes":
		SynthAudio.play_note("bell", _notes[idx] + 12, 0.58)
		SynthAudio.play_note("kal", _notes[idx], 0.30)
	elif _kind == "frogs":
		SynthAudio.play_note("rub", _notes[idx], 0.56)
		SynthAudio.play_note("wood", _notes[idx] - 12, 0.32)
	else:
		SynthAudio.play_note("rub", _notes[idx], 0.56)
		SynthAudio.play_note("kal", _notes[idx] + 12, 0.22)
	var tok: int = _run_token
	get_tree().create_timer(0.32).timeout.connect(func() -> void:
		if tok != _run_token or idx >= _pad_btns.size():
			return
		UiTheme.style_button(_pad_btns[idx], col.lightened(0.18), UiTheme.COL_COCOA, 24, col.darkened(0.22), 3, fsz, 10, 10)
	)


func _play_sequence() -> void:
	_run_token += 1
	var tok: int = _run_token
	_input_enabled = false
	_step = 0
	_update_dots(0)
	_status_lbl.text = I18n.t("Escute o coral..." if _kind == "frogs" else "Escute...")
	await get_tree().create_timer(0.45).timeout
	if tok != _run_token or not _active:
		return
	var seq: Array = _rounds[_round_idx] as Array
	for item in seq:
		_flash_pad(int(item))
		await get_tree().create_timer(0.60).timeout
		if tok != _run_token or not _active:
			return
	_status_lbl.text = I18n.t("Sua vez de reger!" if _kind == "frogs" else "Sua vez!")
	_input_enabled = true


func _on_pad_pressed(idx: int) -> void:
	if not _active or not _input_enabled:
		return
	var tok: int = _run_token
	_flash_pad(idx)
	var seq: Array = _rounds[_round_idx] as Array
	if idx == int(seq[_step]):
		_step += 1
		_update_dots(_step)
		if _step >= seq.size():
			_input_enabled = false
			_status_lbl.text = I18n.t("Que coral!" if _kind == "frogs" else "Muito bem!")
			SynthAudio.play_sfx("ok")
			await get_tree().create_timer(0.85).timeout
			if tok != _run_token or not _active:
				return
			_round_idx += 1
			if _round_idx >= _rounds.size():
				SynthAudio.play_sfx("item")
				_finish(true)
			else:
				_play_sequence()
	else:
		_input_enabled = false
		_status_lbl.text = I18n.t("Um sapo desafinou! De novo..." if _kind == "frogs" else "Tente de novo!")
		SynthAudio.play_sfx("bad")
		await get_tree().create_timer(0.9).timeout
		if tok != _run_token or not _active:
			return
		_play_sequence()


func _finish(won: bool) -> void:
	if not _active:
		return
	_active = false
	_run_token += 1
	_backdrop.visible = false
	_stage_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	SynthAudio.hush(false)
	_completed.emit(won)


func _build_3d_stage(kind: String) -> void:
	for ch in _stage_root.get_children():
		_stage_root.remove_child(ch)
		ch.queue_free()
	_stage_pieces.clear()

	var is_dark: bool = (kind == "luminhos")
	var bg: Color = Color("#1b2440") if is_dark else (Color("#cceeff") if kind == "chimes" else Color("#fff2d8"))
	_stage_panel.add_theme_stylebox_override("panel", UiTheme.box(bg, 20, Color("#dfff9a") if is_dark else UiTheme.COL_GOLD, 2, 0, 0, 4))
	if _stage_vp.world_3d != null and _stage_vp.world_3d.environment != null:
		_stage_vp.world_3d.environment.background_color = bg
		_stage_vp.world_3d.environment.ambient_light_color = Color("#9bb0e0") if is_dark else Color("#fff4e4")
	PortraitStudio.add_studio_lights(_stage_root, Color("#fff4dc"), 0.85 if is_dark else 1.1)

	_stage_cam = Camera3D.new()
	_stage_cam.fov = 34.0
	_stage_root.add_child(_stage_cam)
	_stage_cam.look_at_from_position(Vector3(0.0, 0.95, 2.85), Vector3(0.0, 0.22, 0.0), Vector3.UP)

	match kind:
		"musicbox":
			PortraitStudio._m(_stage_root, ProcMesh.rounded_box(Vector3(1.65, 0.42, 0.92), 0.06, 2), "#c98548", 0.55, Vector3(0, 0.0, 0), Vector3.ZERO, Vector3.ONE, 2)
			PortraitStudio._m(_stage_root, ProcMesh.rounded_box(Vector3(1.65, 0.12, 0.88), 0.04, 2), "#b06e38", 0.55, Vector3(0, 0.58, -0.44), Vector3(-1.15, 0, 0), Vector3.ONE, 2)
			for i in 5:
				var k_node: Node3D = Node3D.new()
				k_node.position = Vector3((float(i) - 2.0) * 0.28, 0.26, 0.08)
				PortraitStudio._m(k_node, ProcMesh.rounded_box(Vector3(0.20, 0.14, 0.42), 0.03, 2), BOX_COLS[i], 0.82, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, 0, 0.15)
				_stage_root.add_child(k_node)
				_stage_pieces.append(k_node)
		"chimes":
			PortraitStudio._m(_stage_root, ProcMesh.rounded_box(Vector3(1.85, 0.12, 0.14), 0.03, 1), "#e8574a", 0.55, Vector3(0, 0.78, 0))
			for sx in [-0.84, 0.84]:
				PortraitStudio._m(_stage_root, ProcMesh.cylinder(0.05, 0.04, 1.35, 0.01, 8), "#9e6e42", 0.40, Vector3(sx, -0.55, 0), Vector3.ZERO, Vector3.ONE, 2)
			for i in 5:
				var tube: Node3D = Node3D.new()
				tube.position = Vector3((float(i) - 2.0) * 0.30, 0.74, 0.0)
				var lt: float = 0.86 - float(i) * 0.09
				PortraitStudio._m(tube, ProcMesh.cylinder(0.068, 0.068, lt, 0.02, 10), BOX_COLS[i], 0.88, Vector3(0, -lt, 0), Vector3.ZERO, Vector3.ONE, 0, 0.18)
				_stage_root.add_child(tube)
				_stage_pieces.append(tube)
		"frogs":
			for i in 4:
				var fx: float = (float(i) - 1.5) * 0.62
				PortraitStudio._m(_stage_root, ProcMesh.cylinder(0.26, 0.26, 0.04, 0.01, 10), "#4da852", 0.35, Vector3(fx, -0.05, 0))
				var fr: VinylCharacter = VinylCharacter.new()
				fr.setup("frog", float(i) * 1.3, FROG_COLS[i])
				fr.position = Vector3(fx, 0.0, 0.0)
				_stage_root.add_child(fr)
				_stage_pieces.append(fr)
		"cook":
			PortraitStudio._m(_stage_root, ProcMesh.mould("bowl", 1), "#f5e4c8", 0.65, Vector3(0, -0.15, 0), Vector3.ZERO, Vector3(0.75, 0.55, 0.75))
			PortraitStudio._m(_stage_root, ProcMesh.sphere(0.55, 0.12, 0.55, 10), "#f4cb84", 0.45, Vector3(0, 0.12, 0))
			for i in 5:
				var ing: Node3D = Node3D.new()
				ing.position = Vector3((float(i) - 2.0) * 0.36, 0.42, -0.18)
				PortraitStudio._m(ing, ProcMesh.sphere(0.14, 0.14, 0.14, 10), COOK_COLS[i], 0.65)
				_stage_root.add_child(ing)
				_stage_pieces.append(ing)
		"luminhos":
			var lan: Node3D = PortraitStudio.build_item_3d("lanternaacesa")
			lan.position = Vector3(0, 0.12, 0)
			lan.scale = Vector3(1.5, 1.5, 1.5)
			_stage_root.add_child(lan)
			for i in 5:
				var a: float = TAU * float(i) / 5.0
				var orb: Node3D = Node3D.new()
				orb.position = Vector3(cos(a) * 0.92, 0.32 + sin(a * 2.0) * 0.20, sin(a) * 0.45)
				PortraitStudio._m(orb, ProcMesh.sphere(0.11, 0.11, 0.11, 10), "#eeff9c", 0.92, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, 0, 1.2)
				_stage_root.add_child(orb)
				_stage_pieces.append(orb)
	_stage_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS


func _pulse_stage_piece(idx: int) -> void:
	if idx < 0 or idx >= _stage_pieces.size():
		return
	var node: Node3D = _stage_pieces[idx]
	if not is_instance_valid(node):
		return
	var tw: Tween = create_tween()
	if _kind == "chimes":
		tw.tween_property(node, "rotation:z", 0.36, 0.12)
		tw.tween_property(node, "rotation:z", -0.24, 0.18)
		tw.tween_property(node, "rotation:z", 0.0, 0.18)
	elif _kind == "luminhos":
		tw.tween_property(node, "position", Vector3(0.0, 0.16, 0.0), 0.35).set_trans(Tween.TRANS_BACK)
		tw.parallel().tween_property(node, "scale", Vector3(0.45, 0.45, 0.45), 0.35)
	else:
		var y0: float = node.position.y
		tw.tween_property(node, "position:y", y0 + 0.24, 0.14).set_trans(Tween.TRANS_SINE)
		tw.tween_property(node, "position:y", y0, 0.18).set_trans(Tween.TRANS_BOUNCE)


func _process(delta: float) -> void:
	if not _active:
		return
	_stage_time += delta
	if _kind == "luminhos":
		for i in _stage_pieces.size():
			if i >= _lum_caught and is_instance_valid(_stage_pieces[i]):
				var a: float = _stage_time * 1.4 + float(i) * 1.25
				_stage_pieces[i].position = Vector3(cos(a) * 0.92, 0.32 + sin(_stage_time * 2.6 + float(i)) * 0.20, sin(a) * 0.45)
