class_name RegionMap
extends Control
## The map: an illustrated sheet for each chapter (the islands of the region, the lands of the dream, old Paris) with a
## little model of every place on it. A tap on a place she has already been to takes her there.

signal travel_requested(place_key: String)

const FNT_NAME: int = 14

var _backdrop: Control
var _still: StillWorld
var _sheet: ColorRect          ## what the map is painted on
var _picture: PaintedOnce      ## lands, roads, models: painted once
var _art: Control              ## where they are painted
var _live: Control             ## what moves: her face over the place where she is, the glow under a finger
var _title: Label
var _secrets: Label
var _secrets_icon: UiIcon
var _hint: Label
var _btn_close: Button
var _current: String = "vila"
var _size: Vector2 = Vector2(360, 520)
var _spots: Dictionary = {}
var _pressed: String = ""
var _names: Array[Rect2] = []
var _pin: Vector2 = Vector2.ZERO
var _t: float = 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()
	add_to_group(Pilot.GROUP)
	Pilot.hand_changed.connect(_on_hand_changed)
	PaceManager.layout_changed.connect(_on_layout_changed)
	I18n.language_changed.connect(_on_language_changed)


func _exit_tree() -> void:
	if Pilot.hand_changed.is_connected(_on_hand_changed):
		Pilot.hand_changed.disconnect(_on_hand_changed)
	if PaceManager.layout_changed.is_connected(_on_layout_changed):
		PaceManager.layout_changed.disconnect(_on_layout_changed)
	if I18n.language_changed.is_connected(_on_language_changed):
		I18n.language_changed.disconnect(_on_language_changed)


func _on_language_changed(_lang: String) -> void:
	if _backdrop != null and _backdrop.visible:
		_refresh()


func _build_ui() -> void:
	_backdrop = Control.new()
	_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_backdrop.visible = false
	_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_backdrop.gui_input.connect(_on_touch)
	add_child(_backdrop)
	_still = StillWorld.new()
	_backdrop.add_child(_still)

	_sheet = ColorRect.new()
	_sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = preload("res://shaders/ui/map_paper.gdshader")
	_sheet.material = m
	var rim: Panel = Panel.new()
	rim.name = "Rim"
	rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rim.show_behind_parent = true
	rim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, -5)
	rim.add_theme_stylebox_override("panel", UiTheme.paper(31, 0, 0, 8))
	_sheet.add_child(rim)
	_backdrop.add_child(_sheet)
	_picture = PaintedOnce.new()
	_backdrop.add_child(_picture)
	_art = _picture.paper
	_art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_art.draw.connect(_draw_art)
	_live = Control.new()
	_live.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_live.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_live.draw.connect(_draw_live)
	_backdrop.add_child(_live)

	_title = Label.new()
	UiTheme.style_label(_title, UiTheme.COL_COCOA, 21)
	_art.add_child(_title)
	_secrets_icon = UiIcon.make("star", 21.0, UiTheme.COL_GOLD_DARK)
	_art.add_child(_secrets_icon)
	_secrets = Label.new()
	UiTheme.style_label(_secrets, UiTheme.COL_COCOA, 15)
	_art.add_child(_secrets)
	_hint = Label.new()
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiTheme.style_label(_hint, UiTheme.COL_COCOA, 12)
	_hint.modulate.a = 0.82
	_art.add_child(_hint)
	_btn_close = UiIcon.button("close", 42.0)
	_btn_close.pressed.connect(func() -> void:
		SynthAudio.play_sfx("tap")
		close()
	)
	_backdrop.add_child(_btn_close)


