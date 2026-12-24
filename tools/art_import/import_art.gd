extends Node
## Turns what the studio wrote (tools/art_baker/out) into native Godot resources in res://art. What stands and moves in a
## place comes from its last step (lean.py), which asks for the same picture in far fewer drawings.
## godot --headless --path . res://tools/art_import/import_art.tscn [-- place place ...]

const SRC: String = "res://tools/art_baker/out/"
const ART: String = "res://art/"
const KINDS: PackedStringArray = ["", "&", ""]
const ROOFS: Dictionary = {"dance": 2.1, "floor": 2.1, "luminhos": 3.9}      ## sets with something hanging over them that may be cut

var _bin: PackedByteArray
var _shapes: Dictionary = {}


func _ready() -> void:
	var only: PackedStringArray = OS.get_cmdline_user_args()
	for d in ["shapes", "tex", "mat", "places", "actors", "toys", "pages", "photos"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ART + d))
	_import_shapes()
	_materials()
	for f in DirAccess.get_files_at(SRC):
		if f.begins_with("place_") and f.ends_with(".json"):
			var key: String = f.trim_prefix("place_").trim_suffix(".json")
			if only.is_empty() or only.has(key):
				_import_place(key)
		elif f.begins_with("actor_") and f.ends_with(".json"):
			var who: String = f.trim_prefix("actor_").trim_suffix(".json")
			if only.is_empty() or only.has(who):
				_import_actor(who)
		elif f.begins_with("toy_") and f.ends_with(".json"):
			var toy: String = f.trim_prefix("toy_").trim_suffix(".json")
			if only.is_empty() or only.has("toys"):
				var tj: Dictionary = _read("toy_" + toy)
				var tm: ArrayMesh = _model(tj)
				tm.custom_aabb = _box(tj)
				_save(tm, ART + "toys/" + toy + ".res")
	for f in DirAccess.get_files_at(SRC):
		if f.begins_with("page_") and f.ends_with(".json"):
			var page: String = f.trim_prefix("page_").trim_suffix(".json")
			if only.is_empty() or only.has("pages") or only.has(page):
				_import_page(page)
	get_tree().quit()


## illustrated pages and the sets of the challenges; the little models of the map are only photographed (photos.gd)
func _import_page(page: String) -> void:
	var j: Dictionary = _read("page_" + page)
	if str(j["kind"]) == "mini":
		return
	var a: StageArt = StageArt.new()
	a.key = page.trim_prefix("set_")
	var many: Array = j["models"] if j.has("models") else [j["model"]]
	for m: Dictionary in many:
		var mesh: ArrayMesh = _model(m, str(j["kind"]) == "set", false)
		mesh.custom_aabb = _box(m)
		a.meshes.append(mesh)
		a.whens.append(str(m.get("when", "")))
	if str(j["kind"]) == "card":
		var L: Array = []
		for q: Array in j["sky"]:
			if L.is_empty() or float(q[0]) > float(L[-1][0]):
				L.append(q)
		a.sky = PackedColorArray([Color(str(L[0][1])), Color(str(L[1][1])) if L.size() > 2 else Color(str(L[0][1])).lerp(Color(str(L[-1][1])), 0.5), Color(str(L[-1][1]))])
		a.half_way = float(L[1][0]) if L.size() > 2 else 0.5
		a.stars = 1.0 if bool(j["stars"]) else 0.0
		var o: Dictionary = j["o"]
		a.foot = float(o.get("y", 0.8))
		a.eye = float(o.get("el", 0.2))
		a.light = o.get("env", {})
	else:
		a.size = Vector2(float(j["w"]), float(j["h"]))
		a.depth = float(j["d"])
		a.middle = float(j["mid"])
		a.tilt = float(j["tilt"])
		a.day = float(j.get("day", 0)) > 0.0
		a.lamp = float(j["lamp"]) if float(j["lamp"]) > 0.0 else 1.0
		a.veil = Color(str(j["veil"])) if j["veil"] != null else Color("#191233")
		a.pieces = int(j["n"])
		for q: Array in (j["pos"] if j["pos"] != null else []):
			if a.spots.size() < a.pieces:
				a.spots.append(Vector4(q[0], q[2], q[1], q[3]))
				a.tall.append(float(q[4]) if q.size() > 4 else 0.0)
		for c in (j["col"] if j["col"] != null else []):
			a.colors.append(Color(str(c)))
		a.extent = a.measure(float(ROOFS.get(a.key, INF)))
	_save(a, ART + "pages/" + page + ".res")


