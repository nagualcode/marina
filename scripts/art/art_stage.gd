class_name ArtStage
extends Node3D
## The toy diorama's lamp room: sun, sky and haze of each place, one picture of the shadows that stay still
## (taken once), a small one of those that move, and the picture from above that gives the ground its soft shade.
## Everything speaks to the shaders in shaders/toy through the r3_* globals.

signal place_ready

const STILL: int = 1 << 10      ## layer of what throws a still shadow
const MOVES: int = 1 << 11      ## layer of what throws a moving one
const S3: float = 45.254834     ## pixels to a tile at scale one, in the numbers of the web version
const EYE: Vector3 = Vector3(0.5519801, 0.625, 0.5519801)   ## from the ground towards the camera
const MAX_LAMPS: int = 8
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
var move_size: int = 768         ## the longer side of the picture of what moves
var shadows: bool = true
var every: int = 1               ## the moving shadows are painted once for this many pictures
var _turn: int = -1
var _told_gust: float = -1.0
var _shape: Vector2 = Vector2.ONE

var _still_vp: SubViewport
var _still_cam: Camera3D
var _still_age: int = -1         ## pictures since the still shadows were taken
var _pair_vp: SubViewport
var _pair_rect: ColorRect
var _above_vp: SubViewport
var _above_rect: ColorRect
var _move_vp: SubViewport
var _move_cam: Camera3D
var _soft_vp: SubViewport
var _soft_rect: ColorRect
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
	add_child(_above_vp)
	_pair_vp = _flat_viewport("Pairs", preload("res://shaders/toy/pairs.gdshader"))
	_pair_rect = _pair_vp.get_child(0) as ColorRect
	_above_vp.add_child(_pair_vp)
	_still_vp = _deep_viewport("StillShadows")
	_still_cam = _sun_camera(_still_vp, STILL)
	_pair_vp.add_child(_still_vp)
	_soft_vp = _flat_viewport("SoftShadows", preload("res://shaders/toy/soft.gdshader"))
	_soft_rect = _soft_vp.get_child(0) as ColorRect
	add_child(_soft_vp)
	_move_vp = _deep_viewport("MovingShadows")
	_move_vp.mesh_lod_threshold = 1.7                    # it is looked at out of focus
	_move_cam = _sun_camera(_move_vp, MOVES)
	_soft_vp.add_child(_move_vp)
	PaceManager.watch(_move_vp)
	PaceManager.watch(_soft_vp)
	(_soft_rect.material as ShaderMaterial).set_shader_parameter("deep", _move_vp.get_texture())
	(_pair_rect.material as ShaderMaterial).set_shader_parameter("raw", _still_vp.get_texture())
	(_above_rect.material as ShaderMaterial).set_shader_parameter("deep", _pair_vp.get_texture())
	_resize_pictures()
	Easel.field(0, self)


func _exit_tree() -> void:
	Easel.eye = PackedFloat32Array([0.0, 0.0, 99.0, 99.0])
	PaceManager.unwatch(_move_vp)
	PaceManager.unwatch(_soft_vp)
	# nobody may go on looking at pictures that are gone
	_tell("r3_shadow0", null)
	_tell("r3_shadow1", null)
	_tell("r3_shadow2", null)


func _flat_viewport(n: String, sh: Shader) -> SubViewport:
	var v: SubViewport = SubViewport.new()
	v.name = n
	v.disable_3d = true
	v.transparent_bg = true
	v.render_target_update_mode = SubViewport.UPDATE_DISABLED
	var r: ColorRect = ColorRect.new()
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = sh
	r.material = m
	v.add_child(r)
	return v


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
	RenderingServer.global_shader_parameter_set(n, v)


func _resize_pictures() -> void:
	_pair_vp.size = Vector2i(still_size, still_size)
	_pair_rect.size = Vector2(still_size, still_size)
	_tell("r3_shz", Vector4(still_size, 1.0 / still_size, 0.0, 0.0))
	_tell("r3_shadow0", _pair_vp.get_texture())
	_shape_moving()


## The moving shadows are taken only where the screen looks, so their pictures have its shape: narrow for a phone
## upright. Half the dots of a square one, and nobody who stands out of sight is painted in it.
func _shape_moving() -> void:
	var hold: Vector3 = ground_seen(sees * 5.0 / maxf(sees.x, sees.y))          # at the usual distance
	var a: float = hold.x / hold.y
	var side: Vector2 = Vector2(minf(1.0, a), minf(1.0, 1.0 / a))
	var m: Vector2i = Vector2i.ONE * 2
	var q: Vector2i = m
	if move_size > 0:
		m = Vector2i((side * float(move_size) / 16.0).ceil()) * 16
		q = Vector2i((side * float(move_size) * 0.8333 / 16.0).ceil()) * 16
	if _move_vp.size != m or _soft_vp.size != q:
		_move_vp.size = m
		_soft_vp.size = q
		_soft_rect.size = Vector2(q)
	_tell("r3_shadow1", _move_vp.get_texture())
	_tell("r3_shadow2", _soft_vp.get_texture())
	_tell("r3_shm", Vector4(m.x, m.y, 1.0 / m.x, 1.0 / m.y))
	_shape = sees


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
	add_child(place)
	var mats: Array[ShaderMaterial] = place.ground_materials()
	for m in mats:
		m.set_shader_parameter("above", _above_vp.get_texture())
	apply_flags(flags)
	_turn = -1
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
	set_light(place.light_for(flags))
	take_still()


