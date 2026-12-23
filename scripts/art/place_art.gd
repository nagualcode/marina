class_name PlaceArt
extends Node3D
## The art of one place, as the studio baked it (tools/art_baker): still shapes, ground, water, light, words.
## Nothing here is drawn by hand: every scene in res://art/places is made again by running the studio.

@export var key: String = ""
@export var size: Vector2 = Vector2.ZERO
@export var cave: bool = false
@export var space: bool = false
@export var sky: bool = false
@export var flat: bool = false
@export var city: bool = false
@export var lights: Dictionary = {}
@export var words: Array = []
@export var trails: Array = []
@export var bounds: Dictionary = {}
@export var grid_size: Vector2i = Vector2i.ZERO
@export var grid_ok: PackedByteArray = PackedByteArray()
@export var above_size: Vector2i = Vector2i.ZERO
@export var levels: Vector2 = Vector2.ZERO
@export var sky_colors: PackedColorArray = PackedColorArray()
@export var fields_ao: Texture2D
@export var fields_land: Texture2D


## "a", "!a", "a&!b": does this moment of the story have it?
static func holds(cond: String, flags: Dictionary) -> bool:
	for c in cond.split("&", false):
		if c.begins_with("!") == bool(flags.get(c.trim_prefix("!"), false)):
			return false
	return true


func apply_flags(flags: Dictionary) -> void:
	for n in get_node("Still").get_children():
		if n.has_meta("when"):
			(n as Node3D).visible = holds(str(n.get_meta("when")), flags)


func light_for(flags: Dictionary) -> Dictionary:
	for f: String in lights:
		if f != "" and bool(flags.get(f, false)):
			return lights[f]
	return lights[""]


func ground_materials() -> Array[ShaderMaterial]:
	var out: Array[ShaderMaterial] = []
	for n: String in ["Ground", "Water"]:
		var g: MeshInstance3D = get_node_or_null(n) as MeshInstance3D
		if g != null:
			for k in g.mesh.get_surface_count():
				out.append(g.mesh.surface_get_material(k) as ShaderMaterial)
	return out