func _read(name: String) -> Dictionary:
	_bin = FileAccess.get_file_as_bytes(SRC + name + ".bin")
	return JSON.parse_string(FileAccess.get_file_as_string(SRC + name + ".json")) as Dictionary


func _f(r: Dictionary) -> PackedFloat32Array:
	return _bin.slice(int(r["at"]), int(r["at"]) + int(r["n"]) * 4).to_float32_array()


func _i(r: Dictionary) -> PackedInt32Array:
	return _bin.slice(int(r["at"]), int(r["at"]) + int(r["n"]) * 4).to_int32_array()


func _b(r: Dictionary) -> PackedByteArray:
	return _bin.slice(int(r["at"]), int(r["at"]) + int(r["n"]))


func _save(res: Resource, path: String) -> void:
	res.take_over_path(path)
	var err: int = ResourceSaver.save(res, path, ResourceSaver.FLAG_COMPRESS)
	assert(err == OK, "could not save " + path)


## the same mesh with lighter versions of itself, which Godot picks by how big it is on the screen
func _lighter(m: ArrayMesh) -> ArrayMesh:
	var im: ImporterMesh = ImporterMesh.new()
	var many: int = 0
	for k in m.get_surface_count():
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, m.surface_get_arrays(k), [], {}, m.surface_get_material(k), "s%d" % k, m.surface_get_format(k) & ~((1 << Mesh.ARRAY_FORMAT_CUSTOM_BASE) - 1))
		many += m.surface_get_array_index_len(k) / 3
	if many < 90:
		return m
	im.generate_lods(60.0, 25.0, [])
	var out: ArrayMesh = im.get_mesh()
	out.resource_name = m.resource_name
	out.custom_aabb = m.custom_aabb
	for q in m.get_meta_list():
		out.set_meta(q, m.get_meta(q))
	return out


## a finer or a coarser cut of the same mould: sph3 -> sph2 -> sph1, bell+ -> bell
static func _coarser(key: String, all: Dictionary) -> String:
	if key.ends_with("+"):
		return key.trim_suffix("+")
	var n: int = key.right(1).to_int()
	var fam: String = key.left(-1)
	if key.right(1).is_valid_int():
		if n > 0 and all.has("%s%d" % [fam, n - 1]):
			return "%s%d" % [fam, n - 1]
		if n == 1 and all.has(fam):
			return fam
	return ""


## how far the flat facets fall from the round shape, for a mould one tile wide
static func _miss(tris: int, kind: int) -> float:
	var n: float = 0.0
	match kind:
		0:
			n = sqrt(float(tris) * 0.75)
		1:
			n = sqrt(float(tris) / 12.0) * 4.0
		2:
			n = sqrt(float(tris)) * 0.85
		3:
			n = sqrt(float(tris)) * 1.15
		_:
			n = sqrt(float(tris))
	return 1.0 - cos(PI / maxf(4.0, n))


