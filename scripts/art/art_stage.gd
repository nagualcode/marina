class_name ArtStage
extends Node3D
## The toy diorama's lamp room: sun, sky and haze of each place, one picture of the shadows that stay still
## (taken once), a small one of those that move, and the picture from above that gives the ground its soft shade.
## What belongs to the place goes with its materials (Easel.shine); what changes with every picture is told to all the
## shaders of shaders/toy at once, through the r3_* globals, and they read it at the corners of things, never at the dots.

signal place_ready

const STILL: int = 1 << 10      ## layer of what throws a still shadow
const MOVES: int = 1 << 11      ## layer of what throws a moving one
const S3: float = 45.254834     ## pixels to a tile at scale one, in the numbers of the web version
const EYE: Vector3 = Vector3(0.5519801, 0.625, 0.5519801)   ## from the ground towards the camera
const MAX_LAMPS: int = 8
const NIGHTS: PackedStringArray = ["vila", "pelourinho"]     ## night falls here once the story is told: its lamps are made ready beforehand
const SQRT2: float = 1.41421356
const ACROSS: Vector3 = Vector3(0.70710678, 0.0, -0.70710678)     ## to the right of the screen, on the ground
const AWAY: Vector3 = Vector3(-0.70710678, 0.0, -0.70710678)      ## and up it

static var now: float = 0.0       ## the time every film is read at
static var resting: bool = false  ## somebody put a photograph over the world: nobody needs its shadows

var place: PlaceArt = null
var time: float = 0.0
var frozen: bool = false
var light: Dictionary = {}
var lamps: Array = []            ## [x, y, z, reach, r, g, b] in the game's axes
var extra_lamps: Array = []      ## the lantern in her hand and the like, same measures
var gust: float = 1.0
var focus: Vector3 = Vector3.ZERO   ## what the camera looks at
var reach: float = 8.0           ## half of what the camera sees, along its longer side
var sees: Vector2 = Vector2(4, 8)   ## half of what it sees, across and up the screen
var still_size: int = 1536
const STEEP: float = 1.0 / 0.06              ## a step is so small a part of a tile (k_melt)
var move_size: int = 768         ## the longer side of the picture of what moves
var every: int = 1               ## the moving shadows are painted once for this many pictures
var _turn: int = -1
var _moon: Array = []            ## from where the moving shadows were last looked at
var _told_gust: float = -1.0
var _shape: Vector2 = Vector2.ONE
var _told: Dictionary = {}       ## what the globals were told last
var _begin: float = 0.0          ## the haze begins so far behind what the camera looks at

var _still_vp: SubViewport
var _still_cam: Camera3D
var _still_age: int = -1         ## pictures since the still shadows were taken
var _melt_vp: SubViewport        ## the same, melted: this is the one that is looked at
var _melt_rect: ColorRect
var _above_vp: SubViewport
var _above_rect: ColorRect
var _move_vp: SubViewport
var _move_cam: Camera3D
var _soft_vp: SubViewport        ## what else is on the sun's way to the ground: what moves (red), the clouds (green); blue: its edge
var _soft_veil: MultiMeshInstance2D
var _soft_edge: Array[ColorRect] = []
var _soft_clouds: MeshInstance2D
var _pool_vp: SubViewport        ## how the water of the place looks in its sun (Water)
var _pool_rect: ColorRect
var _ripple_vp: SubViewport      ## what moves all over it
var _ripples: MeshInstance2D
var _veil: PackedFloat32Array = PackedFloat32Array()     ## where on the ground its picture begins (2), how big it is (2), its dots (2)
var _m0: Projection
var _white: Environment


static func hv(v: Vector3) -> Vector3:
	## the game's axes and Godot's are the same with the last two swapped
	return Vector3(v.x, v.z, v.y)


