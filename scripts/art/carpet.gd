class_name Carpet
extends RefCounted
## The ground, kept. It is most of what one sees, nothing in it moves, and to paint it again for every picture was half of
## the work of the graphics card. So it is painted once, from above, on a sheet of its own (shaders/toy/ground_sheet), and
## every picture only looks it up (shaders/toy/ground_look); what does move over it (shadows, clouds, the haze) is added then.
##
## The sheet lies the way the camera looks: across the screen and towards who looks. It holds a little more than what can be
## seen at once, and it rolls: when the camera walks, only what comes into sight is painted, over what was left behind.
## Seen from much nearer, or from too far for the sheet to hold it all, the ground is painted straight away as before; and
## so it is while the sheet is being painted anew, a few strips at a time (another light, another distance).

const CELL: int = 64                ## it is painted by squares of so many of its dots
const FINER: float = 1.15           ## its dots to a tile, against those of the picture at the usual distance
const MANY: float = 1.9e6           ## (a picture with more dots than this is so sharp that as many are enough)
const NEAR: float = 1.22            ## it serves while things are seen up to so much bigger than at that distance,
const FAR: float = 0.72             ## or so much smaller
const ROOM: float = 0.82            ## and it has room for all that is seen so much smaller
const STRIPS: int = 3               ## how many strips of squares may be painted for one picture when there is no hurry

var ready: bool = false             ## is the ground being looked up?
var brush: ShaderMaterial           ## how it is painted
var lamps: Array = []               ## all those of the place (ArtStage.lamps)

var _ground: MeshInstance3D
var _look: Dictionary = {}          ## surface of the ground -> the material that looks it up
var _sheet: DrawableTexture2D = null
var _dense: Vector2 = Vector2.ZERO  ## its dots to a tile, across and towards the camera
var _cells: Vector2i = Vector2i.ZERO
var _have: Rect2i = Rect2i()        ## what of the ground lies on it now, in squares
var _at: float = 0.0                ## for what distance it was made: how many dots of the picture a tile took
var _px: float = 0.0                ## and how many it takes now
var _stay: int = 0                  ## for how many pictures the camera has been at the same distance


func _init(ground: MeshInstance3D, p_brush: ShaderMaterial, look: Dictionary) -> void:
	_ground = ground
	brush = p_brush
	_look = look


func looks() -> Array[ShaderMaterial]:
	var out: Array[ShaderMaterial] = []
	out.assign(_look.values())
	return out


## what was painted is no longer so: the light has changed, or something of the ground
func spoil() -> void:
	_have = Rect2i()
	_see_dusk()
	_use(false)


## px: how many dots of the picture a tile takes, across; size: the picture, in the same dots; at: what the camera looks at.
## at_once: nobody is looking yet, so there is no reason to go slowly
func roll(px: float, size: Vector2, at: Vector3, at_once: bool) -> void:
	_stay = _stay + 1 if absf(px / maxf(1.0, _px) - 1.0) < 0.003 else 0
	_px = px
	var near: float = px / _at if _sheet != null else 0.0
	if near > NEAR or near < FAR:
		if not at_once and _stay < 12:
			_use(false)
			return
		_lay(px, size)
	var need: Rect2i = _seen(px, size, at)
	if need.size.x > _cells.x or need.size.y > _cells.y:
		_use(false)
		return
	if not _have.encloses(need) and not _paint(need, 9999 if at_once or ready else STRIPS):
		return
	_use(true)


func _use(on: bool) -> void:
	if on == ready:
		return
	ready = on
	for k: int in _look:
		_ground.set_surface_override_material(k, _look[k] if on else null)


## a sheet for this distance
func _lay(px: float, size: Vector2) -> void:
	_at = px
	_dense = Vector2(px, px * 0.625) * (FINER if size.x * size.y < MANY else 1.0)
	var all: Vector4 = _span(px * ROOM, size, Vector3.ZERO)
	var c: Vector2i = Vector2i(ceili(all.z * _dense.x / CELL) + 1, ceili(all.w * _dense.y / CELL) + 1)
	c = c.min(Vector2i.ONE * (4096 / CELL))
	if _sheet == null or c != _cells:
		_cells = c
		_sheet = DrawableTexture2D.new()
		_sheet.setup(c.x * CELL, c.y * CELL, DrawableTexture2D.DRAWABLE_FORMAT_RGBA8, Color(0.0, 0.0, 0.0, 1.0), false)
	_have = Rect2i()
	var fine: float = 256.0 / _dense.y
	brush.set_shader_parameter("v_g", Vector4(log(fine) / log(2.0), fine * 0.0172633, 0.0, fine))
	for k: int in _look:
		var m: ShaderMaterial = _look[k]
		m.set_shader_parameter("sheet", _sheet)
		m.set_shader_parameter("roll", _dense / Vector2(_cells * CELL))
		m.set_shader_parameter("fine", fine)
	_see_dusk()


