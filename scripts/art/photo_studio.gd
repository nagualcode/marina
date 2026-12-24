class_name PhotoStudio
extends SubViewport
## A little photo studio with a world of its own: portraits of who speaks, the illustrated pages of the story, the sets
## of the challenges. The camera and the lamps stand where they stood in the web version.

const R2: float = 0.70710678
const BACKDROP: int = 2      ## layer of the painted sky, which throws no shadow
const SUN: Vector3 = Vector3(-0.16243, 0.60911, 0.77627)     ## in the game's axes, like everything the shaders read

var table: Node3D            ## what is photographed stands here and looks at the camera
var cam: Camera3D
var art: StageArt
var lit: int = -1
var shadows: bool = true
var _models: Array[MeshInstance3D] = []
var _extras: Array[Node3D] = []
var _back: MeshInstance3D
var _back_mat: ShaderMaterial
var _wide: float = 1.0       ## how many dots of the picture one unit of the table takes
var _lamp: SubViewport       ## the shadows, as seen from the sun
var _lamp_cam: Camera3D
var _sun: Vector3 = SUN


func _init() -> void:
	own_world_3d = true
	transparent_bg = true
	handle_input_locally = false
	gui_disable_input = true
	msaa_3d = Viewport.MSAA_2X
	render_target_update_mode = SubViewport.UPDATE_DISABLED
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.0, 0.0, 0.0, 0.0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	world_3d = World3D.new()
	world_3d.environment = env
	table = Node3D.new()
	table.name = "Table"
	table.rotation.y = PI * 0.25
	add_child(table)
	cam = Camera3D.new()
	cam.cull_mask = 1 | BACKDROP
	add_child(cam)
	cam.current = true
	_lamp = SubViewport.new()
	_lamp.name = "Shadows"
	_lamp.size = Vector2i(2, 2)
	_lamp.positional_shadow_atlas_size = 0
	_lamp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_lamp_cam = Camera3D.new()
	_lamp_cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	_lamp_cam.cull_mask = 1
	_lamp_cam.near = 0.05
	var white: Environment = Environment.new()
	white.background_mode = Environment.BG_COLOR
	white.background_color = Color.WHITE
	white.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	white.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	_lamp_cam.environment = white
	_lamp.add_child(_lamp_cam)
	_lamp_cam.current = true
	add_child(_lamp)
	for v: SubViewport in [self, _lamp]:           # nothing flat in them: one round less for the graphics card
		RenderingServer.viewport_set_disable_2d(v.get_viewport_rid(), true)


static var _over: CanvasItemMaterial = null

## how a picture of the studio goes over what is behind it (its colours come already multiplied by how solid they are)
static func over() -> CanvasItemMaterial:
	if _over == null:
		_over = CanvasItemMaterial.new()
		_over.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
	return _over


## s: dots to a unit; x, y: where the middle of the table falls, from the top left corner, in a picture of `dots`;
## eye: how high one looks from (0 level, 1 straight down)
func frame(dots: Vector2, s: float, x: float, y: float, eye: float, dist: float = 9.0) -> void:
	var c: float = sqrt(1.0 - eye * eye)
	var from: Vector3 = Vector3(c * R2, eye, c * R2) * dist
	cam.transform = Transform3D(Basis.looking_at(-from, Vector3.UP), from)
	var n: float = maxf(0.2, dist - 7.0)
	cam.set_frustum(dots.y / (s * dist) * n, Vector2((dots.x * 0.5 - x) / (s * dist) * n, (y - dots.y * 0.5) / (s * dist) * n), n, dist + 14.0)
	_wide = s


func clear() -> void:
	for m in _models:
		m.queue_free()
	for n in _extras:
		if is_instance_valid(n):
			n.queue_free()
	_extras.clear()
	_models.clear()
	_mats.clear()
	art = null
	lit = -1
	if _back != null:
		_back.visible = false


# ---------- light ----------
## every material that stands in the studio (people come with their own)
var _mats: Array[ShaderMaterial] = []
var _light: Dictionary = {}
var _shade: Projection = Projection.IDENTITY


func _process(_delta: float) -> void:
	# the picture of the shadows is taken together with the picture itself
	if _lamp.render_target_update_mode != SubViewport.UPDATE_DISABLED or render_target_update_mode != SubViewport.UPDATE_DISABLED:
		_lamp.render_target_update_mode = render_target_update_mode if shadows else SubViewport.UPDATE_DISABLED


## where the shadows are taken: the middle and half the width of what throws them
func _aim_lamp(c: Vector3, half: float) -> void:
	var b: Basis = ArtStage.sun_axes(_sun)
	var deep: float = half * 1.8
	_lamp_cam.size = 2.0 * half
	_lamp_cam.far = 2.0 * deep
	_lamp_cam.transform = Transform3D(b, c + b.z * deep)
	_shade = ArtStage.sun_matrix(b, c, Vector2(half, half), deep)
	for q in _mats:
		_give_shade(q)