func _import_shapes() -> void:
	var j: Dictionary = _read("shapes")
	var all: Dictionary = {}
	for s: Dictionary in j["shapes"]:
		all[str(s["key"])] = s
	for key: String in all:
		var s: Dictionary = all[key]
		var v: PackedVector3Array = PackedVector3Array()
		var nn: PackedVector3Array = PackedVector3Array()
		var uv: PackedVector2Array = PackedVector2Array()
		var idx: Array[PackedInt32Array] = []
		# every coarser cut travels in the same mesh; Godot picks one by how big it is on the screen
		var k: String = key
		while k != "":
			var q: Dictionary = all[k]
			var P: PackedFloat32Array = _f(q["P"])
			var N: PackedFloat32Array = _f(q["N"])
			var from: int = v.size()
			for i in P.size() / 4:
				v.append(Vector3(P[i * 4], P[i * 4 + 1], P[i * 4 + 2]))
				nn.append(Vector3(N[i * 3], N[i * 3 + 1], N[i * 3 + 2]).normalized())
				uv.append(Vector2(P[i * 4 + 3], float(q["kind"])))
			var I: PackedInt32Array = _i(q["I"])
			for i in I.size():
				I[i] += from
			idx.append(I)
			k = _coarser(k, all)
		var a: Array = []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = v
		a[Mesh.ARRAY_NORMAL] = nn
		a[Mesh.ARRAY_TEX_UV] = uv
		a[Mesh.ARRAY_INDEX] = idx[0]
		var m: ArrayMesh = ArrayMesh.new()
		var lods: Dictionary = {}
		for i in range(1, idx.size()):
			lods[_miss(idx[i].size() / 3, int(s["kind"]))] = idx[i]
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], lods)
		m.resource_name = key
		if idx.size() == 1 and int(s["kind"]) == 0:
			m = _lighter(m)
		var path: String = ART + "shapes/" + _file(key) + ".res"
		_save(m, path)
		_shapes[key] = load(path)
	for t: String in ["det", "cel"]:
		var im: Image = Image.create_from_data(256, 256, false, Image.FORMAT_RGBA8, _b(j[t]))
		im.generate_mipmaps()
		_save(ImageTexture.create_from_image(im), ART + "tex/" + t + ".res")
	print("shapes ", _shapes.size())


static func _file(key: String) -> String:
	return key.replace("+", "_fine")


## Solid things are drawn from the nearest kind to the farthest, so that nobody paints what will be covered: whoever walks
## about first (0), then what stands there, then the ground, and the water last.
const TURN: Dictionary = {"solid": 1, "walls": 1, "glass": 1, "block": 1, "block_skin": 1, "block_walls": 1, "block_glass": 1, "ground_side": 2, "ground": 3, "ground_edge": 3, "water": 4}

func _materials() -> void:
	for n: String in ["solid", "walls", "glass", "block", "block_skin", "block_walls", "block_glass"]:
		var m: ShaderMaterial = ShaderMaterial.new()
		m.shader = load("res://shaders/toy/" + n + ".gdshader") as Shader
		m.render_priority = TURN[n]
		_save(m, ART + "mat/" + n + ".tres")


func _v3(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2])


func _vecs(a: Array) -> PackedVector3Array:
	var o: PackedVector3Array = PackedVector3Array()
	for k in a.size() / 3:
		o.append(Vector3(a[k * 3], a[k * 3 + 1], a[k * 3 + 2]))
	return o