func set_light(l: Dictionary) -> void:
	light = l
	var s: Array = l["sun"]
	var sun: Vector3 = Vector3(s[0], s[1], s[2]).normalized()
	_tell("r3_sun", sun)
	for q in [["r3_sunc", "sunC"], ["r3_sky", "sky"], ["r3_gnd", "gnd"], ["r3_fogc", "fogC"]]:
		var a: Array = l[q[1]]
		_tell(q[0], Vector3(a[0], a[1], a[2]))
	lamps = l.get("lamps", [])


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
	_m0 = sun_matrix(b, c, Vector2(half, half), deep)
	_tell("r3_m0", _m0)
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
	m.set_shader_parameter("soft", Vector4(0.17 / w, 3.2 * half * 0.085 / w, 0.035 / w, float(still_size)))
	m.set_shader_parameter("level", place.levels)
	_still_vp.size = Vector2i(still_size, still_size)
	for v: SubViewport in [_still_vp, _pair_vp, _above_vp]:
		v.render_target_update_mode = SubViewport.UPDATE_ONCE
	_still_age = 0


func _process(delta: float) -> void:
	if not frozen:
		time += delta
	now = time
	if _still_age >= 0:
		_still_age += 1
		if _still_age > 3:                 # it was only needed to make the other two: nineteen megabytes go back
			_still_vp.size = Vector2i(2, 2)
			_still_age = -1
	if light.is_empty():
		return
	var f: Array = light["fog"]
	var D: float = 5.6 * reach
	_tell("r3_fog", Vector4(D + 7.0 * float(f[0]), f[1], f[2], f[3]))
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
	var L: Array = lamps + extra_lamps
	var c: Vector2 = Vector2(focus.x, focus.z)
	if L.size() > MAX_LAMPS:
		L.sort_custom(func(p: Array, q: Array) -> bool: return Vector2(p[0], p[1]).distance_squared_to(c) < Vector2(q[0], q[1]).distance_squared_to(c))
	var n: int = mini(MAX_LAMPS, L.size())
	for k in n:
		var q: Array = L[k]
		_tell("r3_l%d" % k, Vector4(q[0], q[1], q[2], q[3]))
		_tell("r3_c%d" % k, Vector4(q[4], q[5], q[6], 0.0))
	_tell("r3_env", Vector4(light["cloud"], 1.0 if shadows else 0.0, time, n))
	if gust != _told_gust and Easel.hand != null:
		_told_gust = gust
		Easel.hand.world("gust", gust)
	var w: Array = light["wind"]
	_tell("r3_wind", Vector4(w[0], w[1], float(w[2]) * gust, float(w[3]) * gust))
	var moving: bool = shadows and move_size > 0 and not resting
	_tell("r3_view", Vector4(EYE.x, EYE.z, EYE.y, 1.0 if moving else 0.0))
	_turn = (_turn + 1) % every
	var paint: bool = moving and _turn == 0
	_move_vp.render_target_update_mode = SubViewport.UPDATE_ONCE if paint else SubViewport.UPDATE_DISABLED
	_soft_vp.render_target_update_mode = _move_vp.render_target_update_mode
	if paint:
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
		_tell("r3_m1", sun_matrix(b, o, half, deep))
		# the same on the ground itself, without the room for the tall
		var q: Vector2 = Vector2(hold.x - 0.9, hold.y) * SQRT2
		var c2: Vector2 = Vector2(focus.x - focus.z, focus.x + focus.z - hold.z * SQRT2)
		var s2: Vector2 = 2.0 * q / Vector2(_soft_vp.size)
		c2 = c2.snapped(s2) - q
		_tell("r3_soft", Vector4(c2.x, c2.y, 0.5 / q.x, 0.5 / q.y))


## the camera of the web version: straight across the tiles, gentle perspective whatever the zoom.
## px: how many screen dots a tile takes (S3 at scale one); size: the screen, in the same dots
func aim(cam: Camera3D, target: Vector3, px: float, size: Vector2) -> void:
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
	# how sharp the grain of the ground is read: its dots against the screen's
	var dots: float = px * 0.625 * _screen_scale(size.y)
	_tell("r3_lod", Vector4(log(256.0 / dots) / log(2.0), 0, 0, 0))


## real dots for each of the dots the camera counts in
func _screen_scale(high: float) -> float:
	var vp: Viewport = get_viewport()
	if vp == null or high <= 0.0:
		return 1.0
	return vp.get_visible_rect().size.y / high * vp.get_final_transform().get_scale().y * vp.scaling_3d_scale
