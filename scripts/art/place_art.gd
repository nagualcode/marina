class_name PlaceArt
extends Node3D
## One place, drawn here in the device by the hand of the easel (nativo/): still shapes, ground, water, light, words, and
## what moves in it. Everything comes from the same drawings as the page; nothing of it is kept in files.

const PLACES: Dictionary = {1: ["vila", "bosque", "praia", "tunel", "colina"], 2: ["cratera", "feira", "jardim", "deserto", "piramide"],
	3: ["sotao", "dauphine", "cais", "notredame", "torres", "marte", "montmartre", "bagatelle"],
	4: ["barra", "mercado", "pelourinho", "porto", "raia", "dunas", "aeroporto"], 5: ["casa", "quarto", "rua", "farmacia", "praca", "escola"]}
## Solid things are drawn from the nearest kind to the farthest, so that nobody paints what will be covered: whoever walks
## about first (0), then what stands there, then the ground, and the water last. (All that is painted the same way goes
## together: changing paints takes the processor longer than a drawing.)
const TURN: Dictionary = {"block_paint": 1, "block_leaf": 2, "block_walls": 2, "block_stone": 2, "block_glass": 1, "ground_side": 3, "ground_under": 3, "ground_plain": 4, "ground_path": 4, "ground": 4, "ground_edge": 4, "water": 5}
const UNDER: int = 6                       ## and after all that, what lies under the ground
const SHINE: Dictionary = {1: 0.2, 2: 0.16, 3: 0.34, 4: 0.26, 6: 0.6, 7: 0.16, 8: 0.3, 9: 0.5}      ## how much each kind of ground shines (ground_kind in shaders/toy/ground)

var key: String = ""
var size: Vector2 = Vector2.ZERO
var cave: bool = false
var space: bool = false
var sky: bool = false
var flat: bool = false
var city: bool = false
var light: Dictionary = {}                 ## of this moment of the story
var words: Array = []
var trails: Array = []
var bounds: Dictionary = {}
var grid: PackedByteArray = PackedByteArray()          ## where one can walk, in half tiles, as the story stands now
var heights_size: Vector3i = Vector3i.ZERO     ## points across, points down, points to a tile
var heights: PackedFloat32Array = PackedFloat32Array()     ## how high one stands on bridges and stairs
var above_size: Vector2i = Vector2i.ZERO
var levels: Vector2 = Vector2.ZERO
var sky_colors: PackedColorArray = PackedColorArray()
var fields_ao: Texture2D
var fields_land: Texture2D
var water: Water = null                    ## the sea and the rivers, if there are any
var carpet: Carpet = null                  ## the ground, painted beforehand

var _party: bool = false             ## the school is dressed for the party (chapter 5): the blackboard says why
var _still: Shelf
var _calm: Shelf
var _letters: Shelf


static func chapter_of(place: String) -> int:
	for ch: int in PLACES:
		if (PLACES[ch] as Array).has(place):
			return ch
	return 0


## d: what the hand gave back when it opened the place (f_open in nativo/src/mao.cpp)
static func from(place: String, d: Dictionary) -> PlaceArt:
	var a: PlaceArt = PlaceArt.new()
	var hazy: bool = float(d["light"]["fog"][2]) > 0.25
	a.key = place
	a.name = place.capitalize().replace(" ", "")
	a.size = Vector2(d["W"], d["H"])
	a.cave = d["cave"]
	a.space = d["space"]
	a.sky = d["sky"]
	a.flat = d["flat"]
	a.city = d["city"]
	a.trails = d["trails"]
	a.bounds = d["bounds"]
	a.words = d["words"]
	a.light = d["light"]
	a.grid = d["grid"]
	if d["heights"] != null:
		var h: Dictionary = d["heights"]
		a.heights_size = Vector3i(int(h["W"]), int(h["H"]), int(h["R"]))
		a.heights = h["z"]
	a._still = a._shelf("Still")
	a._still.far = hazy
	a._stand(a._still, d)
	if (d["glows"] as PackedFloat32Array).size() > 0:
		a._still.add_child(Easel.glows(d["glows"]))
	a._calm = a._shelf("Calm")
	a._calm.far = hazy
	a._stand(a._calm, d["calm"])
	a._letters = a._shelf("Words")
	a._letters.far = hazy
	a._ground(d)
	for k in int(d["parts"]):
		var m: LiveBody = LiveBody.new()
		m.name = "Movers%d" % k
		a.add_child(m)
		m.start("movers", str(k))
	var air: LiveBody = LiveBody.new()
	air.name = "Air"
	a.add_child(air)
	air.start("air", place)
	return a


