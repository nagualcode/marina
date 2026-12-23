class_name UiIcon
extends Control
## The few signs of the interface, drawn with round strokes (no font has them all, and these stay sharp at any size).

var kind: String = "menu":
	set(v):
		kind = v
		queue_redraw()
var ink: Color = UiTheme.COL_COCOA:
	set(v):
		ink = v
		queue_redraw()


static func make(p_kind: String, side: float = 24.0, p_ink: Color = UiTheme.COL_COCOA) -> UiIcon:
	var i: UiIcon = UiIcon.new()
	i.kind = p_kind
	i.ink = p_ink
	i.custom_minimum_size = Vector2(side, side)
	i.size = Vector2(side, side)
	i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return i


## a round button with a sign on it
static func button(p_kind: String, side: float = 46.0, bg: Color = UiTheme.COL_CREAM, p_ink: Color = UiTheme.COL_COCOA) -> Button:
	var b: Button = Button.new()
	b.custom_minimum_size = Vector2(side, side)
	UiTheme.style_button(b, bg, p_ink, int(side * 0.5), Color.WHITE, 3, 16, 0, 0)
	var i: UiIcon = make(p_kind, side * 0.52, p_ink)
	i.name = "Icon"
	i.position = Vector2(side, side) * 0.24
	b.add_child(i)
	return b


func _line(pts: Array, w: float) -> void:
	var p: PackedVector2Array = PackedVector2Array()
	for q: Vector2 in pts:
		p.append(q)
	draw_polyline(p, ink, w, true)
	draw_circle(p[0], w * 0.5, ink, true, -1.0, true)
	draw_circle(p[p.size() - 1], w * 0.5, ink, true, -1.0, true)