func _import_place(key: String) -> void:
	var t0: int = Time.get_ticks_msec()
	var j: Dictionary = _read("place_" + key)
	var root: Node3D = Node3D.new()
	root.name = key.capitalize().replace(" ", "")
	root.set_script(load("res://scripts/art/place_art.gd"))
	root.set("key", key)
	root.set("size", Vector2(j["W"], j["H"]))
	root.set("cave", j["cave"])
	root.set("space", j["space"])
	root.set("sky", j["sky"])
	root.set("flat", j["flat"])
	root.set("city", j["city"])
	root.set("lights", j["lights"])
	root.set("words", j["words"])
	root.set("trails", j["trails"])
	root.set("bounds", j["bounds"])
	var g: Dictionary = j["grid"]
	root.set("grid_size", Vector2i(int(g["W"]), int(g["H"])))
	root.set("grid_ok", _b(g["ok"]))
	var more: Dictionary = {}
	for f: String in (g["more"] as Dictionary):
		more[f] = PackedInt32Array(g["more"][f])
	root.set("grid_more", more)
	if j["heights"] != null:
		root.set("heights_size", Vector3i(int(j["heights"]["W"]), int(j["heights"]["H"]), int(j["heights"]["R"])))
		root.set("heights", _f(j["heights"]["z"]))
	# --- still things ---
	var still: Node3D = Node3D.new()
	still.name = "Still"
	root.add_child(still)
	still.owner = root
	var mats: Array = [load(ART + "mat/solid.tres"), load(ART + "mat/walls.tres"), load(ART + "mat/glass.tres")]
	var count: Dictionary = {}
	var whole: PackedByteArray = _bin
	var lean: Dictionary = _read("lean_" + key)
	for q: Dictionary in lean["blocks"]:
		var n: MeshInstance3D = MeshInstance3D.new()
		n.mesh = _block(q)
		count[q["mat"]] = int(count.get(q["mat"], 0)) + 1
		n.name = "%s_%d" % [q["mat"], count[q["mat"]]]
		_stand(n, q, str(q["mat"]) != "block_glass")
		still.add_child(n)
		n.owner = root
	for d: Dictionary in lean["draws"]:
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = _shapes[d["shape"]]
		mm.instance_count = int(d["n"])
		mm.buffer = _f(d["buf"])
		var cls: int = int(d["cls"])
		var n: MultiMeshInstance3D = MultiMeshInstance3D.new()
		n.multimesh = mm
		n.material_override = mats[cls & 3]
		_stand(n, d, (cls & 3) != 2 and cls < 4)
		n.lod_bias = clampf(float(d.get("size", 1.0)), 0.004, 8.0)      # the radius its facets follow, for the lighter cuts
		var nm: String = _file(str(d["shape"]))
		count[nm] = int(count.get(nm, 0)) + 1
		n.name = "%s_%d" % [nm, count[nm]]
		still.add_child(n)
		n.owner = root
	# --- things that move ---
	var mv: Node3D = Node3D.new()
	mv.name = "Movers"
	root.add_child(mv)
	mv.owner = root
	for m: Dictionary in lean["models"]:
		var n: MeshInstance3D = MeshInstance3D.new()
		n.mesh = _model(m)
		n.name = "%s_%d%s" % [str(m["name"]).validate_node_name(), int(m["nr"]), "" if str(m["when"]) == "" else "_" + str(m["when"]).replace("!", "sem_").replace("&", "_").replace("|", "_ou_")]
		n.position = Vector3(m["origin"][0], m["origin"][2], m["origin"][1])
		n.set_meta("prop", str(m["name"]))
		_dress(n, m)
		if str(m["when"]) != "":
			n.set_meta("when", str(m["when"]))
			n.visible = PlaceArt.holds(str(m["when"]), {})
		mv.add_child(n)
		n.owner = root
	_bin = whole
	# --- what floats in the air ---
	if FileAccess.file_exists(SRC + "air_" + key + ".json"):
		var keep: PackedByteArray = _bin
		var aj: Dictionary = _read("air_" + key)
		root.set("clouds", aj["clouds"])
		if aj["model"] != null:
			var am: MeshInstance3D = MeshInstance3D.new()
			am.name = "Air"
			am.mesh = _model(aj["model"], true)
			_dress(am, aj["model"])
			root.add_child(am)
			am.owner = root
		_bin = keep
	_ground(root, j)
	var ps: PackedScene = PackedScene.new()
	ps.pack(root)
	_save(ps, ART + "places/" + key + ".scn")
	print("%-10s %3d batches  %4d KB  %d ms" % [key, (lean["draws"] as Array).size() + (lean["blocks"] as Array).size() + (lean["models"] as Array).size(), FileAccess.get_file_as_bytes(ART + "places/" + key + ".scn").size() / 1024, Time.get_ticks_msec() - t0])
	root.free()


