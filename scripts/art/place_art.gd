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
@export var grid_more: Dictionary = {}    ## what a flag of the story changes there: cell * 2, plus one if it opens
@export var heights_size: Vector3i = Vector3i.ZERO     ## points across, points down, points to a tile
@export var heights: PackedFloat32Array = PackedFloat32Array()     ## how high one stands on bridges and stairs
@export var above_size: Vector2i = Vector2i.ZERO
@export var levels: Vector2 = Vector2.ZERO
@export var sky_colors: PackedColorArray = PackedColorArray()
@export var fields_ao: Texture2D
@export var fields_land: Texture2D
@export var clouds: Array = []           ## x, y, height, size and pace of the clouds at the edge of the sea

var _clouds: Array[MeshInstance3D] = []


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	_write_words()
	for c: Array in clouds:
		var n: MeshInstance3D = ToyModels.toy("nuvem")
		add_child(n)
		_clouds.append(n)


func _process(_delta: float) -> void:
	var t: float = ArtStage.now
	for k in _clouds.size():
		var c: Array = clouds[k]
		var u: float = fposmod(t * 0.12 + float(c[4]) * 4.0, 14.0) / 14.0
		_clouds[k].position = Vector3(float(c[0]) + u * 14.0 - 7.0, float(c[2]) + sin(t * 0.3 + float(c[4])) * 0.08, float(c[1]))
		_clouds[k].scale = Vector3.ONE * float(c[3]) * clampf(minf(u, 1.0 - u) * 10.0, 0.01, 1.0)


## the names on the signs, in raised letters and in the player's language
func _write_words() -> void:
	var g: Node3D = Node3D.new()
	g.name = "Words"
	add_child(g)
	for w: Dictionary in words:
		if w["img"] == null:
			g.add_child(raised(str(w["t"]), w))
	I18n.language_changed.connect(_say_again)


func _say_again(_lang: String) -> void:
	for n in get_node("Words").get_children():
		((n as MeshInstance3D).mesh as TextMesh).text = I18n.t(str(n.get_meta("text")))


static func raised(text: String, w: Dictionary) -> MeshInstance3D:
	var h: float = float(w["h"])
	var m: Array = w["m"]
	var t: TextMesh = TextMesh.new()
	t.font = UiTheme.get_font()
	t.font_size = 40
	t.pixel_size = absf(h) * 0.769 / 40.0
	t.depth = 0.014
	t.curve_step = 2.0
	t.text = I18n.t(text)
	var c: Array = w["c"]
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = preload("res://shaders/toy/plain.gdshader")
	mat.set_shader_parameter("color", Color(pow(c[0], 1.0 / 2.2), pow(c[1], 1.0 / 2.2), pow(c[2], 1.0 / 2.2)))
	mat.set_shader_parameter("shine", float(w["gl"]))
	mat.set_shader_parameter("glow", float(w["em"]))
	t.material = mat
	var x: Vector3 = Vector3(m[0], m[8], m[4])
	var y: Vector3 = Vector3(m[1], m[9], m[5]) * signf(h)
	var k: float = x.length()
	x = x.normalized()
	y = y.normalized()
	var z: Vector3 = x.cross(y)
	var n: MeshInstance3D = MeshInstance3D.new()
	n.mesh = t
	n.transform = Transform3D(Basis(x * k, y * k, z * k), Vector3(m[3], m[11], m[7]) + z * 0.007 - y * absf(h) * 0.03)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.set_meta("text", text)
	return n


## "a", "!a", "a&!b", "a|b": is this how the story stands?
static func holds(cond: String, flags: Dictionary) -> bool:
	if cond == "":
		return true
	for part in cond.split("|", false):
		var yes: bool = true
		for c in part.split("&", false):
			if c.begins_with("!") == bool(flags.get(c.trim_prefix("!"), false)):
				yes = false
				break
		if yes:
			return true
	return false


func apply_flags(flags: Dictionary) -> void:
	for g: String in ["Still", "Movers"]:
		for n in get_node(g).get_children():
			if n.has_meta("when"):
				(n as Node3D).visible = holds(str(n.get_meta("when")), flags)


## every piece of a moving thing, by the name the story gives it
func movers(prop: String) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	for n in get_node("Movers").get_children():
		if str(n.get_meta("prop", "")) == prop:
			out.append(n as MeshInstance3D)
	return out


func light_for(flags: Dictionary) -> Dictionary:
	var l: Dictionary = lights[""]
	for f: String in lights:
		if f != "" and bool(flags.get(f, false)):
			l = lights[f]
	return l


func ground_materials() -> Array[ShaderMaterial]:
	var out: Array[ShaderMaterial] = []
	for n: String in ["Ground", "Water"]:
		var g: MeshInstance3D = get_node_or_null(n) as MeshInstance3D
		if g != null:
			for k in g.mesh.get_surface_count():
				out.append(g.mesh.surface_get_material(k) as ShaderMaterial)
	return out
