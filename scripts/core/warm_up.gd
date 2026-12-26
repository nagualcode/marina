class_name WarmUp
extends Node
## A graphics card gets each way of painting ready the first time it meets it, and that takes long enough to make a stroll
## stumble: the first word of a talk, the first puff of dust... So all of them are met here, one for each picture, in a
## corner nobody sees, while one looks at the book of the title screen and nothing moves; whoever goes into a chapter before
## that is over finds the rest being done behind the marks of the paws (Veil). What was made is kept by the device for the
## next time. The scene of the world, with all its stories, is read here too, by another thread.
## The ground is painted differently in each place, and lamps change everything: those are met under the curtain that
## falls between two places (ArtStage.open_place).

## the ones that paint things alone, those that paint crowds of them, and the flat ones
const ALONE: PackedStringArray = ["toy/block_paint", "toy/block_paint FAR", "toy/block_leaf", "toy/block_leaf FAR", "toy/block_walls", "toy/block_stone", "toy/block_glass", "toy/water", "toy/water_edge", "toy/sea", "toy/live", "toy/live_skin", "toy/live_glass", "toy/live_ghost", "toy/live_studio", "toy/live_skin_studio", "toy/live_walls_studio", "toy/live_glass_studio", "toy/mover", "toy/mover_skin", "toy/mover_glass", "toy/sprite", "toy/backdrop", "toy/shade_block", "toy/shade_live", "toy/shade_ground", "toy/ground_look", "toy/ground_look_edge", "lens/contact"]
const CROWDS: PackedStringArray = ["toy/mover", "toy/mover_skin", "toy/sprite", "toy/spark", "toy/feet", "toy/shade_crowd"]
const FLAT: PackedStringArray = ["lens/lens", "lens/lens PLAIN", "lens/small", "lens/melt", "lens/blur", "toy/soft", "toy/clouds", "toy/ripple", "ui/still_world", "ui/picture", "ui/map_paper", "ui/leaf", "ui/table"]
const SKY: String = "toy/sky"
## what is painted as soon as a place opens is met right there, under the curtain
const CURTAIN: PackedStringArray = ["toy/above", "toy/melt_still", "toy/pool", "toy/night", "toy/planet", "toy/planet_there", "toy/stars"]
## each place has its own
const GROUND: PackedStringArray = ["toy/ground_plain", "toy/ground_path", "toy/ground", "toy/ground_edge", "toy/ground_side", "toy/ground_rim", "toy/ground_under", "toy/ground_sheet"]
## those that lamps change
const LAMP_ALONE: PackedStringArray = ["toy/block_paint", "toy/block_leaf", "toy/block_glass", "toy/live", "toy/live_skin", "toy/live_glass", "toy/mover", "toy/mover_skin", "toy/mover_glass"]
const LAMP_CROWDS: PackedStringArray = ["toy/mover", "toy/mover_skin"]

static var here: WarmUp = null
static var _lamps_met: bool = false

var done: bool = false
var asked: String = ""                ## the scene that is being read
var _scene: PackedScene = null
var _rest: float = 0.0
var _k: int = 0
var _all: Array[Array] = []
var _corner: SubViewport
var _last: Node = null


static func of(tree: SceneTree) -> WarmUp:
	if not is_instance_valid(here):
		here = WarmUp.new()
		here.name = "WarmUp"
		tree.root.add_child.call_deferred(here)
	return here


func _init() -> void:
	done = DisplayServer.get_name() == "headless"


func _ready() -> void:
	if done:
		return
	for q: String in ALONE:
		if q != "lens/contact" or OS.get_processor_count() > 4:          # (the shade where things touch is only for who may have strength to spare)
			_all.append([q, 0])
	for q: String in CROWDS:
		_all.append([q, 1])
	for q: String in FLAT:
		_all.append([q, 2])
	_all.append([SKY, 3])
	_corner = _make_corner()
	add_child(_corner)


## what the lists above call "name" or "name SOMETHING MORE"
static func way(q: String) -> Shader:
	return Easel.shader(q.get_slice(" ", 0), q.substr(q.find(" ") + 1) if q.contains(" ") else "")


## the next scene, with everything it needs
func read(path: String) -> void:
	if asked != path:
		asked = path
		_scene = null
		ResourceLoader.load_threaded_request(path, "", true)


