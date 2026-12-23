class_name FxManager
extends Node3D
## Little effects, solid ones like toys: stars, puffs of dust, leaves, splinters, drops, hearts, notes, a breath of
## wind; and soft ones: the ring under a finger, footprints, ripples, a glint on what can be used.

const MOST: int = 72                    ## of each kind at the same time
const LIFT: float = 0.6228              ## what a unit of the web version's height is worth here
const SOLID: Dictionary = {"star": "fx_estrela", "puff": "fx_bola", "chip": "fx_lasca", "leaf": "fx_folha", "drop": "fx_gota", "heart": "fx_coracao", "note": "fx_nota", "wind": "fx_brisa"}

var ground: Callable = Callable()       ## how high the ground is there

var _live: Dictionary = {}
var _mm: Dictionary = {}
var _soft: MultiMesh
var _soft_live: Array[Dictionary] = []
var _beacon_on: bool = false
var _beacon_a: float = 0.0
var _beacon_t: float = 0.0
var _beacon_at: Vector3 = Vector3.ZERO
var _beacon_to: Vector3 = Vector3.ZERO
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	for k: String in SOLID:
		var toy: MeshInstance3D = ToyModels.toy(SOLID[k])
		if toy == null:
			continue
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = toy.mesh
		mm.instance_count = MOST
		mm.visible_instance_count = 0
		var n: MultiMeshInstance3D = MultiMeshInstance3D.new()
		n.name = k.capitalize()
		n.multimesh = mm
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.layers = 1 | (0 if k == "wind" or k == "puff" else ArtStage.MOVES)
		n.custom_aabb = AABB(Vector3(-40, -5, -40), Vector3(120, 40, 120))
		add_child(n)
		_mm[k] = mm
		_live[k] = [] as Array[Dictionary]
		toy.free()
	var q: QuadMesh = QuadMesh.new()
	q.size = Vector2(2, 2)
	var sm: ShaderMaterial = ShaderMaterial.new()
	sm.shader = preload("res://shaders/toy/spark.gdshader")
	sm.render_priority = 2
	q.material = sm
	_soft = MultiMesh.new()
	_soft.transform_format = MultiMesh.TRANSFORM_3D
	_soft.use_colors = true
	_soft.use_custom_data = true
	_soft.mesh = q
	_soft.instance_count = MOST
	_soft.visible_instance_count = 0
	var s: MultiMeshInstance3D = MultiMeshInstance3D.new()
	s.name = "Soft"
	s.multimesh = _soft
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.layers = 1
	s.custom_aabb = AABB(Vector3(-40, -5, -40), Vector3(120, 40, 120))
	add_child(s)


func clear_all() -> void:
	for k: String in _live:
		(_live[k] as Array).clear()
		(_mm[k] as MultiMesh).visible_instance_count = 0
	_soft_live.clear()
	_beacon_on = false
	_beacon_a = 0.0
	if _soft != null:
		_soft.visible_instance_count = 0


func _r(a: float = 0.0, b: float = 1.0) -> float:
	return _rng.randf_range(a, b)


func _some(n: int) -> int:
	return maxi(1, roundi(float(n) * clampf(PaceManager.get_particle_scale() + 0.25, 0.4, 1.0)))


func _add(kind: String, f: Dictionary) -> void:
	if not _live.has(kind) or (_live[kind] as Array).size() >= MOST:
		return
	f["t"] = -float(f.get("wait", 0.0))
	f["g"] = ground.call(f["p"].x, f["p"].z) if ground.is_valid() else 0.0
	(_live[kind] as Array).append(f)


func _add_soft(f: Dictionary) -> void:
	if _soft_live.size() >= MOST:
		_soft_live.pop_front()
	f["t"] = -float(f.get("wait", 0.0))
	_soft_live.append(f)


# ---------- what the game asks for ----------
func ring(pos: Vector3, ok: bool = true) -> void:
	_add_soft({"k": "ring", "p": pos + Vector3(0, 0.02, 0), "life": 0.55, "ok": ok})


func spark(pos: Vector3) -> void:
	for k in 6:
		var a: float = TAU * k / 6.0
		_add("star", {"p": pos, "v": Vector3(cos(a) * 0.6, 0.25, sin(a) * 0.6), "life": 0.5, "c": Color("#ffd23f") if k % 2 == 1 else Color("#fffdf8")})


