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

var _clouds: MultiMesh


var _party: bool = false             ## the school is dressed for the party (chapter 5): the blackboard says why


func _ready() -> void:
	set_process(false)
	if Engine.is_editor_hint():
		return
	_write_words()
	I18n.language_changed.connect(func(_lang: String) -> void: _write_words())
	if not clouds.is_empty():
		var n: MultiMeshInstance3D = ToyModels.crowd("nuvem", clouds.size(), 1 | ArtStage.MOVES)
		n.name = "Clouds"
		add_child(n)
		_clouds = n.multimesh
		_clouds.visible_instance_count = clouds.size()
		set_process(true)


func _process(_delta: float) -> void:
	var t: float = ArtStage.now
	for k in clouds.size():
		var c: Array = clouds[k]
		var u: float = fposmod(t * 0.12 + float(c[4]) * 4.0, 14.0) / 14.0
		var s: float = float(c[3]) * clampf(minf(u, 1.0 - u) * 10.0, 0.01, 1.0)
		_clouds.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3(s, s, s)), Vector3(float(c[0]) + u * 14.0 - 7.0, float(c[2]) + sin(t * 0.3 + float(c[4])) * 0.08, float(c[1]))))


## the names on the signs, in raised letters and in the player's language: all of them in one mesh
func _write_words() -> void:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var inks: PackedColorArray = PackedColorArray()
	var more: PackedByteArray = PackedByteArray()
	for w: Dictionary in words:
		if w["img"] != null or w["t"] == "Feliz aniversário!" and not _party:
			continue
		var t: TextMesh = lettering(str(w["t"]), float(w["h"]))
		st.append_from(t, 0, _on_the_sign(w).scaled_local(_to_fit(str(w["t"]), t)))
		var many: int = (t.get_mesh_arrays()[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		var c: Array = w["c"]
		var ink: PackedColorArray = PackedColorArray()
		ink.resize(many)
		ink.fill(Color(sqrt(c[0]), sqrt(c[1]), sqrt(c[2]), float(w["gl"])))
		inks.append_array(ink)
		var own: PackedInt32Array = PackedInt32Array()          # CUSTOM0 of block.gdshader: a light of its own, no pattern, solid, still
		own.resize(many)
		own.fill(roundi(clampf(sqrt(float(w["em"])) * 0.5, 0.0, 1.0) * 255.0) | 255 << 16)
		more.append_array(own.to_byte_array())
	if inks.is_empty():
		return
	var a: Array = st.commit_to_arrays()
	var b: Array = []
	b.resize(Mesh.ARRAY_MAX)
	for k in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_INDEX]:
		b[k] = a[k]
	b[Mesh.ARRAY_COLOR] = inks
	b[Mesh.ARRAY_CUSTOM0] = more
	var m: ArrayMesh = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b, [], {}, Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	m.surface_set_material(0, preload("res://art/mat/block.tres"))
	var n: MeshInstance3D = get_node_or_null("Words") as MeshInstance3D
	if n == null:
		n = MeshInstance3D.new()
		n.name = "Words"
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(n)
	n.mesh = m


static func lettering(text: String, h: float) -> TextMesh:
	var t: TextMesh = TextMesh.new()
	t.font = UiTheme.get_font()
	t.font_size = 40
	t.pixel_size = absf(h) * 0.769 / 40.0
	t.depth = 0.014
	t.curve_step = 2.0
	t.text = I18n.t(text)
	return t


## the boards were cut for the words in Portuguese: a longer one is set in narrower letters, and a little smaller
static func _to_fit(text: String, t: TextMesh) -> Vector3:
	var f: Font = UiTheme.get_font()
	var room: float = f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, t.font_size).x * 1.12
	var over: float = f.get_string_size(t.text, HORIZONTAL_ALIGNMENT_LEFT, -1, t.font_size).x / maxf(1.0, room)
	return Vector3(1.0 / over, 1.0 / pow(over, 0.45), 1.0) if over > 1.0 else Vector3.ONE


static func _on_the_sign(w: Dictionary) -> Transform3D:
	var h: float = float(w["h"])
	var m: Array = w["m"]
	var x: Vector3 = Vector3(m[0], m[8], m[4])
	var y: Vector3 = Vector3(m[1], m[9], m[5]) * signf(h)
	var k: float = x.length()
	x = x.normalized()
	y = y.normalized()
	var z: Vector3 = x.cross(y)
	return Transform3D(Basis(x * k, y * k, z * k), Vector3(m[3], m[11], m[7]) + z * 0.007 - y * absf(h) * 0.03)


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
	if _party != bool(flags.get("surpresa5", false)):
		_party = not _party
		if is_inside_tree():
			_write_words()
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
	# chapter 5: she goes to school in the afternoon, and the sun knows it
	if city and Ch5Story.all_gone(flags):
		l = l.duplicate(true)
		l["sunC"] = [float(l["sunC"][0]) * 1.06, float(l["sunC"][1]) * 0.84, float(l["sunC"][2]) * 0.62]
		l["sky"] = [float(l["sky"][0]) * 0.96, float(l["sky"][1]) * 0.86, float(l["sky"][2]) * 0.96]
		l["sun"] = [float(l["sun"][0]) * 1.25, float(l["sun"][1]) * 0.9, float(l["sun"][2]) * 0.74]
	return l


func ground_materials() -> Array[ShaderMaterial]:
	var out: Array[ShaderMaterial] = []
	for n: String in ["Ground", "Water"]:
		var g: MeshInstance3D = get_node_or_null(n) as MeshInstance3D
		if g != null:
			for k in g.mesh.get_surface_count():
				out.append(g.mesh.surface_get_material(k) as ShaderMaterial)
	return out
