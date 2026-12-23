class_name MinigameOverlay
extends CanvasLayer
## Playable tactile musical-memory minigames: Mama's Music Box & Dona Broa's Rain Fritter Recipe.

signal _completed(won: bool)

const BOX_NOTES: Array[int] = [64, 67, 69, 62, 60] # E5, G5, A5, D5, C5
const BOX_COLS: Array[String] = ["#ffd23f", "#ff6b6b", "#64c8ff", "#7ee081", "#c59cff"]
const BOX_SYMS: Array[String] = ["♪", "♫", "♬", "★", "♡"]
const BOX_SEQ: Array[int] = [0, 1, 2, 1, 0, 3] # Faithful lullaby opener

const COOK_NOTES: Array[int] = [60, 62, 64, 67, 69] # C4 pentatonic warm marimba
const COOK_COLS: Array[String] = ["#ffd98a", "#ff9fc0", "#7fc4f5", "#e8c48a", "#c9744a"]
const COOK_NAMES: Array[String] = ["Ovo", "Açúcar", "Leite", "Farinha", "Canela"]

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
var _run_token: int = 0


func _ready() -> void:
	layer = 20
	_build_ui()
	PaceManager.layout_changed.connect(_on_layout_changed)


func _build_ui() -> void:
	_backdrop = ColorRect.new()
	_backdrop.color = Color(0.14, 0.12, 0.24, 0.62)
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
		if _active and _input_enabled:
			_play_sequence()
	)
	actions.add_child(_btn_replay)

	_btn_close = Button.new()
	_btn_close.custom_minimum_size = Vector2(120, 48)
	UiTheme.style_button(_btn_close, Color("#efe5d8"), UiTheme.COL_COCOA, 20, Color("#decbb4"), 2, 18)
	_btn_close.pressed.connect(func() -> void:
		_finish(false)
	)
	actions.add_child(_btn_close)


func _on_layout_changed(info: Dictionary) -> void:
	var sz: Vector2 = info.get("size", Vector2(720, 1280)) as Vector2
	var compact: bool = sz.x < 580.0
	_card.custom_minimum_size = Vector2(minf(sz.x - 32.0, 620.0), 0)
	_pads_row.columns = 3 if compact else 5


func is_open() -> bool:
	return _active


func play_musicbox() -> bool:
	return await _start_game("musicbox")


func play_cook() -> bool:
	return await _start_game("cook")


func show_preview(kind: String) -> void:
	_setup_kind(kind)
	_status_lbl.text = I18n.t("Sua vez!")
	_update_dots(2)
	_backdrop.visible = true
	_on_layout_changed(PaceManager.layout_info)


func _setup_kind(kind: String) -> void:
	_kind = kind
	_round_idx = 0
	_step = 0
	if kind == "musicbox":
		_title_lbl.text = I18n.t("Caixinha de Música")
		_notes = BOX_NOTES
		_cols = BOX_COLS
		_rounds = [BOX_SEQ]
	else:
		_title_lbl.text = I18n.t("Receita da Dona Broa")
		_notes = COOK_NOTES
		_cols = COOK_COLS
		_rounds = [[0, 1, 2], [0, 1, 2, 3], [0, 1, 2, 3, 4]]

	_btn_replay.text = I18n.t("Ouvir de novo")
	_btn_close.text = I18n.t("Sair")

	for ch in _pads_row.get_children():
		ch.queue_free()
	_pad_btns.clear()

	for i in 5:
		var b: Button = Button.new()
		b.custom_minimum_size = Vector2(96, 108)
		b.text = BOX_SYMS[i] if kind == "musicbox" else I18n.t(COOK_NAMES[i])
		var col: Color = Color.html(_cols[i])
		UiTheme.style_button(b, col.lightened(0.18), UiTheme.COL_COCOA, 24, col.darkened(0.22), 3, 28 if kind == "musicbox" else 16, 10, 10)
		b.pressed.connect(func() -> void: _on_pad_pressed(i))
		_pads_row.add_child(b)
		_pad_btns.append(b)
	_update_dots(0)


func _start_game(kind: String) -> bool:
	_active = true
	_run_token += 1
	_setup_kind(kind)
	_on_layout_changed(PaceManager.layout_info)
	_backdrop.visible = true
	SynthAudio.hush(true)
	_play_sequence()
	var won: bool = await _completed
	return won


func _update_dots(filled: int) -> void:
	for ch in _dots_row.get_children():
		ch.queue_free()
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
	UiTheme.style_button(b, Color("#ffffff"), UiTheme.COL_COCOA, 24, col, 5, 28 if _kind == "musicbox" else 16, 10, 10)
	if _kind == "musicbox":
		SynthAudio.play_note("bell", _notes[idx] + 12, 0.58)
		SynthAudio.play_note("kal", _notes[idx], 0.32)
	else:
		SynthAudio.play_note("rub", _notes[idx], 0.56)
		SynthAudio.play_note("kal", _notes[idx] + 12, 0.22)
	var tok: int = _run_token
	get_tree().create_timer(0.32).timeout.connect(func() -> void:
		if tok != _run_token or idx >= _pad_btns.size():
			return
		UiTheme.style_button(_pad_btns[idx], col.lightened(0.18), UiTheme.COL_COCOA, 24, col.darkened(0.22), 3, 28 if _kind == "musicbox" else 16, 10, 10)
	)


func _play_sequence() -> void:
	var tok: int = _run_token
	_input_enabled = false
	_step = 0
	_update_dots(0)
	_status_lbl.text = I18n.t("Escute...")
	await get_tree().create_timer(0.45).timeout
	if tok != _run_token or not _active:
		return
	var seq: Array = _rounds[_round_idx] as Array
	for item in seq:
		_flash_pad(int(item))
		await get_tree().create_timer(0.62).timeout
		if tok != _run_token or not _active:
			return
	_status_lbl.text = I18n.t("Sua vez!")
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
			_status_lbl.text = I18n.t("Muito bem!")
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
		_status_lbl.text = I18n.t("Tente de novo!")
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
