extends Node
## Everything seen in the game is drawn by code, here in the device, by the same hand that draws the page (nativo/).
## The easel is where that hand works: it holds what is alive (LiveBody), asks for all of it to be drawn again for each
## picture, and shows the graphics card the table with every line of it (r3_rows). Places, things of the bag, pages and
## sets of the challenges are asked for here too.

const WORLD: Dictionary = {"plain": "live", "skin": "live_skin", "walls": "live_skin", "glass": "live_glass"}
const STUDIO: Dictionary = {"plain": "live_studio", "skin": "live_skin_studio", "walls": "live_walls_studio", "glass": "live_glass_studio"}
const TOY: Dictionary = {"plain": "mover", "skin": "mover_skin", "walls": "mover_skin", "glass": "mover_glass"}

var hand: Object = null                      ## the one that draws (nativo/src/mao.cpp)
var eye: PackedFloat32Array = PackedFloat32Array([0.0, 0.0, 99.0, 99.0])      ## the ground the camera looks at, half of what it sees across and away

var took: float = 0.0                       ## how long everybody took to be drawn for the last picture, in milliseconds

var _bodies: Array[LiveBody] = []
var _table: ImageTexture = ImageTexture.new()
var _picture: Image = Image.new()
var _was: float = -1.0
var _moulds: Dictionary = {}
var _toys: Dictionary = {}
var _fields: Dictionary = {}                 ## world -> the soft lights of it, all in a single drawing
var _pages: Dictionary = {}
var _dress: Dictionary = {}

# ---------- the light ----------
## What stands in the sun of the place: each of its materials, and the way of painting it uses. They all carry the light of
## the place with them (k_* in shaders/toy/light): a dot of the screen has no time to go and look for it.
var look: Dictionary = {}
var lamps: bool = false                      ## are there lamps in this place?
var _sunny: Dictionary = {}


func in_the_sun(m: ShaderMaterial, way: String, extra: String = "") -> ShaderMaterial:
	_sunny[m] = [way, extra]
	m.shader = _painted(m)
	for k: String in look:
		m.set_shader_parameter(k, look[k])
	return m


func out_of_the_sun(m: ShaderMaterial) -> void:
	_sunny.erase(m)


## the light changed: what is new in it goes to everybody
func shine(d: Dictionary) -> void:
	for k: String in d:
		if look.has(k) and look[k] == d[k]:
			continue
		look[k] = d[k]
		for m: ShaderMaterial in _sunny:
			m.set_shader_parameter(k, d[k])


## painting lamps costs, even where there are none: only the places that have some use that way of painting
func light_lamps(on: bool) -> void:
	if on == lamps:
		return
	lamps = on
	for m: ShaderMaterial in _sunny:
		m.shader = _painted(m)


func _painted(m: ShaderMaterial) -> Shader:
	return by_night(m) if lamps else shader(_sunny[m][0], _sunny[m][1])


## how it is painted where there are lamps
func by_night(m: ShaderMaterial) -> Shader:
	var q: Array = _sunny[m]
	return shader(q[0], str(q[1]) + ("" if str(q[0]).begins_with("toy/shade") or q[0] in ["toy/water", "toy/water_edge", "toy/sea", "toy/ground_look", "toy/ground_look_edge"] else "LAMPS"))


func _init() -> void:
	if ClassDB.class_exists("DrawingHand"):
		hand = ClassDB.instantiate("DrawingHand")
	else:
		push_error("The drawing library is missing (nativo/bin): build it with nativo/compila.sh")


func _ready() -> void:
	_picture.set_data(320, 4, false, Image.FORMAT_RGBAF, _nothing(4))
	_table.set_image(_picture)
	RenderingServer.global_shader_parameter_set("r3_rows", _table)
	I18n.language_changed.connect(func(_lang: String) -> void: _teach(hand.known()))
	RenderingServer.frame_pre_draw.connect(paint)      # after everybody has moved, right before the picture is painted


static func _nothing(high: int) -> PackedByteArray:
	var b: PackedByteArray = PackedByteArray()
	b.resize(320 * high * 16)
	return b


# ---------- who is alive ----------
func take(b: LiveBody) -> void:
	_bodies.append(b)


func leave(b: LiveBody) -> void:
	_bodies.erase(b)
	if b.id >= 0 and hand != null:
		hand.let_go(b.id)