func _ready() -> void:
	process_priority = 90
	_white = Environment.new()
	_white.background_mode = Environment.BG_COLOR
	_white.background_color = Color.WHITE
	_white.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	_white.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	_above_vp = _flat_viewport("Above", preload("res://shaders/toy/above.gdshader"))
	_above_rect = _above_vp.get_child(0) as ColorRect
	_pool_vp = _flat_viewport("Pool", null)
	_pool_rect = _pool_vp.get_child(0) as ColorRect
	Easel.in_the_sun(_pool_rect.material as ShaderMaterial, "toy/pool")
	_pool_vp.add_child(_above_vp)
	add_child(_pool_vp)
	_ripple_vp = SubViewport.new()
	_ripple_vp.name = "Ripples"
	_ripple_vp.disable_3d = true
	_ripple_vp.transparent_bg = true
	_ripple_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_ripples = MeshInstance2D.new()
	_ripples.mesh = _net(2, 2)
	_ripples.material = ShaderMaterial.new()
	(_ripples.material as ShaderMaterial).shader = preload("res://shaders/toy/ripple.gdshader")
	_ripple_vp.add_child(_ripples)
	add_child(_ripple_vp)
	_melt_vp = _flat_viewport("Melted", preload("res://shaders/toy/melt_still.gdshader"))
	_melt_rect = _melt_vp.get_child(0) as ColorRect
	_melt_vp.transparent_bg = false                 # (where nothing has to be seen through, the engine keeps ten bits of each colour)
	_above_vp.add_child(_melt_vp)
	_still_vp = _deep_viewport("StillShadows")
	_still_cam = _sun_camera(_still_vp, STILL)
	_still_cam.environment = _white.duplicate() as Environment
	_still_cam.environment.background_color = Color.BLACK                    # (nothing there: as low as can be)
	_melt_vp.add_child(_still_vp)
	_soft_vp = SubViewport.new()
	_soft_vp.name = "SoftShadows"
	_soft_vp.disable_3d = true
	_soft_vp.transparent_bg = true
	_soft_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_soft_veil = _make_veil()
	_soft_vp.add_child(_soft_veil)
	for k in 4:
		var e: ColorRect = ColorRect.new()
		e.color = Color(0.0, 0.0, 1.0)
		_soft_vp.add_child(e)
		_soft_edge.append(e)
	_soft_clouds = MeshInstance2D.new()
	_soft_clouds.mesh = _net(20, 40)
	_soft_clouds.material = ShaderMaterial.new()
	(_soft_clouds.material as ShaderMaterial).shader = preload("res://shaders/toy/clouds.gdshader")
	_soft_clouds.visible = false
	_soft_vp.add_child(_soft_clouds)
	add_child(_soft_vp)
	_move_vp = _deep_viewport("MovingShadows")
	_move_vp.mesh_lod_threshold = 1.7                    # it is looked at out of focus
	_move_cam = _sun_camera(_move_vp, MOVES)
	_soft_vp.add_child(_move_vp)
	PaceManager.watch(_move_vp)
	PaceManager.watch(_soft_vp)
	PaceManager.watch(_ripple_vp)
	(_soft_veil.material as ShaderMaterial).set_shader_parameter("deep", _move_vp.get_texture())
	(_melt_rect.material as ShaderMaterial).set_shader_parameter("high", _still_vp.get_texture())
	(_above_rect.material as ShaderMaterial).set_shader_parameter("high", _still_vp.get_texture())
	_resize_pictures()
	Easel.field(0, self)


func _exit_tree() -> void:
	Easel.eye = PackedFloat32Array([0.0, 0.0, 99.0, 99.0])
	PaceManager.unwatch(_move_vp)
	PaceManager.unwatch(_soft_vp)
	PaceManager.unwatch(_ripple_vp)
	Easel.out_of_the_sun(_pool_rect.material as ShaderMaterial)
	# nobody may go on looking at pictures that are gone
	for n: String in ["r3_shadow0", "r3_shadow1", "r3_ripple"]:
		_tell(n, null)
	_tell("r3_shadow2", nothing())


func _flat_viewport(n: String, sh: Shader) -> SubViewport:
	var v: SubViewport = SubViewport.new()
	v.name = n
	v.disable_3d = true
	v.transparent_bg = true
	v.render_target_update_mode = SubViewport.UPDATE_DISABLED
	var r: ColorRect = ColorRect.new()
	var m: ShaderMaterial = ShaderMaterial.new()
	if sh != null:
		m.shader = sh
	r.material = m
	v.add_child(r)
	return v


