extends Node
## Everything seen in the game is drawn by code, here in the device, by the same hand that draws the page (nativo/).
## The easel is where that hand works: it holds what is alive (LiveBody), asks for all of it to be drawn again for each
## picture, and shows the graphics card the table with every line of it (r3_rows). Places, things of the bag, pages and
## sets of the challenges are asked for here too.

const PLACES: Dictionary = {1: ["vila", "bosque", "praia", "tunel", "colina"], 2: ["cratera", "feira", "jardim", "deserto", "piramide"],
	3: ["sotao", "dauphine", "cais", "notredame", "torres", "marte", "montmartre", "bagatelle"],
	4: ["barra", "mercado", "pelourinho", "porto", "raia", "dunas", "aeroporto"], 5: ["casa", "quarto", "rua", "farmacia", "praca", "escola"]}
const WORLD: Dictionary = {"plain": "live", "skin": "live_skin", "walls": "live_skin", "glass": "live_glass"}
const STUDIO: Dictionary = {"plain": "live_studio", "skin": "live_skin_studio", "walls": "live_walls_studio", "glass": "live_glass_studio"}
const TOY: Dictionary = {"plain": "mover", "skin": "mover_skin", "walls": "mover_skin", "glass": "mover_glass"}
const STILL: int = 1 << 10      ## layer of what throws a still shadow
const MOVES: int = 1 << 11      ## layer of what throws a moving one

static var now: float = 0.0       ## the time every film is read at
static var resting: bool = false  ## somebody put a photograph over the world: nobody needs its shadows

var hand: Object = null                      ## the one that draws (nativo/src/mao.cpp)
var eye: PackedFloat32Array = PackedFloat32Array([0.0, 0.0, 99.0, 99.0])      ## the ground the camera looks at, half of what it sees across and away

var took: float = 0.0                       ## how long everybody took to be drawn for the last picture, in milliseconds

var _bodies: Array[LiveBody] = []
var _table: ImageTexture = ImageTexture.new()
var _picture: Image = Image.new()
var _was: float = -1.0
var _ink: Texture2DArray = Texture2DArray.new()      ## how each paint of the living looks (Tinteiro in nativo/src/tintas.hpp), and one of its pages
var _page: Image = Image.create_empty(512, 256, false, Image.FORMAT_RGBA8)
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
	return shader(q[0], str(q[1]) + ("" if str(q[0]).begins_with("toy/shade") or q[0] in ["toy/water", "toy/water_edge", "toy/sea", "toy/pool", "toy/ground_look", "toy/ground_look_edge", "toy/block_paint", "toy/block_leaf", "toy/block_walls", "toy/block_stone"] else "LAMPS"))


func _init() -> void:
	if ClassDB.class_exists("DrawingHand"):
		hand = ClassDB.instantiate("DrawingHand")
		hand.raw(raw)
	else:
		push_error("The drawing library is missing (nativo/bin): build it with nativo/compila.sh")


func _ready() -> void:
	_picture.set_data(320, 4, false, Image.FORMAT_RGBAF, _nothing(4))
	_table.set_image(_picture)
	RenderingServer.global_shader_parameter_set("r3_rows", _table)
	var pages: Array[Image] = []
	for k in 8:
		pages.append(_page)
	_ink.create_from_images(pages)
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


static var _plain: Dictionary = {}

static func _all_of(c: Color) -> ImageTexture:
	if not _plain.has(c):
		var i: Image = Image.create_empty(2, 2, false, Image.FORMAT_RGBA8)
		i.fill(c)
		_plain[c] = ImageTexture.create_from_image(i)
	return _plain[c] as ImageTexture


## the pictures of the shadows of a place where nothing that moves throws one: how deep, and how much sun is taken away
static func white() -> ImageTexture:
	return _all_of(Color.WHITE)


static func nothing() -> ImageTexture:
	return _all_of(Color.TRANSPARENT)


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
	for k: int in hand.inks():
		if hand.ink(_page, k):
			_ink.update_layer(_page, k)
	for w: int in _fields:
		if not is_instance_valid(_fields[w]):
			_fields.erase(w)
			break
		_light_up(_fields[w] as MultiMeshInstance3D, hand.glows(w))
	if news >= 1000000:
		woke.emit()


# ---------- who else throws a shadow ----------
## Small things that are not drawn afresh, and the ones that fly by (FxManager): the hand has to know where they are too,
## for the soft shadows are painted only where something may throw one (ArtStage)
var sparks: PackedFloat32Array = PackedFloat32Array()        ## four numbers each: across, down, up, how far it goes
var _things: Array[MeshInstance3D] = []


