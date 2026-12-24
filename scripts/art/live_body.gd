class_name LiveBody
extends MeshInstance3D
## Something that is drawn afresh for every picture: somebody, a toy that moves by itself, the moving things of a place,
## a page. It is a single mesh whose parts read where they are from the table of the easel (shaders/toy/live).

var id: int = -1
var studio: PhotoStudio = null           ## under whose lamps it stands (null: the sun of the place)
var mats: Dictionary = {}                ## kind of surface -> its material
var ghost: bool = false                  ## a soft shape of it shows through what stands before it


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
		for k: String in ["plain", "glass", "walls"] if kind == "page" else ["plain", "glass"]:
			material(k)
	else:
		layers = 1 | ArtStage.MOVES
	id = Easel.hand.raise(kind, what, opts) if Easel.hand != null else -1
	Easel.take(self)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		Easel.leave(self)


func material(kind: String) -> ShaderMaterial:
	var sh: String = str((Easel.STUDIO if studio != null else Easel.WORLD)[kind])
	if not mats.has(sh):
		var m: ShaderMaterial = ShaderMaterial.new()
		m.shader = load("res://shaders/toy/%s.gdshader" % sh) as Shader
		if kind == "glass":
			m.render_priority = 1
		elif ghost:
			m.next_pass = _shade()
		mats[sh] = m
	return mats[sh] as ShaderMaterial


func materials() -> Array[ShaderMaterial]:
	var out: Array[ShaderMaterial] = []
	out.assign(mats.values())
	return out


## is there anybody to look at it now?
func wanted() -> bool:
	if not is_visible_in_tree():
		return false
	if studio != null:
		return studio.painting()
	return not ArtStage.resting


## what changed: where its lines begin, its mesh, how far it reaches
func take_shape(c: Dictionary) -> void:
	if c.has("mesh"):
		Easel.fill(mesh as ArrayMesh, c["mesh"], material)
	if c.has("box"):
		custom_aabb = c["box"]
	for m: ShaderMaterial in mats.values():
		m.set_shader_parameter("first", int(c["first"]))
		if m.next_pass != null:
			(m.next_pass as ShaderMaterial).set_shader_parameter("first", int(c["first"]))


func _shade() -> ShaderMaterial:
	var g: ShaderMaterial = ShaderMaterial.new()
	g.shader = preload("res://shaders/toy/live_ghost.gdshader")
	g.render_priority = 3
	return g


func show_through() -> void:
	ghost = true
	for sh: String in mats:
		if sh in ["live", "live_skin"] and (mats[sh] as ShaderMaterial).next_pass == null:
			(mats[sh] as ShaderMaterial).next_pass = _shade()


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
	if id >= 0 and not Easel.busy:
		Easel.hand.step(id, delta, speed, global_transform)
