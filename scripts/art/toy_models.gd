class_name ToyModels
extends RefCounted
## The small things of the game: what goes in the bag, the star over a head, clouds, the suitcase. Those that never move by
## themselves are one mesh, made the first time somebody asks for them; the others are drawn afresh, like people are.


## studio: under whose lamps it will stand (null: the sun of the place)
static func toy(what: String, studio: PhotoStudio = null) -> MeshInstance3D:
	var d: Dictionary = Easel.toy(what)
	if d.is_empty():
		push_warning("No toy called '%s'" % what)
		return null
	if bool(d["alive"]) or studio != null:
		var b: LiveBody = LiveBody.new()
		b.name = what.capitalize().replace(" ", "")
		b.studio = studio
		b.start("thing", what, {"item": d["item"]} if str(d["item"]) != "" else {})
		return b
	var n: MeshInstance3D = MeshInstance3D.new()
	n.name = what.capitalize().replace(" ", "")
	n.mesh = d["mesh"] as ArrayMesh
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.layers = 1 | ArtStage.MOVES
	Easel.throws(n)
	return n


## many copies of the same small thing in a single drawing; whoever asks for them puts them in their places
static func crowd(what: String, most: int, layers: int, colors: bool = false) -> MultiMeshInstance3D:
	var d: Dictionary = Easel.toy(what)
	if d.is_empty():
		return null
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = colors
	mm.mesh = d["mesh"] as ArrayMesh
	mm.instance_count = most
	mm.visible_instance_count = 0
	var n: MultiMeshInstance3D = MultiMeshInstance3D.new()
	n.name = what.capitalize().replace(" ", "")
	n.multimesh = mm
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.layers = layers
	n.custom_aabb = AABB(Vector3(-40, -5, -40), Vector3(120, 40, 120))
	return n


static func item(id: String, studio: PhotoStudio = null) -> MeshInstance3D:
	return toy("item_" + id, studio)
