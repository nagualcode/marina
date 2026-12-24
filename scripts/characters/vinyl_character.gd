class_name VinylCharacter
extends Node3D
## People and animals in soft vinyl. The drawings and their poses come from the studio (res://art/actors); the graphics
## card plays them by itself (shaders/toy/rig), so somebody who goes on doing the same thing costs the processor nothing.

## who speaks: the name under the words
const LOOKS: Dictionary = {
	"marina": {"name": "Marina"},
	"vovo": {"name": "Vovô João"},
	"tito": {"name": "Tito"},
	"lia": {"name": "Lia"},
	"broa": {"name": "Dona Broa"},
	"prego": {"name": "Seu Prego"},
	"cepilho": {"name": "Mestre Cepilho"},
	"flor": {"name": "Dona Flor"},
	"anzol": {"name": "Seu Anzol"},
	"mare": {"name": "Dona Maré"},
	"zeca": {"name": "Zeca"},
	"mochibu": {"name": "Mochibu"},
	"raposo": {"name": "Raposo"},
	"tartaruga": {"name": "Dona Tartaruga"},
	"mingau": {"name": "Safira"},
	"sopro": {"name": "Sopro"},
	"capitao": {"name": "Capitão"},
	"bolinha": {"name": "Bolinha"},
	"parafuso": {"name": "Seu Parafuso"},
	"grave": {"name": "Grave"},
	"tumtum": {"name": "Tum-Tum"},
	"quitute": {"name": "Dona Quitute"},
	"tuti": {"name": "Tuti"},
	"vodisco": {"name": "Vó Disco"},
	"calmo": {"name": "Gigante Calmo"},
	"bebe": {"name": "Bebê Gigante"},
	"pernalta": {"name": "Pernalta"},
	"duna": {"name": "Vó Duna"},
	"lux": {"name": "DJ Lux"},
	"volt": {"name": "DJ Volt"},
	"celeste": {"name": "Vovó Maria"},
	"gaspard": {"name": "Gaspard"},
	"margot": {"name": "Margot"},
	"anatole": {"name": "Anatole"},
	"aristides": {"name": "Aristides"},
	"odette": {"name": "Odette"},
	"maurice": {"name": "Seu Maurice"},
	"loire": {"name": "Seu Loire"},
	"jeanne": {"name": "Jeanne"},
	"violeta": {"name": "Violeta"},
	"anselmo": {"name": "Seu Anselmo"},
	"filomena": {"name": "Filomena"},
	"felix": {"name": "Félix"},
	"hipolito": {"name": "Seu Hipólito"},
	"berta": {"name": "Dona Berta"},
	"claude": {"name": "Claude"},
	"mimi": {"name": "Mimi"},
	"santos": {"name": "Santos Dumont"},
	"chapin": {"name": "Chapin"},
	"cuigno": {"name": "Kuigno"},
	"pega": {"name": "Dona Pega"},
	"pavao": {"name": "Pavão"},
	"lili": {"name": "Lili"},
	"guarda": {"name": "O guarda"},
	"lulu": {"name": "Lulu"},
	"pipo": {"name": "Pipo"},
	"narr": {"name": ""},
	# chapter 4
	"otto": {"name": "Tio Otto"},
	"dani": {"name": "Tia Dani"},
	"nono": {"name": "Seu Nonô"},
	"zefa": {"name": "Dona Zefa"},
	"bento": {"name": "Mestre Bento"},
	"valdir": {"name": "Seu Valdir"},
	"juca": {"name": "Juca"},
	"jacira": {"name": "Dona Jacira"},
	"tiao": {"name": "Mestre Tião"},
	"nina": {"name": "Nina"},
	"dudu": {"name": "Dudu"},
	"caco": {"name": "Caco"},
	"andorinha": {"name": "Mestra Andorinha"},
	"grilo": {"name": "Grilo"},
	"pitanga": {"name": "Pitanga"},
	"nara": {"name": "Nara"},
	"iara": {"name": "Iara"},
	"kaue": {"name": "Kauê"},
	"rosa4": {"name": "Comandante Rosa"},
	"mico": {"name": "Chiclete"},
	"caramelo": {"name": "Caramelo"},
	"pingo": {"name": "Tartaruguinha"},
	"bemtevi": {"name": "Bem-te-vi"},
	"bia": {"name": "Bia"},
	"raul": {"name": "Seu Raul"},
	# chapter 5
	"dade": {"name": "Papai Dade"},
	"lise": {"name": "Mamãe Lise"},
	"tereza": {"name": "Tereza"},
	"safira": {"name": "Safira"},
	"basilio": {"name": "Seu Basílio"},
	"cida": {"name": "Dona Cida"},
	"nestor": {"name": "Nestor"},
	"lola": {"name": "Lola"},
	"dodo": {"name": "Seu Dodô"},
	"nico": {"name": "Nico"},
	"milton": {"name": "Seu Milton"},
	"luisa": {"name": "Professora Luísa"},
	"bel": {"name": "Bel"},
	"alice": {"name": "Alice"},
	"cecilia": {"name": "Cecília"},
	"yumi": {"name": "Yumi"},
	"dora": {"name": "Dora"},
	"pombo5": {"name": "Pombo de colete"},
}

