class_name LoadingSign
extends Control
## Something is getting ready: a kitten goes round and round, and all one sees of her is the marks of her paws.

const PAWS: int = 9
const ROUND: float = 1.5             ## seconds for a whole round

var ink: Color = Color.WHITE
var _t: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	if is_visible_in_tree():
		_t += minf(delta, 0.05)      # after a long picture she goes on from where she was
		queue_redraw()


func _draw() -> void:
	var far: float = minf(size.x, size.y) * 0.5
	var c: Vector2 = size * 0.5
	for k in PAWS:
		var old: float = fposmod(_t / ROUND - float(k) / float(PAWS), 1.0)       # 0: she has just stepped there
		var a: float = TAU * float(k) / float(PAWS)
		var side: float = 0.80 if k % 2 == 0 else 0.62                          # left, right
		_paw(c + Vector2(sin(a), -cos(a)) * far * side, a + PI * 0.5, far * 0.17 * (1.0 + 0.14 * maxf(0.0, 1.0 - old * 8.0)), Color(ink, ink.a * lerpf(1.0, 0.2, minf(1.0, old * 1.2))))


## where: the middle of it; way: where it points (0: up); r: how big its cushion is
func _paw(where: Vector2, way: float, r: float, col: Color) -> void:
	draw_set_transform(where, way, Vector2.ONE)
	draw_circle(Vector2(0.0, r * 0.45), r * 0.82, col, true, -1.0, true)
	for q: Vector2 in [Vector2(-1.02, -0.32), Vector2(-0.38, -0.98), Vector2(0.38, -0.98), Vector2(1.02, -0.32)]:
		draw_circle(q * r, r * 0.36, col, true, -1.0, true)
	draw_set_transform(Vector2.ZERO)
