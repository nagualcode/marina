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


const IN_STUDIO: Dictionary = {"mover": "mover_studio", "mover_glass": "mover_glass_studio", "rig": "rig_studio"}

## the same thing under the photographer's lamps, for icons and pages
static func in_studio(n: MeshInstance3D) -> MeshInstance3D:
	if n == null:
		return null
	n.layers = 1
	for s in n.mesh.get_surface_count():
		var m: ShaderMaterial = n.mesh.surface_get_material(s) as ShaderMaterial
		if m == null:
			continue
		var w: String = m.shader.resource_path.get_file().get_basename()
		if IN_STUDIO.has(w):
			var d: ShaderMaterial = m.duplicate() as ShaderMaterial
			d.shader = load("res://shaders/toy/%s.gdshader" % IN_STUDIO[w]) as Shader
			n.set_surface_override_material(s, d)
	return n
