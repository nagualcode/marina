class_name WarmUp
extends Node
## A graphics card gets each way of painting ready the first time it meets it, and that takes long enough to make a stroll
## stumble: the first word of a talk, the first puff of dust... So all of them are met here, one for each picture, in a
## corner nobody sees, while the mark of the studio is on the screen. What was made is kept by the device for the next time.

## the ones that paint things alone, those that paint crowds of them, and the flat ones
const ALONE: PackedStringArray = ["toy/block", "toy/block_skin", "toy/block_walls", "toy/block_glass", "toy/ground", "toy/ground_edge", "toy/ground_side", "toy/water", "toy/live", "toy/live_skin", "toy/live_glass", "toy/live_ghost", "toy/live_studio", "toy/live_walls_studio", "toy/live_glass_studio", "toy/mover", "toy/mover_skin", "toy/mover_glass", "toy/sprite", "toy/backdrop"]
const CROWDS: PackedStringArray = ["toy/solid", "toy/walls", "toy/glass", "toy/mover", "toy/mover_skin", "toy/sprite", "toy/spark", "toy/feet"]
const FLAT: PackedStringArray = ["lens/lens", "lens/small", "lens/melt", "toy/above", "toy/pairs", "toy/soft", "ui/still_world", "ui/picture", "ui/map_paper", "ui/leaf", "ui/table"]
const SKY: String = "toy/sky"

var done: bool = false
var _k: int = 0
var _all: Array[Array] = []
var _corner: SubViewport
var _env: Environment
var _last: Node = null


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		done = true
		return
	for q: String in ALONE:
		_all.append([q, 0])
	for q: String in CROWDS:
		_all.append([q, 1])
	for q: String in FLAT:
		_all.append([q, 2])
	_all.append([SKY, 3])
	_corner = SubViewport.new()
	_corner.size = Vector2i(16, 16)
	_corner.own_world_3d = true
	_corner.gui_disable_input = true
	_corner.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_env = Environment.new()
	_env.background_mode = Environment.BG_COLOR
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	_env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	var cam: Camera3D = Camera3D.new()
	cam.position = Vector3(0.0, 0.0, 2.0)
	cam.environment = _env
	_corner.add_child(cam)
	add_child(_corner)


## one more of them; true when there are none left
func step() -> bool:
	if done:
		return true
	if _last != null:
		_last.queue_free()
		_last = null
	if _k >= _all.size():
		_corner.render_target_update_mode = SubViewport.UPDATE_DISABLED
		done = true
		return true
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = load("res://shaders/%s.gdshader" % _all[_k][0]) as Shader
	match int(_all[_k][1]):
		0, 1:
			var q: QuadMesh = QuadMesh.new()
			q.material = m
			var g: GeometryInstance3D
			if int(_all[_k][1]) == 0:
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
			_last = g
		2:
			var r: ColorRect = ColorRect.new()
			r.size = Vector2(16, 16)
			r.material = m
			_last = r
		3:
			var s: Sky = Sky.new()
			s.sky_material = m
			s.radiance_size = Sky.RADIANCE_SIZE_32
			_env.sky = s
			_env.background_mode = Environment.BG_SKY
	if _last != null:
		_corner.add_child(_last)
	_corner.render_target_update_mode = SubViewport.UPDATE_ONCE
	_k += 1
	return false
