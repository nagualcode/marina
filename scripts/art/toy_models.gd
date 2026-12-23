class_name ToyModels
extends RefCounted
## The small things of the game (res://art/toys): what goes in the bag, the star over a head, clouds, the suitcase.


static func toy(what: String) -> MeshInstance3D:
	var path: String = "res://art/toys/%s.res" % what
	if not ResourceLoader.exists(path):
		push_warning("No toy called '%s'" % what)
		return null
	var n: MeshInstance3D = MeshInstance3D.new()
	n.name = what.capitalize().replace(" ", "")
	n.mesh = load(path) as ArrayMesh
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.layers = 1 | ArtStage.MOVES
	return n


static func item(id: String) -> MeshInstance3D:
	return toy("item_" + id)


## the same thing under the photographer's lamps, for icons and cards
static func in_studio(n: MeshInstance3D) -> MeshInstance3D:
	if n == null:
		return null
	n.layers = 1
	for s in n.mesh.get_surface_count():
		var m: ShaderMaterial = n.mesh.surface_get_material(s) as ShaderMaterial
		if m != null and m.shader.resource_path.ends_with("/mover.gdshader"):
			var d: ShaderMaterial = m.duplicate() as ShaderMaterial
			d.shader = preload("res://shaders/toy/mover_studio.gdshader")
			n.set_surface_override_material(s, d)
	return n
