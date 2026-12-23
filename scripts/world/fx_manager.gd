class_name FxManager
extends Node3D
## Zero-allocation pooled 3D soft-toy particle system for footsteps, chimney smoke, sparkles & wind wisps.

const POOL_COUNT: int = 44

var _nodes: Array[MeshInstance3D] = []
var _vel: PackedVector3Array = PackedVector3Array()
var _age: PackedFloat32Array = PackedFloat32Array()
var _life: PackedFloat32Array = PackedFloat32Array()
var _size0: PackedFloat32Array = PackedFloat32Array()
var _grow: PackedFloat32Array = PackedFloat32Array()
var _cursor: int = 0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	_vel.resize(POOL_COUNT)
	_age.resize(POOL_COUNT)
	_life.resize(POOL_COUNT)
	_size0.resize(POOL_COUNT)
	_grow.resize(POOL_COUNT)
	var sph: ArrayMesh = ProcMesh.sphere(0.14, 0.14, 0.14, 6)
	for _i in POOL_COUNT:
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = sph
		mi.visible = false
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		_nodes.append(mi)
		_life[_i] = 0.0
		_age[_i] = 0.0


func clear_all() -> void:
	for i in POOL_COUNT:
		_life[i] = 0.0
		if i < _nodes.size():
			_nodes[i].visible = false


func _emit_one(pos: Vector3, velocity: Vector3, col: Color, life_sec: float, sc0: float, grow_rate: float, em: float = 0.0) -> void:
	if _nodes.is_empty():
		return
	var idx: int = _cursor
	_cursor = (_cursor + 1) % POOL_COUNT
	var mi: MeshInstance3D = _nodes[idx]
	mi.position = pos
	mi.scale = Vector3(sc0, sc0, sc0)
	mi.material_override = ToyMaterial.get_mat(col, 0.25, 0, 0.0, em)
	mi.visible = true
	_vel[idx] = velocity
	_age[idx] = 0.0
	_life[idx] = maxf(0.1, life_sec)
	_size0[idx] = sc0
	_grow[idx] = grow_rate


func spawn_dust(pos: Vector3) -> void:
	if _rng.randf() > PaceManager.get_particle_scale():
		return
	var p: Vector3 = pos + Vector3(_rng.randf_range(-0.14, 0.14), 0.06, _rng.randf_range(-0.14, 0.14))
	var v: Vector3 = Vector3(_rng.randf_range(-0.22, 0.22), _rng.randf_range(0.28, 0.52), _rng.randf_range(-0.22, 0.22))
	_emit_one(p, v, Color("#fff3dc"), 0.52, 0.45, 0.85, 0.0)


func spawn_smoke(pos: Vector3) -> void:
	if _rng.randf() > PaceManager.get_particle_scale():
		return
	var p: Vector3 = pos + Vector3(_rng.randf_range(-0.08, 0.08), 0.0, _rng.randf_range(-0.08, 0.08))
	var v: Vector3 = Vector3(_rng.randf_range(0.18, 0.38), _rng.randf_range(0.55, 0.85), _rng.randf_range(-0.14, 0.06))
	_emit_one(p, v, Color("#fffaf2"), 1.85, 0.65, 1.35, 0.05)


func spawn_burst(pos: Vector3, col: Color = Color("#ffd23f"), count: int = 8) -> void:
	var n: int = maxi(2, int(roundf(float(count) * PaceManager.get_particle_scale())))
	for k in n:
		var a: float = TAU * float(k) / float(n) + _rng.randf_range(-0.2, 0.2)
		var spd: float = _rng.randf_range(0.9, 1.6)
		var v: Vector3 = Vector3(cos(a) * spd, _rng.randf_range(1.1, 2.0), sin(a) * spd)
		_emit_one(pos + Vector3(0, 0.55, 0), v, col, 0.72, 0.52, -0.35, 0.65)


func spawn_wind_wisp(pos: Vector3) -> void:
	if _rng.randf() > PaceManager.get_particle_scale():
		return
	var v: Vector3 = Vector3(2.8, _rng.randf_range(-0.1, 0.2), -0.45)
	_emit_one(pos, v, Color("#f2faff"), 0.95, 0.40, 0.5, 0.30)


func _process(delta: float) -> void:
	for i in POOL_COUNT:
		var lf: float = _life[i]
		if lf <= 0.0:
			continue
		var ag: float = _age[i] + delta
		_age[i] = ag
		if ag >= lf:
			_life[i] = 0.0
			_nodes[i].visible = false
			continue
		var u: float = ag / lf
		var mi: MeshInstance3D = _nodes[i]
		mi.position += _vel[i] * delta
		_vel[i] *= (1.0 - minf(0.9, delta * 1.4))
		var fade: float = sin(u * PI)
		var sc: float = maxf(0.05, (_size0[i] + _grow[i] * u) * (0.35 + 0.65 * fade))
		mi.scale = Vector3(sc, sc, sc)
