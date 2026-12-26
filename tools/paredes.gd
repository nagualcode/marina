extends SceneTree
## Draws art/tex/wall.res: blocks of stone, slates and zinc, as shaders/toy/block_stone looks them up instead of working them out
## for every dot. Only needed again if one of these patterns changes:
##   godot --headless --path . --script tools/paredes.gd
## Red: blocks of stone, 8 across and 16 down, with their grain; green: slates, 16 by 16; blue: the seams of zinc, 16 across;
## alpha: the grain of the stone alone. Each keeps how much a wall gets darker or lighter there, as the eye takes it after the
## film (T: y + y * T * (1 - 0.92 y) is what film() makes of so many times the light).

const N: int = 512
const LOW: float = -0.875          ## T goes from here
const WIDE: float = 1.125          ## so far


static func hsh(a: float, b: float, c: float) -> float:
	return fposmod(sin(a * 12.71 + b * 78.23 + c * 37.72) * 437.585, 1.0)


static func edge(d: float, w: float) -> float:
	return smoothstep(-w, w, d)


## what the eye sees of f times the light, for stone, slates, zinc (k: how it bends)
static func seen(f: float, k: Vector3) -> float:
	var t: float = f - 1.0
	return ((k.x * t + k.y) * t + k.z) * t


func _initialize() -> void:
	var det: Image = (load("res://art/tex/det.res") as Texture2D).get_image()
	det.clear_mipmaps()
	var dots: PackedByteArray = PackedByteArray()
	dots.resize(N * N * 4)
	for j in N:
		var v: float = (j + 0.5) / N
		for i in N:
			var u: float = (i + 0.5) / N
			var grain: float = _look(det, u, v * 2.0)
			# blocks
			var r: float = v * 16.0
			var row: float = floorf(r)
			var s: float = u * 8.0 + 0.5 * fposmod(row, 2.0)
			var joint: float = maxf(edge(absf(r - row - 0.5) - 0.455, 0.02), edge(absf(s - floorf(s) - 0.5) - 0.475, 0.012))
			var plain: float = 0.9 + 0.2 * grain
			var stone: float = plain * (0.93 + 0.14 * hsh(row, fposmod(floorf(s), 8.0), 2.0)) * (1.0 - 0.2 * joint)
			# slates
			s = u * 16.0 + 0.5 * fposmod(row, 2.0)
			var slate: float = (0.86 + 0.26 * hsh(row, fposmod(floorf(s), 16.0), 1.0)) * (1.0 - 0.34 * edge(0.13 - (r - row), 0.06)) * (1.0 - 0.2 * edge(0.06 - absf(s - floorf(s) - 0.5), 0.04))
			# zinc
			s = u * 16.0
			var d: float = absf(s - floorf(s) - 0.5)
			var zinc: float = 1.0 + 0.24 * edge(0.05 - d, 0.02) - 0.2 * edge(0.1 - absf(d - 0.1), 0.02) * (1.0 if d > 0.05 else 0.0)
			var o: int = (j * N + i) * 4
			var q: Array[float] = [seen(stone, Vector3(0.6358, -0.6884, 0.9183)), seen(slate, Vector3(0.627, -0.5226, 0.9859)), seen(zinc, Vector3(0.4351, -0.6631, 0.9469)), seen(plain, Vector3(0.6358, -0.6884, 0.9183))]
			for c in 4:
				dots[o + c] = clampi(roundi((q[c] - LOW) / WIDE * 255.0), 0, 255)
	var im: Image = Image.create_from_data(N, N, false, Image.FORMAT_RGBA8, dots)
	im.generate_mipmaps()
	print("wall.res: ", error_string(ResourceSaver.save(ImageTexture.create_from_image(im), "res://art/tex/wall.res", ResourceSaver.FLAG_COMPRESS)))
	quit()


## the grain, between its dots, over and over
static func _look(im: Image, u: float, v: float) -> float:
	var x: float = u * im.get_width() - 0.5
	var y: float = v * im.get_height() - 0.5
	var a: int = floori(x)
	var b: int = floori(y)
	var w: int = im.get_width()
	var h: int = im.get_height()
	var p: Callable = func(i: int, j: int) -> float: return im.get_pixel(posmod(i, w), posmod(j, h)).r
	return lerpf(lerpf(p.call(a, b), p.call(a + 1, b), x - a), lerpf(p.call(a, b + 1), p.call(a + 1, b + 1), x - a), y - b)