func _shelf(n: String) -> Shelf:
	var q: Shelf = Shelf.new()
	q.name = n
	add_child(q)
	return q


func _ready() -> void:
	_write_words()
	I18n.language_changed.connect(_on_language)
	Easel.woke.connect(_on_woke)


func _exit_tree() -> void:
	I18n.language_changed.disconnect(_on_language)
	Easel.woke.disconnect(_on_woke)


func _on_language(_lang: String) -> void:
	_write_words()


func _on_woke() -> void:
	_lay_calm(Easel.hand.calm())


# ---------- what stands still ----------
static var _mats: Dictionary = {}

static func _material(n: String) -> ShaderMaterial:
	if not _mats.has(n):
		var way: String = n.trim_suffix("_under")
		_mats[n] = Easel.in_the_sun(ShaderMaterial.new(), "toy/" + way)
		(_mats[n] as ShaderMaterial).render_priority = TURN[way] if way == n else UNDER
	return _mats[n] as ShaderMaterial


static func _block_material(kind: String) -> ShaderMaterial:
	return _material("block_" + kind)


## What the camera sees of it comes in cells, each about as wide as the screen: only those that the screen touches are drawn.
## What throws its shadows is something else, that only the sun sees.
class Shelf extends Node3D:
	var cells: Array[MeshInstance3D] = []
	var _reaches: PackedFloat32Array = PackedFloat32Array()      ## six numbers for each cell: how far it goes on the camera's axes
	var _seen: PackedInt32Array = PackedInt32Array()

	var far: bool = false                                       ## a thick haze gathers over what is far (cities, seen from their roofs)
	var _chart: ImageTexture = null                             ## how each paint of the plain things looks (nativo/src/tintas.cpp)
	var _paints: Dictionary = {}

	## d: cells, and the chart they look their colours up on
	func put(d: Dictionary, flags: Dictionary) -> void:
		if d.has("chart"):
			var c: Dictionary = d["chart"]
			_chart = ImageTexture.create_from_image(Image.create_from_data(int(c["w"]), int(c["h"]), false, Image.FORMAT_RGBA8, c["dots"]))
		for q: Dictionary in d["cells"]:
			var n: MeshInstance3D = MeshInstance3D.new()
			n.mesh = Easel.mesh_of([q], _material_of)
			n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			n.custom_aabb = (q["surface"]["aabb"] as AABB).grow(0.25)
			n.layers = 0
			if str(q["when"]) != "":
				n.set_meta("when", str(q["when"]))
			add_child(n)
			cells.append(n)
			_reaches.append_array(q["reach"])
			_seen.append(0)
		tell(flags)

	func _material_of(kind: String) -> ShaderMaterial:
		var way: String = "block_" + kind.get_slice("_", 0)
		if way != "block_paint" and way != "block_leaf":
			return PlaceArt._block_material(kind)
		if not _paints.has(kind):
			var m: ShaderMaterial = Easel.in_the_sun(ShaderMaterial.new(), "toy/" + way, (("LAMPS LOOSE " if kind.contains("loose") else ("LAMPS " if kind.contains("lamps") else "")) + ("FAR" if far else "")).strip_edges())
			m.set_shader_parameter("paints", _chart)
			if way == "block_leaf":
				m.set_shader_parameter("green", Easel.leaves("leaf"))
				m.set_shader_parameter("fall", Easel.leaves("fall"))
			m.render_priority = PlaceArt.UNDER if kind.ends_with("_under") else int(PlaceArt.TURN[way])
			_paints[kind] = m
		return _paints[kind] as ShaderMaterial

	func _notification(what: int) -> void:
		if what == NOTIFICATION_PREDELETE:
			_forget()

	func _forget() -> void:
		for k: String in _paints:
			Easel.out_of_the_sun(_paints[k])
		_paints.clear()
		_chart = null

	## the same things under another light
	func renew(d: Dictionary, flags: Dictionary) -> void:
		for n in cells:
			remove_child(n)
			n.queue_free()
		cells.clear()
		_reaches.clear()
		_seen.clear()
		_forget()
		put(d, flags)

	func clear() -> void:
		for n in get_children():
			remove_child(n)
			n.queue_free()
		cells.clear()
		_reaches.clear()
		_seen.clear()
		_forget()

	## how the story stands
	func tell(flags: Dictionary) -> void:
		for n in cells:
			if n.has_meta("when"):
				n.visible = PlaceArt.holds(str(n.get_meta("when")), flags)

	func look(view: PackedFloat32Array) -> void:
		if cells.is_empty() or view.is_empty():
			return
		var now: Variant = Easel.hand.around(view, _reaches, _seen)
		if now == null:
			return
		var was: PackedInt32Array = _seen
		_seen = now
		for k in _seen.size():
			if _seen[k] != was[k]:
				cells[k].layers = _seen[k]


