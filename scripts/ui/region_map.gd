class_name RegionMap
extends CanvasLayer
## Interactive illustrated Region Map supporting Chapters 1, 2, and 3 fast travel.

signal travel_requested(place_key: String)

var _backdrop: ColorRect
var _card: PanelContainer
var _title_lbl: Label
var _secrets_lbl: Label
var _map_canvas: Control
var _btn_close: Button
var _place_btns: Dictionary = {}
var _current_place: String = "vila"
var _loaded_chapter: int = -1


func _ready() -> void:
	layer = 18
	_build_ui()
	PaceManager.layout_changed.connect(_on_layout_changed)
	I18n.language_changed.connect(_on_language_changed)


func _exit_tree() -> void:
	if PaceManager.layout_changed.is_connected(_on_layout_changed):
		PaceManager.layout_changed.disconnect(_on_layout_changed)
	if I18n.language_changed.is_connected(_on_language_changed):
		I18n.language_changed.disconnect(_on_language_changed)


func _on_language_changed(_lang: String) -> void:
	if _backdrop != null and _backdrop.visible:
		_refresh()


func _build_ui() -> void:
	_backdrop = ColorRect.new()
	_backdrop.color = Color(0.14, 0.17, 0.34, 0.72)
	_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_backdrop.visible = false
	_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_backdrop)

	var cc: CenterContainer = CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_backdrop.add_child(cc)

	_card = PanelContainer.new()
	_card.add_theme_stylebox_override("panel", UiTheme.box(Color("#d8eef8"), 30, UiTheme.COL_CREAM, 4, 22, 20, 16))
	cc.add_child(_card)

	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	_card.add_child(v)

	var hdr: HBoxContainer = HBoxContainer.new()
	v.add_child(hdr)
	_title_lbl = Label.new()
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UiTheme.style_label(_title_lbl, UiTheme.COL_COCOA, 24)
	hdr.add_child(_title_lbl)

	_secrets_lbl = Label.new()
	UiTheme.style_label(_secrets_lbl, UiTheme.COL_CORAL, 17)
	hdr.add_child(_secrets_lbl)

	_map_canvas = Control.new()
	_map_canvas.custom_minimum_size = Vector2(460, 380)
	_map_canvas.draw.connect(_draw_links)
	v.add_child(_map_canvas)

	var bc: CenterContainer = CenterContainer.new()
	v.add_child(bc)
	_btn_close = Button.new()
	_btn_close.custom_minimum_size = Vector2(140, 48)
	UiTheme.style_button(_btn_close, UiTheme.COL_CREAM, UiTheme.COL_COCOA, 22, Color("#b8cfe0"), 2, 18)
	_btn_close.pressed.connect(func() -> void:
		SynthAudio.play_sfx("tap")
		close()
	)
	bc.add_child(_btn_close)


func _ensure_chapter_nodes() -> void:
	if _loaded_chapter == GameState.chapter and not _place_btns.is_empty():
		return
	_loaded_chapter = GameState.chapter
	for ch in _map_canvas.get_children():
		_map_canvas.remove_child(ch)
		ch.queue_free()
	_place_btns.clear()

	var mdata: Dictionary = Ch1Places.get_chapter_map(GameState.chapter)
	var bg_v: Variant = mdata.get("bg", "#d8eef8")
	var bg_col: Color = bg_v as Color if bg_v is Color else Color.html(str(bg_v))
	var is_space: bool = bool(mdata.get("space", false))
	_card.add_theme_stylebox_override("panel", UiTheme.box(bg_col, 30, Color("#7ff6ff") if is_space else UiTheme.COL_CREAM, 4, 22, 20, 16))
	UiTheme.style_label(_title_lbl, Color("#fff2ff") if is_space else UiTheme.COL_COCOA, 24)
	UiTheme.style_label(_secrets_lbl, Color("#ffe066") if is_space else UiTheme.COL_CORAL, 17)

	var keys: Array = mdata.get("keys", Ch1Places.MAP_KEYS) as Array
	for k_var in keys:
		var pk: String = str(k_var)
		var b: Button = Button.new()
		b.custom_minimum_size = Vector2(118, 50)
		b.pressed.connect(func() -> void:
			if pk == _current_place:
				close()
				return
			if bool(GameState.seen_places.get(pk, false)):
				SynthAudio.play_sfx("ok")
				close()
				travel_requested.emit(pk)
			else:
				SynthAudio.play_sfx("bad")
		)
		_map_canvas.add_child(b)
		_place_btns[pk] = b


