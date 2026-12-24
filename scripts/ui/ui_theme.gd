class_name UiTheme
extends RefCounted
## The storybook look of the interface: thick paper with a white rim, buttons with a lip like toy keys,
## M PLUS Rounded 1c in the four languages. Sizes are in points (PaceManager makes a point the same on every screen).

const FONT_LATIN: FontFile = preload("res://assets/fonts/mplus_latin.ttf")
const FONT_CJK: FontFile = preload("res://assets/fonts/mplus_cjk.ttf")

const COL_CREAM: Color = Color("#fffdf8")
const COL_CREAM_SOFT: Color = Color("#fff5e2")
const COL_COCOA: Color = Color("#5b3b44")
const COL_COCOA_SOFT: Color = Color("#866570")
const COL_CORAL: Color = Color("#ee4f3f")
const COL_CORAL_DARK: Color = Color("#c93a2c")
const COL_GOLD: Color = Color("#ffd23f")
const COL_GOLD_DARK: Color = Color("#d9a21f")
const COL_MINT: Color = Color("#5fb865")
const COL_SKY: Color = Color("#5caee8")
const COL_SHADOW: Color = Color(0.24, 0.14, 0.18, 0.22)
const COL_NIGHT: Color = Color(0.17, 0.13, 0.24, 0.93)

static var _font_var: FontVariation = null
static var _box_cache: Dictionary = {}
static var _photos: Dictionary = {}


static func clear_cache() -> void:
	_box_cache.clear()
	_photos.clear()


static func get_font() -> Font:
	if _font_var == null:
		_font_var = FontVariation.new()
		_font_var.base_font = FONT_LATIN
		var fallbacks: Array[Font] = [FONT_CJK]
		_font_var.fallbacks = fallbacks
	return _font_var


## a piece of paper of any colour; shadow_size: how soft the shadow it throws is
static func box(bg: Color, radius: int = 20, border_col: Color = Color.TRANSPARENT, border_w: int = 0, pad_x: int = 16, pad_y: int = 12, shadow_size: int = 6) -> StyleBox:
	var key: String = "%s|%d|%s|%d|%d|%d|%d" % [bg.to_html(true), radius, border_col.to_html(true), border_w, pad_x, pad_y, shadow_size]
	if not _box_cache.has(key):
		if bg.a > 0.99 and (border_w == 0 or border_col.a > 0.99) and shadow_size <= 3:
			_box_cache[key] = _cut_paper(bg, radius, border_col, border_w, pad_x, pad_y, COL_SHADOW if shadow_size > 0 else Color.TRANSPARENT, Vector2(3.0, shadow_size * 0.5))
		else:
			_box_cache[key] = _flat_box(bg, radius, border_col, border_w, pad_x, pad_y, shadow_size)
	return _box_cache[key] as StyleBox


## the kind the engine draws: for paper one sees through, and for wide shadows
static func _flat_box(bg: Color, radius: int, border_col: Color, border_w: int, pad_x: int, pad_y: int, shadow_size: int) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	sb.corner_detail = clampi(radius / 2, 6, 14)
	if border_w > 0:
		sb.set_border_width_all(border_w)
		sb.border_color = border_col
	sb.content_margin_left = float(pad_x)
	sb.content_margin_right = float(pad_x)
	sb.content_margin_top = float(pad_y)
	sb.content_margin_bottom = float(pad_y)
	if shadow_size > 0:
		sb.shadow_color = COL_SHADOW
		sb.shadow_size = shadow_size
		sb.shadow_offset = Vector2(0, 3)
	return sb


## a piece of thick paper with a white rim; lip: how much of its side one sees below
static func paper(radius: int = 22, pad_x: int = 16, pad_y: int = 12, lip: int = 5, bg: Color = COL_CREAM, rim: Color = Color.WHITE) -> StyleBox:
	var key: String = "paper|%s|%s|%d|%d|%d|%d" % [bg.to_html(true), rim.to_html(true), radius, pad_x, pad_y, lip]
	if _box_cache.has(key):
		return _box_cache[key] as StyleBox
	var shade: Color = Color(0.25, 0.14, 0.2, 0.26)
	if bg.a > 0.99 and rim.a > 0.99:
		_box_cache[key] = _cut_paper(bg, radius, rim, 3.0, pad_x, pad_y, shade, Vector2(lip, 1.0))
		return _box_cache[key] as StyleBox
	# one sees through it: only the other kind has a rim that does not go on under the face
	var sb: StyleBoxFlat = _flat_box(bg, radius, rim, 3, pad_x, pad_y, 0)
	sb.border_blend = false
	sb.shadow_color = shade
	sb.shadow_size = 2
	sb.shadow_offset = Vector2(0, lip)
	_box_cache[key] = sb
	return sb


static func _cut_paper(bg: Color, radius: float, rim: Color, rim_w: float, pad_x: float, pad_y: float, side: Color, how: Vector2) -> PaperBox:
	var p: PaperBox = PaperBox.new()
	p.radius = radius
	p.rim = rim_w
	p.face_color = bg
	p.rim_color = rim
	p.side_color = side
	p.side = how
	p.content_margin_left = pad_x
	p.content_margin_right = pad_x
	p.content_margin_top = pad_y
	p.content_margin_bottom = pad_y
	return p


