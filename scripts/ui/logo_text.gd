class_name LogoText
extends Control
## The name of the game in fat vinyl letters: a white rim, a deep side, a light edge on top, each letter with its own hop.

var text: String = "Marina":
	set(v):
		text = v
		_measure()
var px: int = 90:
	set(v):
		px = maxi(1, v)
		_measure()
var face: Color = Color("#f4574a")
var deep: Color = Color("#b9323c")
var hops: bool = true                 ## on a device that can afford it
var _t: float = 0.0
var _w: PackedFloat32Array = PackedFloat32Array()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	set_process(hops)


func _measure() -> void:
	var f: Font = UiTheme.get_font()
	_w.clear()
	var all: float = 0.0
	for c in text:
		var w: float = f.get_string_size(c, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		_w.append(w)
		all += w
	custom_minimum_size = Vector2(all + float(px) * 0.24, float(px) * 1.08)
	size = custom_minimum_size
	queue_redraw()


func _process(delta: float) -> void:
	if is_visible_in_tree():
		_t += delta
		queue_redraw()


func _draw() -> void:
	var f: Font = UiTheme.get_font()
	var d: int = maxi(3, int(float(px) * 0.075))
	var rim: int = int(float(px) * 0.2)
	var base: float = float(px) * 0.86
	var at: Array[Transform2D] = []
	var x: float = (size.x - custom_minimum_size.x) * 0.5 + float(px) * 0.12
	for k in text.length():
		var a: float = sin(float(k) * 2.1 + 0.6) * 0.035 + sin(_t * 1.4 + float(k) * 0.7) * 0.012
		var y: float = base + sin(float(k) * 1.7) * float(px) * 0.018 + sin(_t * 2.0 - float(k) * 0.55) * float(px) * 0.018
		at.append(Transform2D(a, Vector2(x + _w[k] * 0.5, y)))
		x += _w[k]
	for pass_ in 4:
		for k in text.length():
			var c: String = text[k]
			var o: Vector2 = Vector2(-_w[k] * 0.5, 0.0)
			draw_set_transform_matrix(at[k])
			match pass_:
				0:
					draw_string_outline(f, o + Vector2(0, d + px * 0.07), c, HORIZONTAL_ALIGNMENT_LEFT, -1, px, rim, Color(0.42, 0.12, 0.18, 0.2))
				1:
					draw_string_outline(f, o + Vector2(0, d), c, HORIZONTAL_ALIGNMENT_LEFT, -1, px, rim, Color.WHITE)
					draw_string_outline(f, o, c, HORIZONTAL_ALIGNMENT_LEFT, -1, px, rim, Color.WHITE)
				2:
					for y in range(d, 0, -1):
						draw_string(f, o + Vector2(0, y), c, HORIZONTAL_ALIGNMENT_LEFT, -1, px, deep)
				3:
					draw_string(f, o + Vector2(0, -maxf(1.0, px * 0.018)), c, HORIZONTAL_ALIGNMENT_LEFT, -1, px, face.lightened(0.42))
					draw_string(f, o, c, HORIZONTAL_ALIGNMENT_LEFT, -1, px, face)
	draw_set_transform_matrix(Transform2D.IDENTITY)