var _view: PackedFloat32Array = PackedFloat32Array()         ## what the camera looks at (2), half of what it sees (2), how far it stands
var _flags: Dictionary = {}

func _stand(where: Shelf, d: Dictionary) -> void:
	where.put(d, _flags)
	where.look(_view)
	for q: Dictionary in d["blocks"]:
		var b: MeshInstance3D = MeshInstance3D.new()
		b.mesh = Easel.mesh_of([q], func(_kind: String) -> Material: return null)
		_for_the_sun(b, where, "shade_block", q["surface"]["aabb"], str(q["when"]))
	for q: Dictionary in d["crowds"]:
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = Easel.mould(int(q["mould"]))
		mm.instance_count = int(q["count"])
		mm.buffer = q["buffer"]
		var c: MultiMeshInstance3D = MultiMeshInstance3D.new()
		c.multimesh = mm
		_for_the_sun(c, where, "shade_crowd", q["box"], str(q["when"]))


## the camera looks somewhere else: from now on the cells that the screen touches are drawn, and no others
func look(target: Vector3, sees: Vector2, far: float) -> void:
	_view = PackedFloat32Array([target.x, target.z, sees.x, sees.y, far])
	_still.look(_view)
	_calm.look(_view)
	_letters.look(_view)


# ---------- its shadows ----------
static var _shades: Dictionary = {}

static func _shade_of(n: String) -> ShaderMaterial:
	if not _shades.has(n):
		_shades[n] = Easel.in_the_sun(ShaderMaterial.new(), "toy/" + n)
	return _shades[n] as ShaderMaterial


## what throws the still shadows: only seen while their picture is taken, painted in depths
var _dark: Array[GeometryInstance3D] = []

func _for_the_sun(n: GeometryInstance3D, where: Node3D, way: String, box: AABB, when: String = "") -> void:
	if way != "":
		n.material_override = _shade_of(way)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.custom_aabb = box.grow(0.25)
	n.layers = ArtStage.STILL
	n.visible = false
	if when != "":
		n.set_meta("when", when)
	where.add_child(n)
	_dark.append(n)


## how low and how high what stands here reaches (of what comes by the hundred only the box around their balls is known: it
## says too much, and their cells know better)
func tallness() -> Vector2:
	var t: Vector2 = Vector2(minf(-0.6, minf(levels.x, levels.y) - 0.05), 1.0)          # (the water too: nothing may be lower than the lowest)
	var all: Array = _still.cells + _calm.cells + _dark.filter(func(n: GeometryInstance3D) -> bool: return n is MeshInstance3D)
	for n: GeometryInstance3D in all:
		t = Vector2(minf(t.x, n.custom_aabb.position.y), maxf(t.y, n.custom_aabb.end.y))
	return t


func throw_shade(on: bool) -> void:
	for n in _dark:
		n.visible = on and (not n.has_meta("when") or holds(str(n.get_meta("when")), _flags))


func _lay_calm(d: Dictionary) -> void:
	if bool(d["same"]):
		return
	_dark = _dark.filter(func(n: GeometryInstance3D) -> bool: return n.get_parent() != _calm)
	_calm.clear()
	_stand(_calm, d)