## the soft lights of a world (0: the places; each studio has its own) are added to whoever asks for them
func field(world: int, where: Node) -> void:
	var n: MultiMeshInstance3D = MultiMeshInstance3D.new()
	n.name = "Glows"
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = glow_square()
	n.multimesh = mm
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.custom_aabb = AABB(Vector3(-60, -20, -60), Vector3(180, 60, 180))
	n.visible = false
	where.add_child(n)
	_fields[world] = n


static var _square: QuadMesh = null

static func glow_square() -> QuadMesh:
	if _square == null:
		_square = QuadMesh.new()
		_square.size = Vector2(2.0, 2.0)
		var m: ShaderMaterial = ShaderMaterial.new()
		m.shader = preload("res://shaders/toy/spark.gdshader")
		m.render_priority = 2
		_square.material = m
	return _square


## soft lights that stand still
static func glows(numbers: PackedFloat32Array) -> MultiMeshInstance3D:
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = glow_square()
	mm.instance_count = numbers.size() / 20
	mm.buffer = numbers
	var n: MultiMeshInstance3D = MultiMeshInstance3D.new()
	n.name = "Glows"
	n.multimesh = mm
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n


## Draws everybody who can be seen. While the engine paints one picture, another thread already draws the next: so what is
## seen of a gesture is as old as the last picture, but where each one stands is always of now. If the other thread is late
## nobody waits for it: gestures stop for one picture, the game does not. Whoever has just come, and is not among those
## already drawn, waits for the next; not in a studio, though, which may be taking a single picture.
var at_once: bool = false                   ## nobody waits for anybody (for photographs that have to come out the same)
var _turn: int = 0                          ## how many times everybody has been drawn, counting the one that is being drawn
var _done: int = 0                          ## which of them is on the graphics card

func paint() -> void:
	if hand == null:
		return
	var t0: int = Time.get_ticks_usec()
	_paint()
	took = float(Time.get_ticks_usec() - t0) * 0.001


func _paint() -> void:
	var here: Array[LiveBody] = []
	var hurry: bool = at_once
	for b in _bodies:
		if b.id >= 0 and b.wanted():
			here.append(b)
			hurry = hurry or b.studio != null and not b.drawn_in(_turn)
	var now: float = ArtStage.now
	if here.is_empty():
		_was = now
		return
	if _done != _turn and not hurry:
		if not hand.done():
			for b in here:
				b.show_up(b.drawn_in(_done))
			return
		_done = _turn
		_show(hand.news(), here)
	var dt: float = clampf(now - _was, 0.0, 0.1) if _was >= 0.0 else 0.0
	_was = now
	var ids: PackedInt32Array = PackedInt32Array()
	var steps: PackedFloat32Array = PackedFloat32Array()
	_turn += 1
	for b in here:
		b.follow()
		b.draw_in(_turn)
		ids.append(b.id)
		steps.append(b.since)
		steps.append(b.speed)
		b.since = 0.0
	if hurry:
		_done = _turn
		_show(hand.paint(now, dt, ids, eye, steps), here)
	else:
		hand.begin(now, dt, ids, eye, steps)


## what has been drawn goes to the graphics card
func _show(news: int, here: Array[LiveBody]) -> void:
	if news % 1000000 > 0:
		for c: Dictionary in hand.changes():
			var b: LiveBody = _who(int(c["id"]))
			if b != null:
				b.take_shape(c)
	for b in here:
		b.show_up(b.drawn_in(_done))
	_teach(hand.unknown())
	var high: int = hand.high()
	if _picture.get_height() != high:
		_picture.set_data(320, high, false, Image.FORMAT_RGBAF, _nothing(high))
	hand.table(_picture)
	if _table.get_height() != high:
		_table.set_image(_picture)
	else:
		_table.update(_picture)
	for w: int in _fields:
		if not is_instance_valid(_fields[w]):
			_fields.erase(w)
			break
		_light_up(_fields[w] as MultiMeshInstance3D, hand.glows(w))
	if news >= 1000000:
		woke.emit()


signal woke                    ## something that was taken for a still thing has moved: PlaceArt takes it out of the still part


func _who(id: int) -> LiveBody:
	for b in _bodies:
		if b.id == id:
			return b
	return null


static func _light_up(n: MultiMeshInstance3D, numbers: PackedFloat32Array) -> void:
	var many: int = numbers.size() / 20
	n.visible = many > 0
	if many == 0:
		return
	var mm: MultiMesh = n.multimesh
	if mm.instance_count < many:
		mm.instance_count = many + 16
	if many < mm.instance_count:
		numbers.resize(mm.instance_count * 20)
	mm.buffer = numbers
	mm.visible_instance_count = many


