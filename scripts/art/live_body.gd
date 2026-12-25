class_name LiveBody
extends MeshInstance3D
## Something that is drawn afresh for every picture: somebody, a toy that moves by itself, the moving things of a place,
## a page. It is a single mesh whose parts read where they are from the table of the easel (shaders/toy/live).

var id: int = -1
var studio: PhotoStudio = null           ## under whose lamps it stands (null: the sun of the place)
var ghost: bool = false                  ## a soft shape of it shows through what stands before it
var _kinds: PackedStringArray = PackedStringArray()     ## of each surface of its mesh


## kind: someone, thing, movers, air, page, set (see f_raise in nativo/src/mao.cpp)
func start(kind: String, what: String, opts: Dictionary = {}) -> void:
	if id >= 0:
		Easel.leave(self)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not mesh is ArrayMesh:
		mesh = ArrayMesh.new()
	if studio != null:
		opts["world"] = studio.world
		layers = 1
	else:
		layers = 1 | ArtStage.MOVES
	id = Easel.hand.raise(kind, what, opts) if Easel.hand != null else -1
	Easel.take(self)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		Easel.leave(self)


func material(kind: String) -> ShaderMaterial:
	return studio.material(kind) if studio != null else Easel.material(kind, ghost)


## is there anybody to look at it now?
func wanted() -> bool:
	if not (is_inside_tree() and is_visible_in_tree()):
		return false
	if studio != null:
		return studio.painting()
	return not ArtStage.resting


## what changed: where its lines begin, its mesh, how far it reaches
func take_shape(c: Dictionary) -> void:
	if c.has("mesh"):
		_kinds.clear()
		for q: Dictionary in c["mesh"]:
			_kinds.append(str(q["kind"]))
		Easel.fill(mesh as ArrayMesh, c["mesh"], material)
	if c.has("box"):
		custom_aabb = c["box"]
	set_instance_shader_parameter("first", int(c["first"]))


func show_through() -> void:
	ghost = true
	for k in _kinds.size():
		(mesh as ArrayMesh).surface_set_material(k, material(_kinds[k]))


func tell(what: String, v: Variant) -> void:
	if id >= 0:
		Easel.hand.tell(id, what, v)


func pose(p: String, melt: bool = true) -> void:
	if id >= 0:
		Easel.hand.pose(id, p, melt)


var _at: Transform3D = Transform3D.IDENTITY

## its lights are seen from where it stands
func follow() -> void:
	if global_transform != _at:
		_at = global_transform
		Easel.hand.place(id, _at)


func step(delta: float, speed: float) -> void:
	if id >= 0:
		Easel.hand.step(id, delta, speed, global_transform)