## the parts of the picture of the soft shadows that have to be painted: rectangles, all of them in a single drawing
static func _make_veil() -> MultiMeshInstance2D:
	var one: QuadMesh = QuadMesh.new()
	one.size = Vector2.ONE
	one.center_offset = Vector3(0.5, 0.5, 0.0)
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_2D
	mm.mesh = one
	mm.instance_count = 48
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = preload("res://shaders/toy/soft.gdshader")
	var n: MultiMeshInstance2D = MultiMeshInstance2D.new()
	n.multimesh = mm
	n.material = m
	return n


## a net of so many knots across and down, one wide and one high
static func _net(across: int, down: int) -> ArrayMesh:
	var v: PackedVector2Array = PackedVector2Array()
	var idx: PackedInt32Array = PackedInt32Array()
	for j in down:
		for i in across:
			v.append(Vector2(i / float(across - 1), j / float(down - 1)))
			if i > 0 and j > 0:
				var k: int = j * across + i
				idx.append_array(PackedInt32Array([k - across - 1, k - across, k, k - across - 1, k, k - 1]))
	var a: Array = []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_TEX_UV] = v
	a[Mesh.ARRAY_INDEX] = idx
	var m: ArrayMesh = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return m


func _deep_viewport(n: String) -> SubViewport:
	var v: SubViewport = SubViewport.new()
	v.name = n
	v.own_world_3d = false
	v.msaa_3d = Viewport.MSAA_DISABLED
	v.positional_shadow_atlas_size = 0
	v.render_target_update_mode = SubViewport.UPDATE_DISABLED
	RenderingServer.viewport_set_disable_2d(v.get_viewport_rid(), true)       # nothing flat in it: one round less
	return v


func _sun_camera(vp: SubViewport, layer: int) -> Camera3D:
	var c: Camera3D = Camera3D.new()
	c.projection = Camera3D.PROJECTION_ORTHOGONAL
	c.cull_mask = layer
	c.environment = _white
	c.near = 0.05
	vp.add_child(c)
	c.current = true
	return c


func _tell(n: String, v: Variant) -> void:
	if _told.get(n) != v or not _told.has(n):
		_told[n] = v
		RenderingServer.global_shader_parameter_set(n, v)


func _resize_pictures() -> void:
	_melt_vp.size = Vector2i(still_size, still_size)
	_melt_rect.size = Vector2(still_size, still_size)
	_tell("r3_shadow0", _melt_vp.get_texture())
	_shape_moving()


static var _plain: Dictionary = {}

static func _all_of(c: Color) -> ImageTexture:
	if not _plain.has(c):
		var i: Image = Image.create_empty(2, 2, false, Image.FORMAT_RGBA8)
		i.fill(c)
		_plain[c] = ImageTexture.create_from_image(i)
	return _plain[c] as ImageTexture


## the pictures of the shadows of a place where nothing that moves throws one: how deep, and how much sun is taken away
static func white() -> ImageTexture:
	return _all_of(Color.WHITE)


static func nothing() -> ImageTexture:
	return _all_of(Color.TRANSPARENT)


## The moving shadows are taken only where the screen looks, so their pictures have its shape: narrow for a phone
## upright. Half the dots of a square one, and nobody who stands out of sight is painted in it.
func _shape_moving() -> void:
	var hold: Vector3 = ground_seen(sees * 5.0 / maxf(sees.x, sees.y))          # at the usual distance
	var a: float = hold.x / hold.y
	var side: Vector2 = Vector2(minf(1.0, a), minf(1.0, 1.0 / a))
	var m: Vector2i = Vector2i.ONE * 2
	if move_size > 0:
		m = Vector2i((side * float(move_size) / 16.0).ceil()) * 16
	var q: Vector2i = Vector2i((side * float(move_size if move_size > 0 else 384) * 0.8333 / 16.0).ceil()) * 16
	if _move_vp.size != m or _soft_vp.size != q:
		_move_vp.size = m
		_soft_vp.size = q
		_ripple_vp.size = q
		for n: CanvasItem in [_soft_veil, _soft_clouds, _ripples]:
			(n.material as ShaderMaterial).set_shader_parameter("dots", Vector2(q))
		for k in 4:
			_soft_edge[k].size = Vector2(q.x, 2.0) if k < 2 else Vector2(2.0, q.y)
			_soft_edge[k].position = [Vector2.ZERO, Vector2(0.0, q.y - 2.0), Vector2.ZERO, Vector2(q.x - 2.0, 0.0)][k]
	_soft_veil.visible = move_size > 0
	_tell("r3_shadow1", _move_vp.get_texture() if move_size > 0 else white())
	_tell("r3_ripple", _ripple_vp.get_texture())
	_tell_soft()
	_shape = sees