func ready_for(path: String) -> bool:
	return done and asked == path and (_scene != null or ResourceLoader.load_threaded_get_status(path) != ResourceLoader.THREAD_LOAD_IN_PROGRESS)


## (it stays at hand: who goes back to the book and into a chapter again does not wait)
func what_was_read(path: String) -> PackedScene:
	if _scene == null:
		_scene = ResourceLoader.load_threaded_get(path) as PackedScene
	return _scene


## one more of them if the last one is over, and then a rest as long as half the time it took: fingers and keys are heard in between
func breathe(delta: float) -> void:
	if done:
		return
	if _last != null and _rest <= 0.0:
		_rest = minf(delta * 0.5, 0.2)
	_rest -= delta
	if _last == null or _rest <= 0.0:
		step()


## one more of them; true when there are none left
func step() -> bool:
	if done:
		return true
	if _corner == null:
		return false
	if _last != null:
		_last.queue_free()
		_last = null
	if _k >= _all.size():
		_corner.render_target_update_mode = SubViewport.UPDATE_DISABLED
		done = true
		return true
	_last = _meet(_corner, way(str(_all[_k][0])), int(_all[_k][1]))
	_corner.render_target_update_mode = SubViewport.UPDATE_ONCE
	_k += 1
	return false


## under the curtain: all the ways of painting that lamps change (only the first time), and the ground of this place by night
static func lamps(where: Node, ground: Array[Shader]) -> void:
	if DisplayServer.get_name() == "headless" or _lamps_met and ground.is_empty():
		return
	var c: SubViewport = _make_corner()
	for s: Shader in ground:
		_meet(c, s, 0)
	if not _lamps_met:
		_lamps_met = true
		for q: String in LAMP_ALONE:
			_meet(c, Easel.shader(q, "LAMPS"), 0)
		for q: String in ["toy/block_paint", "toy/block_leaf"]:
			_meet(c, Easel.shader(q, "LAMPS FAR"), 0)
		for q: String in LAMP_CROWDS:
			_meet(c, Easel.shader(q, "LAMPS"), 1)
	where.add_child(c)
	c.render_target_update_mode = SubViewport.UPDATE_ONCE
	for k in 3:
		await RenderingServer.frame_post_draw
	if is_instance_valid(c):
		c.queue_free()


## those that paint on a sheet (Carpet) are met on one of a few dots
static func brush(s: Shader) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = s
	var t: DrawableTexture2D = DrawableTexture2D.new()
	t.setup(4, 4, DrawableTexture2D.DRAWABLE_FORMAT_RGBA8, Color.BLACK, false)
	t.blit_rect(Rect2i(0, 0, 4, 4), Easel.white(), Color.WHITE, 0, m)


static func _make_corner() -> SubViewport:
	var c: SubViewport = SubViewport.new()
	c.name = "Corner"
	c.size = Vector2i(16, 16)
	c.own_world_3d = true
	c.gui_disable_input = true
	c.render_target_update_mode = SubViewport.UPDATE_DISABLED
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	var cam: Camera3D = Camera3D.new()
	cam.name = "Eye"
	cam.position = Vector3(0.0, 0.0, 2.0)
	cam.environment = env
	c.add_child(cam)
	return c


static func _meet(corner: SubViewport, s: Shader, how: int) -> Node:
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = s
	var n: Node = null
	match how:
		0, 1:
			var q: QuadMesh = QuadMesh.new()
			q.material = m
			var g: GeometryInstance3D
			if how == 0:
				g = MeshInstance3D.new()
				(g as MeshInstance3D).mesh = q
			else:
				var mm: MultiMesh = MultiMesh.new()
				mm.transform_format = MultiMesh.TRANSFORM_3D
				mm.mesh = q
				mm.instance_count = 1
				g = MultiMeshInstance3D.new()
				(g as MultiMeshInstance3D).multimesh = mm
			g.extra_cull_margin = 1000.0
			n = g
		2:
			var r: ColorRect = ColorRect.new()
			r.size = Vector2(16, 16)
			r.material = m
			n = r
		3:
			var y: Sky = Sky.new()
			y.sky_material = m
			y.radiance_size = Sky.RADIANCE_SIZE_32
			var env: Environment = (corner.get_node("Eye") as Camera3D).environment
			env.sky = y
			env.background_mode = Environment.BG_SKY
	if n != null:
		corner.add_child(n)
	return n