## something that stands still: where it is, whether it throws a shadow, at which moments of the story it is there
func _stand(n: GeometryInstance3D, d: Dictionary, shade: bool) -> void:
	var lo: Vector3 = _v3(d["lo"])
	var hi: Vector3 = _v3(d["hi"])
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.custom_aabb = AABB(Vector3(lo.x, lo.z, lo.y), Vector3(hi.x - lo.x, hi.z - lo.z, hi.y - lo.y)).grow(0.25)
	# layer 1: seen; layer 11: throws a still shadow
	n.layers = 1 | (1 << 10 if shade else 0)
	if str(d["when"]) != "":
		n.set_meta("when", str(d["when"]))
		n.visible = PlaceArt.holds(str(d["when"]), {})


## small things melted into one mesh
func _block(q: Dictionary) -> ArrayMesh:
	var a: Array = []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = _v3s(_f(q["V"]))
	a[Mesh.ARRAY_NORMAL] = _v3s(_f(q["N"]))
	a[Mesh.ARRAY_COLOR] = _colors(_b(q["C"]))
	a[Mesh.ARRAY_CUSTOM0] = _b(q["K0"])
	a[Mesh.ARRAY_INDEX] = _i(q["I"])
	var fmt: int = Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
	if q.has("K1"):
		if str(q["mat"]) == "block_walls":         # windows have bars as thin as a hair: they need every digit
			a[Mesh.ARRAY_CUSTOM1] = _f(q["K1"])
			fmt |= Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
		else:
			a[Mesh.ARRAY_CUSTOM1] = _halves(_b4(q["K1"]))
			fmt |= Mesh.ARRAY_CUSTOM_RGBA_HALF << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
		a[Mesh.ARRAY_CUSTOM2] = _halves(_b4(q["K2"]))
		fmt |= Mesh.ARRAY_CUSTOM_RGBA_HALF << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT
	var m: ArrayMesh = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, fmt)
	m.surface_set_material(0, load(ART + "mat/%s.tres" % q["mat"]) as Material)
	return m


## how a moving thing is drawn: seen by all, throws a moving shadow, never thrown away while any of its film is on screen
func _dress(n: MeshInstance3D, m: Dictionary) -> void:
	var lo: Vector3 = _v3(m["lo"])
	var hi: Vector3 = _v3(m["hi"])
	n.custom_aabb = AABB(Vector3(lo.x, lo.z, lo.y), Vector3(hi.x - lo.x, hi.z - lo.z, hi.y - lo.y)).grow(0.3)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var solid: bool = false
	for s: Dictionary in m["surfaces"]:
		solid = solid or str(s["mat"]) == "mover"
	n.layers = 1 | (1 << 11 if solid else 0)


func _v3s(a: PackedFloat32Array) -> PackedVector3Array:
	var o: PackedVector3Array = PackedVector3Array()
	o.resize(a.size() / 3)
	for k in o.size():
		o[k] = Vector3(a[k * 3], a[k * 3 + 2], a[k * 3 + 1])
	return o


func _v2s(a: PackedFloat32Array) -> PackedVector2Array:
	var o: PackedVector2Array = PackedVector2Array()
	o.resize(a.size() / 2)
	for k in o.size():
		o[k] = Vector2(a[k * 2], a[k * 2 + 1])
	return o


func _colors(b: PackedByteArray) -> PackedColorArray:
	var o: PackedColorArray = PackedColorArray()
	o.resize(b.size() / 4)
	for k in o.size():
		o[k] = Color8(b[k * 4], b[k * 4 + 1], b[k * 4 + 2], b[k * 4 + 3])
	return o


