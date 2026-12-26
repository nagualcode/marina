class_name NightSky
extends Node3D
## The night of the dream, behind the places that float in it. What hardly changes (its colours, its nebulae, the planet) is
## painted beforehand on two pictures; the stars are little squares, each beating on its own; and all the rest of the sky
## costs the graphics card a single look (shaders/toy/sky).

const SIZE: Vector2 = Vector2(0.56, 0.33)        ## how much of the sky the picture of the planet takes, in heights of the screen

var _night: SubViewport
var _paint: ShaderMaterial
var _planet: SubViewport
var _there: ShaderMaterial
var _stars: MeshInstance3D
var _shine: ShaderMaterial = ShaderMaterial.new()
var _told: Array = []


func _init() -> void:
	name = "NightSky"
	_night = _canvas("Night", preload("res://shaders/toy/night.gdshader"))
	_paint = (_night.get_child(0) as ColorRect).material as ShaderMaterial
	_planet = _canvas("Planet", preload("res://shaders/toy/planet.gdshader"))
	((_planet.get_child(0) as ColorRect).material as ShaderMaterial).set_shader_parameter("size", SIZE)
	_there = ShaderMaterial.new()
	_there.shader = Easel.shader("toy/planet_there")
	_there.render_priority = -8
	_there.set_shader_parameter("picture", _planet.get_texture())
	_there.set_shader_parameter("size", SIZE)
	_shine.shader = Easel.shader("toy/stars")
	_shine.render_priority = -9
	_stars = _behind(ArrayMesh.new(), _shine)
	_behind(QuadMesh.new(), _there)


func _canvas(n: String, s: Shader) -> SubViewport:
	var v: SubViewport = SubViewport.new()
	v.name = n
	v.disable_3d = true
	v.transparent_bg = true
	v.render_target_update_mode = SubViewport.UPDATE_DISABLED
	var r: ColorRect = ColorRect.new()
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = s
	r.material = m
	v.add_child(r)
	add_child(v)
	return v


func _behind(what: Mesh, m: ShaderMaterial) -> MeshInstance3D:
	var n: MeshInstance3D = MeshInstance3D.new()
	n.mesh = what
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.ignore_occlusion_culling = true
	n.custom_aabb = AABB(Vector3(-900, -900, -900), Vector3(1800, 1800, 1800))
	add_child(n)
	return n


## what the sky looks up
func picture() -> Texture2D:
	return _night.get_texture()


## the three colours of the place, the shape of the screen (wide over high), how many dots high it is
func hang(colors: PackedColorArray, aspect: float, high: float) -> void:
	var now: Array = [colors, snappedf(aspect, 0.001), roundi(high)]
	if now == _told:
		return
	_told = now
	for k in 3:
		_paint.set_shader_parameter("c%d" % k, Vector3(colors[k].r, colors[k].g, colors[k].b))
	for m: ShaderMaterial in [_paint, _there, _shine]:
		m.set_shader_parameter("aspect", aspect)
	_show(_night, Vector2i((Vector2(aspect, 1.0) * minf(512.0, high * 0.4)).round()))
	_show(_planet, Vector2i((SIZE * minf(high, 1800.0)).round()))
	_sow(aspect)


static func _show(v: SubViewport, dots: Vector2i) -> void:
	v.size = dots.max(Vector2i(2, 2))
	(v.get_child(0) as ColorRect).size = Vector2(v.size)
	v.render_target_update_mode = SubViewport.UPDATE_ONCE


## a square for each cell that may have a star, and one for the star that falls
func _sow(aspect: float) -> void:
	var p: PackedVector3Array = PackedVector3Array()
	var uv: PackedVector2Array = PackedVector2Array()
	var cell: PackedFloat32Array = PackedFloat32Array()
	var idx: PackedInt32Array = PackedInt32Array()
	var add: Callable = func(a: float, b: float, i: float) -> void:
		var o: int = p.size()
		for c: Vector2 in [Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN]:
			p.append(Vector3.ZERO)
			uv.append(c)
			cell.append_array(PackedFloat32Array([a, b, i, 0.0]))
		idx.append_array(PackedInt32Array([o, o + 1, o + 2, o, o + 2, o + 3]))
	for i in 3:
		var s: float = 9.0 + i * 8.0
		for b in ceili(s) + 1:
			for a in ceili(s * aspect) + 1:
				add.call(a, b, i)
	add.call(0.0, 0.0, 3.0)
	var q: Array = []
	q.resize(Mesh.ARRAY_MAX)
	q[Mesh.ARRAY_VERTEX] = p
	q[Mesh.ARRAY_TEX_UV] = uv
	q[Mesh.ARRAY_CUSTOM0] = cell
	q[Mesh.ARRAY_INDEX] = idx
	var m: ArrayMesh = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, q, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	_stars.mesh = m


## the camera walked: the near stars go by faster than the far ones, and the planet hardly moves
func drift(pan: Vector2, aspect: float) -> void:
	_shine.set_shader_parameter("pan", pan)
	_there.set_shader_parameter("at", Vector2(aspect * 0.82, 0.8) - pan * 0.03)