func burst(pos: Vector3, n: int = 10, cols: Array = [], speed: float = 1.0, life: float = 0.7) -> void:
	for k in _some(n):
		var a: float = _r() * TAU
		var s: float = speed * (0.4 + _r() * 0.6)
		_add("star", {"p": pos, "v": Vector3(cos(a) * s, (0.6 + _r() * 0.8) * LIFT, sin(a) * s), "life": life * (0.7 + _r() * 0.5), "c": cols[k % cols.size()] if not cols.is_empty() else Color("#ffd23f")})


func puff(pos: Vector3, n: int = 6, col: Color = Color.WHITE, speed: float = 0.5, up: float = 0.4, size: float = 3.6, life: float = 0.7) -> void:
	for k in _some(n):
		var a: float = _r() * TAU
		var s: float = speed * (0.5 + _r() * 0.7)
		_add("puff", {"p": pos, "v": Vector3(cos(a) * s, up * (0.6 + _r() * 0.6) * LIFT, sin(a) * s), "r": size / 45.0 * (0.7 + _r() * 0.6), "life": life * (0.8 + _r() * 0.4), "c": col})


func chips(pos: Vector3, n: int = 8, col: Color = Color("#e6c89a")) -> void:
	for k in _some(n):
		_add("chip", {"p": pos, "v": Vector3(_r(-0.8, 0.8), (1.4 + _r() * 1.6) * LIFT, _r(-0.8, 0.8)), "life": 0.8, "c": col, "a": _r() * 6.0})


func leaves(pos: Vector3, n: int = 8, cols: Array = []) -> void:
	var L: Array = cols if not cols.is_empty() else [Color("#5fc44f"), Color("#86dc5f"), Color("#3f9c3c")]
	for k in _some(n):
		_add("leaf", {"p": pos + Vector3(_r(-0.7, 0.7), _r() * LIFT, _r(-0.7, 0.7)), "v": Vector3(_r(-0.12, 0.28), 0.0, _r(-0.15, 0.15)), "life": 2.0 + _r(), "c": L[k % L.size()], "a": _r() * 6.0})


func splash(pos: Vector3, big: bool = false) -> void:
	for k in 3:
		_add_soft({"k": "ripple", "p": Vector3(pos.x, pos.y - 0.128, pos.z), "life": 1.0, "wait": k * 0.15})
	for k in _some(18 if big else 10):
		_add("drop", {"p": pos - Vector3(0, 0.12, 0), "v": Vector3(_r(-0.7, 0.7), (1.6 + _r() * 1.6) * LIFT, _r(-0.7, 0.7)), "life": 1.2, "c": Color("#dff6ff")})


func heart(pos: Vector3) -> void:
	_add("heart", {"p": pos, "v": Vector3.ZERO, "life": 1.1, "c": Color("#ff5f7e")})


func note(pos: Vector3, col: Color = Color("#3f7fbf")) -> void:
	for k in 2:
		_add("note", {"p": pos, "v": Vector3.ZERO, "dx": (k - 0.5) * 10.0, "life": 1.2, "wait": k * 0.18, "c": col})


func wind(pos: Vector3, n: int = 1, spread: float = 6.0) -> void:
	for k in n:
		_add("wind", {"p": pos + Vector3(_r(-0.5, 0.5) * spread, (0.6 + _r() * 2.0) * LIFT, _r(-0.5, 0.5) * spread), "v": Vector3.ZERO, "life": 1.2 + _r() * 0.6, "len": 0.7 + _r() * 0.7, "c": Color.WHITE})


## a discreet glint on something that can be used, when she has been standing still for a while
func glint(pos: Vector3, col: Color = Color("#fff6d0"), big: bool = false, wait: float = 0.0) -> void:
	_add_soft({"k": "glint", "p": pos, "life": 1.5, "c": col, "s": 1.25 if big else 1.0, "wait": wait})


## the same little star, but it stays: here is something for the main key (INF: nothing)
func beacon(pos: Vector3) -> void:
	if pos == Vector3.INF:
		_beacon_on = false
		return
	if not _beacon_on:
		_beacon_t = 0.0
		if _beacon_a <= 0.01:
			_beacon_at = pos
	_beacon_on = true
	_beacon_to = pos


func footprint(pos: Vector3) -> void:
	_add_soft({"k": "print", "p": pos + Vector3(0, 0.012, 0), "life": 7.0})


# ---------- the names the project already used ----------
func spawn_dust(pos: Vector3) -> void:
	_add("puff", {"p": pos + Vector3(0, 0.05, 0), "v": Vector3(0, 0.15, 0), "r": 0.053, "life": 0.45, "c": Color("#fffaf0")})