const SPEAKER_COLORS: Dictionary = {
	"marina": Color("#ee4f3f"),
	"vovo": Color("#5f9e64"),
	"tito": Color("#4f7fc9"),
	"lia": Color("#e3aa24"),
	"broa": Color("#e98aa0"),
	"prego": Color("#5d7f99"),
	"cepilho": Color("#b86b3a"),
	"flor": Color("#5fae6a"),
	"anzol": Color("#2f6fbf"),
	"mare": Color("#4b7fb8"),
	"capitao": Color("#54a848"),
	"zeca": Color("#6b8a4e"),
	"mochibu": Color("#f0889e"),
	"raposo": Color("#d96b34"),
	"tartaruga": Color("#4c8a56"),
	"mingau": Color("#6495ed"),
	"sopro": Color("#6bbbe8"),
	"narr": Color("#7c6470"),
	# Chapter 2
	"bolinha": Color("#8e68e8"),
	"parafuso": Color("#d9923b"),
	"grave": Color("#7a58d8"),
	"tumtum": Color("#e86a4a"),
	"quitute": Color("#e682b4"),
	"tuti": Color("#58b8d8"),
	"vodisco": Color("#c868e8"),
	"calmo": Color("#5a8ae0"),
	"bebe": Color("#78c2f0"),
	"pernalta": Color("#f07848"),
	"duna": Color("#d9689a"),
	"lux": Color("#52c8e8"),
	"volt": Color("#d9a232"),
	# Chapter 3
	"celeste": Color("#6ea872"),
	"gaspard": Color("#8a6244"),
	"margot": Color("#c85444"),
	"anatole": Color("#5a6c88"),
	"aristides": Color("#8a664c"),
	"odette": Color("#5c7a9e"),
	"maurice": Color("#3f5f9e"),
	"loire": Color("#4a78a8"),
	"jeanne": Color("#3a629a"),
	"violeta": Color("#8a5ec0"),
	"anselmo": Color("#6e645c"),
	"filomena": Color("#8e887e"),
	"felix": Color("#7a5842"),
	"hipolito": Color("#d94e3f"),
	"berta": Color("#4f78b8"),
	"claude": Color("#4a5882"),
	"mimi": Color("#e8547a"),
	"santos": Color("#b88a4a"),
	"chapin": Color("#5c6e7e"),
	"cuigno": Color("#8e7a6a"),
	"pega": Color("#4a5878"),
	"pavao": Color("#3a9a98"),
	"lili": Color("#e07ab0"),
	"guarda": Color("#3a4a78"),
	"lulu": Color("#d86a8a"),
	"pipo": Color("#5a8a5a"),
	"otto": Color("#d9742e"),
	"dani": Color("#24907f"),
	"nono": Color("#2f8fa3"),
	"zefa": Color("#c9741c"),
	"bento": Color("#2f7fa8"),
	"valdir": Color("#b5483c"),
	"juca": Color("#2f8fc4"),
	"jacira": Color("#c2688a"),
	"tiao": Color("#2f8a48"),
	"nina": Color("#c98a14"),
	"dudu": Color("#d0443a"),
	"caco": Color("#2f8a4a"),
	"andorinha": Color("#b5483c"),
	"grilo": Color("#4a8f45"),
	"pitanga": Color("#d0443a"),
	"nara": Color("#2f84b4"),
	"iara": Color("#24897a"),
	"kaue": Color("#3f6fd0"),
	"rosa4": Color("#26467a"),
	"mico": Color("#8a7664"),
	"caramelo": Color("#b8742c"),
	"pingo": Color("#3f8a72"),
	"bemtevi": Color("#b88a14"),
	"dade": Color("#3f6f9f"),
	"lise": Color("#7a64c8"),
	"tereza": Color("#d08a1a"),
	"safira": Color("#6495ed"),
	"pombo5": Color("#c9414f"),
	"basilio": Color("#2f8a5a"),
	"cida": Color("#d0622c"),
	"nestor": Color("#3a8a56"),
	"lola": Color("#d0443a"),
	"dodo": Color("#7a4a34"),
	"nico": Color("#c9801c"),
	"milton": Color("#c0483a"),
	"luisa": Color("#2a7f8a"),
	"bel": Color("#d04f8a"),
	"alice": Color("#3f8fc8"),
	"cecilia": Color("#3f8a58"),
	"yumi": Color("#d8506a"),
	"dora": Color("#7a5ac8"),
	"bia": Color("#e0607a"),
	"raul": Color("#3f8f7a"),
}