func _give_shade(q: ShaderMaterial) -> void:
	q.set_shader_parameter("s_m", _shade)
	q.set_shader_parameter("s_shadow", _lamp.get_texture())
	q.set_shader_parameter("s_shz", Vector4(_lamp.size.x, 1.0 / float(_lamp.size.x), 0.86 if shadows else 0.0, 0.0))


const LAMP: int = 640

## how many dots the picture has. A studio nobody is using gives them all back (Vector2i.ZERO)
func open(dots: Vector2i) -> void:
	size = Vector2i(maxi(2, dots.x), maxi(2, dots.y))
	var l: int = LAMP if dots.x > 2 else 2
	if _lamp.size.x != l:
		_lamp.size = Vector2i(l, l)
		for q in _mats:
			_give_shade(q)


func close() -> void:
	render_target_update_mode = SubViewport.UPDATE_DISABLED
	clear()
	open(Vector2i.ZERO)


## something more on the table of a set: it goes in the table's own measures, under the same lamps
func add_to_set(n: Node3D) -> void:
	var mats: Array[ShaderMaterial] = []
	if n is VinylCharacter:
		mats.append_array((n as VinylCharacter).studio_materials())
	elif n is MeshInstance3D:
		ToyModels.in_studio(n as MeshInstance3D)
		for s in (n as MeshInstance3D).mesh.get_surface_count():
			var m: ShaderMaterial = (n as MeshInstance3D).get_surface_override_material(s) as ShaderMaterial
			if m != null:
				mats.append(m)
	for m in mats:
		light_up(m, _light)
		_give_shade(m)
	_mats.append_array(mats)
	_extras.append(n)
	table.add_child(n)


## l: sun (where it comes from), sunC, sky, gnd, exp and lights [[x, y, z, reach, r, g, b], ...], in the game's axes
static func light_up(m: ShaderMaterial, l: Dictionary) -> void:
	if l.has("sun"):
		var d: Array = l["sun"]
		m.set_shader_parameter("s_sun", Vector3(d[0], d[1], d[2]).normalized())
	for q: Array in [["sunC", "s_sunc"], ["sky", "s_sky"], ["gnd", "s_gnd"]]:
		if l.has(q[0]):
			var c: Array = l[q[0]]
			m.set_shader_parameter(q[1], Vector3(c[0], c[1], c[2]))
	if l.has("exp"):
		m.set_shader_parameter("s_exp", float(l["exp"]))
	var many: Array = l.get("lights", [])
	for k in mini(2, many.size()):
		var a: Array = many[k]
		m.set_shader_parameter("s_l%d" % k, Vector4(a[0], a[1], a[2], a[3]))
		m.set_shader_parameter("s_c%d" % k, Vector4(a[4], a[5], a[6], 0.0))


func _bring(a: StageArt, l: Dictionary) -> void:
	clear()
	art = a
	_light = l
	var d: Array = l.get("sun", [SUN.x, SUN.y, SUN.z])
	_sun = Vector3(d[0], d[1], d[2]).normalized()
	for k in a.meshes.size():
		var n: MeshInstance3D = MeshInstance3D.new()
		n.mesh = a.meshes[k]
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ToyModels.in_studio(n)
		for s in n.mesh.get_surface_count():
			var m: ShaderMaterial = n.get_surface_override_material(s) as ShaderMaterial
			if m != null:
				light_up(m, l)
				_mats.append(m)
		table.add_child(n)
		_models.append(n)
	light_piece(-1)


## which piece of the set is sounding
func light_piece(k: int) -> void:
	lit = k
	for i in _models.size():
		_models[i].visible = art.shows(i, k)
		_models[i].transform = Transform3D.IDENTITY


## the piece that sounds, a little bigger or smaller around where it stands
func swell(k: int, by: float) -> void:
	if art == null or k < 0 or k >= art.spots.size():
		return
	var q: Vector4 = art.spots[k]
	var c: Vector3 = Vector3(q.x, q.y, q.z)
	for i in _models.size():
		if art.whens[i] == "l%d" % k:
			_models[i].transform = Transform3D(Basis.from_scale(Vector3.ONE * by), c - c * by)


# ---------- one thing, one person ----------
var _guest: Node3D


## anything baked (ToyModels.toy), at rest on the table; half: half the room it takes, middle: where its middle is
func show_thing(n: MeshInstance3D, half: float, middle: Vector3 = Vector3.ZERO) -> void:
	_send_away()
	_sun = SUN
	ToyModels.in_studio(n)
	for s in n.mesh.get_surface_count():
		if n.get_surface_override_material(s) != null:
			_mats.append(n.get_surface_override_material(s))
	_guest = n
	add_child(n)
	_aim_lamp(middle, half)