func spawn_smoke(pos: Vector3) -> void:
	_add("puff", {"p": pos, "v": Vector3(_r(0.3, 0.6), 0.75, _r(-0.25, 0.05)), "r": 0.1, "life": 1.9, "c": Color("#fffaf2")})


func spawn_burst(pos: Vector3, col: Color = Color("#ffd23f"), count: int = 8) -> void:
	burst(pos + Vector3(0, 0.55, 0), count, [col, Color("#fffdf8")], 1.2)


func spawn_wind_wisp(pos: Vector3) -> void:
	wind(pos, 1, 3.0)


# ---------- every frame ----------
static func _turned(yaw: float, about: Vector3 = Vector3.UP) -> Basis:
	return Basis(about, yaw)


func _process(delta: float) -> void:
	for k: String in _live:
		_move(k, delta)
	_move_soft(delta)


func _move(kind: String, delta: float) -> void:
	var L: Array = _live[kind]
	var mm: MultiMesh = _mm[kind]
	if L.is_empty():
		if mm.visible_instance_count != 0:
			mm.visible_instance_count = 0
		return
	var n: int = 0
	var keep: Array[Dictionary] = []
	for f: Dictionary in L:
		f["t"] += delta
		var t: float = f["t"]
		var u: float = t / float(f["life"])
		if u >= 1.0:
			continue
		keep.append(f)
		if u < 0.0:
			continue
		var p: Vector3 = f["p"]
		var v: Vector3 = f["v"]
		var g: float = f["g"]
		var b: Basis = Basis.IDENTITY
		match kind:
			"star":
				var s: float = 0.085 * (1.0 - u) * minf(1.0, u / 0.12)
				p += v * t
				b = (Basis(Vector3.UP, -PI * 0.25) * Basis(Vector3.RIGHT, 1.0) * Basis(Vector3.UP, t * 5.0 + v.x * 9.0)).scaled(Vector3.ONE * maxf(s, 0.0001))
			"puff":
				var e: float = 1.0 - (1.0 - u) * (1.0 - u)
				p += Vector3(v.x * e, v.y * e * 1.4, v.z * e)
				b = b.scaled(Vector3.ONE * maxf(0.0001, float(f["r"]) * (0.7 + u * 0.6) * minf(1.0, (1.0 - u) * 2.2)))
			"chip":
				p += Vector3(v.x * t, v.y * t - 5.5 * LIFT * t * t, v.z * t)
				if p.y < g:
					continue
				b = Basis(Vector3.UP, float(f["a"])) * Basis(Vector3.RIGHT, t * 14.0)
			"leaf":
				p = Vector3(p.x + v.x * t + sin(t * 3.0 + float(f["a"])) * 0.15, maxf(g + 0.02, p.y - t * 0.42), p.z + v.z * t)
				b = (Basis(Vector3.UP, t * 1.4 + float(f["a"])) * Basis(Vector3.RIGHT, sin(t * 4.0 + float(f["a"])) * 0.8 if p.y > g + 0.03 else 0.0)).scaled(Vector3.ONE * maxf(0.0001, 0.085 * minf(1.0, (1.0 - u) * 3.0)))
			"drop":
				p += Vector3(v.x * t, v.y * t - 4.9 * LIFT * t * t, v.z * t)
				if p.y < g - 0.16:
					continue
			"heart":
				p.y += u * 0.55
				b = Basis(Vector3.UP, -(PI * 0.25 + sin(u * 9.0) * 0.25) + PI * 0.5).scaled(Vector3.ONE * maxf(0.0001, (0.6 + sin(minf(1.0, u * 5.0) * PI * 0.5) * 0.6) * 0.13 * minf(1.0, (1.0 - u) * 4.0)))
			"note":
				p.y += u * 0.75
				b = Basis(Vector3.UP, PI * 0.25).scaled(Vector3.ONE * maxf(0.0001, minf(1.0, u * 6.0) * minf(1.0, (1.0 - u) * 4.0) * 1.1))
				p += Vector3(0.7071, 0, -0.7071) * (float(f["dx"]) / 45.0 + sin(u * 7.0 + float(f["dx"])) * 0.05)
			"wind":
				var a: float = sin(u * PI)
				var w: Vector3 = Vector3(1.0, 0.0, -0.3).normalized()
				p += w * t * 3.0
				p.y += sin(t * 3.0) * 0.07
				b = Basis(w * float(f["len"]), Vector3.UP * maxf(0.001, a), w.cross(Vector3.UP) * maxf(0.001, a))
		mm.set_instance_transform(n, Transform3D(b, p))
		mm.set_instance_color(n, _root(f["c"]))
		n += 1
	_live[kind] = keep
	mm.visible_instance_count = n