## one mesh, up to three surfaces (solid, glass, soft lights), and the film they all read
func _model(m: Dictionary, half: bool = false, lods: bool = true) -> ArrayMesh:
	var mesh: ArrayMesh = ArrayMesh.new()
	var im: Image = Image.create_from_data(256, int(m["high"]), false, Image.FORMAT_RGBAF, _bin.slice(int(m["film"]["at"]), int(m["film"]["at"]) + int(m["film"]["n"]) * 4))
	if half:
		im.convert(Image.FORMAT_RGBAH)
	var film: ImageTexture = ImageTexture.create_from_image(im)
	for s: Dictionary in m["surfaces"]:
		var a: Array = []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = _v3s(_f(s["V"]))
		a[Mesh.ARRAY_NORMAL] = _v3s(_f(s["N"]))
		a[Mesh.ARRAY_COLOR] = _colors(_b(s["C"]))
		a[Mesh.ARRAY_TEX_UV] = _v2s(_f(s["U"]))
		a[Mesh.ARRAY_TEX_UV2] = _v2s(_f(s["U2"]))
		a[Mesh.ARRAY_INDEX] = _i(s["I"])
		var fmt: int = 0
		if s.has("K0"):
			a[Mesh.ARRAY_CUSTOM0] = _b(s["K0"])
			fmt |= Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
		if s.has("K0f"):
			a[Mesh.ARRAY_CUSTOM0] = _f(s["K0f"])
			fmt |= Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
		# what nobody reads does not travel: colours that never change, the place on the mould of what has no pattern
		if s.has("K1") and (str(s["mat"]) == "sprite" or _counts(_f(s["K1"]), 4, 1)):
			a[Mesh.ARRAY_CUSTOM1] = _f(s["K1"])
			fmt |= Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
		if s.has("K2") and (not s.has("K0") or _counts_b(_b(s["K0"]), 4, 1)):
			a[Mesh.ARRAY_CUSTOM2] = _halves(_b4(s["K2"]))
			fmt |= Mesh.ARRAY_CUSTOM_RGBA_HALF << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, fmt)
		var mat: ShaderMaterial = ShaderMaterial.new()
		var skin: bool = str(s["mat"]) in ["mover", "rig"] and (_counts_b(_b(s["K0"]), 4, 1) if s.has("K0") else _counts(_f(s["K0f"]), 4, 1))
		mat.shader = load("res://shaders/toy/" + str(s["mat"]) + ("_skin" if skin else "") + ".gdshader") as Shader
		mat.set_shader_parameter("tracks", film)
		if str(s["mat"]) != "mover" and str(s["mat"]) != "rig":
			mat.render_priority = 2 if str(s["mat"]) == "sprite" else 1
		mesh.surface_set_material(mesh.get_surface_count() - 1, mat)
	return _lighter(mesh) if lods else mesh


func _b4(r: Dictionary) -> PackedByteArray:
	return _bin.slice(int(r["at"]), int(r["at"]) + int(r["n"]) * 4)


## the same numbers in half the room
static func _halves(b: PackedByteArray) -> PackedByteArray:
	var n: int = b.size() / 16
	var wide: int = mini(n, 4096)
	var high: int = ceili(float(n) / float(maxi(1, wide)))
	b.resize(wide * high * 16)
	var im: Image = Image.create_from_data(wide, high, false, Image.FORMAT_RGBAF, b)
	im.convert(Image.FORMAT_RGBAH)
	var out: PackedByteArray = im.get_data()
	out.resize(n * 8)
	return out


## is there anything but nought in this column?
static func _counts(v: PackedFloat32Array, wide: int, col: int) -> bool:
	for k in range(col, v.size(), wide):
		if absf(v[k]) > 1e-6:
			return true
	return false


static func _counts_b(v: PackedByteArray, wide: int, col: int) -> bool:
	for k in range(col, v.size(), wide):
		if v[k] != 0:
			return true
	return false