func _tell_soft() -> void:
	_tell("r3_shadow2", _soft_vp.get_texture() if move_size > 0 or _soft_clouds.visible else nothing())


## the ground a screen shows that sees so much: half of it across, half of it away from who looks, and how far ahead of
## what the camera looks at its middle is (the far half is longer). With some room for who is taller than the ground
static func ground_seen(s: Vector2) -> Vector3:
	var p: float = 0.223 * s.y / maxf(0.1, maxf(s.x, s.y))
	var far: float = 1.52 * s.y / (1.0 - p) + 0.4
	var near: float = 1.6 * s.y / (1.0 + p) + 0.8
	return Vector3(minf(14.0, s.x * (1.0 + 1.25 * p) + 1.2), minf(15.0, (far + near) * 0.5), clampf((far - near) * 0.5, 0.0, 2.0))


## how good the shadows are: dots across the still picture, dots across the moving one (0: none), and how many pictures
## of the place go by for each of these
func set_quality(p_still: int, p_move: int, p_every: int = 1) -> void:
	every = maxi(1, p_every)
	if p_still == still_size and p_move == move_size:
		return
	var again: bool = p_still != still_size
	still_size = maxi(256, p_still)
	move_size = maxi(0, p_move)
	_turn = -1
	if is_inside_tree():
		if again:
			_resize_pictures()
			if place != null:
				take_still()
		else:
			_shape_moving()


## brings a place on stage; flags are the story's
func open_place(p_key: String, flags: Dictionary = {}) -> PlaceArt:
	close_place()
	place = PlaceArt.from(p_key, Easel.open_place(p_key, flags))
	_aimed = []
	add_child(place)
	var mats: Array[ShaderMaterial] = place.ground_materials()
	for m in mats:
		m.set_shader_parameter("above", _above_vp.get_texture())
	if place.water != null:
		place.water.fill(_pool_vp.get_texture())
		(_ripples.material as ShaderMaterial).set_shader_parameter("f0", place.water.land)
		(_ripples.material as ShaderMaterial).set_shader_parameter("frame", place.water.frame)
	apply_flags(flags)
	if Easel.lamps or p_key in NIGHTS:
		var ground: Array[Shader] = []
		if not Easel.lamps:
			for m in mats + (place.carpet.looks() if place.carpet != null else []):
				var by_night: Shader = Easel.by_night(m)
				if place.carpet != null and m == place.carpet.brush:
					WarmUp.brush(by_night)
				else:
					ground.append(by_night)
		WarmUp.lamps(self, ground)
	_turn = -1
	_opened = true
	return place


func close_place() -> void:
	if place != null:
		remove_child(place)
		place.queue_free()
		place = null


## shows the drawings that belong to this moment of the story, sets its light and takes its shadows again
func apply_flags(flags: Dictionary) -> void:
	if place == null:
		return
	place.apply_flags(flags)
	set_light(place.light)
	if place.carpet != null:
		place.carpet.spoil()
	take_still()


func set_light(l: Dictionary) -> void:
	light = l
	lamps = l.get("lamps", [])
	var d: Dictionary = mix_light(l, float(l["fog"][3]))
	var f: Array = l["fogC"]
	d["k_haze"] = Vector4(f[0], f[1], f[2], 0.0) * float(l["fog"][3]) + Vector4(0.0, 0.0, 0.0, l["fog"][2])
	d["k_far"] = float(l["fog"][1])
	_soft_clouds.visible = float(l["cloud"]) > 0.0
	(_soft_clouds.material as ShaderMaterial).set_shader_parameter("much", float(l["cloud"]))
	_tell_soft()
	_begin = 7.0 * float(l["fog"][0])
	Easel.light_lamps(not lamps.is_empty() or not (l.get("film", []) as Array).is_empty())
	Easel.shine(d)
	if place != null and place.water != null:
		place.water.see()
		var h: Vector3 = ((d["k_sun"] as Vector3) + Vector3(0.55198, 0.55198, 0.625)).normalized()
		var day: Vector4 = d["k_day"]
		(_ripples.material as ShaderMaterial).set_shader_parameter("halfway", h)
		(_ripples.material as ShaderMaterial).set_shader_parameter("glint", 6.76 * (day.x * 0.3 + day.y * 0.59 + day.z * 0.11))
	_told_gust = -1.0
	_lit_by = []
	if Easel.hand != null:
		var s: Array = l["sun"]
		Easel.hand.sun(float(s[0]) / float(s[2]), float(s[1]) / float(s[2]))