## the story's names for some of them, and the drawing each one wears
const WEARS: Dictionary = {
	"raposo": "fox", "tartaruga": "tortoise", "capitao": "mare", "sapo": "frog", "cabra": "goat", "biscoito": "dog",
	"galinha": "hen", "pega": "sparrow", "baguete": "basset", "pombo": "pigeon",
}
const BASE_COLORS: Dictionary = {"frog": "#6cc24f", "hen": "#fffaf0", "goat": "#fbf7ef"}
## a pose asked for by the story -> the poses that will do, best first
const POSES: Dictionary = {
	"talk": ["talk", "idle"], "chop": ["chop", "work"], "kite": ["kite", "wave"], "lift": ["lift", "wave"], "hold": ["hold", "work"],
	"push": ["push", "work"], "play": ["play", "work"], "swim": ["swim", "idle"], "sleep": ["sleep", "sit", "idle"], "fly": ["fly", "idle"],
	"sing": ["sing", "idle"], "fan": ["fan", "idle"], "flee": ["flee", "walk"], "peek": ["peek", "idle"], "sly": ["sly", "idle"], "run": ["run", "walk"],
	"drum": ["drum", "work"], "ginga": ["ginga", "dance"], "photo": ["photo", "hold"], "float": ["float", "swim", "idle"],
	"stand": ["stand", "idle"], "listen": ["listen", "idle"], "dance": ["dance", "talk"], "happy": ["idle"],
}
const MELT: float = 0.2

static var _shelf: Dictionary = {}
static var _dyed: Dictionary = {}

var char_id: String = "marina"
var mode: String = "idle"
var mood: String = "normal"
var is_talking: bool = false
var seed_v: float = 0.0
var is_moving: bool = false
var target_yaw: float = 0.0
var creature_color: String = "#ffffff"
var cloud_scale: float = 1.0
var lantern: bool = false
var in_studio: bool = false          ## lit by the photographer's lamps instead of the place's sun
var height: float = 1.1

var _art: ActorArt
var _body: MeshInstance3D
var _mats: Array[ShaderMaterial] = []
var _clip: String = ""
var _clip_t0: float = 0.0
var statue: bool = false                 ## holding still, whatever happens
var _statue_at: float = 0.0
var _clip_rate: float = 1.0
var _face_key: String = ""
var _lift_item_node: Node3D
var _indicator_node: Node3D
var _indicator_y: float = 1.35
var _rider_mount: Node3D
var _blob: MeshInstance3D
var _last_pos: Vector3 = Vector3.INF
var _speed: float = 0.0
var _spin_t: float = 0.0


static func art_of(who: String) -> ActorArt:
	var w: String = str(WEARS.get(who, who))
	if not _shelf.has(w):
		var path: String = "res://art/actors/%s.res" % w
		if not ResourceLoader.exists(path):
			push_warning("No drawing for '%s'" % who)
			path = "res://art/actors/lia.res"
		_shelf[w] = load(path)
	return _shelf[w] as ActorArt


static func clear_shelf() -> void:
	_shelf.clear()
	_dyed.clear()