## what the camera sees of the ground, in tiles: from where, and how much, across and towards the camera (below: of something flat
## that lies so much lower)
static func _span(px: float, size: Vector2, at: Vector3, below: float = 0.0) -> Vector4:
	var sees: Vector2 = size * 0.5 / px
	var far: float = 5.6 * maxf(sees.x, sees.y)
	var t: Vector2 = sees / far
	var eye: Vector2 = Vector2(0.0, ArtStage.EYE.x * ArtStage.SQRT2) * far
	var up: float = ArtStage.EYE.y * far + below
	var top: float = up / (ArtStage.EYE.y - t.y * ArtStage.EYE.x * ArtStage.SQRT2)
	var low: float = up / (ArtStage.EYE.y + t.y * ArtStage.EYE.x * ArtStage.SQRT2)
	var b0: float = eye.y - top * (ArtStage.EYE.x * ArtStage.SQRT2 + t.y * ArtStage.EYE.y)
	var b1: float = eye.y - low * (ArtStage.EYE.x * ArtStage.SQRT2 - t.y * ArtStage.EYE.y)
	var half: float = top * t.x
	return Vector4((at.x - at.z) / ArtStage.SQRT2 - half, (at.x + at.z) / ArtStage.SQRT2 + b0, 2.0 * half, b1 - b0)


func _seen(px: float, size: Vector2, at: Vector3) -> Rect2i:
	var s: Vector4 = _span(px, size, at)
	var a: Vector2i = Vector2i((Vector2(s.x, s.y) * _dense / CELL - Vector2(0.05, 0.05)).floor())
	return Rect2i(a, Vector2i(((Vector2(s.x + s.z, s.y + s.w) * _dense) / CELL + Vector2(0.05, 0.05)).floor()) - a + Vector2i.ONE)


## paints what is missing of `need`, no more than so many strips of it; true when nothing is missing any more
func _paint(need: Rect2i, most: int) -> bool:
	var had: Rect2i = _have
	if not had.intersects(need) or had.size.x < 1:
		had = Rect2i(need.position, Vector2i(need.size.x, 0))
	# what was there and still has room stays: she may turn back
	var x: Vector2i = _along(had.position.x, had.end.x, need.position.x, need.end.x, _cells.x)
	var y: Vector2i = _along(had.position.y, had.end.y, need.position.y, need.end.y, _cells.y)
	var y0: int = maxi(y.x, had.position.y)
	var y1: int = mini(y.y, had.end.y)
	var kept: Rect2i = Rect2i(maxi(x.x, had.position.x), y0, 0, y1 - y0)
	kept.size.x = mini(x.y, had.end.x) - kept.position.x
	if kept.size.y > 0:                            # first what is new to the sides of it
		if x.x < kept.position.x:
			_stroke(Rect2i(x.x, kept.position.y, kept.position.x - x.x, kept.size.y))
			most -= kept.position.x - x.x
		if x.y > kept.end.x:
			_stroke(Rect2i(kept.end.x, kept.position.y, x.y - kept.end.x, kept.size.y))
			most -= x.y - kept.end.x
	while y0 > y.x and most > 0:                   # and then above it and below, a strip at a time
		var n: int = mini(most, y0 - y.x)
		y0 -= n
		most -= n
		_stroke(Rect2i(x.x, y0, x.y - x.x, n))
	while y1 < y.y and most > 0:
		var n: int = mini(most, y.y - y1)
		_stroke(Rect2i(x.x, y1, x.y - x.x, n))
		y1 += n
		most -= n
	_have = Rect2i(x.x, y0, x.y - x.x, y1 - y0)
	return _have.encloses(need)