## the light of a place, or of a studio, the way the shaders take it (k_* in shaders/toy/light): what comes from everywhere, how
## it changes from below to above, from the side, the sun, the bright ceiling that the varnish mirrors; all with the exposure in it
static func mix_light(l: Dictionary, exposure: float) -> Dictionary:
	var s: Array = l["sun"]
	var c: Dictionary = {}
	for k: String in ["sunC", "sky", "gnd"]:
		var a: Array = l[k]
		c[k] = Vector4(a[0], a[1], a[2], 0.0) * exposure
	var ceil: Vector4 = c["sky"] * 1.25 + c["sunC"] * 0.12
	var edge: Vector4 = c["sky"] * 0.16 / ceil
	return {"k_sun": Vector3(s[0], s[1], s[2]).normalized(), "k_all": (c["gnd"] + c["sky"]) * 0.5 + Vector4(0.0, 0.0, 0.0, exposure), "k_up": (c["sky"] - c["gnd"]) * 0.5,
		"k_side": c["sky"] * 0.3 + c["sunC"] * 0.12, "k_day": c["sunC"], "k_ceil": ceil + Vector4(0.0, 0.0, 0.0, (edge.x + edge.y + edge.z) / 3.0)}


## where the lamps are and how far they reach, their colours; [x, y, z, reach, r, g, b] each, in the game's axes
static func lamp_look(L: Array, most: int = MAX_LAMPS, hands: int = 0) -> Dictionary:
	var at: PackedVector4Array = PackedVector4Array()
	var glow: PackedVector4Array = PackedVector4Array()
	for k in MAX_LAMPS:
		var q: Array = L[k] if k < L.size() else [0.0, 0.0, -99.0, 0.001, 0.0, 0.0, 0.0]
		at.append(Vector4(q[0], q[1], q[2], q[3]))
		glow.append(Vector4(q[4], q[5], q[6], 0.0))
	var near: PackedVector4Array = PackedVector4Array()
	for g in MAX_LAMPS / 4:
		var x: Array = [Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO]
		for k in 4:
			var q: Vector4 = at[g * 4 + k]
			for c in 4:
				x[c][k] = q[c] if c < 3 else q.w * q.w
		near.append_array(PackedVector4Array(x))
	return {"k_lamps": mini(most, L.size()), "k_hands": hands, "k_lamp": at, "k_glow": glow, "k_near": near}


var keeps_ground: bool = true    ## the ground is painted once and looked up afterwards (Carpet)
var _rolled: Array = []          ## for what the camera saw, the last time
var _opened: bool = false        ## a place has just come on stage: nobody sees it yet

## the sheet of the ground rolls after the camera; it waits for the shadows that lie on it
func _roll_carpet(dancing: bool) -> void:
	var c: Carpet = place.carpet if place != null else null
	if c == null or _aimed.is_empty() or _still_age >= 0 and _still_age < 2:
		return
	if dancing or not keeps_ground or PaceManager.tier == 0:       # (who can paint everything for every picture does)
		c.spoil()
		return
	if c.ready and is_same(_rolled, _aimed):
		return
	_rolled = _aimed
	c.lamps = lamps
	var k: float = _screen_scale((_aimed[3] as Vector2).y)
	c.roll(float(_aimed[2]) * k, (_aimed[3] as Vector2) * k, focus, _opened)
	_opened = false


var _lit_by: Array = []          ## from where, and with which lamps in hand, the lamps were last chosen