## those who stayed behind in another place go out of memory: each one is a mesh and a film
static func tidy_shelf() -> void:
	var one: Dictionary = {"nobody": RefCounted.new()}
	var alone: int = (one["nobody"] as RefCounted).get_reference_count()       # how it counts what only a shelf holds
	for d: Dictionary in [_dyed, _shelf]:
		for k: String in d.keys():
			if (d[k] as RefCounted).get_reference_count() <= alone:
				d.erase(k)


## what Marina wears depends on the story: pyjamas for the dream, the necklace, the beret, a straw hat, a swimming cap
static func marina_look() -> String:
	match GameState.chapter:
		2:
			return "marina2"
		3:
			if GameState.has_flag("boina"):
				return "marina4"
			if GameState.has_flag("colar") or GameState.has_flag("intro3") and GameState.place != "sotao":
				return "marina3"
		4:
			if GameState.has_flag("maio"):
				return "marina6"
			return "marina7" if GameState.has_flag("medalha") else "marina5"
		5:
			if GameState.has_flag("coroa5"):
				return "marina10"
			return "marina9" if GameState.has_flag("uniforme5") else "marina8"
	return "marina"


func setup(look_id: String, custom_seed: float = 0.0, col_override: String = "") -> void:
	char_id = look_id
	seed_v = custom_seed
	creature_color = col_override
	_art = art_of(look_id)
	if _body == null:
		_body = MeshInstance3D.new()
		_body.name = "Body"
		_body.rotation.y = -PI * 0.5          # drawn looking along x; the game looks along z
		_body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_body)
		_rider_mount = Node3D.new()
		_rider_mount.name = "RiderMount"
		add_child(_rider_mount)
	_dress()
	height = _art.bounds.end.y - 0.15 if _art.clips.is_empty() else _standing_height()
	_indicator_y = height + 0.3
	_rider_mount.position = Vector3(0.0, 1.0 if str(WEARS.get(look_id, look_id)) == "tortoise" else 0.22, 0.0)
	_clip = ""
	_play(_pose_wanted(), 0.0)
	_show_face(true)


## another set of clothes for the same person (Marina between chapters)
func wear(look_id: String) -> void:
	if look_id == _art.key:
		return
	var ghost: bool = not _mats.is_empty() and _mats[0].next_pass != null
	setup(look_id, seed_v, creature_color)
	if ghost:
		enable_occluded_silhouette()


func _standing_height() -> float:
	var h: float = 0.0
	if _art.face.has("head"):
		return float((_art.face["head"] as Array)[2]) + 0.34
	h = _art.bounds.end.y - 0.15
	return minf(h, 1.6)


func _dress() -> void:
	_mats.clear()
	var m: ArrayMesh = _art.mesh if _art.mesh != null else _art.states.values()[0] as ArrayMesh
	if creature_color != "" and BASE_COLORS.has(_art.key) and creature_color != str(BASE_COLORS[_art.key]):
		var k: String = _art.key + creature_color
		if not _dyed.has(k):
			_dyed[k] = _art.recolored(Color(str(BASE_COLORS[_art.key])), Color(creature_color))
		m = _dyed[k] as ArrayMesh
	_body.mesh = m
	_body.custom_aabb = _art.bounds
	_body.layers = 1 | ArtStage.MOVES
	for s in m.get_surface_count():
		var mat: ShaderMaterial = m.surface_get_material(s).duplicate() as ShaderMaterial
		if in_studio:
			_to_studio(mat)
		_body.set_surface_override_material(s, mat)
		_mats.append(mat)
	_tell("shift", seed_v * 1.7)
	var rows: Array = _art.face.get("blink:1", [0, 0, 0])
	_tell("lids", Vector4(rows[0], 1.0 if _art.face.has("blink:1") else 0.0, 0.0, seed_v))
	if _art.face.has("talk:1"):
		_tell("speech", Vector3(_art.face["talk:1"][2], _art.face["talk:2"][2], _art.face["talk:3"][2]))


static func _to_studio(mat: ShaderMaterial) -> void:
	var w: String = mat.shader.resource_path.get_file().get_basename()
	if ToyModels.IN_STUDIO.has(w):
		mat.shader = load("res://shaders/toy/%s.gdshader" % ToyModels.IN_STUDIO[w]) as Shader


## what the photographer has to light (only once the character is dressed)
func studio_materials() -> Array[ShaderMaterial]:
	return _mats


