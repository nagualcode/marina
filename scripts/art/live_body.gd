class_name LiveBody
extends MeshInstance3D
## Something that is drawn afresh for every picture: somebody, a toy that moves by itself, the moving things of a place,
## a page. It is a single mesh whose parts read where they are from the table of the easel (shaders/toy/live).

var id: int = -1
var studio: SubViewport = null           ## the PhotoStudio under whose lamps it stands (null: the sun of the place)
var ghost: bool = false                  ## a soft shape of it shows through what stands before it
var _turn: int = -1                      ## the last time it was drawn (Easel._turn), and the time before
var _last: int = -1
var _first: int = -1                     ## where its lines begin in the table
var _up: bool = false                    ## are they there now?
var _kinds: PackedStringArray = PackedStringArray()     ## of each surface of its mesh
var _dark: MeshInstance3D = null         ## what throws its shadow on the place: much simpler, and only the sun sees it


## kind: someone, thing, movers, air, page, set (see f_raise in nativo/src/mao.cpp)
func start(kind: String, what: String, opts: Dictionary = {}) -> void:
	if id >= 0:
		Easel.leave(self)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not mesh is ArrayMesh:
		mesh = ArrayMesh.new()
	layers = 1
	if studio != null:
		opts["world"] = studio.world
	elif _dark == null:
		_dark = MeshInstance3D.new()
		_dark.name = "Dark"
		_dark.mesh = ArrayMesh.new()
		_dark.layers = Easel.MOVES
		_dark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_dark)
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
	return not Easel.resting


## what changed: where its lines begin, its mesh, how far it reaches
func take_shape(c: Dictionary) -> void:
	if c.has("mesh"):
		_kinds.clear()
		var seen: Array = []
		var dark: Array = []
		for q: Dictionary in c["mesh"]:
			if str(q["kind"]) == "shade":
				dark.append(q)
				continue
			_kinds.append(str(q["kind"]))
			seen.append(q)
		Easel.fill(mesh as ArrayMesh, seen, material)
		if _dark != null:
			Easel.fill(_dark.mesh as ArrayMesh, dark, Easel.shade_material)
	if c.has("box"):
		custom_aabb = c["box"]
		if _dark != null:
			_dark.custom_aabb = custom_aabb
	if _first != int(c["first"]):
		_first = int(c["first"])
		_up = false


func draw_in(turn: int) -> void:
	_last = _turn
	_turn = turn


func drawn_in(turn: int) -> bool:
	return _turn == turn or _last == turn


## the table that is about to be used has its lines, or not
func show_up(on: bool) -> void:
	if on and _first < 0 or on == _up:
		return
	_up = on
	set_instance_shader_parameter("first", _first if on else -1)
	if _dark != null:
		_dark.set_instance_shader_parameter("first", _first if on else -1)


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


## life goes on: how long since the last time, how fast the ground runs under the feet (the hand is told with the next picture)
var since: float = 0.0
var speed: float = 0.0

func step(delta: float, how_fast: float) -> void:
	since += delta
	speed = how_fast