## the longest stretch that has all that is needed and as much as fits of what was there
static func _along(had0: int, had1: int, need0: int, need1: int, room: int) -> Vector2i:
	var a: int = mini(had0, need0)
	var b: int = maxi(had1, need1)
	if b - a > room:
		if need1 > had1:
			a = b - room
		else:
			b = a + room
	return Vector2i(mini(a, need0), maxi(b, need1))


## some squares of the ground, with the lamps that reach them (no more than eight at a time), wherever they fall on the
## sheet: past its end they begin again on the other side
func _stroke(r: Rect2i) -> void:
	if Easel.lamps:
		var on: Array = _reached(r)
		if on.size() > ArtStage.MAX_LAMPS and maxi(r.size.x, r.size.y) > 1:
			var half: Vector2i = Vector2i(r.size.x / 2, r.size.y) if r.size.x >= r.size.y else Vector2i(r.size.x, r.size.y / 2)
			var rest: Vector2i = Vector2i(half.x, 0) if r.size.x >= r.size.y else Vector2i(0, half.y)
			_stroke(Rect2i(r.position, half))
			_stroke(Rect2i(r.position + rest, r.size - rest))
			return
		if on.size() > ArtStage.MAX_LAMPS:         # so many of them: the ones that tell the most here
			var mid: Vector2 = (Vector2(r.position) + Vector2(r.size) * 0.5) * CELL / _dense
			var says: Callable = func(q: Array) -> float:
				var far: float = Vector3((q[0] - q[1]) / ArtStage.SQRT2 - mid.x, (q[0] + q[1]) / ArtStage.SQRT2 - mid.y, q[2]).length()
				var k: float = 1.0 - smoothstep(0.0, float(q[3]), far)
				return k * k * maxf(q[4], maxf(q[5], q[6]))
			on.sort_custom(func(p: Array, q: Array) -> bool: return says.call(p) > says.call(q))
		var look: Dictionary = ArtStage.lamp_look(on)
		for k: String in look:
			brush.set_shader_parameter(k, look[k])
	var j: int = r.position.y
	while j < r.end.y:
		var v: int = posmod(j, _cells.y)
		var h: int = mini(r.end.y - j, _cells.y - v)
		var i: int = r.position.x
		while i < r.end.x:
			var u: int = posmod(i, _cells.x)
			var w: int = mini(r.end.x - i, _cells.x - u)
			var from: Vector2 = Vector2(i, j) * CELL / _dense
			var much: Vector2 = Vector2(w, h) * CELL / _dense
			_sheet.blit_rect(Rect2i(u * CELL, v * CELL, w * CELL, h * CELL), ArtStage.white(), Color(from.x, from.y, much.x, much.y), 0, brush)
			i += w
		j += h


func _reached(r: Rect2i) -> Array:
	var box: Rect2 = Rect2(Vector2(r.position) * CELL / _dense, Vector2(r.size) * CELL / _dense)
	return lamps.filter(func(q: Array) -> bool:
		var c: Vector2 = Vector2(q[0] - q[1], q[0] + q[1]) / ArtStage.SQRT2
		return c.distance_to(c.clamp(box.position, box.end)) < float(q[3]))