func _on_layout_changed(info: Dictionary) -> void:
	var sz: Vector2 = info.get("size", Vector2(720, 1280)) as Vector2
	var ins: Dictionary = info.get("safe_insets", {}) as Dictionary
	var avail_w: float = sz.x - float(ins.get("left", 0.0)) - float(ins.get("right", 0.0))
	var avail_h: float = sz.y - float(ins.get("top", 0.0)) - float(ins.get("bottom", 0.0))
	var w: float = clampf(avail_w - 36.0, 300.0, 640.0)
	var h: float = clampf(avail_h * 0.54, 240.0, 460.0)
	_map_canvas.custom_minimum_size = Vector2(w - 44.0, h)
	_layout_nodes()


func _layout_nodes() -> void:
	if _place_btns.is_empty():
		return
	var mdata: Dictionary = Ch1Places.get_chapter_map(GameState.chapter)
	var spots: Dictionary = mdata.get("spots", {}) as Dictionary
	var sz: Vector2 = _map_canvas.custom_minimum_size
	var btn_w: float = clampf(sz.x * 0.30, 102.0, 146.0)
	var btn_h: float = 46.0 if sz.y < 320.0 else 52.0
	for pk in _place_btns.keys():
		var b: Button = _place_btns[pk] as Button
		var uv: Vector2 = spots.get(pk, Vector2(0.5, 0.5)) as Vector2
		b.custom_minimum_size = Vector2(btn_w, btn_h)
		b.size = Vector2(btn_w, btn_h)
		var px: float = clampf(uv.x * sz.x - btn_w * 0.5, 4.0, maxf(4.0, sz.x - btn_w - 4.0))
		var py: float = clampf(uv.y * sz.y - btn_h * 0.5, 4.0, maxf(4.0, sz.y - btn_h - 4.0))
		b.position = Vector2(px, py)
	_map_canvas.queue_redraw()


func _draw_links() -> void:
	var mdata: Dictionary = Ch1Places.get_chapter_map(GameState.chapter)
	var spots: Dictionary = mdata.get("spots", {}) as Dictionary
	var links: Array = mdata.get("links", []) as Array
	var line_col: Color = Color("#b89aff") if bool(mdata.get("space", false)) else Color("#5b3b44")
	var sz: Vector2 = _map_canvas.custom_minimum_size
	for pair in links:
		var pa: Array = pair as Array
		var a_uv: Vector2 = spots.get(str(pa[0]), Vector2(0.5, 0.5)) as Vector2
		var b_uv: Vector2 = spots.get(str(pa[1]), Vector2(0.5, 0.5)) as Vector2
		var p0: Vector2 = Vector2(a_uv.x * sz.x, a_uv.y * sz.y)
		var p1: Vector2 = Vector2(b_uv.x * sz.x, b_uv.y * sz.y)
		_map_canvas.draw_dashed_line(p0, p1, line_col, 3.5, 10.0, true)


func open(current_place: String) -> void:
	_current_place = current_place
	_ensure_chapter_nodes()
	_on_layout_changed(PaceManager.layout_info)
	_refresh()
	_backdrop.visible = true


func open_preview(current_place: String) -> void:
	open(current_place)


func close() -> void:
	_backdrop.visible = false


func is_open() -> bool:
	return _backdrop.visible


func _refresh() -> void:
	_ensure_chapter_nodes()
	var mdata: Dictionary = Ch1Places.get_chapter_map(GameState.chapter)
	var colors: Dictionary = mdata.get("colors", {}) as Dictionary
	_title_lbl.text = I18n.t(str(mdata.get("title", "Mapa da região")))
	_secrets_lbl.text = "★ %d/%d" % [GameState.egg_count(), GameState.TOTAL_EGGS]
	_btn_close.text = I18n.t("Sair")
	for pk in _place_btns.keys():
		var b: Button = _place_btns[pk] as Button
		var seen: bool = bool(GameState.seen_places.get(pk, false))
		var here: bool = pk == _current_place
		var info: Dictionary = Ch1Places.get_place(pk)
		var label: String = I18n.t(str(info.get("name", pk))) if seen else "???"
		if here:
			label = "● " + label
		b.text = label
		var bg: Color = Color.html(str(colors.get(pk, "#ffd23f"))) if seen else Color("#cfc9c0")
		var border: Color = UiTheme.COL_CORAL if here else (bg.darkened(0.25) if seen else Color("#a09890"))
		UiTheme.style_button(b, bg, UiTheme.COL_COCOA, 20, border, 4 if here else 2, 12 if label.length() > 14 else 14, 6, 6)
	_layout_nodes()
