class_name UiTheme
extends RefCounted
## Shared cozy storybook UI theme with M PLUS Rounded 1c (PT/EN/FR/JA fallback) & rounded pills.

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

static var _font_var: FontVariation = null
static var _box_cache: Dictionary = {}


static func clear_cache() -> void:
	_box_cache.clear()


static func get_font() -> Font:
	if _font_var == null:
		_font_var = FontVariation.new()
		_font_var.base_font = FONT_LATIN
		var fallbacks: Array[Font] = [FONT_CJK]
		_font_var.fallbacks = fallbacks
	return _font_var


static func box(bg: Color, radius: int = 20, border_col: Color = Color.TRANSPARENT, border_w: int = 0, pad_x: int = 16, pad_y: int = 12, shadow_size: int = 6) -> StyleBoxFlat:
	var key: String = "%s|%d|%s|%d|%d|%d|%d" % [bg.to_html(true), radius, border_col.to_html(true), border_w, pad_x, pad_y, shadow_size]
	if _box_cache.has(key):
		return _box_cache[key] as StyleBoxFlat
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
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
	_box_cache[key] = sb
	return sb


static func style_button(btn: Button, bg: Color, fg: Color, radius: int = 22, border_col: Color = Color.TRANSPARENT, border_w: int = 0, font_sz: int = 20, pad_x: int = 20, pad_y: int = 12) -> void:
	btn.add_theme_font_override("font", get_font())
	btn.add_theme_font_size_override("font_size", font_sz)
	btn.add_theme_color_override("font_color", fg)
	btn.add_theme_color_override("font_hover_color", fg)
	btn.add_theme_color_override("font_pressed_color", fg)
	btn.add_theme_color_override("font_focus_color", fg)
	btn.add_theme_color_override("font_disabled_color", fg)
	var normal_sb: StyleBoxFlat = box(bg, radius, border_col, border_w, pad_x, pad_y, 5)
	btn.add_theme_stylebox_override("normal", normal_sb)
	btn.add_theme_stylebox_override("hover", box(bg.lightened(0.06), radius, border_col, border_w, pad_x, pad_y, 6))
	btn.add_theme_stylebox_override("pressed", box(bg.darkened(0.08), radius, border_col, border_w, pad_x, pad_y, 2))
	btn.add_theme_stylebox_override("disabled", box(bg, radius, border_col, border_w, pad_x, pad_y, 2))
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


static func style_label(lbl: Label, col: Color = COL_COCOA, font_sz: int = 20) -> void:
	lbl.add_theme_font_override("font", get_font())
	lbl.add_theme_font_size_override("font_size", font_sz)
	lbl.add_theme_color_override("font_color", col)