# ---------- the ground and the water ----------
static func _field(d: Dictionary, k: String, wide: int, high: int) -> ImageTexture:
	return ImageTexture.create_from_image(Image.create_from_data(wide, high, false, Image.FORMAT_RGBA8, d[k]))


static func _v3(a: PackedFloat32Array, k: int = 0) -> Vector3:
	return Vector3(a[k], a[k + 1], a[k + 2])


static func _vecs(a: PackedFloat32Array) -> PackedVector3Array:
	var o: PackedVector3Array = PackedVector3Array()
	for k in a.size() / 3:
		o.append(_v3(a, k * 3))
	return o


static func _v4(a: PackedFloat32Array) -> Vector4:
	return Vector4(a[0], a[1], a[2], a[3])


var _own: Array[ShaderMaterial] = []       ## what is only of this place

func _ground_material(way: String, extra: String = "") -> ShaderMaterial:
	_own.append(Easel.in_the_sun(ShaderMaterial.new(), way, extra))
	return _own[-1]


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		for m in _own:
			Easel.out_of_the_sun(m)


func _ground(d: Dictionary) -> void:
	var g: Dictionary = d["ground"]
	var ink: Dictionary = g["ink"]
	var wide: int = int(d["nx"])
	var high: int = int(d["ny"])
	var f0: ImageTexture = _field(g, "u0", wide, high)
	var f1: ImageTexture = _field(g, "u1", wide, high)
	var f2: ImageTexture = _field(g, "u2", wide, high)
	above_size = Vector2i(int(d["br"]["w"]), int(d["br"]["h"]))
	var wz: float = float(d["wz"]) if d["wz"] != null else -0.14
	var layers_of: ArrayMesh = ArrayMesh.new()
	# the ground is most of the screen: its shader knows of no other kinds than those of this place
	var many: int = clampi(int(ink["nl"]), 1, 5)
	var kinds: String = "KINDS=%d " % many
	for k in many:
		var w: String = "K%d " % int(ink["P"][k])
		if not kinds.contains(w):
			kinds += w
	var land: String = "CAVE " if cave else ("TOWN " if city else "")
	var L: Array = []
	var parts: PackedInt32Array = PackedInt32Array()
	var kept: Dictionary = {}
	var brush: ShaderMaterial = null
	for q: Array in [["plain", "ground_plain", 0], ["path", "ground_path", 0], ["full", "ground", 0], ["edge", "ground_edge", 1], ["side", "ground_side", 2], ["deep", "ground_under", 2], ["", "ground_sheet", 0]]:
		if q[0] != "" and not g.has(q[0]):
			continue
		var m: ShaderMaterial = _ground_material("toy/" + str(q[1]), ("" if q[0] == "deep" else kinds) + (land if q[2] == 2 else ""))
		if q[0] != "":
			parts.append(q[2])
			m.render_priority = TURN[q[1]]
		m.set_shader_parameter("f0", f0)
		m.set_shader_parameter("f1", f1)
		m.set_shader_parameter("frame", _v4(ink["fr"]))
		m.set_shader_parameter("frame_above", _v4(ink["br"]))
		m.set_shader_parameter("col_a", _vecs(ink["A"]))
		m.set_shader_parameter("col_b", _vecs(ink["Bc"]))
		m.set_shader_parameter("pat", ink["P"])
		m.set_shader_parameter("over_path", _v4(ink["cv"]))
		m.set_shader_parameter("path_a", _v3(ink["pa"]))
		m.set_shader_parameter("path_b", _v3(ink["pe"]))
		m.set_shader_parameter("soil", _vecs(ink["so"]))
		m.set_shader_parameter("neon", _v3(ink["gl"]))
		m.set_shader_parameter("shape", Vector4(-wz if city else float(d["dep"]), 2.0 if city else (1.0 if space or sky else 0.0), float(ink["bc"]), 10.0))
		if q[0] == "":
			brush = m
			continue
		if q[2] < 2:                            # the same, looked up instead of painted
			var w: ShaderMaterial = _ground_material("toy/ground_look_edge" if q[2] == 1 else "toy/ground_look", "GLOW" if kinds.contains("K6 ") else ("LAMPS HAND" if cave else ""))
			w.render_priority = TURN[q[1]]
			w.set_shader_parameter("f0", f0)
			w.set_shader_parameter("frame", _v4(ink["fr"]))
			if cave:
				var which: int = Array(ink["P"]).find(4.0)
				var over: Vector4 = Vector4.ZERO
				if which > 0:
					over[which - 1] = 1.0
				w.set_shader_parameter("f1", f1)
				w.set_shader_parameter("rock", over)
			elif kinds.contains("K6 "):        # a line of light beats around some of its tiles
				var which: int = Array(ink["P"]).find(6.0)
				var over: Vector4 = Vector4.ZERO
				if which > 0:
					over[which - 1] = 1.0
				w.set_shader_parameter("f1", f1)
				w.set_shader_parameter("glow_of", over)
				w.set_meta("glow", [(_v3(ink["A"], which * 3) + _v3(ink["Bc"], which * 3)) * 0.5, _v3(ink["gl"])])
			kept[L.size()] = w
		elif q[0] == "side":
			var w: ShaderMaterial = _ground_material("toy/ground_rim", land + ("MOUTH " if g.has("water") and not city else ""))
			w.render_priority = TURN[q[1]]
			w.set_shader_parameter("f0", f0)
			w.set_shader_parameter("frame", _v4(ink["fr"]))
			w.set_shader_parameter("soil", _vecs(ink["so"]))
			w.set_shader_parameter("shape", m.get_shader_parameter("shape"))
			w.set_shader_parameter("shine", float(SHINE.get(int(ink["P"][0]), 0.18)))
			kept[L.size()] = w
		var s: Dictionary = g[q[0]]
		s["material"] = m
		L.append(s)
	layers_of.set("_surfaces", L)
	var n: MeshInstance3D = MeshInstance3D.new()
	n.name = "Ground"
	n.mesh = layers_of        # no lighter versions: its edges must meet
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	if brush != null:
		carpet = Carpet.new(n, brush, kept)
	var t: MeshInstance3D = MeshInstance3D.new()
	t.mesh = layers_of
	_for_the_sun(t, self, "", AABB())
	t.custom_aabb = AABB()
	var shade: Callable = func(part: int) -> ShaderMaterial:
		var m: ShaderMaterial = Easel.in_the_sun(ShaderMaterial.new(), "toy/shade_ground")
		_own.append(m)
		m.set_shader_parameter("part", part)
		m.set_shader_parameter("f0", f0)
		m.set_shader_parameter("frame", _v4(ink["fr"]))
		return m
	for k in parts.size():
		t.set_surface_override_material(k, shade.call(parts[k]))
	if g.has("back"):                          # the sides that turn their backs on us are only there for the shadow they throw
		var back: Dictionary = g["back"]
		var b: MeshInstance3D = MeshInstance3D.new()
		b.name = "ShadeBack"
		var bm: ArrayMesh = ArrayMesh.new()
		back["material"] = shade.call(2)
		bm.set("_surfaces", [back])
		b.mesh = bm
		_for_the_sun(b, self, "", AABB())
		b.custom_aabb = AABB()
	L = []
	for q: String in ["water", "coast", "sea"]:
		if not g.has(q):
			continue
		if water == null:
			water = Water.new()
			water.frame = _v4(ink["fr"])
			water.fields = Vector2i(wide, high)
			water.land = f0
			water.wide = f2
		var m: ShaderMaterial = _ground_material({"water": "toy/water", "coast": "toy/water_edge", "sea": "toy/sea"}[q])
		m.render_priority = TURN["water"]
		m.set_shader_parameter("frame", water.frame)
		if q == "sea":
			water.sea.append(m)
			water.sea_colors = PackedVector3Array([_v3(ink["s1"]), _v3(ink["s2"]), _v3(ink["w3"])])
		else:
			water.river.append(m)
			water.river_colors = PackedVector3Array([_v3(ink["w1"]), _v3(ink["w2"])])
			var flow: Array = Array(g["flow"])
			m.set_shader_parameter("flow", Vector4(flow[0], flow[1], 0.0 if float(d["still"]) > 0.0 else (0.34 if city else 1.0), 0.0))
			if q == "coast":
				m.set_shader_parameter("f0", f0)
		var s: Dictionary = g[q]
		s["material"] = m
		L.append(s)
	if not L.is_empty():
		var w: MeshInstance3D = MeshInstance3D.new()
		w.name = "Water"
		var wm: ArrayMesh = ArrayMesh.new()
		wm.set("_surfaces", L)
		w.mesh = wm
		w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(w)
	fields_ao = f2
	fields_land = f0
	levels = Vector2(float(d["sea"]) if int(d["cnt"]["nSea"]) > 0 else 0.0, wz)
	for k in 3:
		var c: PackedFloat32Array = ink["c%d" % k]
		sky_colors.append(Color(c[0], c[1], c[2]))