## colours travel to the shaders as the square root of their light
static func _root(c: Color) -> Color:
	return Color(pow(c.r, 1.1), pow(c.g, 1.1), pow(c.b, 1.1), c.a)


func _move_soft(delta: float) -> void:
	_beacon_t += delta
	_beacon_a = move_toward(_beacon_a, 1.0 if _beacon_on else 0.0, delta * 6.5)
	if _soft_live.is_empty() and _beacon_a <= 0.01:
		if _soft != null and _soft.visible_instance_count != 0:
			_soft.visible_instance_count = 0
		return
	var n: int = 0
	if _beacon_a > 0.01:
		n = _draw_beacon(delta)
	var keep: Array[Dictionary] = []
	for f in _soft_live:
		f["t"] += delta
		var u: float = float(f["t"]) / float(f["life"])
		if u >= 1.0:
			continue
		keep.append(f)
		if u < 0.0 or n >= MOST - 1:
			continue
		var p: Vector3 = f["p"]
		match str(f["k"]):
			"ring":
				var ok: bool = f["ok"]
				_dab(n, p, 0.12 + u * 0.34, 3, 0.0, 0.72, Color("#fffdf0") if ok else Color("#ff8a8a"), (1.0 - u) * 0.95)
				if ok:
					n += 1
					_dab(n, p + Vector3(0, 0.001, 0), 0.3 * (1.0 - u * 0.5), 5, 0.0, 0.0, Color("#fff3c0"), (1.0 - u) * 0.35)
			"ripple":
				_dab(n, p, 0.1 + u * 0.62, 3, 0.0, 0.86, Color.WHITE, (1.0 - u) * 0.85)
			"print":
				_dab(n, p, 0.07, 0, 0.0, 0.0, Color("#7a5a2a"), minf(1.0, (1.0 - u) * 2.0) * 0.55)
			"glint":
				var a: float = sin(minf(1.0, u * 1.15) * PI)
				if a <= 0.0:
					continue
				var s: float = f["s"]
				_dab(n, p, (0.15 + 0.1 * a) * s, 4, u * 0.7, 0.0, f["c"], a * 0.95)
				n += 1
				_dab(n, p, 0.17 * s, 1, 0.0, 0.0, f["c"], a * 0.3)
		n += 1
	_soft_live = keep
	_soft.visible_instance_count = n


## it turns a little, breathes, and two small ones twinkle around it
func _draw_beacon(delta: float) -> int:
	_beacon_at = _beacon_at.lerp(_beacon_to, 1.0 - exp(-delta * 18.0))
	var t: float = _beacon_t
	var a: float = _beacon_a
	var p: Vector3 = _beacon_at + Vector3(0, sin(t * 3.0) * 0.035, 0)
	var s: float = (1.0 + 0.12 * sin(t * 4.6)) * (a * (1.7 - 0.7 * a))
	_dab(0, p, 0.36 * s, 1, 0.0, 0.0, Color("#ffd766"), 0.62 * a)
	_dab(1, p, 0.34 * s, 4, sin(t * 1.7) * 0.22, 0.0, Color("#ffd23a"), a)
	_dab(2, p, 0.24 * s, 4, sin(t * 1.7) * 0.22, 0.0, Color("#fffbe6"), a)
	for k in 2:
		var u: float = fmod(t * 0.62 + 0.5 * float(k), 1.0)
		var q: Vector3 = p + Vector3(0.7071, 0.0, -0.7071) * (0.27 if k == 0 else -0.25) + Vector3(0, (0.12 if k == 0 else -0.06) + u * 0.07, 0)
		_dab(3 + k, q, 0.1 * s, 4, u * 1.2, 0.0, Color("#fff3b8"), a * sin(u * PI) * 0.95)
	return 5


func _dab(k: int, p: Vector3, size: float, kind: int, turn: float, thick: float, col: Color, strong: float) -> void:
	_soft.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3.ONE * size), p))
	var c: Color = _root(col)
	c.a = strong
	_soft.set_instance_color(k, c)
	_soft.set_instance_custom_data(k, Color(float(kind), turn, thick, 0.0))
