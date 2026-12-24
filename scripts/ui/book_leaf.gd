class_name BookLeaf
extends Control
## One leaf of the picture book, from lying on the right (t = 0) to lying on the left (t = 1). Its spine is at x = 0.
## While it turns it bends: the free edge goes ahead and the rest comes after it. Its two sides are ordinary pages, `front`
## (from 0 to the right) and `back` (from 0 to the left): they are painted where they would lie flat, in the back buffer, and
## the bent leaf is cut out of that picture. A side that is null is blank paper.

const STRIPS: int = 20
const LEAF: Shader = preload("res://shaders/ui/leaf.gdshader")

var page: Vector2 = Vector2(320, 440)
var front: Control = null
var back: Control = null
var hard: bool = false                   ## a cover does not bend
var t: float = 0.0:
	set(v):
		t = clampf(v, 0.0, 1.0)
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = LEAF
	material = m


func dress(p_page: Vector2, p_front: Control, p_back: Control, p_hard: bool = false, blank: Color = Color("#fff9ed")) -> void:
	page = p_page
	front = p_front
	back = p_back
	hard = p_hard
	(material as ShaderMaterial).set_shader_parameter("blank", blank)
	for c: Control in [front, back]:
		if c != null:
			if c.get_parent() != null:
				c.reparent(self, false)
			else:
				add_child(c)
			c.position = Vector2.ZERO if c == front else Vector2(-page.x, 0.0)
	RenderingServer.canvas_item_set_canvas_group_mode(get_canvas_item(), RenderingServer.CANVAS_GROUP_MODE_TRANSPARENT, 0.0, false, 0.0, false)
	queue_redraw()


static func _soft(x: float) -> float:
	var u: float = clampf(x, 0.0, 1.0)
	return u * u * (3.0 - 2.0 * u)


## where the leaf passes, seen from above: x (perspective included), how high it is, the angle there, and how much bigger
## things look at that height
func _curve() -> Array:
	var a: float = PI * (_soft(t) if hard else _soft((t - 0.16) / 0.84))
	var b: float = PI * (_soft(t) if hard else _soft(t / 0.84))
	var far: float = page.x * 3.4
	var out: Array = []
	var x: float = 0.0
	var z: float = 0.0
	for i in STRIPS + 1:
		var u: float = float(i) / float(STRIPS)
		var g: float = lerpf(a, b, u)
		if i > 0:
			var mid: float = lerpf(a, b, u - 0.5 / float(STRIPS))
			x += cos(mid) * page.x / float(STRIPS)
			z += sin(mid) * page.x / float(STRIPS)
		var p: float = far / (far - z)
		out.append([x * p, z, g, p])
	return out


## how far the free edge is, for whoever drags it
func edge() -> float:
	return (_curve()[STRIPS] as Array)[0]


## the shade it throws on the pages below, drawn by whoever is under it
func shade_on(c: Control, at: Vector2) -> void:
	if t <= 0.0 or t >= 1.0:
		return
	var L: Array = _curve()
	var e: float = (L[STRIPS] as Array)[0]
	var h: float = sin(t * PI)
	var wide: float = page.x * (0.10 + 0.34 * h)
	var dark: Color = Color(0.20, 0.10, 0.14, 0.26 * h)
	var none: Color = Color(dark, 0.0)
	var x0: float = at.x
	var x1: float = clampf(e + wide * 0.4, -page.x, page.x) + at.x
	var x2: float = clampf(e + wide * (1.0 if e > -page.x * 0.6 else 0.0), -page.x, page.x) + at.x
	if e > 0.0:
		c.draw_polygon(PackedVector2Array([Vector2(x0, at.y), Vector2(x1, at.y), Vector2(x1, at.y + page.y), Vector2(x0, at.y + page.y)]), PackedColorArray([dark, dark, dark, dark]))
		c.draw_polygon(PackedVector2Array([Vector2(x1, at.y), Vector2(x2, at.y), Vector2(x2, at.y + page.y), Vector2(x1, at.y + page.y)]), PackedColorArray([dark, none, none, dark]))
	else:
		var r: float = at.x + page.x * (0.42 * h)
		c.draw_polygon(PackedVector2Array([Vector2(x0, at.y), Vector2(r, at.y), Vector2(r, at.y + page.y), Vector2(x0, at.y + page.y)]), PackedColorArray([dark, none, none, dark]))
		var l: float = maxf(-page.x, e - wide * 0.7) + at.x
		c.draw_polygon(PackedVector2Array([Vector2(l, at.y), Vector2(e + at.x, at.y), Vector2(e + at.x, at.y + page.y), Vector2(l, at.y + page.y)]), PackedColorArray([none, dark, dark, none]))


func _draw() -> void:
	# this one is not seen: it says how much of the back buffer belongs to the leaf
	draw_rect(Rect2(-page.x * 1.5, -page.y * 0.25, page.x * 3.0, page.y * 1.5), Color(1.0, 1.0, 1.0, 0.0))
	var all: Vector2 = get_viewport_rect().size
	var to_canvas: Transform2D = get_global_transform_with_canvas()
	var L: Array = _curve()
	var cy: float = page.y * 0.5
	for i in STRIPS:
		var a: Array = L[i]
		var b: Array = L[i + 1]
		var face: bool = b[0] >= a[0]
		var q: PackedVector2Array = PackedVector2Array([
			Vector2(a[0], cy - cy * a[3]), Vector2(b[0], cy - cy * b[3]), Vector2(b[0], cy + cy * b[3]), Vector2(a[0], cy + cy * a[3])])
		if absf(b[0] - a[0]) < 0.02:
			continue
		var uv: PackedVector2Array = PackedVector2Array()
		var side: Control = front if face else back
		var s0: float = page.x * float(i) / float(STRIPS) * (1.0 if face else -1.0)
		var s1: float = page.x * float(i + 1) / float(STRIPS) * (1.0 if face else -1.0)
		for w: Vector2 in [Vector2(s0, 0.0), Vector2(s1, 0.0), Vector2(s1, page.y), Vector2(s0, page.y)]:
			uv.append(to_canvas * w / all if side != null else Vector2(-1.0, 0.0))
		draw_polygon(q, PackedColorArray([_lit(a[2], face), _lit(b[2], face), _lit(b[2], face), _lit(a[2], face)]), uv)


## paper turned towards the light, or away from it
func _lit(angle: float, face: bool) -> Color:
	var up: float = cos(angle) if face else -cos(angle)
	var k: float = lerpf(0.74, 1.0, clampf(up * 0.9 + 0.1, 0.0, 1.0)) + (0.05 if face else -0.02) * sin(angle)
	if t <= 0.0 or t >= 1.0:
		k = 1.0
	return Color(k, k * 0.992, k * 0.975, 1.0)