# ---------- words ----------
## the names on the signs, in raised letters and in the player's language
func _write_words() -> void:
	var points: PackedVector3Array = PackedVector3Array()
	var faces: PackedVector3Array = PackedVector3Array()
	var corners: PackedInt32Array = PackedInt32Array()
	var many: PackedInt32Array = PackedInt32Array()
	var each: PackedFloat32Array = PackedFloat32Array()
	for w: Dictionary in words:
		if bool(w["img"]) or w["t"] == "Feliz aniversário!" and not _party:
			continue
		var t: TextMesh = lettering(str(w["t"]), float(w["h"]))
		var a: Array = t.get_mesh_arrays()
		if a.size() <= Mesh.ARRAY_INDEX or a[Mesh.ARRAY_VERTEX] == null:
			continue
		points.append_array(a[Mesh.ARRAY_VERTEX])
		faces.append_array(a[Mesh.ARRAY_NORMAL])
		corners.append_array(a[Mesh.ARRAY_INDEX])
		many.append((a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())
		many.append((a[Mesh.ARRAY_INDEX] as PackedInt32Array).size())
		var x: Transform3D = _on_the_sign(w).scaled_local(to_fit(str(w["t"]), t))
		var c: PackedFloat32Array = w["c"]
		each.append_array([x.basis.x.x, x.basis.y.x, x.basis.z.x, x.origin.x, x.basis.x.y, x.basis.y.y, x.basis.z.y, x.origin.y,
			x.basis.x.z, x.basis.y.z, x.basis.z.z, x.origin.z, c[0], c[1], c[2], float(w["em"]), float(w["gl"])])
	_letters.clear()
	if not many.is_empty():
		_letters.put(Easel.hand.words(points, faces, corners, many, each), {})
		_letters.look(_view)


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
static func to_fit(text: String, t: TextMesh) -> Vector3:
	var f: Font = UiTheme.get_font()
	var room: float = f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, t.font_size).x * 1.12
	var over: float = f.get_string_size(t.text, HORIZONTAL_ALIGNMENT_LEFT, -1, t.font_size).x / maxf(1.0, room)
	return Vector3(1.0 / over, 1.0 / pow(over, 0.45), 1.0) if over > 1.0 else Vector3.ONE