## Every lamp costs a little in every dot, near it or not: only those that reach what the camera sees are lit, and of these
## the eight nearest to what she looks at. (A step of the camera is a quarter of a tile: nobody sees them being chosen)
func _choose_lamps(dancing: bool) -> void:
	var here: Array = [(focus * 4.0).round(), sees, extra_lamps]
	if here == _lit_by and not dancing:
		return
	_lit_by = here.duplicate(true)
	var hands: Array = extra_lamps
	var L: Array = lamps
	if is_instance_valid(_camera):
		var walls: Array[Plane] = _camera.get_frustum()
		var in_sight: Callable = func(q: Array) -> bool:
			var c: Vector3 = Vector3(q[0], q[2], q[1])
			for w in walls:
				if w.distance_to(c) > float(q[3]) + 0.45:
					return false
			return true
		L = L.filter(in_sight)
		hands = hands.filter(in_sight)
	if L.size() + hands.size() > MAX_LAMPS:
		var c: Vector2 = Vector2(focus.x, focus.z)
		L.sort_custom(func(p: Array, q: Array) -> bool: return Vector2(p[0], p[1]).distance_squared_to(c) < Vector2(q[0], q[1]).distance_squared_to(c))
	Easel.shine(lamp_look(hands + L, MAX_LAMPS, hands.size()))


static func sun_axes(sun: Vector3) -> Basis:
	var z: Vector3 = hv(sun)
	var x: Vector3 = Vector3.UP.cross(z).normalized()
	return Basis(x, z.cross(x), z)


## from the world (game's axes) to the picture of the shadows
static func sun_matrix(b: Basis, c: Vector3, half: Vector2, deep: float) -> Projection:
	var X: Vector3 = hv(b.x) / (2.0 * half.x)
	var Y: Vector3 = -hv(b.y) / (2.0 * half.y)
	var Z: Vector3 = -hv(b.z) / (2.0 * deep)
	var o: Vector3 = hv(c)
	return Projection(Vector4(X.x, Y.x, Z.x, 0), Vector4(X.y, Y.y, Z.y, 0), Vector4(X.z, Y.z, Z.z, 0),
		Vector4(0.5 - X.dot(o), 0.5 - Y.dot(o), 0.5 - Z.dot(o), 1))


func take_still() -> void:
	if place == null or light.is_empty():
		return
	var s: Array = light["sun"]
	var b: Basis = sun_axes(Vector3(s[0], s[1], s[2]).normalized())
	var half: float = place.size.length() * 0.6
	var deep: float = half * 1.6
	var c: Vector3 = Vector3(place.size.x * 0.5, 0.0, place.size.y * 0.5)
	_still_cam.size = 2.0 * half
	_still_cam.far = 2.0 * deep
	_still_cam.transform = Transform3D(b, c + b.z * deep)
	# this picture keeps how high things are, not how deep: what is nearer to the sun, on each of its rays, is higher
	var tall: Vector2 = place.tallness()
	_m0 = sun_matrix(b, c, Vector2(half, half), deep)
	for k in 3:
		_m0[k].z = 1.0 / (tall.y - tall.x) if k == 2 else 0.0
	_m0.w.z = -tall.x / (tall.y - tall.x)
	var steep: float = STEEP * (tall.y - tall.x)
	Easel.shine({"k_in": _m0, "k_out": _m0.inverse(), "k_melt": steep})
	(_melt_rect.material as ShaderMaterial).set_shader_parameter("steep", steep)
	var m: ShaderMaterial = _above_rect.material as ShaderMaterial
	_above_vp.size = place.above_size
	_above_rect.size = Vector2(place.above_size)
	var g: Array[ShaderMaterial] = place.ground_materials()
	m.set_shader_parameter("f0", place.fields_land)
	m.set_shader_parameter("f2", place.fields_ao)
	m.set_shader_parameter("sun", _m0)
	m.set_shader_parameter("frame", g[0].get_shader_parameter("frame"))
	m.set_shader_parameter("frame_above", g[0].get_shader_parameter("frame_above"))
	var w: float = 2.0 * half
	m.set_shader_parameter("soft", Vector4(0.17 / w, (tall.y - tall.x) / (float(s[2]) / Vector3(s[0], s[1], s[2]).length()) * 0.085 / w, 0.035 / w, float(still_size)))
	m.set_shader_parameter("level", place.levels)
	_still_vp.size = Vector2i(still_size, still_size)
	for v: SubViewport in [_still_vp, _melt_vp, _above_vp]:
		v.render_target_update_mode = SubViewport.UPDATE_ONCE
	if place.water != null:
		_pool_vp.size = place.water.dip(_pool_rect.material as ShaderMaterial, _above_vp.get_texture(), g[0].get_shader_parameter("frame_above"))
		_pool_rect.size = Vector2(_pool_vp.size)
		_pool_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	place.throw_shade(true)
	_still_age = 0