## somebody from the shoulders up, framed as `who` is (Portraits); the character has to be told it is in the studio
## before it is dressed
func show_person(c: VinylCharacter, who: String, dots: Vector2) -> void:
	_send_away()
	_sun = SUN
	_mats.append_array(c.studio_materials())
	_guest = c
	add_child(c)
	var f: Array = Portraits.of(who)
	c.target_yaw = float(f[4])
	c.rotation.y = c.target_yaw
	c.position = -Vector3(sin(c.target_yaw), 0.0, cos(c.target_yaw)) * (1.25 if who == "tartaruga" else 0.0)     # her head is far ahead of her
	var up: float = (float(f[2]) - 0.5) / float(f[0])
	_aim_lamp(Vector3(0.0, up, 0.0), maxf(0.8, 0.95 / float(f[0])))
	person_size(who, dots)


func person_size(who: String, dots: Vector2) -> void:
	var f: Array = Portraits.of(who)
	var side: float = minf(dots.x, dots.y)
	frame(dots, side * float(f[0]), dots.x * 0.5 + side * (float(f[1]) - 0.5), dots.y * 0.5 + side * (float(f[2]) - 0.5), float(f[3]))


func _send_away() -> void:
	clear()
	if is_instance_valid(_guest):
		_guest.queue_free()
	_guest = null


# ---------- the illustrated pages ----------
func show_page(a: StageArt, dots: Vector2) -> void:
	table.transform = Transform3D.IDENTITY     # the pages were baked already turned to the camera
	_bring(a, a.light)
	_aim_lamp(Vector3(0.0, 0.62, 0.0), 2.1)
	if _back == null:
		_back = MeshInstance3D.new()
		_back.mesh = QuadMesh.new()
		_back.extra_cull_margin = 16384.0
		_back_mat = ShaderMaterial.new()
		_back_mat.shader = preload("res://shaders/toy/backdrop.gdshader")
		_back_mat.render_priority = -20
		_back.material_override = _back_mat
		_back.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_back.layers = BACKDROP
		add_child(_back)
	_back.visible = true
	_back_mat.set_shader_parameter("top", a.sky[0])
	_back_mat.set_shader_parameter("middle", a.sky[1])
	_back_mat.set_shader_parameter("bottom", a.sky[2])
	_back_mat.set_shader_parameter("half_way", a.half_way)
	_back_mat.set_shader_parameter("stars", a.stars)
	page_size(dots)


func page_size(dots: Vector2) -> void:
	if art == null:
		return
	# the pages are composed for a picture one and a half times as wide as it is high; whatever the shape of this one,
	# everybody in it is seen, and there is a little more or less of sky
	var s: float = dots.x / 2.42
	frame(dots, s, dots.x * 0.5, dots.y * art.foot, art.eye, 11.0)
	if _back_mat != null:
		_back_mat.set_shader_parameter("shape", dots.x / maxf(1.0, dots.y))


# ---------- the sets of the challenges ----------
const SE: float = StageArt.SE      ## the game looks down from here
const LIFT: float = 12.0     ## far from the floor, where nothing is in its own shade

## place: the light of where it happens (PlaceArt.lights); area: the part of the picture that is free for the set, in dots
func show_set(a: StageArt, dots: Vector2, place: Dictionary, area: Rect2) -> void:
	var ground: float = 1.0 if place.is_empty() or place["sunC"][0] < 0.5 else 0.22
	var l: Dictionary = {}
	for q: String in ["sun", "sunC", "sky", "gnd"]:
		if place.has(q):
			l[q] = place[q]
	if a.day or place.is_empty():
		l = {"sun": [-0.35, 0.72, 1.05], "sunC": [0.80, 0.72, 0.62], "sky": [0.42, 0.45, 0.50], "gnd": [0.34, 0.30, 0.27]}
	l["exp"] = 0.82
	var w: float = maxf(0.35, 1.25 * ground) * a.lamp
	l["lights"] = [[-1.7, 2.4, LIFT + 9.0, 22.0, 0.98 * w, 0.88 * w, 0.68 * w]]
	_bring(a, l)
	place_set(dots, area)
	_aim_lamp(Vector3(0.0, LIFT, 0.0), maxf(a.size.x, a.size.y) * 0.62)


func place_set(dots: Vector2, area: Rect2) -> void:
	if art == null:
		return
	var x: Rect2 = art.extent
	var s: float = maxf(1.0, minf(area.size.x / x.size.x, area.size.y / x.size.y))
	# the whole set leans back to face the camera, instead of the camera going down: the lamps fall as in the world
	table.transform = Transform3D(Basis(Vector3.UP, PI * 0.25) * Basis(Vector3.RIGHT, -art.tilt), Vector3(0.0, LIFT, 0.0)).translated_local(Vector3(0.0, -art.middle, 0.0))
	var d: float = 24.0
	var c: Vector2 = area.get_center() + Vector2(-x.get_center().x, x.get_center().y) * s
	frame(dots, s, c.x, c.y, SE, d)
	cam.position.y += LIFT
	cam.far = d + 20.0


## where a place on the table falls in the picture, in dots; z: how high
func on_screen(q: Vector3) -> Vector2:
	return cam.unproject_position(table.global_transform * q)


func spot(k: int) -> Vector2:
	var q: Vector4 = art.spots[k]
	return on_screen(Vector3(q.x, q.y, q.z))


## how many dots one unit of the table takes
func scale_of_table() -> float:
	return _wide