## words are drawn with moulds of their own: each one is taught the first time it is asked for, in the player's language
func _teach(words: Array) -> void:
	for w: String in words:
		var t: TextMesh = PlaceArt.lettering(w, 1.0)
		t.depth = 0.07
		var a: Array = t.get_mesh_arrays()
		if a.size() > Mesh.ARRAY_INDEX and a[Mesh.ARRAY_VERTEX] != null:
			var fit: Vector3 = PlaceArt.to_fit(w, t)
			var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			for k in v.size():
				v[k] *= fit
			hand.teach(w, v, a[Mesh.ARRAY_NORMAL], a[Mesh.ARRAY_INDEX])


# ---------- meshes ----------
var _shaders: Dictionary = {}

## an engine made for the game (nativo/motor) takes the colours as they are, instead of to linear and back
static var raw: bool = OS.has_feature("marina")

## each way of painting is read once and kept: a graphics card takes its time to get one ready.
## extra: words that change it ("LAMPS", "K1 K2 KINDS=2")
func shader(n: String, extra: String = "") -> Shader:
	var k: String = n + " " + extra if extra != "" else n
	if not _shaders.has(k):
		var s: Shader = load("res://shaders/%s.gdshader" % n)
		var as_it_is: bool = raw and s.code.begins_with("shader_type spatial") and s.code.contains("render_mode unshaded")
		if extra != "" or as_it_is:
			var v: Shader = Shader.new()
			var at: int = s.code.find(";", s.code.find("render_mode")) + 1
			var more: String = "\n#define RAW\n" if as_it_is else "\n"
			for w in extra.split(" ", false):
				more += "#define %s\n" % w.replace("=", " ")
			v.code = s.code.insert(at, more)
			if as_it_is:
				v.code = v.code.replace("render_mode unshaded", "render_mode unshaded, ambient_light_disabled")
			s = v
		_shaders[k] = s
	return _shaders[k] as Shader


## the material of whoever is drawn afresh and stands in the sun: one for all of them, so that the graphics card does not
## have to change its paints from one to the next. ghost: a soft shape of them shows through what stands before them
func material(kind: String, ghost: bool = false) -> ShaderMaterial:
	var way: String = "toy/" + str(WORLD[kind])
	var k: String = way + ("+" if ghost and kind != "glass" else "")
	if not _dress.has(k):
		var m: ShaderMaterial = in_the_sun(ShaderMaterial.new(), way)
		if kind == "glass":
			m.render_priority = 1
		elif ghost:
			var g: ShaderMaterial = ShaderMaterial.new()
			g.shader = shader("toy/live_ghost")
			g.render_priority = 3
			m.next_pass = g
		_dress[k] = m
	return _dress[k] as ShaderMaterial


## surfaces come from the hand already packed the way the engine keeps them
static func mesh_of(surfaces: Array, materials: Callable) -> ArrayMesh:
	var m: ArrayMesh = ArrayMesh.new()
	fill(m, surfaces, materials)
	return m


static func fill(m: ArrayMesh, surfaces: Array, materials: Callable) -> void:
	var L: Array = []
	for s: Dictionary in surfaces:
		var q: Dictionary = s["surface"]
		q["material"] = materials.call(str(s["kind"]))
		L.append(q)
	m.set("_surfaces", L)


## a mould on its own, for what comes by the hundred
func mould(k: int) -> ArrayMesh:
	if not _moulds.has(k):
		var m: ArrayMesh = ArrayMesh.new()
		var s: Dictionary = hand.mould(k)
		m.set("_surfaces", [s])
		if (s.get("lods", []) as Array).is_empty() and int(s["index_count"]) >= 270:
			s["lods"] = _lighter(m)
			m.set("_surfaces", [s])
		m.resource_name = str(hand.mould_name(k))
		_moulds[k] = m
	return _moulds[k] as ArrayMesh


## balls, posts and boxes have coarser cuts of their own; for the other moulds the engine makes them
static func _lighter(m: ArrayMesh) -> Array:
	var im: ImporterMesh = ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, m.surface_get_arrays(0))
	im.generate_lods(60.0, 25.0, [])
	var out: Array = []
	for k in im.get_surface_lod_count(0):
		var idx: PackedInt32Array = im.get_surface_lod_indices(0, k)
		var b: PackedByteArray = PackedByteArray()
		b.resize(idx.size() * 2)
		for i in idx.size():
			b.encode_u16(i * 2, idx[i])
		out.append(im.get_surface_lod_size(0, k))
		out.append(b)
	return out