func _process(delta: float) -> void:
	if not frozen:
		time += delta
	now = time
	if _still_age >= 0:
		_still_age += 1
		if _still_age > 3:                 # it was only needed to make the others: nineteen megabytes go back
			_still_vp.size = Vector2i(2, 2)
			_still_age = -1
			if place != null:
				place.throw_shade(false)
	if light.is_empty():
		return
	# the lamps nearest to what she sees (some of them dance: eight moments a second)
	var reel: Array = light.get("film", [])
	if not reel.is_empty():
		var u: float = fposmod(time * 8.0, float(reel.size()))
		var a: Array = reel[int(u)]
		var b: Array = reel[(int(u) + 1) % reel.size()]
		lamps = a.duplicate(true)
		for k in lamps.size():
			for c in 7:
				lamps[k][c] = lerpf(a[k][c], b[k][c], fposmod(u, 1.0))
	if Easel.lamps:
		_choose_lamps(not reel.is_empty())
	_tell("r3_env", Vector4(5.6 * reach + _begin, 0.0, time, 0.0))
	if gust != _told_gust and Easel.hand != null:
		_told_gust = gust
		Easel.hand.world("gust", gust)
		var w: Array = light["wind"]
		_tell("r3_wind", Vector4(w[0], w[1], float(w[2]) * gust, float(w[3]) * gust))
	_roll_carpet(not reel.is_empty())
	_turn = (_turn + 1) % every
	var wet: bool = place != null and place.water != null
	var paint: bool = (move_size > 0 or _soft_clouds.visible or wet) and not resting and _turn == 0
	_soft_vp.render_target_update_mode = SubViewport.UPDATE_ONCE if paint else SubViewport.UPDATE_DISABLED
	_ripple_vp.render_target_update_mode = SubViewport.UPDATE_ONCE if paint and wet else SubViewport.UPDATE_DISABLED
	_move_vp.render_target_update_mode = SubViewport.UPDATE_ONCE if paint and move_size > 0 else SubViewport.UPDATE_DISABLED
	var aimed: Array = [focus, sees, light["sun"], _m0, _soft_vp.size]
	if paint and aimed != _moon:
		var s: Array = light["sun"]
		var b: Basis = sun_axes(Vector3(s[0], s[1], s[2]).normalized())
		if absf(sees.x / sees.y - _shape.x / _shape.y) > 0.02 * sees.x / sees.y:       # the phone was turned
			_shape_moving()
		var hold: Vector3 = ground_seen(sees)
		# the top of that picture points where the top of the screen does
		var away: Vector2 = Vector2(b.x.dot(AWAY), b.y.dot(AWAY))
		b = b.rotated(b.z, away.angle() - PI * 0.5)
		var side: Vector2 = Vector2(absf(b.x.dot(ACROSS)) * hold.x, b.y.dot(AWAY) * hold.y + absf(b.y.dot(ACROSS)) * hold.x)
		var m: Vector2 = Vector2(_move_vp.size)
		var half: Vector2 = Vector2(maxf(side.x, side.y * m.x / m.y), maxf(side.y, side.x * m.y / m.x))
		var deep: float = maxf(half.x, half.y) * 1.7
		# whole dots at a time, so that the edges do not crawl
		var o: Vector3 = Vector3(focus.x, 0.0, focus.z) + AWAY * hold.z
		var dot: float = 2.0 * half.y / m.y
		o = b * Vector3(snappedf(b.x.dot(o), dot), snappedf(b.y.dot(o), dot), b.z.dot(o))
		_move_cam.size = 2.0 * half.y
		_move_cam.far = 2.0 * deep
		_move_cam.transform = Transform3D(b, o + b.z * deep)
		var m1: Projection = sun_matrix(b, o, half, deep)
		_tell("r3_m1", m1)
		# from the picture of the still ones to this one, a little nearer to the sun, so that nothing shades itself
		var m10: Projection = m1 * _m0.inverse()
		m10.w.z -= 0.0015
		_tell("r3_m10", m10)
		# the same on the ground itself, without the room for the tall
		var q: Vector2 = Vector2(hold.x - 0.9, hold.y) * SQRT2
		var c2: Vector2 = Vector2(focus.x - focus.z, focus.x + focus.z - hold.z * SQRT2)
		var s2: Vector2 = 2.0 * q / Vector2(_soft_vp.size)
		c2 = c2.snapped(s2) - q
		var soft: Vector4 = Vector4(c2.x, c2.y, 0.5 / q.x, 0.5 / q.y)
		_tell("r3_soft", soft)
		if wet:
			# all the water that the screen shows, whatever the zoom; the sea lies lower than a river
			var up: Vector4 = Carpet._span(1.0, sees * 2.0, focus)
			var low: Vector4 = Carpet._span(1.0, sees * 2.0, focus, maxf(0.0, -minf(place.levels.x, place.levels.y)))
			var from: Vector2 = Vector2(minf(up.x, low.x), minf(up.y, low.y)) - Vector2(0.2, 0.2)
			var much: Vector2 = (Vector2(maxf(up.x + up.z, low.x + low.z), maxf(up.y + up.w, low.y + low.w)) + Vector2(0.2, 0.2) - from) * SQRT2
			from = (from * SQRT2).snapped(much / Vector2(_ripple_vp.size))
			var pool: Vector4 = Vector4(from.x, from.y, 1.0 / much.x, 1.0 / much.y)
			_tell("r3_pool", pool)
			(_ripples.material as ShaderMaterial).set_shader_parameter("ground", pool)
		var sm: ShaderMaterial = _soft_veil.material as ShaderMaterial
		sm.set_shader_parameter("sun", m1)
		sm.set_shader_parameter("ground", soft)
		(_soft_clouds.material as ShaderMaterial).set_shader_parameter("ground", soft)
		sm.set_shader_parameter("stride", Vector2(Vector3(m1.x.x, m1.y.x, m1.z.x).length(), Vector3(m1.x.y, m1.y.y, m1.z.y).length()))
		_veil = PackedFloat32Array([c2.x, c2.y, 2.0 * q.x, 2.0 * q.y, float(_soft_vp.size.x), float(_soft_vp.size.y)])
		_moon = [focus, sees, light["sun"], _m0, _soft_vp.size]
	if paint and move_size > 0 and not _veil.is_empty():
		var parts: Variant = Easel.hand.veil(_veil, Easel.throwers())
		if parts != null:
			_soft_veil.multimesh.buffer = parts


