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
const FROG_SYMS: Array[String] = ["Do", "Sol", "Mi", "Ré"]

var _backdrop: ColorRect
var _card: PanelContainer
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


func _exit_tree() -> void:
	if PaceManager.layout_changed.is_connected(_on_layout_changed):
		PaceManager.layout_changed.disconnect(_on_layout_changed)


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
	_card.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.COL_CREAM, 30, UiTheme.COL_GOLD, 4, 24, 22, 16))
	cc.add_child(_card)

	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	_card.add_child(v)

	_title_lbl = Label.new()
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_label(_title_lbl, UiTheme.COL_COCOA, 26)
	v.add_child(_title_lbl)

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
		b.text = I18n.t(_syms[i]) if kind == "cook" else _syms[i]
		var col: Color = Color.html(_cols[i])
		var fsz: int = 16 if kind == "cook" else (22 if kind == "frogs" else 28)
		UiTheme.style_button(b, col.lightened(0.18), UiTheme.COL_COCOA, 24, col.darkened(0.22), 3, fsz, 10, 10)
		b.pressed.connect(func() -> void: _on_pad_pressed(i))
		_pads_row.add_child(b)
		_pad_btns.append(b)
	_update_dots(0)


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
	SynthAudio.hush(false)
	_completed.emit(won)