## the material of what never moves by itself: one for all of them
func toy_material(kind: String) -> ShaderMaterial:
	if not _dress.has(kind):
		var m: ShaderMaterial = in_the_sun(ShaderMaterial.new(), "toy/" + str(TOY[kind]))
		if kind == "glass":
			m.render_priority = 1
		_dress[kind] = m
	return _dress[kind] as ShaderMaterial


# ---------- places ----------
## everything a place is made of (PlaceArt.from), as the story stands
func open_place(key: String, flags: Dictionary) -> Dictionary:
	return hand.open(PlaceArt.chapter_of(key), key, flags)


## only what one has to know to walk in it: its size, its grid, how high its stairs are
func look_at(key: String, flags: Dictionary) -> Dictionary:
	return hand.look(PlaceArt.chapter_of(key), key, flags)


# ---------- small things ----------
## {mesh, alive}: what a toy is made of; alive when it moves by itself, and has to be drawn afresh every time
func toy(what: String) -> Dictionary:
	if not _toys.has(what):
		var item: String = what.trim_prefix("item_") if what.begins_with("item_") else ""
		if hand == null or not hand.has(what, item):
			return {}
		var d: Dictionary = hand.toy(what, item)
		var m: ArrayMesh = mesh_of(d["mesh"], toy_material)
		if not bool(d["alive"]):
			_add_glows(m, d["glows"])
		_toys[what] = {"alive": d["alive"], "item": item, "mesh": m}
	return _toys[what] as Dictionary


## the soft lights of something small go in its own mesh, so that a crowd of them is still a single drawing
func _add_glows(m: ArrayMesh, q: PackedFloat32Array) -> void:
	if q.is_empty():
		return
	var many: int = q.size() / 20
	var v: PackedVector3Array = PackedVector3Array()
	var n: PackedVector3Array = PackedVector3Array()
	var c: PackedColorArray = PackedColorArray()
	var u: PackedVector2Array = PackedVector2Array()
	var k0: PackedFloat32Array = PackedFloat32Array()
	var k1: PackedFloat32Array = PackedFloat32Array()
	var idx: PackedInt32Array = PackedInt32Array()
	for k in many:
		var o: int = k * 20
		for e: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			v.append(Vector3(q[o + 3], q[o + 7], q[o + 11]))
			n.append(Vector3.UP)
			c.append(Color(q[o + 12], q[o + 13], q[o + 14], clampf(q[o + 15], 0.0, 1.0)))
			u.append(e)
			k0.append_array(PackedFloat32Array([q[o + 16], q[o], q[o + 5], q[o + 17]]))
			k1.append_array(PackedFloat32Array([q[o + 18], 0.0, 0.0, 0.0]))
		for e: int in [0, 1, 2, 0, 2, 3]:
			idx.append(k * 4 + e)
	var a: Array = []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	a[Mesh.ARRAY_COLOR] = c
	a[Mesh.ARRAY_TEX_UV] = u
	a[Mesh.ARRAY_CUSTOM0] = k0
	a[Mesh.ARRAY_CUSTOM1] = k1
	a[Mesh.ARRAY_INDEX] = idx
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
	if not _dress.has("glow"):
		var g: ShaderMaterial = ShaderMaterial.new()
		g.shader = preload("res://shaders/toy/sprite.gdshader")
		g.render_priority = 2
		_dress["glow"] = g
	m.surface_set_material(m.get_surface_count() - 1, _dress["glow"])


# ---------- the pages of the story and the sets of the challenges ----------
const ROOFS: Dictionary = {"dance": 2.1, "floor": 2.1, "luminhos": 3.9}      ## sets with something hanging over them that may be cut
const WIDER: Dictionary = {"bell_chimes": 4.7, "musicbox": 3.9}              ## sets that show more of their sides on an upright screen than the page does

func page(what: String) -> StageArt:
	if not _pages.has(what):
		_pages[what] = StageArt.of_page(what)
	return _pages[what] as StageArt


func set_of(what: String) -> StageArt:
	var k: String = "set_" + what
	if not _pages.has(k):
		_pages[k] = StageArt.of_set(what)
	return _pages[k] as StageArt