static func _on_the_sign(w: Dictionary) -> Transform3D:
	var h: float = float(w["h"])
	var m: PackedFloat32Array = w["m"]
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


## how the story stands: what belongs to this moment is shown, and the rest is drawn that way from now on
func apply_flags(flags: Dictionary) -> void:
	if _party != bool(flags.get("surpresa5", false)):
		_party = not _party
		if is_inside_tree():
			_write_words()
	_flags = flags
	_still.tell(flags)
	var d: Dictionary = Easel.hand.flags(flags)
	light = d["light"]
	grid = d["grid"]
	if d.has("cells"):                     # the light is another one, and what stands still was lit beforehand
		_still.renew(d, flags)
		_still.look(_view)
		if is_inside_tree():
			_write_words()
	_lay_calm(d["calm"])


## where one can walk while the story stands like this
func grid_for(flags: Dictionary) -> PackedByteArray:
	return Easel.hand.grid(flags)


func ground_materials() -> Array[ShaderMaterial]:
	var out: Array[ShaderMaterial] = []
	for n: String in ["Ground", "Water"]:
		var g: MeshInstance3D = get_node_or_null(n) as MeshInstance3D
		if g != null:
			for k in g.mesh.get_surface_count():
				out.append(g.mesh.surface_get_material(k) as ShaderMaterial)
	if carpet != null:
		out.append(carpet.brush)
	return out
