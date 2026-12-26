extends SceneTree
## Draws art/tex/leaf.res and art/tex/fall.res: the creases of a ball of leaves (green ones, and those of autumn) for each way out
## of its middle, as shaders/toy/block_leaf looks them up instead of putting them together for every dot from three sides.
## Only needed again if leaf() in shaders/toy/pattern changes:
##   godot --headless --path . --script tools/folhas.gd
## Red, green, blue: how the leaf slopes there along the three axes of the ball (from -1.6 to 1.6); alpha: how high it is. The six
## sides of the cube, one under the other (Easel.leaves)

const STEEP: float = 1.6

var _cel: PackedByteArray
var _wide: int
var _high: int


func _initialize() -> void:
	var im: Image = (load("res://art/tex/cel.res") as Texture2D).get_image()
	im.clear_mipmaps()
	im.convert(Image.FORMAT_RGBA8)
	_cel = im.get_data()
	_wide = im.get_width()
	_high = im.get_height()
	_draw("leaf", 0.24, 128)
	_draw("fall", 0.47, 192)
	quit()


func _draw(n: String, size: float, dots: int) -> void:
	var b: PackedByteArray = PackedByteArray()
	b.resize(dots * dots * 24)
	for side in 6:
		for j in dots:
			var t: float = (j + 0.5) / dots * 2.0 - 1.0
			for i in dots:
				var s: float = (i + 0.5) / dots * 2.0 - 1.0
				var d: Vector3 = ([Vector3(1.0, -t, -s), Vector3(-1.0, -t, s), Vector3(s, 1.0, t), Vector3(s, -1.0, -t), Vector3(s, -t, 1.0), Vector3(-s, -t, -1.0)][side] as Vector3).normalized()
				var h: Vector4 = _leaf(d * size, d)
				var o: int = ((side * dots + j) * dots + i) * 4
				for c in 3:
					b[o + c] = clampi(roundi((h[c] / STEEP * 0.5 + 0.5) * 255.0), 0, 255)
				b[o + 3] = clampi(roundi(h.w * 255.0), 0, 255)
	var strip: Image = Image.create_from_data(dots, dots * 6, false, Image.FORMAT_RGBA8, b)
	print(n, ".res: ", error_string(ResourceSaver.save(strip, "res://art/tex/%s.res" % n, ResourceSaver.FLAG_COMPRESS)))


## leaf() of shaders/toy/pattern.gdshaderinc
func _leaf(q: Vector3, n: Vector3) -> Vector4:
	var w: Vector3 = Vector3(pow(n.x, 4.0), pow(n.y, 4.0), pow(n.z, 4.0))
	w /= w.x + w.y + w.z
	var a: Vector3 = _look(q.x + 0.1, q.y + 0.1)
	var b: Vector3 = _look(q.y + 0.3, q.z + 0.3)
	var c: Vector3 = _look(q.x + 0.7, q.z + 0.7)
	var t: float = clampf((a.x * w.z + b.x * w.x + c.x * w.y) * 2.381, 0.0, 1.0)
	a = (a - Vector3.ONE * 0.5) * w.z
	b = (b - Vector3.ONE * 0.5) * w.x
	c = (c - Vector3.ONE * 0.5) * w.y
	var g: Vector3 = Vector3(a.y + c.y, a.z + b.y, b.z + c.z) * (6.0 * t * (1.0 - t) * 2.381)
	return Vector4(g.x, g.y, g.z, t * t * (3.0 - 2.0 * t))


## between the dots of the picture, over and over
func _look(u: float, v: float) -> Vector3:
	var x: float = u * _wide - 0.5
	var y: float = v * _high - 0.5
	var i: int = floori(x)
	var j: int = floori(y)
	var f: float = x - i
	var g: float = y - j
	return (_dot(i, j) * (1.0 - f) + _dot(i + 1, j) * f) * (1.0 - g) + (_dot(i, j + 1) * (1.0 - f) + _dot(i + 1, j + 1) * f) * g


func _dot(i: int, j: int) -> Vector3:
	var o: int = (posmod(j, _high) * _wide + posmod(i, _wide)) * 4
	return Vector3(_cel[o], _cel[o + 1], _cel[o + 2]) / 255.0