func _draw() -> void:
	var u: float = minf(size.x, size.y) / 24.0
	draw_set_transform((size - Vector2(24, 24) * u) * 0.5, 0.0, Vector2(u, u))
	match kind:
		"menu":
			for y: float in [6.0, 12.0, 18.0]:
				_line([Vector2(4, y), Vector2(20, y)], 3.0)
		"map":
			# a folded map with the way on it
			for p: Array in [[Vector2(3, 6), Vector2(9, 3.6), Vector2(9, 18), Vector2(3, 20.4), Vector2(3, 6)], [Vector2(9, 3.6), Vector2(15, 6), Vector2(15, 20.4), Vector2(9, 18)], [Vector2(15, 6), Vector2(21, 3.6), Vector2(21, 18), Vector2(15, 20.4)]]:
				_line(p, 2.2)
			for q: Vector2 in [Vector2(12, 10.2), Vector2(12.4, 13.4)]:
				draw_circle(q, 1.1, ink, true, -1.0, true)
		"sound", "mute":
			draw_circle(Vector2(6.6, 18.0), 2.9, ink, true, -1.0, true)
			draw_circle(Vector2(17.0, 16.0), 2.9, ink, true, -1.0, true)
			_line([Vector2(8.7, 18), Vector2(8.7, 6.4), Vector2(19.1, 4.2), Vector2(19.1, 16)], 2.4)
			_line([Vector2(8.7, 8.4), Vector2(19.1, 6.2)], 3.0)
			if kind == "mute":
				draw_line(Vector2(3, 3.4), Vector2(21.4, 21), Color(ink, 0.0).lerp(UiTheme.COL_CREAM, 1.0), 5.4, true)
				_line([Vector2(3.4, 3.8), Vector2(21, 20.6)], 2.6)
		"close":
			_line([Vector2(6, 6), Vector2(18, 18)], 3.2)
			_line([Vector2(18, 6), Vector2(6, 18)], 3.2)
		"again":
			# a note and the waves it makes
			draw_circle(Vector2(6.2, 17.4), 3.4, ink, true, -1.0, true)
			_line([Vector2(9.0, 17.0), Vector2(9.0, 5.0), Vector2(13.2, 6.6)], 2.5)
			for r: float in [5.0, 9.0]:
				draw_arc(Vector2(11.4, 13.0), r, -0.72, 0.72, 14, ink, 2.4, true)
		"eye":
			var p0: PackedVector2Array = PackedVector2Array()
			for k in 25:
				var a: float = float(k) / 24.0 * TAU
				p0.append(Vector2(12.0 + cos(a) * 10.0, 12.0 + sin(a) * 6.4 * (1.0 - 0.22 * absf(cos(a)))))
			draw_polyline(p0, ink, 2.4, true)
			draw_circle(Vector2(12, 12), 3.4, ink, true, -1.0, true)
		"gear":
			for k in 8:
				var a: float = float(k) / 8.0 * TAU
				_line([Vector2(12, 12) + Vector2(cos(a), sin(a)) * 6.6, Vector2(12, 12) + Vector2(cos(a), sin(a)) * 9.4], 3.4)
			draw_arc(Vector2(12, 12), 5.4, 0.0, TAU, 28, ink, 3.2, true)
		"home":
			_line([Vector2(3.4, 12), Vector2(12, 4.2), Vector2(20.6, 12)], 2.8)
			_line([Vector2(6.2, 11.6), Vector2(6.2, 19.6), Vector2(17.8, 19.6), Vector2(17.8, 11.6)], 2.6)
			_line([Vector2(12, 19.4), Vector2(12, 15.0)], 3.4)
		"restart":
			draw_arc(Vector2(12, 12.6), 7.4, -0.9, TAU - 1.9, 30, ink, 2.8, true)
			draw_colored_polygon(PackedVector2Array([Vector2(13.2, 1.8), Vector2(20.2, 4.4), Vector2(14.6, 9.6)]), ink)
		"bag":
			# her satchel: the strap, the flap and its button
			draw_arc(Vector2(12, 9.4), 6.2, PI + 0.25, TAU - 0.25, 20, ink, 2.4, true)
			_line([Vector2(4.4, 9.8), Vector2(19.6, 9.8), Vector2(19.6, 19.6), Vector2(4.4, 19.6), Vector2(4.4, 9.8)], 2.6)
			_line([Vector2(4.8, 10.2), Vector2(12, 15.0), Vector2(19.2, 10.2)], 2.2)
			draw_circle(Vector2(12, 15.2), 2.1, ink, true, -1.0, true)
		"play":
			draw_colored_polygon(PackedVector2Array([Vector2(7.2, 4.6), Vector2(19.6, 12), Vector2(7.2, 19.4)]), ink)
			for q: Array in [[Vector2(7.2, 4.6), Vector2(19.6, 12)], [Vector2(19.6, 12), Vector2(7.2, 19.4)], [Vector2(7.2, 19.4), Vector2(7.2, 4.6)]]:
				_line(q, 2.4)
		"next":
			draw_colored_polygon(PackedVector2Array([Vector2(4.4, 7.6), Vector2(19.6, 7.6), Vector2(12, 17.8)]), ink)
			for q: Array in [[Vector2(4.4, 7.6), Vector2(19.6, 7.6)], [Vector2(19.6, 7.6), Vector2(12, 17.8)], [Vector2(12, 17.8), Vector2(4.4, 7.6)]]:
				_line(q, 2.6)
		"star":
			draw_colored_polygon(star(Vector2(12, 12.6), 10.6, 5.1), ink)
		"drop":
			_line([Vector2(12, 4), Vector2(12, 4)], 1.0)
	draw_set_transform(Vector2.ZERO)


## a star with soft points
static func star(c: Vector2, r1: float, r0: float, turn: float = -PI * 0.5) -> PackedVector2Array:
	var p: PackedVector2Array = PackedVector2Array()
	for k in 10:
		var a: float = turn + float(k) * PI / 5.0
		var r: float = r1 if k % 2 == 0 else r0
		if k % 2 == 0:
			# the point is a little round
			p.append(c + Vector2(cos(a - 0.12), sin(a - 0.12)) * r * 0.93)
			p.append(c + Vector2(cos(a), sin(a)) * r)
			p.append(c + Vector2(cos(a + 0.12), sin(a + 0.12)) * r * 0.93)
		else:
			p.append(c + Vector2(cos(a), sin(a)) * r)
	return p