## a button like a toy key: it has a lip of a darker shade, and goes down when it is touched
static func style_button(btn: Button, bg: Color, fg: Color, radius: int = 22, border_col: Color = Color.TRANSPARENT, border_w: int = 0, font_sz: int = 20, pad_x: int = 20, pad_y: int = 12) -> void:
	btn.add_theme_font_override("font", get_font())
	btn.add_theme_font_size_override("font_size", font_sz)
	for c: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color", "font_hover_pressed_color"]:
		btn.add_theme_color_override(c, fg)
	btn.add_theme_stylebox_override("normal", _key(bg, radius, border_col, border_w, pad_x, pad_y, false))
	btn.add_theme_stylebox_override("hover", _key(bg.lightened(0.05), radius, border_col, border_w, pad_x, pad_y, false))
	btn.add_theme_stylebox_override("pressed", _key(bg.darkened(0.04), radius, border_col, border_w, pad_x, pad_y, true))
	btn.add_theme_stylebox_override("disabled", _key(bg, radius, border_col, border_w, pad_x, pad_y, true))
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


static func _key(bg: Color, radius: int, border_col: Color, border_w: int, pad_x: int, pad_y: int, down: bool) -> StyleBox:
	var key: String = "key|%s|%d|%s|%d|%d|%d|%s" % [bg.to_html(true), radius, border_col.to_html(true), border_w, pad_x, pad_y, down]
	if _box_cache.has(key):
		return _box_cache[key] as StyleBox
	var side: Color = (border_col if border_w > 0 and border_col.a > 0.5 and border_col != Color.WHITE else bg).darkened(0.24)
	side.a = 0.95 * bg.a
	if bg.a > 0.99 and (border_w == 0 or border_col.a > 0.99):
		var p: PaperBox = _cut_paper(bg, radius, border_col, border_w, pad_x, pad_y, side, Vector2(1.0 if down else 3.0, 0.5))
		if down:
			p.down = 2.0
			p.content_margin_top = float(pad_y) + 2.0
			p.content_margin_bottom = maxf(0.0, float(pad_y) - 2.0)
		_box_cache[key] = p
		return p
	var sb: StyleBoxFlat = _flat_box(bg, radius, border_col, border_w, pad_x, pad_y, 0)
	if bg.a > 0.05:
		sb.shadow_color = side
		sb.shadow_size = 1
		sb.shadow_offset = Vector2(0, 1 if down else 3)
		if down:
			sb.expand_margin_top = -2.0
			sb.expand_margin_bottom = 2.0
			sb.content_margin_top = float(pad_y) + 2.0
			sb.content_margin_bottom = maxf(0.0, float(pad_y) - 2.0)
	_box_cache[key] = sb
	return sb


## room for a sign at the left of the words
static func room_for_icon(btn: Button, left: float, right: float) -> void:
	for st: String in ["normal", "hover", "pressed", "disabled"]:
		var sb: StyleBox = btn.get_theme_stylebox(st).duplicate() as StyleBox
		sb.content_margin_left = left
		sb.content_margin_right = right
		btn.add_theme_stylebox_override(st, sb)


## the text at the size asked for, smaller when the room is short, and in two lines when it would become too small
static func fit_text(l: Label, px: int, room: float, least: int = 14) -> void:
	var one: float = get_font().get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var q: int = px if one <= room else int(floorf(float(px) * room / one))
	var two: bool = q < least
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if two else TextServer.AUTOWRAP_OFF
	l.add_theme_constant_override("line_spacing", -4 if two else 0)
	l.add_theme_font_size_override("font_size", least if two else q)


## a button as wide as this at most: long words go on two lines
static func fit_button(b: Button, room: float) -> void:
	var pad: float = b.get_theme_stylebox("normal").get_minimum_size().x
	var long: bool = b.get_theme_font("font").get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size("font_size")).x > room - pad
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if long else TextServer.AUTOWRAP_OFF
	b.size = Vector2(room, b.custom_minimum_size.y)


static func style_label(lbl: Label, col: Color = COL_COCOA, font_sz: int = 20) -> void:
	lbl.add_theme_font_override("font", get_font())
	lbl.add_theme_font_size_override("font_size", font_sz)
	lbl.add_theme_color_override("font_color", col)


## the picture of a thing taken by the studio (res://art/photos)
static func photo(what: String) -> Texture2D:
	if _photos.has(what):
		return _photos[what] as Texture2D
	var path: String = "res://art/photos/%s.png" % what
	if not ResourceLoader.exists(path):
		push_warning("No photograph of '%s'" % what)
		return null
	# kept at hand: what is only drawn, and not worn by a node, would vanish at once
	_photos[what] = load(path)
	return _photos[what] as Texture2D


static func photo_rect(what: String, side: float) -> TextureRect:
	var r: TextureRect = TextureRect.new()
	r.texture = photo(what)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	r.custom_minimum_size = Vector2(side, side)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


## something new on the screen comes in with a little jump
static func pop_in(c: Control, from: float = 0.86, dur: float = 0.28) -> void:
	if not c.is_inside_tree():
		return
	c.pivot_offset = c.size * 0.5
	c.scale = Vector2(from, from)
	c.modulate.a = 0.0
	var tw: Tween = c.create_tween().set_parallel(true)
	tw.tween_property(c, "scale", Vector2.ONE, dur).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(c, "modulate:a", 1.0, dur * 0.5)