## How much a colour loses where less sun gets, straight on what the eye sees, so that no dot has to go back to light and
## come again: three grounds, from dark to pale, each a little and wholly in the shade, and what goes through all of them.
func _see_dusk() -> void:
	if not Easel.look.has("k_day"):
		return
	var by: Array[Array] = []
	for t: float in [0.3, 1.0]:
		var sun: Array[Vector3] = []
		var lost: Array[Vector3] = []
		for a: float in [0.1, 0.35, 0.9]:
			var y: Vector3 = _film(_light(a, 1.0))
			sun.append(y)
			lost.append((Vector3.ONE - _film(_light(a, 1.0 - t)) / y) / t)
		var k: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
		for c in 3:
			var x: Vector3 = Vector3(sun[0][c], sun[1][c], sun[2][c])
			var q: Vector3 = Basis(Vector3.ONE, x, x * x).inverse() * Vector3(lost[0][c], lost[1][c], lost[2][c])
			for n in 3:
				k[n][c] = q[n]
		by.append(k)
	var dim: Array[Vector3] = []
	for n in 3:
		dim.append(by[0][n] - (by[1][n] - by[0][n]) * (0.3 / 0.7))
	for n in 3:
		dim.append((by[1][n] - by[0][n]) / 0.7)
	var shade: Vector3 = _flat(0.0)
	var above: Vector4 = Easel.look["k_ceil"]
	for k: int in _look:
		var m: ShaderMaterial = _look[k]
		m.set_shader_parameter("dim", dim)
		var g: Variant = m.get_shader_parameter("shine")            # (the sides find on the sheet what lies over their lip)
		var f: float = float(g) if g != null else 0.2
		m.set_shader_parameter("top", [shade, _flat(1.0) - shade, Vector3(above.x, above.y, above.z) * ((0.0291 + 0.0189 * f) * (0.25 + 0.75 * f) + above.w * 0.0527)])
		if m.has_meta("glow"):                 # the line of light around a tile, at its brightest: most of it neon, and shining by itself (K6 in ground)
			var c: Vector3 = (m.get_meta("glow")[0] as Vector3).lerp(m.get_meta("glow")[1], 0.75)
			m.set_shader_parameter("glow", _film(c * _light(1.0, 1.0).lerp(Vector3.ONE * 1.67 * (Easel.look["k_all"] as Vector4).w, 0.65)))


## film() and lit() of shaders/toy/light, for a ground of grey
static func _film(c: Vector3) -> Vector3:
	c = rich(c)
	return Vector3(eye(c.x), eye(c.y), eye(c.z))


static func rich(c: Vector3) -> Vector3:
	return c * 1.08 - Vector3.ONE * c.dot(Vector3(0.02, 0.048, 0.012))


## of each colour, once its neighbours have had their say (rich)
static func eye(r: float) -> float:
	var x: float = maxf(r, 0.0)
	return sqrt(x * (x + 0.01376) / (x * (0.967 * x + 0.23557) + 0.04177)) if Easel.raw else sqrt(x * (x + 0.0076) / (x * (1.02539 * x + 0.23685) + 0.04865)) + 0.0271


## and back
static func light_of(y: float) -> float:
	var z: float = y * y if Easel.raw else (y - 0.0271) * (y - 0.0271)
	var a: float = 1.0 - (0.967 if Easel.raw else 1.02539) * z
	var b: float = 0.01376 - 0.23557 * z if Easel.raw else 0.0076 - 0.23685 * z
	return (sqrt(b * b + 4.0 * a * (0.04177 if Easel.raw else 0.04865) * z) - b) / (2.0 * a)


## the light of something white that lies flat (but what depends on its tone is that of a middle one)
static func _flat(sun: float) -> Vector3:
	var L: Dictionary = Easel.look
	var z: float = (L["k_sun"] as Vector3).z
	var x: float = smoothstep(0.0, 1.0, z * 0.884956 + 0.159292)
	var d: float = x + x * smoothstep(0.0, 1.0, z * 4.166667 + 0.5) * (sun - 1.0)
	var all: Vector4 = (L["k_all"] as Vector4) + (L["k_up"] as Vector4) + (L["k_side"] as Vector4) * 0.18697 + (L["k_day"] as Vector4) * (d + 0.6 * smoothstep(0.0, 1.0, z * 1.25 + 0.875) * (1.0 - d) * 0.16)
	return Vector3(all.x, all.y, all.z)


static func _light(a: float, sun: float) -> Vector3:
	var L: Dictionary = Easel.look
	var z: float = (L["k_sun"] as Vector3).z
	var x: float = smoothstep(0.0, 1.0, z * 0.884956 + 0.159292)
	var d: float = x + x * smoothstep(0.0, 1.0, z * 4.166667 + 0.5) * (sun - 1.0)
	var e: float = 1.0 - d
	var m: float = 0.2925 * e
	var out: Vector3 = Vector3.ZERO
	for c in 3:
		var day: float = (L["k_day"] as Vector4)[c]
		var all: float = (L["k_all"] as Vector4)[c] + (L["k_up"] as Vector4)[c] + (L["k_side"] as Vector4)[c] * 0.18697
		out[c] = a * ((all + day * d) * (1.0 - m + m * a) + day * a * (smoothstep(0.0, 1.0, z * 1.25 + 0.875) * e * 0.16))
	return out