## the camera of the web version: straight across the tiles, gentle perspective whatever the zoom.
## px: how many screen dots a tile takes (S3 at scale one); size: the screen, in the same dots
func aim(cam: Camera3D, target: Vector3, px: float, size: Vector2) -> void:
	var is_there: Array = [cam, target, px, size, get_viewport().get("size") if is_inside_tree() else null]
	if is_there == _aimed:
		return
	_aimed = is_there
	_camera = cam
	focus = target
	sees = size * 0.5 / px
	var hold: Vector3 = ground_seen(sees)
	Easel.eye = PackedFloat32Array([target.x, target.z, hold.x, hold.y + hold.z])
	reach = maxf(sees.x, sees.y)
	var D: float = 5.6 * reach
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.fov = rad_to_deg(2.0 * atan(size.y * 0.5 / px / D))
	cam.near = maxf(0.5, D - 26.0)
	cam.far = D + 90.0
	cam.look_at_from_position(target + EYE * D, target, Vector3.UP)
	if place != null:
		place.look(target, sees, D)
	# how sharp the grain of the ground is read: its dots against the screen's
	var dots: float = px * 0.625 * _screen_scale(size.y)
	_tell("r3_lod", Vector4(log(256.0 / dots) / log(2.0), 0, 0, 0))


var _camera: Camera3D = null     ## the one that looks at the place
var _aimed: Array = []           ## where it was left (somebody who stands still sees the same)


## real dots for each of the dots the camera counts in
func _screen_scale(high: float) -> float:
	var vp: Viewport = get_viewport()
	if vp == null or high <= 0.0:
		return 1.0
	return vp.get_visible_rect().size.y / high * vp.get_final_transform().get_scale().y * vp.scaling_3d_scale