func _tell(what: String, v: Variant) -> void:
	for m in _mats:
		m.set_shader_parameter(what, v)
		if m.next_pass != null:
			(m.next_pass as ShaderMaterial).set_shader_parameter(what, v)


# ---------- poses ----------
func _pose_wanted() -> String:
	var L: Dictionary = _art.clips if not _art.clips.is_empty() else _art.states
	if is_moving and mode != "swim" and mode != "roll":
		if _speed > 3.1 and L.has("run"):
			return "run"
		if L.has("flee") and mode == "flee":
			return "flee"
		if L.has("walk"):
			return "walk"
		if L.has("fly"):
			return "fly"
	if is_talking and mode == "idle" and L.has("talk"):
		return "talk"
	if L.has(mode):
		return mode
	for p: String in POSES.get(mode, []):
		if L.has(p):
			return p
	return "idle" if L.has("idle") else str(L.keys()[0])


func _play(clip: String, melt: float = MELT) -> void:
	if clip == _clip:
		return
	_clip = clip
	if _art.clips.is_empty():
		var m: ArrayMesh = _art.states[clip] as ArrayMesh
		if _body.mesh != m and creature_color == "":
			_dress_state(m)
		return
	var c: Array = _art.clips[clip]
	var now: float = ArtStage.now
	if melt > 0.0 and not _mats.is_empty():
		_tell("clip_b", _mats[0].get_shader_parameter("clip_a"))
	_clip_rate = float(c[2])
	_clip_t0 = now - (seed_v * 1.7 if clip == "idle" or clip == "sit" or clip == "sleep" else 0.0)
	_tell("clip_a", Vector4(float(c[0]), float(c[1]), _clip_rate, _clip_t0))
	_tell("melt", Vector2(now if melt > 0.0 else -9.0, maxf(melt, 0.01)))


func _dress_state(m: ArrayMesh) -> void:
	var before: ShaderMaterial = _mats[0] if not _mats.is_empty() else null
	_mats.clear()
	_body.mesh = m
	for s in m.get_surface_count():
		var mat: ShaderMaterial = m.surface_get_material(s).duplicate() as ShaderMaterial
		mat.set_shader_parameter("shift", seed_v * 1.7)
		if in_studio:
			_to_studio(mat)
			for q: String in ["s_m", "s_shadow", "s_shz"]:
				if before != null:
					mat.set_shader_parameter(q, before.get_shader_parameter(q))
		_body.set_surface_override_material(s, mat)
		_mats.append(mat)


## a statue: whatever the pose was doing, it stays there until let go
func hold_still(on: bool) -> void:
	if on == statue or _art == null:
		return
	statue = on
	if _art.clips.is_empty() or not _art.clips.has(_clip):
		return
	var c: Array = _art.clips[_clip]
	var now: float = ArtStage.now
	if on:
		_statue_at = (now - _clip_t0) * _clip_rate
		_tell("clip_a", Vector4(float(c[0]), float(c[1]), 0.0001, now - _statue_at / 0.0001))
	else:
		_clip_t0 = now - _statue_at / maxf(0.001, _clip_rate)
		_tell("clip_a", Vector4(float(c[0]), float(c[1]), _clip_rate, _clip_t0))


## steps keep time with the ground: the film of the walk runs as fast as she goes
func _keep_step() -> void:
	var c: Array = _art.clips.get(_clip, [])
	if c.size() < 5 or float(c[4]) <= 0.0:
		return
	var want: float = float(c[2]) * clampf(_speed / float(c[4]), 0.45, 1.9)
	if absf(want - _clip_rate) < 0.05 * _clip_rate:
		return
	var now: float = ArtStage.now
	var at: float = (now - _clip_t0) * _clip_rate
	_clip_rate = want
	_clip_t0 = now - at / want
	_tell("clip_a", Vector4(float(c[0]), float(c[1]), _clip_rate, _clip_t0))