func throws(n: MeshInstance3D) -> void:
	n.set_meta("box", n.mesh.get_aabb())
	_things.append(n)


func throwers() -> PackedFloat32Array:
	if _things.is_empty():
		return sparks
	var o: PackedFloat32Array = sparks.duplicate()
	for k in range(_things.size() - 1, -1, -1):
		if not is_instance_valid(_things[k]):
			_things.remove_at(k)
			continue
		var n: MeshInstance3D = _things[k]
		if not (n.is_inside_tree() and n.is_visible_in_tree()):
			continue
		var b: AABB = n.get_meta("box")
		var t: Transform3D = n.global_transform
		var c: Vector3 = t * b.get_center()
		o.append_array([c.x, c.z, c.y, b.size.length() * 0.5 * maxf(t.basis.x.length(), maxf(t.basis.y.length(), t.basis.z.length()))])
	return o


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
		var t: TextMesh = Lettering.make(w, 1.0)
		t.depth = 0.07
		var a: Array = t.get_mesh_arrays()
		if a.size() > Mesh.ARRAY_INDEX and a[Mesh.ARRAY_VERTEX] != null:
			var fit: Vector3 = Lettering.to_fit(w, t)
			var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			for k in v.size():
				v[k] *= fit
			hand.teach(w, v, a[Mesh.ARRAY_NORMAL], a[Mesh.ARRAY_INDEX])


var _leaves: Dictionary = {}

## the creases of a ball of leaves, for each way out of its middle (tools/folhas.gd): "leaf" or, in autumn, "fall"
func leaves(n: String) -> Cubemap:
	if not _leaves.has(n):
		var strip: Image = load("res://art/tex/%s.res" % n)
		var side: int = strip.get_width()
		var sides: Array[Image] = []
		for k in 6:
			var i: Image = strip.get_region(Rect2i(0, k * side, side, side))
			i.generate_mipmaps()
			sides.append(i)
		var c: Cubemap = Cubemap.new()
		c.create_from_images(sides)
		_leaves[n] = c
	return _leaves[n] as Cubemap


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
		var solid: bool = s.code.begins_with("shader_type spatial")
		var as_it_is: bool = raw and (solid and s.code.contains("render_mode unshaded") or not solid and s.code.contains("light.gdshaderinc") or s.code.begins_with("shader_type texture_blit"))
		if extra != "" or as_it_is:
			var v: Shader = Shader.new()
			var at: int = s.code.find(";", s.code.find("render_mode")) + 1
			var more: String = "\n#define RAW\n" if as_it_is else "\n"
			for w in extra.split(" ", false):
				more += "#define %s\n" % w.replace("=", " ")
			v.code = s.code.insert(at, more)
			if as_it_is and solid:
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
		if kind == "plain":
			m.set_shader_parameter("paints", _ink)
		if kind == "glass":
			m.render_priority = 1
		elif ghost:
			var g: ShaderMaterial = ShaderMaterial.new()
			g.shader = shader("toy/live_ghost")
			g.render_priority = 3
			m.next_pass = g
		_dress[k] = m
	return _dress[k] as ShaderMaterial


## of what throws the shadow of the living
func shade_material(_kind: String) -> ShaderMaterial:
	if not _dress.has("shade"):
		_dress["shade"] = in_the_sun(ShaderMaterial.new(), "toy/shade_live")
	return _dress["shade"] as ShaderMaterial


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


## a mould on its own, for the shadows of what comes by the hundred
func mould(k: int) -> ArrayMesh:
	if not _moulds.has(k):
		var m: ArrayMesh = ArrayMesh.new()
		m.set("_surfaces", [hand.mould(k)])
		m.resource_name = str(hand.mould_name(k))
		_moulds[k] = m
	return _moulds[k] as ArrayMesh


## the material of what never moves by itself: one for all of them
func toy_material(kind: String) -> ShaderMaterial:
	if not _dress.has(kind):
		var m: ShaderMaterial = in_the_sun(ShaderMaterial.new(), "toy/" + str(TOY[kind]))
		if kind == "glass":
			m.render_priority = 1
		_dress[kind] = m
	return _dress[kind] as ShaderMaterial


# ---------- places ----------
static func chapter_of(place: String) -> int:
	for ch: int in PLACES:
		if (PLACES[ch] as Array).has(place):
			return ch
	return 0


## everything a place is made of (PlaceArt.from), as the story stands
func open_place(key: String, flags: Dictionary) -> Dictionary:
	return hand.open(chapter_of(key), key, flags)


## only what one has to know to walk in it: its size, its grid, how high its stairs are
func look_at(key: String, flags: Dictionary) -> Dictionary:
	return hand.look(chapter_of(key), key, flags)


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
