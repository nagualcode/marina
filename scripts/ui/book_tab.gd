class_name BookTab
extends Button
## A marker that sticks out of the top of the book: the number of a chapter, a little house for the cover, a heart for the
## last page. The one that is open stands higher and brighter.

var colour: Color = Color("#ee4f3f")
var sign_of: String = ""                 ## "" for a number, or: home, heart
var up: float = 0.0:                      ## 0: like the others, 1: this is the page that is open
	set(v):
		up = v
		queue_redraw()
var _on: bool = false


func _init() -> void:
	flat = true
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for st: String in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]:
		add_theme_stylebox_override(st, StyleBoxEmpty.new())
	button_down.connect(queue_redraw)
	button_up.connect(queue_redraw)


func set_open(on: bool, at_once: bool = false) -> void:
	if on == _on and not at_once:
		return
	_on = on
	if at_once:
		up = 1.0 if on else 0.0
		return
	create_tween().tween_property(self, "up", 1.0 if on else 0.0, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## the piece of card: it goes on below, behind the page
func _draw() -> void:
	var top: float = lerpf(9.0, 1.0, up) + (2.0 if button_pressed or is_pressed() else 0.0)
	var c: Color = colour.lerp(Color("#cbb9ad"), 0.0) if up > 0.5 else colour.lerp(Color("#fff2df"), 0.10)
	var r: Rect2 = Rect2(0.0, top, size.x, size.y - top + 16.0)
	var b: StyleBox = UiTheme.box(c.darkened(0.0 if up > 0.5 else 0.06), 13, Color(1.0, 0.985, 0.95), 3 if up > 0.5 else 2, 0, 0, 2)
	b.draw(get_canvas_item(), r)
	var mid: Vector2 = Vector2(size.x * 0.5, top + (size.y - top) * 0.52)
	if sign_of == "heart":
		draw_colored_polygon(heart(mid, 8.4 + up), Color.WHITE)
	elif sign_of == "home":
		draw_colored_polygon(PackedVector2Array([mid + Vector2(-9, 0), mid + Vector2(0, -9), mid + Vector2(9, 0), mid + Vector2(6.4, 0), mid + Vector2(6.4, 8), mid + Vector2(-6.4, 8), mid + Vector2(-6.4, 0)]), Color.WHITE)
		draw_rect(Rect2(mid + Vector2(-2.0, 2.4), Vector2(4.0, 5.6)), c)
	else:
		var f: Font = UiTheme.get_font()
		var px: int = 21 if up > 0.5 else 18
		var w: float = f.get_string_size(text_of(), HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		draw_string(f, mid + Vector2(-w * 0.5, float(px) * 0.36), text_of(), HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color.WHITE)


var number: int = 0

func text_of() -> String:
	return str(number)


static func heart(c: Vector2, r: float) -> PackedVector2Array:
	var p: PackedVector2Array = PackedVector2Array()
	for k in 28:
		var a: float = TAU * float(k) / 28.0
		p.append(c + Vector2(pow(sin(a), 3.0) * 16.0, -(13.0 * cos(a) - 5.0 * cos(2.0 * a) - 2.0 * cos(3.0 * a) - cos(4.0 * a))) * r / 16.0)
	return p