# ---------- the face ----------
func _show_face(force: bool = false) -> void:
	if _art.face.is_empty():
		return
	var m: String = mood
	if mode == "sleep":
		m = "sleep"
	elif mode == "scared" and m == "normal":
		m = "scared"
	elif (mode == "dance" or mode == "wave" or mode == "lift" or mode == "hug") and m == "normal":
		m = "happy2" if mode != "wave" else "happy"
	var k: String = "%s|%s|%s" % [m, is_talking, lantern]
	if k == _face_key and not force:
		return
	_face_key = k
	var row: Array = _art.face.get("mood:" + m, _art.face.get("mood:None", _art.face.get("mood:<null>", [0, 0, 0])))
	_tell("face", Vector4(row[0], row[1], row[2], 1.0 if lantern else 0.0))
	var b: Array = _art.face.get("blink:1", [0, 0, 0])
	_tell("lids", Vector4(b[0], 0.0 if m == "happy2" or m == "sleep" else 1.0, 1.0 if is_talking else 0.0, seed_v))


# ---------- things around them ----------
func set_cloud_scale(sc: float) -> void:
	cloud_scale = sc
	_body.scale = Vector3(sc, sc, sc)
	_rider_mount.position = Vector3(0.0, 0.22 * sc, 0.0)


func get_rider_mount() -> Node3D:
	return _rider_mount


## the little star over the head of who has something to say (all the stars are drawn at once, by PlaceCast)
func set_indicator_visible(vis: bool) -> void:
	if vis and _indicator_node == null:
		_indicator_node = Node3D.new()
		_indicator_node.name = "Indicator"
		add_child(_indicator_node)
	if _indicator_node != null:
		_indicator_node.visible = vis


## what she has just been given, over her head for all to see
func show_lift_item(_color_hex: String, item_id: String = "") -> void:
	hide_lift_item()
	_lift_item_node = Node3D.new()
	_lift_item_node.name = "Found"
	var it: MeshInstance3D = ToyModels.item(item_id if item_id != "" else "estrela")
	if it != null:
		it.scale = Vector3.ONE * 0.92
		_lift_item_node.add_child(it)
	_lift_item_node.position = Vector3(0.0, height + 0.2, 0.0)
	_lift_item_node.scale = Vector3.ONE * 0.05
	add_child(_lift_item_node)
	_spin_t = 0.0
	mode = "lift"


func hide_lift_item() -> void:
	if _lift_item_node != null:
		_lift_item_node.queue_free()
		_lift_item_node = null
	if mode == "lift":
		mode = "idle"


## behind a house or a tree, a soft shape of her shows through
func enable_occluded_silhouette() -> void:
	for m in _mats:
		if not m.shader.resource_path.get_file() in ["rig.gdshader", "rig_skin.gdshader"]:
			continue
		var g: ShaderMaterial = ShaderMaterial.new()
		g.shader = preload("res://shaders/toy/rig_ghost.gdshader")
		g.render_priority = 3
		for p: String in ["tracks", "bones", "clip_a", "clip_b", "melt", "face", "lids", "speech"]:
			var v: Variant = m.get_shader_parameter(p)
			if v != null:
				g.set_shader_parameter(p, v)
		m.next_pass = g


func face_toward(world_pos: Vector3) -> void:
	var d: Vector3 = world_pos - global_position
	if d.x * d.x + d.z * d.z > 0.001:
		target_yaw = atan2(d.x, d.z)


func _process(delta: float) -> void:
	if _art == null:
		return
	if _last_pos != Vector3.INF and delta > 0.0:
		var v: float = Vector2(global_position.x - _last_pos.x, global_position.z - _last_pos.z).length() / delta
		_speed = lerpf(_speed, minf(v, 8.0), minf(1.0, delta * 9.0))
	_last_pos = global_position
	rotation.y = lerp_angle(rotation.y, target_yaw, minf(1.0, delta * (14.0 if is_moving else 10.0)))
	if statue:
		return
	_play(_pose_wanted())
	if is_moving:
		_keep_step()
	_show_face()
	if _indicator_node != null and _indicator_node.visible:
		_indicator_node.rotation.y += delta * 1.8
		_indicator_node.position.y = _indicator_y + sin(ArtStage.now * 3.2 + seed_v) * 0.05
	if _lift_item_node != null:
		_spin_t += delta
		var u: float = _spin_t
		var pop: float = minf(1.0, u * 4.0)
		var s: float = pop * (1.0 + sin(minf(1.0, u * 3.0) * PI) * 0.35)
		_lift_item_node.scale = Vector3.ONE * maxf(0.02, s)
		_lift_item_node.rotation.y = -rotation.y + u * 1.5
		_lift_item_node.position.y = 1.36 + minf(1.0, u * 3.0) * 0.16 + sin(u * 3.0) * 0.02