func _box(m: Dictionary) -> AABB:
	var lo: Vector3 = _v3(m["lo"])
	var hi: Vector3 = _v3(m["hi"])
	return AABB(Vector3(lo.x, lo.z, lo.y), Vector3(hi.x - lo.x, hi.z - lo.z, hi.y - lo.y)).grow(0.15)


func _import_actor(who: String) -> void:
	var j: Dictionary = _read("actor_" + who)
	var a: ActorArt = ActorArt.new()
	a.key = who
	if str(j["kind"]) == "rig":
		a.mesh = _model(j, true)
		a.bones = int(j["bones"])
		a.clips = j["clips"]
		a.face = j["face"]
		a.bounds = _box(j)
		a.film = (a.mesh.surface_get_material(0) as ShaderMaterial).get_shader_parameter("tracks")
		for k in a.mesh.get_surface_count():
			(a.mesh.surface_get_material(k) as ShaderMaterial).set_shader_parameter("bones", a.bones)
	else:
		for s: Dictionary in j["states"]:
			a.states[str(s["name"])] = _model(s)
			a.bounds = _box(s) if a.bounds.size == Vector3.ZERO else a.bounds.merge(_box(s))
	_save(a, ART + "actors/" + who + ".res")


func _field(j: Dictionary, k: String) -> ImageTexture:
	return ImageTexture.create_from_image(Image.create_from_data(int(j["nx"]), int(j["ny"]), false, Image.FORMAT_RGBA8, _b(j[k])))


## 10 floats to a point: place 3, which way it faces 3, what it is 4
func _sheet(m: ArrayMesh, V: PackedFloat32Array, I: PackedInt32Array, side: bool, mat: Material) -> void:
	if I.is_empty():
		return
	var used: PackedInt32Array = PackedInt32Array()
	used.resize(V.size() / 10)
	used.fill(-1)
	var v: PackedVector3Array = PackedVector3Array()
	var n: PackedVector3Array = PackedVector3Array()
	var c: PackedFloat32Array = PackedFloat32Array()
	var idx: PackedInt32Array = PackedInt32Array()
	idx.resize(I.size())
	for q in I.size():
		var k: int = I[q]
		if used[k] < 0:
			used[k] = v.size()
			v.append(Vector3(V[k * 10], V[k * 10 + 2], V[k * 10 + 1]))
			n.append(Vector3(V[k * 10 + 3], V[k * 10 + 5], V[k * 10 + 4]).normalized())
			if side:
				c.append_array(PackedFloat32Array([V[k * 10 + 6], V[k * 10 + 7], V[k * 10 + 8], V[k * 10 + 9]]))
		idx[q] = used[k]
	var a: Array = []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	a[Mesh.ARRAY_INDEX] = idx
	var fmt: int = 0
	if side:
		a[Mesh.ARRAY_CUSTOM0] = c
		fmt = Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, fmt)
	m.surface_set_material(m.get_surface_count() - 1, mat)