# ---------- opening, closing, touching ----------
func open(current_place: String) -> void:
	if is_open():
		return
	_current = current_place
	_still.take(Color(0.11, 0.12, 0.28, 0.58), true)
	_backdrop.visible = true
	_on_layout_changed(PaceManager.layout_info)
	_refresh()
	for c: Control in [_sheet, _picture, _live]:
		c.pivot_offset = _size * 0.5
		c.scale = Vector2(0.92, 0.92)
		c.modulate.a = 0.0
		var tw: Tween = c.create_tween().set_parallel(true)
		tw.tween_property(c, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(c, "modulate:a", 1.0, 0.16)


func open_preview(current_place: String) -> void:
	open(current_place)


func close() -> void:
	_backdrop.visible = false
	_picture.put_away()
	_still.wake()


func is_open() -> bool:
	return _backdrop.visible


func _seen(pk: String) -> bool:
	return bool(GameState.seen_places.get(pk, false)) or pk == _current


func _on_touch(event: InputEvent) -> void:
	if not (event is InputEventMouseButton) or (event as InputEventMouseButton).button_index != MOUSE_BUTTON_LEFT:
		return
	var mb: InputEventMouseButton = event as InputEventMouseButton
	var p: Vector2 = mb.position - _art.position
	var best: String = ""
	var near: float = maxf(44.0, _radius() * 1.15)
	for pk: String in _spots:
		var d: float = (p - (_spots[pk] as Vector2) + Vector2(0, _radius() * 0.35)).length()
		if d < near:
			near = d
			best = pk
	if mb.pressed:
		_pressed = best
		_live.queue_redraw()
		if best == "" and not Rect2(Vector2.ZERO, _size).has_point(p):
			SynthAudio.play_sfx("tap")
			close()
		return
	var pk: String = _pressed
	_pressed = ""
	_live.queue_redraw()
	if pk == "" or pk != best:
		return
	_go_to(pk)


func _go_to(pk: String) -> void:
	if pk == _current:
		SynthAudio.play_sfx("tick")
		close()
	elif _seen(pk):
		SynthAudio.play_sfx("ok")
		close()
		travel_requested.emit(pk)
	else:
		SynthAudio.play_sfx("bad")


# ---------- without a finger ----------
func pilot_level() -> int:
	return 60 if is_open() else 0


func pilot_choices() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var keys: Array = Ch1Places.get_chapter_map(GameState.chapter)["keys"]
	for i in keys.size():
		var pk: String = keys[i]
		if not _spots.has(pk) or not _seen(pk) or i >= _names.size():
			continue
		var r: float = _radius()
		var c: Vector2 = _spots[pk]
		var box: Rect2 = Rect2(c - Vector2(r * 1.2, r * 1.25), Vector2(r * 2.4, r * 1.9)).merge(_names[i])
		out.append({"id": pk, "rect": Rect2(box.position + _art.position, box.size), "press": _go_to.bind(pk), "main": pk == _current, "round": 20.0})
	out.append_array(Pilot.buttons([_btn_close]))
	return out


func pilot_back() -> void:
	SynthAudio.play_sfx("tap")
	close()


func pilot_key(_action: String) -> void:
	pilot_back()


func _on_hand_changed(_by_keys: bool) -> void:
	if is_open():
		_refresh()


# ---------- where everything goes ----------
func _radius() -> float:
	return minf(_size.x, _size.y) * 0.13


func _on_layout_changed(info: Dictionary) -> void:
	if _backdrop == null or not _backdrop.visible:
		return
	var sz: Vector2 = info.get("size", Vector2(411, 914)) as Vector2
	var ins: Dictionary = info.get("safe_insets", {}) as Dictionary
	var l: float = float(ins.get("left", 0.0)) + 15.0
	var t: float = float(ins.get("top", 0.0)) + 15.0
	var room: Vector2 = Vector2(sz.x - l - float(ins.get("right", 0.0)) - 15.0, sz.y - t - float(ins.get("bottom", 0.0)) - 20.0)
	var asp: float = clampf(room.x / room.y, 0.64, 1.75)
	_size = Vector2(minf(room.x, room.y * asp), minf(room.y, room.x / asp)).floor()
	var at: Vector2 = Vector2(l, t) + ((room - _size) * 0.5).floor()
	_picture.lay(at, _size)
	for c: Control in [_sheet, _live]:
		c.position = at
		c.size = _size
	_btn_close.position = at + Vector2(_size.x - 31.0, -11.0)
	var d: Dictionary = Ch1Places.get_chapter_map(GameState.chapter)
	var lying: bool = _size.x > _size.y * 1.15
	var from: Dictionary = d.get("wide", d["spots"]) if lying else d["spots"]
	_spots.clear()
	for pk: String in d["keys"]:
		_spots[pk] = Vector2(from.get(pk, Vector2(0.5, 0.5))) * _size + (Vector2(0, 8.0) if lying else Vector2.ZERO)
	_place_words()
	_picture.again()
	_live.queue_redraw()


func _place_words() -> void:
	_title.position = Vector2(18, 10)
	_title.reset_size()
	var x: float = _title.position.x + _title.size.x + 14.0
	_secrets_icon.position = Vector2(x, 14)
	_secrets.position = Vector2(x + 25.0, 14)
	var lying: bool = _size.x > _size.y * 1.15
	if lying:
		_hint.size = Vector2(_size.x - x - 130.0, 20)
		_hint.position = Vector2(x + 84.0, 17)
	else:
		_hint.size = Vector2(_size.x - 36.0, 20)
		_hint.position = Vector2(18, _size.y - 27)
	UiTheme.fit_text(_hint, 12, _hint.size.x, 9)


func _refresh() -> void:
	var d: Dictionary = Ch1Places.get_chapter_map(GameState.chapter)
	var space: bool = bool(d.get("space", GameState.chapter == 2))
	var paris: bool = GameState.chapter == 3
	var town: bool = GameState.chapter == 5
	var ink: Color = Color("#fff4ff") if space else UiTheme.COL_COCOA
	for q: Label in [_title, _secrets, _hint]:
		q.add_theme_color_override("font_color", ink)
	_title.text = I18n.t(str(d.get("title", "Mapa da região")))
	_secrets.text = "%d/%d" % [GameState.egg_count(), GameState.TOTAL_EGGS]
	_secrets_icon.ink = UiTheme.COL_GOLD if space else UiTheme.COL_GOLD_DARK
	_hint.text = I18n.t("Toque num lugar que você já visitou para ir até lá.")
	var m: ShaderMaterial = _sheet.material as ShaderMaterial
	m.set_shader_parameter("kind", 1 if space else (2 if paris or town else 0))
	m.set_shader_parameter("dots", _size)
	var warm: bool = GameState.chapter == 4        # a warmer sea
	m.set_shader_parameter("col_a", Color("#2a1f5c") if space else (Color("#dff0c4") if town else Color("#f6e8cc") if paris else (Color("#a6ebe6") if warm else Color("#c4ebf5"))))
	m.set_shader_parameter("col_b", Color("#54307c") if space else (Color("#a9d48c") if town else Color("#e6cb9c") if paris else (Color("#43bccb") if warm else Color("#79c4e6"))))
	m.set_shader_parameter("col_c", Color("#a8407e"))
	_place_words()
	_picture.again()
	_live.queue_redraw()


func _process(delta: float) -> void:
	if _backdrop != null and _backdrop.visible:
		_t += delta
		_live.queue_redraw()


# ---------- painting ----------
static func _blob(c: Vector2, r: float, wide: float, seed_v: float, rough: float = 0.09) -> PackedVector2Array:
	var p: PackedVector2Array = PackedVector2Array()
	for i in 64:
		var a: float = float(i) / 64.0 * TAU
		var k: float = r * (1.0 + rough * sin(a * 3.0 + seed_v) + rough * 0.55 * sin(a * 5.0 + seed_v * 2.3))
		p.append(c + Vector2(cos(a) * k * wide, sin(a) * k * 0.84))
	return p


func _shape(ci: Control, p: PackedVector2Array, col: Color) -> void:
	ci.draw_colored_polygon(p, col)
	var q: PackedVector2Array = p.duplicate()
	q.append(p[0])
	ci.draw_polyline(q, col, 1.2, true)


func _draw_art() -> void:
	var d: Dictionary = Ch1Places.get_chapter_map(GameState.chapter)
	var space: bool = GameState.chapter == 2
	if GameState.chapter == 3:
		_paint_paris()
	elif GameState.chapter == 4:
		_paint_bahia(d)
	elif GameState.chapter == 5:
		_paint_bairro(d)
	else:
		for pk: String in d["keys"]:
			_paint_land(pk, d, space)
	for link: Array in d["links"]:
		_paint_road(str(link[0]), str(link[1]), Color("#ffe9a8") if space else Color("#6a4650"), space)
	for pk: String in d["keys"]:
		_paint_place(pk, d)
	_names.clear()
	for pk: String in d["keys"]:
		_paint_name(pk)
	_find_pin()


## her face goes beside the model of the place, wherever it hides no name
func _find_pin() -> void:
	if not _spots.has(_current):
		return
	var r: float = _radius()
	var worst: float = INF
	for q: Vector2 in [Vector2(0.72, -1.0), Vector2(-0.72, -1.0), Vector2(0.0, -1.75), Vector2(1.05, -0.45), Vector2(-1.05, -0.45), Vector2(0.95, -1.4), Vector2(-0.95, -1.4)]:
		var c: Vector2 = (_spots[_current] + q * r).clamp(Vector2(30, 62), _size - Vector2(30, 60))
		var bad: float = 0.0
		for n in _names:
			var o: Rect2 = n.intersection(Rect2(c - Vector2(27, 34), Vector2(54, 70)))
			bad += o.size.x * o.size.y
		for pk: String in _spots:
			if pk != _current:
				bad += maxf(0.0, r * 1.2 - c.distance_to(_spots[pk] - Vector2(0, r * 0.4))) * 14.0
		if bad < worst - 1.0:
			worst = bad
			_pin = c


func _land_radius(pk: String, d: Dictionary) -> float:
	return _radius() * float((d.get("sizes", {}) as Dictionary).get(pk, 1.0))


func _paint_land(pk: String, d: Dictionary, space: bool) -> void:
	var c: Vector2 = _spots[pk]
	var r: float = _land_radius(pk, d)
	var col: Color = Color(str((d["colors"] as Dictionary)[pk]))
	var s: float = c.x * 0.021 + 1.0
	var clouds: bool = (d.get("clouds", []) as Array).has(pk)
	if space:
		# a piece of ground adrift in the night: the rock under it, and its light
		for k in 5:
			_art.draw_circle(c + Vector2(0, r * 0.3), r * (1.9 - 0.18 * k), Color(col, 0.045))
		_shape(_art, _blob(c + Vector2(0, r * 0.42), r * 0.86, 1.16, s + 0.4, 0.13), col.darkened(0.62))
		_shape(_art, _blob(c + Vector2(0, r * 0.24), r * 0.97, 1.28, s, 0.1), col.darkened(0.42))
	elif clouds:
		for q: Array in [[-1.15, 0.52, 0.46], [1.05, 0.56, 0.42], [-0.5, 0.82, 0.52], [0.45, 0.84, 0.5], [0.0, 0.62, 0.7]]:
			_art.draw_circle(c + Vector2(q[0], q[1]) * r + Vector2(0, 5), r * q[2], Color(0.2, 0.42, 0.58, 0.16), true, -1.0, true)
		for q: Array in [[-1.15, 0.52, 0.46], [1.05, 0.56, 0.42], [-0.5, 0.82, 0.52], [0.45, 0.84, 0.5], [0.0, 0.62, 0.7]]:
			_art.draw_circle(c + Vector2(q[0], q[1]) * r, r * q[2], Color(1, 1, 1, 0.96), true, -1.0, true)
	else:
		_shape(_art, _blob(c + Vector2(0, 5), r * 1.32, 1.27, s), Color(1, 1, 1, 0.22))
		_shape(_art, _blob(c + Vector2(0, 3), r * 1.2, 1.28, s), Color(0.86, 0.98, 0.98, 0.5))
		_shape(_art, _blob(c + Vector2(0, 4), r * 1.075, 1.3, s), Color("#c9a868"))
		_shape(_art, _blob(c, r * 1.075, 1.3, s), Color("#f6e4b2"))
	var top: Color = col.lerp(Color.WHITE, 0.06)
	_shape(_art, _blob(c + Vector2(0, 1.5), r * (1.0 if space or clouds else 0.965), 1.29, s), top.darkened(0.2))
	_shape(_art, _blob(c, r * (1.0 if space or clouds else 0.965), 1.29, s), top)
	_shape(_art, _blob(c + Vector2(-r * 0.05, -r * 0.08), r * 0.76, 1.3, s + 0.2), top.lightened(0.13))
	# tufts, pebbles, sparks
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash(pk)
	for k in 15:
		var a: float = rng.randf() * TAU
		var q: float = sqrt(rng.randf_range(0.28, 0.82)) * r
		var p: Vector2 = c + Vector2(cos(a) * q * 1.2, sin(a) * q * 0.76)
		if space:
			_art.draw_circle(p, rng.randf_range(0.9, 1.8), Color(1, 1, 1, 0.55), true, -1.0, true)
		elif pk == "praia" or pk == "tunel":
			_art.draw_circle(p, rng.randf_range(1.0, 1.9), top.darkened(0.16), true, -1.0, true)
		else:
			for w: float in [-0.5, 0.0, 0.5]:
				_art.draw_line(p, p + Vector2(w * 3.6, -4.2 + absf(w) * 1.6), top.darkened(0.22), 1.3, true)


func _curve(a: Vector2, b: Vector2) -> PackedVector2Array:
	var m: Vector2 = (a + b) * 0.5 + Vector2(20, -20) * minf(1.0, a.distance_to(b) / 160.0)
	var p: PackedVector2Array = PackedVector2Array()
	for i in 41:
		var u: float = float(i) / 40.0
		p.append(a.lerp(m, u).lerp(m.lerp(b, u), u))
	return p


## round dots from one place to the other, whatever the length of the way
func _paint_road(pa: String, pb: String, col: Color, space: bool) -> void:
	if not _spots.has(pa) or not _spots.has(pb):
		return
	var a: Vector2 = _spots[pa]
	var b: Vector2 = _spots[pb]
	var p: PackedVector2Array = _curve(a, b)
	var keep: float = _radius() * 0.72
	var gone: float = 0.0
	for i in range(1, p.size()):
		var l: float = p[i - 1].distance_to(p[i])
		while gone < l:
			var q: Vector2 = p[i - 1].lerp(p[i], gone / l)
			if q.distance_to(a) > keep and q.distance_to(b) > keep:
				if not space:
					_art.draw_circle(q, 4.3, Color(1, 1, 1, 0.75), true, -1.0, true)
				_art.draw_circle(q, 2.5, col, true, -1.0, true)
			gone += 11.0
		gone -= l


func _paint_place(pk: String, d: Dictionary) -> void:
	var c: Vector2 = _spots[pk]
	var r: float = _radius()
	var tex: Texture2D = UiTheme.photo("mini_" + pk)
	var known: bool = _seen(pk)
	var side: float = r * (3.0 if GameState.chapter == 3 else 2.75)
	var at: Vector2 = c + Vector2(0, r * 0.3)
	# the soft shade under the model
	for k in 4:
		_art.draw_set_transform(at, 0.0, Vector2(1.0, 0.42))
		_art.draw_circle(Vector2.ZERO, r * (0.92 - 0.13 * k), Color(0.2, 0.1, 0.16, 0.075), true, -1.0, true)
	_art.draw_set_transform(Vector2.ZERO)
	if tex != null:
		_art.draw_texture_rect(tex, Rect2(at - Vector2(0.5, 0.72) * side, Vector2(side, side)), false, Color.WHITE if known else Color(0.28, 0.3, 0.42, 0.34))
	if not known:
		_art.draw_circle(c, 17.0, Color(0.2, 0.12, 0.2, 0.2), true, -1.0, true)
		_art.draw_circle(c - Vector2(0, 2), 16.0, UiTheme.COL_CREAM, true, -1.0, true)
		_art.draw_string(UiTheme.get_font(), c + Vector2(-20, 6), "?", HORIZONTAL_ALIGNMENT_CENTER, 40.0, 22, Color("#a08f98"))


func _paint_name(pk: String) -> void:
	var known: bool = _seen(pk)
	var here: bool = pk == _current
	var s: String = I18n.t(str(Ch1Places.get_place(pk).get("name", pk))) if known else "???"
	var f: Font = UiTheme.get_font()
	var fs: int = FNT_NAME if _size.x > 330.0 else 12
	var w: float = f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 20.0
	var c: Vector2 = _spots[pk]
	var x: float = clampf(c.x, w * 0.5 + 8.0, _size.x - w * 0.5 - 8.0)
	var y: float = minf(c.y + _radius() * 0.68, _size.y - 54.0)
	var box: Rect2 = Rect2(roundf(x - w * 0.5), roundf(y), roundf(w), float(fs) + 11.0)
	_names.append(box)
	_art.draw_style_box(UiTheme.paper(12, 0, 0, 3, UiTheme.COL_CORAL if here else UiTheme.COL_CREAM), box)
	_art.draw_string(f, Vector2(box.position.x, box.position.y + float(fs) + 2.5), s, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, fs, Color.WHITE if here else UiTheme.COL_COCOA)


func _draw_live() -> void:
	if _pressed != "" and _spots.has(_pressed):
		var q: Vector2 = _spots[_pressed]
		_live.draw_arc(q, _radius() * 1.12, 0.0, TAU, 48, Color(1, 1, 1, 0.85), 4.0, true)
	if not _spots.has(_current):
		return
	# her face, on a pin that hops over the place where she is
	var r: float = 21.0
	var hop: float = absf(sin(_t * 2.6)) * 7.0
	var c: Vector2 = _pin - Vector2(0, hop)
	_live.draw_colored_polygon(PackedVector2Array([c + Vector2(-9, r * 0.72), c + Vector2(9, r * 0.72), c + Vector2(0, r + 13.0)]), UiTheme.COL_CORAL)
	_live.draw_circle(c + Vector2(0, 2), r + 3.0, Color(0.3, 0.1, 0.16, 0.22), true, -1.0, true)
	_live.draw_circle(c, r + 3.0, UiTheme.COL_CORAL, true, -1.0, true)
	_live.draw_circle(c, r, Color("#fff0dc"), true, -1.0, true)
	var tex: Texture2D = UiTheme.photo("face_" + VinylCharacter.marina_look())
	if tex != null:
		_live.draw_texture_rect(tex, Rect2(c - Vector2(r, r) * 0.98, Vector2(r, r) * 1.96), false)


# ---------- Paris on paper: pale blocks, green parks, the river in one stroke with its two islands ----------
func _river(from: Array, wide: float, col: Color, dashes: bool = false) -> void:
	var q: PackedVector2Array = PackedVector2Array()
	for p: Array in from:
		q.append(Vector2(p[0], p[1]) * _size)
	var out: PackedVector2Array = PackedVector2Array([q[0]])
	var a: Vector2 = q[0]
	for i in range(1, q.size() - 1):
		var e: Vector2 = q[i + 1] if i == q.size() - 2 else (q[i] + q[i + 1]) * 0.5
		for k in range(1, 15):
			var u: float = float(k) / 14.0
			out.append(a.lerp(q[i], u).lerp(q[i].lerp(e, u), u))
		a = e
	if dashes:
		for i in range(2, out.size() - 1, 4):
			_art.draw_line(out[i], out[i].lerp(out[i + 1], 0.9), col, wide, true)
		return
	_art.draw_polyline(out, col, wide, true)
	for e: Vector2 in [out[0], out[out.size() - 1]]:
		_art.draw_circle(e, wide * 0.5, col, true, -1.0, true)


## a neighbourhood seen from a balloon: blocks of little roofs, streets with room for trees, and the ground of each place
func _paint_bairro(d: Dictionary) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 505
	var s: float = clampf(minf(_size.x, _size.y) / 5.4, 52.0, 96.0)
	var clip: Rect2 = Rect2(Vector2(10, 10), _size - Vector2(20, 20))
	var roofs: Array = [Color("#f2a07a"), Color("#e8806a"), Color("#f6c98a"), Color("#9fc8e0"), Color("#b9a8dc"), Color("#f2b8c4")]
	var row: int = 0
	var y: float = 6.0
	while y < _size.y:
		var x: float = -s * (0.2 + 0.5 * (row % 2))
		while x < _size.x:
			var b: Rect2 = Rect2(x, y, s * 1.34, s * 0.78).intersection(clip)
			if b.size.x > 14.0 and b.size.y > 14.0:
				_art.draw_style_box(UiTheme.box(Color("#eef4d8"), 9), b)
				var n: int = maxi(1, int(b.size.x / (s * 0.3)))
				for k in n:
					for j in maxi(1, int(b.size.y / (s * 0.36))):
						var c: Vector2 = b.position + Vector2((k + 0.5) * b.size.x / n, (j + 0.5) * s * 0.37)
						if not b.grow(-4.0).has_point(c + Vector2(0, s * 0.1)):
							continue
						if rng.randf() < 0.3:
							_art.draw_circle(c + Vector2(0, 2.0), s * 0.085, Color("#7fb45c", 0.7), true, -1.0, true)
							_art.draw_circle(c, s * 0.085, Color("#f0b0d0") if rng.randf() < 0.45 else Color("#a4d67a"), true, -1.0, true)
						else:
							var w: float = s * rng.randf_range(0.19, 0.24)
							var col: Color = (roofs[rng.randi() % roofs.size()] as Color).lerp(Color("#fff6e2"), 0.42)
							_art.draw_rect(Rect2(c - Vector2(w, w * 0.8) * 0.5 + Vector2(0, 2), Vector2(w, w * 0.8)), Color(0.45, 0.42, 0.3, 0.16))
							_art.draw_rect(Rect2(c - Vector2(w, w * 0.8) * 0.5, Vector2(w, w * 0.8)), col)
							_art.draw_rect(Rect2(c - Vector2(w, w * 0.8) * 0.5, Vector2(w, w * 0.4)), col.lightened(0.18))
			x += s * 1.52
		y += s * 0.96
		row += 1
	for pk: String in d["keys"]:
		var c: Vector2 = _spots[pk]
		var r: float = _land_radius(pk, d)
		var col: Color = Color(str((d["colors"] as Dictionary)[pk]))
		var t: float = c.x * 0.021 + 1.0
		_shape(_art, _blob(c + Vector2(0, 4), r * 1.07, 1.26, t), Color(0.35, 0.42, 0.22, 0.24))
		_shape(_art, _blob(c, r * 1.07, 1.26, t), Color("#fffaf0"))
		_shape(_art, _blob(c, r * 0.96, 1.26, t), col)
		_shape(_art, _blob(c + Vector2(-r * 0.05, -r * 0.08), r * 0.74, 1.28, t + 0.2), col.lightened(0.16))


func _paint_paris() -> void:
	var lying: bool = _size.x > _size.y * 1.15
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 75
	var s: float = minf(_size.x, _size.y) / 14.0
	var clip: Rect2 = Rect2(Vector2(9, 9), _size - Vector2(18, 18))
	var y: float = -s * 0.4
	while y < _size.y:
		var x: float = -s * 0.3
		while x < _size.x:
			var w: Vector2 = Vector2(s * rng.randf_range(0.82, 1.06), s * rng.randf_range(0.52, 0.7))
			var c: Vector2 = Vector2(x + s * 0.4, y + s * 0.3)
			var turn: float = -0.12 + rng.randf() * 0.06
			if clip.has_point(c - w * 0.5) and clip.has_point(c + w * 0.5):
				_art.draw_set_transform(c + Vector2(0, 1.6), turn)
				_art.draw_rect(Rect2(-w * 0.5, w), Color(0.62, 0.44, 0.26, 0.16), true, -1.0, true)
				_art.draw_set_transform(c, turn)
				_art.draw_rect(Rect2(-w * 0.5, w), Color(1.0, 0.985, 0.94, 0.86), true, -1.0, true)
				_art.draw_rect(Rect2(-w * 0.5 + Vector2(1.5, 1.5), Vector2(w.x - 3.0, w.y * 0.34)), Color(0.55, 0.62, 0.74, 0.16) if rng.randf() > 0.4 else Color(0.85, 0.55, 0.42, 0.14), true, -1.0, true)
			x += s * 1.18
		y += s * 0.86
	_art.draw_set_transform(Vector2.ZERO)
	var parks: Array = [[0.12, 0.46, 0.13, 0.27], [0.33, 0.3, 0.09, 0.13], [0.36, 0.86, 0.09, 0.09], [0.955, 0.17, 0.05, 0.1]] if lying else [[0.12, 0.38, 0.12, 0.13], [0.42, 0.18, 0.12, 0.07], [0.38, 0.83, 0.12, 0.07], [0.93, 0.17, 0.07, 0.07], [0.92, 0.93, 0.08, 0.045]]
	for q: Array in parks:
		var c: Vector2 = Vector2(q[0], q[1]) * _size
		var k: float = float(q[2]) * _size.x
		var asp: float = float(q[3]) * _size.y / k
		for z: Array in [[1.08, Color("#a9c46e")], [1.0, Color("#c4dc8c")], [0.7, Color("#d3e6a2")]]:
			var p: PackedVector2Array = PackedVector2Array()
			for i in 48:
				var a: float = float(i) / 48.0 * TAU
				var rr: float = k * float(z[0]) * (1.0 + 0.06 * sin(a * 4.0 + c.x))
				p.append((c + Vector2(cos(a) * rr, sin(a) * rr * asp)).clamp(Vector2(4, 4), _size - Vector2(4, 4)))
			_art.draw_colored_polygon(p, z[1])
		for i in 7:
			var a: float = float(i) * 2.4
			var p: Vector2 = c + Vector2(cos(a), sin(a) * asp) * k * (0.36 + 0.09 * float(i % 4))
			if clip.has_point(p):
				_art.draw_circle(p + Vector2(0, 1.6), 4.2, Color(0.3, 0.42, 0.2, 0.3), true, -1.0, true)
				_art.draw_circle(p, 4.0, [Color("#8fbf5a"), Color("#e0a24a"), Color("#a6cc6a")][i % 3], true, -1.0, true)
	var w0: float = minf(_size.x, _size.y) * 0.1
	var arms: Dictionary = {
		"e": [[0.995, 0.86], [0.97, 0.76], [0.94, 0.6]], "n": [[0.95, 0.63], [0.9, 0.36], [0.66, 0.3], [0.48, 0.34], [0.35, 0.55]],
		"s": [[0.945, 0.58], [0.9, 0.9], [0.64, 0.97], [0.48, 0.88], [0.345, 0.53]], "w": [[0.355, 0.53], [0.25, 0.66], [0.19, 0.86], [0.16, 0.985]],
	} if lying else {
		"e": [[0.99, 0.80], [0.985, 0.7], [0.95, 0.57]], "n": [[0.955, 0.6], [0.94, 0.31], [0.7, 0.3], [0.5, 0.31], [0.34, 0.48]],
		"s": [[0.95, 0.56], [0.93, 0.71], [0.7, 0.75], [0.5, 0.67], [0.335, 0.46]], "w": [[0.345, 0.465], [0.22, 0.6], [0.17, 0.8], [0.1, 0.99]],
	}
	for z: Array in [[1.26, Color("#cdb488")], [1.12, Color("#efe0bd")], [1.0, Color("#8fcbdc")], [0.62, Color("#a5d8e6")]]:
		for k: String in arms:
			_river(arms[k], (w0 * 0.72 if k == "n" or k == "s" else w0) * float(z[0]), z[1])
	for k: String in arms:
		_river(arms[k], w0 * 0.06, Color(1, 1, 1, 0.65), true)
	# the bridges
	for q: Array in ([[0.56, 0.33, 0.5], [0.72, 0.33, 0.1], [0.6, 0.93, 0.1], [0.77, 0.92, -0.4], [0.24, 0.7, 0.9]] if lying else [[0.61, 0.303, 0.1], [0.8, 0.31, 0.15], [0.6, 0.715, 0.35], [0.8, 0.735, -0.2], [0.235, 0.59, 0.85]]):
		_art.draw_set_transform(Vector2(q[0], q[1]) * _size, float(q[2]))
		_art.draw_rect(Rect2(-w0 * 0.17, -w0 * 0.62, w0 * 0.34, w0 * 1.24), Color("#b79a6c"), true, -1.0, true)
		_art.draw_rect(Rect2(-w0 * 0.12, -w0 * 0.62, w0 * 0.24, w0 * 1.24), Color("#f6ead0"), true, -1.0, true)
	_art.draw_set_transform(Vector2.ZERO)
	# a compass in the corner
	var cc: Vector2 = Vector2(46.0, 84.0) if not lying else Vector2(_size.x * 0.035 + 14.0, _size.y - 38.0)
	_compass(cc)


func _compass(cc: Vector2) -> void:
	_art.draw_circle(cc, 19.0, Color(1, 0.985, 0.94, 0.9), true, -1.0, true)
	_art.draw_arc(cc, 19.0, 0.0, TAU, 40, Color("#b98f5c"), 1.8, true)
	for k in 4:
		var a: float = float(k) * PI * 0.5 - PI * 0.5
		var u: Vector2 = Vector2(cos(a), sin(a))
		var v: Vector2 = Vector2(-u.y, u.x)
		_art.draw_colored_polygon(PackedVector2Array([cc + u * 16.0, cc + v * 4.0, cc]), Color("#d8574a") if k == 0 else Color("#8a6a4c"))
		_art.draw_colored_polygon(PackedVector2Array([cc + u * 16.0, cc - v * 4.0, cc]), Color("#ee7a6a") if k == 0 else Color("#b9966c"))


# ---------- Bahia: the city on its tongue of land, between the bay and the open sea ----------
## a closed line that goes softly through the points given (in parts of the sheet)
func _round(ring: Array) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	var n: int = ring.size()
	for i in n:
		var q: Array = [ring[(i + n - 1) % n], ring[i], ring[(i + 1) % n], ring[(i + 2) % n]].map(func(v: Array) -> Vector2: return Vector2(v[0], v[1]) * _size)
		for k in 12:
			out.append((q[1] as Vector2).cubic_interpolate(q[2], q[0], q[3], float(k) / 12.0).clamp(Vector2(7, 7), _size - Vector2(7, 7)))
	return out


func _grown(p: PackedVector2Array, by: float, col: Color, down: float = 0.0) -> void:
	for q: PackedVector2Array in Geometry2D.offset_polygon(p, by, Geometry2D.JOIN_ROUND):
		if down != 0.0:
			for i in q.size():
				q[i].y += down
		_shape(_art, q, col)


func _palm(p: Vector2, s: float, lean: float) -> void:
	var top: Vector2 = p + Vector2(lean * 5.0, -17.0) * s
	_art.draw_set_transform(p, 0.0, Vector2(1.0, 0.4))
	_art.draw_circle(Vector2.ZERO, 6.5 * s, Color(0.2, 0.25, 0.1, 0.2), true, -1.0, true)
	_art.draw_set_transform(Vector2.ZERO)
	_art.draw_polyline(PackedVector2Array([p, p + Vector2(lean * 1.4, -9.0) * s, top]), Color("#9a6a40"), 2.6 * s, true)
	for k in 6:
		var a: float = -PI * 0.5 + (float(k) - 2.5) * 0.92
		var u: Vector2 = Vector2(cos(a), sin(a) * 0.72)
		var leaf: PackedVector2Array = PackedVector2Array([top, top + u * 5.5 * s + Vector2(0, -2.6) * s, top + u * 11.0 * s + Vector2(0, 2.4) * s, top + u * 5.0 * s + Vector2(0, 1.0) * s])
		_art.draw_colored_polygon(leaf, Color("#3f9a4a") if k % 2 == 0 else Color("#5cb84e"))


func _boat(p: Vector2, s: float, sail: Color) -> void:
	_art.draw_polyline(PackedVector2Array([p + Vector2(-13, 7) * s, p + Vector2(-4, 8.5) * s, p + Vector2(5, 7) * s, p + Vector2(14, 8.5) * s]), Color(1, 1, 1, 0.75), 1.6, true)
	_art.draw_colored_polygon(PackedVector2Array([p + Vector2(-10, 0) * s, p + Vector2(11, 0) * s, p + Vector2(7, 6) * s, p + Vector2(-7, 6) * s]), Color("#b4683c"))
	_art.draw_line(p + Vector2(-10, 0) * s, p + Vector2(11, 0) * s, Color("#fff4dc"), 1.8 * s, true)
	_art.draw_line(p, p + Vector2(0, -20) * s, Color("#7a4a30"), 1.6 * s, true)
	_art.draw_colored_polygon(PackedVector2Array([p + Vector2(1, -20) * s, p + Vector2(12, -3) * s, p + Vector2(1, -2) * s]), sail)
	_art.draw_colored_polygon(PackedVector2Array([p + Vector2(-1, -17) * s, p + Vector2(-1, -2) * s, p + Vector2(-8, -3) * s]), sail.lightened(0.35))


func _paint_bahia(d: Dictionary) -> void:
	var lying: bool = _size.x > _size.y * 1.15
	var land: PackedVector2Array = _round([[0.17, 0.26], [0.33, 0.19], [0.6, 0.16], [0.88, 0.17], [0.955, 0.36], [0.945, 0.58], [0.83, 0.79], [0.66, 0.9], [0.5, 0.86], [0.4, 0.93], [0.27, 0.96], [0.17, 0.86], [0.06, 0.72], [0.045, 0.5], [0.13, 0.39]] if lying \
		else [[0.15, 0.2], [0.35, 0.115], [0.66, 0.1], [0.9, 0.135], [0.95, 0.33], [0.93, 0.56], [0.78, 0.7], [0.6, 0.76], [0.54, 0.86], [0.4, 0.925], [0.23, 0.9], [0.13, 0.76], [0.06, 0.62], [0.085, 0.48], [0.1, 0.33]])
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 411
	# the shallows
	_grown(land, 22.0, Color(0.62, 0.95, 0.93, 0.35))
	_grown(land, 13.0, Color(0.74, 0.98, 0.95, 0.55))
	_grown(land, 6.5, Color(1, 1, 1, 0.8))
	# waves all over the rest of the sea
	var far: Array = Geometry2D.offset_polygon(land, 27.0, Geometry2D.JOIN_ROUND)
	var y: float = 52.0
	var odd: int = 0
	while y < _size.y - 34.0:
		var x: float = 22.0 + 21.0 * float(odd % 2)
		while x < _size.x - 26.0:
			var c: Vector2 = Vector2(x + rng.randf_range(-6, 6), y + rng.randf_range(-4, 4))
			var free: bool = true
			for q: PackedVector2Array in far:
				free = free and not Geometry2D.is_point_in_polygon(c, q)
			if free:
				_art.draw_arc(c + Vector2(-5, 0), 5.0, PI * 1.12, PI * 1.88, 10, Color(1, 1, 1, 0.62), 1.7, true)
				_art.draw_arc(c + Vector2(4.4, 0), 5.0, PI * 1.12, PI * 1.88, 10, Color(1, 1, 1, 0.62), 1.7, true)
			x += 42.0
		y += 25.0
		odd += 1
	# sand, grass, and the light in the middle of it
	_grown(land, 1.0, Color("#c9a868"), 4.0)
	_grown(land, 0.0, Color("#f8e8bc"))
	_grown(land, -9.0, Color("#8fc25e"), 1.8)
	_grown(land, -9.0, Color("#a9d873"))
	_grown(land, -24.0, Color("#b9e287"))
	# the high city and the low city: a green wall between them
	var wall: Array = [[0.425, 0.235], [0.42, 0.42], [0.395, 0.6]] if lying else [[0.4, 0.13], [0.405, 0.3], [0.37, 0.45]]
	_river(wall, 11.0, Color("#6fae4e"))
	_river(wall, 5.0, Color("#86c25c"))
	# the white dunes and the dark lake
	var r: float = _radius()
	var c0: Vector2 = _spots["dunas"]
	for q: Array in [[-0.95, 0.42, 0.66], [0.85, 0.5, 0.62], [0.0, 0.1, 1.12], [0.55, -0.55, 0.6], [-0.7, -0.4, 0.62]]:
		var at: Vector2 = c0 + Vector2(q[0], q[1]) * r
		for z: Array in [[2.5, Color("#e2cfa4")], [0.0, Color("#fff6e2")]]:
			for part: PackedVector2Array in Geometry2D.intersect_polygons(_blob(at + Vector2(0, float(z[0])), r * float(q[2]), 1.3, at.x, 0.05), land):
				_shape(_art, part, z[1])
	for pk: String in d["keys"]:
		if pk != "dunas":
			_shape(_art, _blob(_spots[pk], r * 0.94, 1.24, (_spots[pk] as Vector2).x * 0.03, 0.05), Color(Color(str((d["colors"] as Dictionary)[pk])), 0.72))
	# palm trees along the open sea, boats in the bay
	for q: Array in ([[0.24, 0.29, 1.0], [0.62, 0.27, -0.6], [0.7, 0.24, 0.8], [0.9, 0.62, 1.0], [0.79, 0.79, 0.9], [0.5, 0.79, -0.8], [0.45, 0.72, 0.5], [0.07, 0.68, -0.9], [0.2, 0.88, -0.8]] if lying \
		else [[0.2, 0.2, -0.8], [0.7, 0.165, 0.6], [0.62, 0.42, -0.5], [0.9, 0.44, 0.9], [0.62, 0.7, 0.8], [0.52, 0.66, -0.5], [0.52, 0.8, 0.9], [0.13, 0.7, -0.9], [0.5, 0.46, 0.5]]):
		_palm(Vector2(q[0], q[1]) * _size, 1.0 if _size.x > 330.0 else 0.85, float(q[2]))
	for q: Array in ([[0.05, 0.27, "#ffd45e"], [0.93, 0.88, "#ff8a6a"], [0.56, 0.955, "#ffffff"]] if lying else [[0.85, 0.8, "#ff8a6a"], [0.07, 0.86, "#ffd45e"], [0.68, 0.9, "#ffffff"]]):
		_boat(Vector2(q[0], q[1]) * _size, 1.0, Color(str(q[2])))
	_compass(Vector2(_size.x - 42.0, _size.y - 62.0) if not lying else Vector2(_size.x * 0.035 + 14.0, _size.y - 38.0))
