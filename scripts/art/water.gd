class_name Water
extends RefCounted
## The sea and the rivers of a place. How they look in its sun is painted on a picture when the light changes (pool), and what
## moves all over them on another for each picture of the game (ripple); here is what the shaders have to know to put the two
## together (shaders/toy/water), and it changes only with the light.

var sea: Array[ShaderMaterial] = []            ## what paints each of them on the screen
var river: Array[ShaderMaterial] = []
var sea_colors: PackedVector3Array             ## near the shore, farther, far away
var river_colors: PackedVector3Array           ## at the bank, in the middle
var frame: Vector4                             ## where the fields of the ground are
var fields: Vector2i                           ## how many dots they have
var land: Texture2D
var wide: Texture2D


## the picture that knows how it looks, and which part of it is whose
func fill(pool: Texture2D) -> void:
	for m in sea:
		m.set_shader_parameter("pool", pool)
		m.set_shader_parameter("part", Vector2(1.0, 0.0) if river.is_empty() else Vector2(0.5, 0.0))
	for m in river:
		m.set_shader_parameter("pool", pool)
		m.set_shader_parameter("part", Vector2(1.0, 0.0) if sea.is_empty() else Vector2(0.5, 0.5))


## what the brush of that picture has to know; and how big it is
func dip(brush: ShaderMaterial, above: Texture2D, frame_above: Vector4) -> Vector2i:
	brush.set_shader_parameter("f0", land)
	brush.set_shader_parameter("f2", wide)
	brush.set_shader_parameter("above", above)
	brush.set_shader_parameter("frame", frame)
	brush.set_shader_parameter("frame_above", frame_above)
	brush.set_shader_parameter("parts", Vector2(0.0 if sea.is_empty() else 1.0, 0.0 if river.is_empty() else 1.0))
	brush.set_shader_parameter("sea", sea_colors)
	brush.set_shader_parameter("river", river_colors)
	var dots: Vector2 = Vector2(fields.x * (1 if sea.is_empty() or river.is_empty() else 2), fields.y)
	return Vector2i((dots * minf(1.6, sqrt(1.0e6 / (dots.x * dots.y)))).round())         # (fine enough for the shadow of a reed)


## the light changed: how a tone changes with a line of the net of light, in the shade, in the haze
func see() -> void:
	var L: Dictionary = Easel.look
	if not L.has("k_day"):
		return
	var day: Vector3 = _v(L["k_day"])
	var from_all: Vector3 = _v(L["k_all"])
	var up: Vector3 = _v(L["k_up"])
	var sky: Vector3 = from_all + up
	var in_shade: Vector3 = (from_all + up * 0.6) * 0.75 + day * 0.32
	var in_sun: Vector3 = in_shade + day * 0.36
	var much: float = maxf((L["k_haze"] as Vector4).w, 0.001)
	var haze: Vector3 = Carpet.rich(_v(L["k_haze"]))
	var froth: Vector3 = Carpet._film(sky * 0.96 + day * 0.96)
	var seen: Callable = func(c: Vector3) -> Vector3: return Carpet._film(c * in_sun + sky * 0.026)
	for salt: bool in [true, false]:
		var line: Vector3 = Carpet.rich(in_sun * (Vector3(0.136, 0.17, 0.17) if salt else Vector3.ONE * 0.17))
		var crest: PackedVector3Array = curve(func(r: float, _y: float, c: int) -> float: return Carpet.eye(r + line[c]) - _y)
		var fade: PackedVector3Array = curve(func(r: float, y: float, c: int) -> float: return 1.0 - Carpet.eye(r * in_shade[c] / maxf(in_sun[c], 0.001)) / y)
		var mist: PackedVector3Array = curve(func(r: float, y: float, c: int) -> float: return (Carpet.eye(lerpf(r, haze[c], much)) - y) / much)
		var other: PackedVector3Array = PackedVector3Array([seen.call(Vector3(0.62, 0.80, 0.72)), seen.call(Vector3(0.74, 0.70, 0.47))])
		if not salt and river_colors.size() > 0:
			other = PackedVector3Array([seen.call(river_colors[0].lerp(Vector3.ONE, 0.25)), seen.call(river_colors[0].lerp(Vector3.ONE, 0.8))])
		for m: ShaderMaterial in sea if salt else river:
			m.set_shader_parameter("crest", crest)
			m.set_shader_parameter("fade", fade)
			m.set_shader_parameter("mist", mist)
			m.set_shader_parameter("froth", froth)
			m.set_shader_parameter("other", other)


## The curve through three tones (what the eye sees of them, and the light r it takes): c0 + y * (c1 + y * c2)
static func curve(what: Callable) -> PackedVector3Array:
	const TONES: Array[float] = [0.12, 0.45, 0.82]
	var k: PackedVector3Array = PackedVector3Array([Vector3.ZERO, Vector3.ZERO, Vector3.ZERO])
	for c in 3:
		var v: Array[float] = []
		for y in TONES:
			v.append(what.call(Carpet.light_of(y), y, c))
		var b: float = (v[1] - v[0]) / (TONES[1] - TONES[0])
		var a: float = ((v[2] - v[0]) / (TONES[2] - TONES[0]) - b) / (TONES[2] - TONES[1])
		b -= a * (TONES[0] + TONES[1])
		k[2][c] = a
		k[1][c] = b
		k[0][c] = v[0] - TONES[0] * (b + TONES[0] * a)
	return k


static func _v(q: Vector4) -> Vector3:
	return Vector3(q.x, q.y, q.z)