func _ground(root: Node3D, j: Dictionary) -> void:
	var L: Dictionary = j["land"]
	var U: Dictionary = L["U"]
	var f0: ImageTexture = _field(L, "u0")
	var f1: ImageTexture = _field(L, "u1")
	var f2: ImageTexture = _field(L, "u2")
	var br: Dictionary = L["br"]
	root.set("above_size", Vector2i(int(br["w"]), int(br["h"])))
	var frame: Vector4 = Vector4(U["fr"][0], U["fr"][1], U["fr"][2], U["fr"][3])
	var fa: Vector4 = Vector4(U["br"][0], U["br"][1], U["br"][2], U["br"][3])
	var mats: Array[ShaderMaterial] = []
	for n: String in ["ground", "ground_edge", "ground_side"]:
		var m: ShaderMaterial = ShaderMaterial.new()
		m.shader = load("res://shaders/toy/" + n + ".gdshader") as Shader
		m.render_priority = TURN[n]
		m.set_shader_parameter("f0", f0)
		m.set_shader_parameter("f1", f1)
		m.set_shader_parameter("frame", frame)
		m.set_shader_parameter("frame_above", fa)
		m.set_shader_parameter("col_a", _vecs(U["A"]))
		m.set_shader_parameter("col_b", _vecs(U["Bc"]))
		m.set_shader_parameter("pat", PackedFloat32Array(U["P"]))
		m.set_shader_parameter("over_path", Vector4(U["cv"][0], U["cv"][1], U["cv"][2], U["cv"][3]))
		m.set_shader_parameter("kinds", int(U["nl"]))
		m.set_shader_parameter("path_a", _v3(U["pa"]))
		m.set_shader_parameter("path_b", _v3(U["pe"]))
		m.set_shader_parameter("soil", _vecs(U["so"]))
		m.set_shader_parameter("neon", _v3(U["gl"]))
		var wz: float = float(j["wz"]) if j["wz"] != null else -0.14
		m.set_shader_parameter("shape", Vector4(-wz if j["city"] else float(L["dep"]), 2.0 if j["city"] else (1.0 if j["space"] or j["sky"] else 0.0), float(U["bc"]), 10.0))
		mats.append(m)
	var V: PackedFloat32Array = _f(L["v"])
	var I: PackedInt32Array = _i(L["i"])
	var full: int = int(L["cnt"]["nFull"])
	var top: int = int(L["cnt"]["nTop"])
	var mesh: ArrayMesh = ArrayMesh.new()
	_sheet(mesh, V, I.slice(0, full), false, mats[0])
	_sheet(mesh, V, I.slice(full, top), false, mats[1])
	_sheet(mesh, V, I.slice(top), true, mats[2])
	var g: MeshInstance3D = MeshInstance3D.new()
	g.name = "Ground"
	g.mesh = mesh        # no lighter versions: its edges must meet
	g.layers = 1 | 1 << 10
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(g)
	g.owner = root
	var W: PackedFloat32Array = _f(L["w"])
	var Iw: PackedInt32Array = _i(L["iw"])
	var nw: int = int(L["cnt"]["nW"])
	if Iw.size() > 0:
		var wm: ArrayMesh = ArrayMesh.new()
		for part in 2:
			var ii: PackedInt32Array = Iw.slice(0, nw) if part == 0 else Iw.slice(nw)
			if ii.is_empty():
				continue
			var m: ShaderMaterial = ShaderMaterial.new()
			m.shader = load("res://shaders/toy/water.gdshader") as Shader
			m.render_priority = TURN["water"]
			m.set_shader_parameter("f0", f0)
			m.set_shader_parameter("f2", f2)
			m.set_shader_parameter("frame", frame)
			m.set_shader_parameter("frame_above", fa)
			var still_water: bool = float(j["still"]) > 0.0
			m.set_shader_parameter("flow", Vector4(L["flow"][0], L["flow"][1], 0.0 if still_water else (0.34 if j["city"] else 1.0), 0.0))
			m.set_shader_parameter("w1", _v3(U["w1"] if part == 0 else U["s1"]))
			m.set_shader_parameter("w2", _v3(U["w2"] if part == 0 else U["s2"]))
			m.set_shader_parameter("w3", _v3(U["w3"]))
			_sheet(wm, W, ii, true, m)
		var w: MeshInstance3D = MeshInstance3D.new()
		w.name = "Water"
		w.mesh = wm
		w.layers = 1
		w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(w)
		w.owner = root
	root.set("fields_ao", f2)
	root.set("fields_land", f0)
	root.set("levels", Vector2(float(L["sea"]) if int(L["cnt"]["nSea"]) > 0 else 0.0, float(j["wz"]) if j["wz"] != null else -0.14))
	root.set("sky_colors", PackedColorArray([Color(U["c0"][0], U["c0"][1], U["c0"][2]), Color(U["c1"][0], U["c1"][1], U["c1"][2]), Color(U["c2"][0], U["c2"][1], U["c2"][2])]))
