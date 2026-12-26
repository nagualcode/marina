class_name VinylCharacter
extends Node3D
## People and animals in soft vinyl. The hand of the easel draws them afresh for every picture (LiveBody); here is only
## what they are doing: which way they look, how fast they go, in what mood they are.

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
## how high they are: what stands over a head begins there
const HEIGHTS: Dictionary = {
	"alice": 1.122, "anatole": 1.304, "andorinha": 1.421, "anselmo": 1.403, "anzol": 1.379, "aristides": 1.361,
	"basilio": 1.323, "basset": 1.075, "bat": 0.571, "bebe": 1.6, "beetle": 0.508, "bel": 1.146, "bemtevi": 0.733,
	"bento": 1.332, "berta": 1.379, "bia": 1.4, "bolinha": 1.589, "broa": 1.362, "bubble": 1.131, "bus": 1.726,
	"caco": 1.362, "calmo": 4.777, "caramelo": 0.948, "cart": 0.987, "cecilia": 1.138, "celeste": 1.304,
	"celestinha": 1.122, "cepilho": 1.362, "chapin": 1.342, "cida": 1.383, "claude": 1.342, "crab": 0.697,
	"cuigno": 1.6, "dade": 1.452, "dama1": 1.421, "dama2": 1.441, "danca1": 1.379, "danca2": 1.122, "danca3": 1.362,
	"dani": 1.431, "dodo": 1.342, "dog": 0.79, "dora": 1.153, "duck": 0.22, "dudu": 1.153, "duna": 1.385,
	"felix": 1.431, "filomena": 1.6, "firefly": 1.441, "flor": 1.304, "fox": 1.009, "frog": 0.538, "gaspard": 1.169,
	"goat": 1.151, "golfinho": 0.993, "grave": 1.6, "grilo": 1.161, "guarda": 1.504, "hedgehog": 0.519, "hen": 0.842,
	"hipolito": 1.362, "iara": 1.146, "jacira": 1.393, "jeanne": 1.421, "jelly": 2.519, "juca": 1.161, "kaue": 1.122,
	"lia": 1.122, "lili": 1.173, "lise": 1.41, "loire": 1.304, "lola": 1.431, "luisa": 1.421, "lulu": 1.122,
	"luminho": 0.57, "lux": 1.6, "mare": 1.421, "margot": 1.362, "marina": 1.122, "marina10": 1.122, "marina2": 1.173,
	"marina3": 1.122, "marina4": 1.122, "marina5": 1.122, "marina6": 1.122, "marina7": 1.122, "marina8": 1.122,
	"marina9": 1.122, "maurice": 1.296, "mico": 0.87, "milton": 1.362, "mimi": 1.431, "mingau": 0.72, "mochibu": 1.156,
	"nara": 1.431, "nestor": 1.421, "nico": 1.4, "nina": 1.122, "nono": 1.304, "odette": 1.41, "otto": 1.403,
	"owl": 0.892, "parafuso": 1.6, "pavao": 1.283, "pernalta": 1.6, "pigeon": 0.854, "pingo": 0.747, "pipo": 1.075,
	"pitanga": 1.122, "pombo5": 0.866, "prego": 1.441, "quitute": 1.6, "raul": 1.304, "rosa4": 1.441, "safira": 0.72,
	"santos": 1.327, "santos0": 1.327, "senhor1": 1.483, "senhor2": 1.441, "slug": 0.441, "sopro": 0.986,
	"sparrow": 0.613, "tereza": 1.6, "tiao": 1.504, "tito": 1.122, "tortoise": 1.6, "tumtum": 1.6, "tuti": 1.173,
	"valdir": 1.441, "violeta": 1.337, "vodisco": 1.355, "volt": 1.6, "vovo": 1.304, "yumi": 1.107, "zeca": 1.161,
	"zefa": 1.362
}
## what people know how to do (each animal knows its own: PODE in nativo/cenas.js)
const PEOPLE: PackedStringArray = ["idle", "wave", "sit", "work", "dance", "hug", "scared", "lift", "hold", "push", "play", "listen", "chop", "kite", "sleep", "pump", "roll", "drum", "ginga", "swim", "float", "photo", "chiu", "piano", "solo", "baixo", "sopra"]
## a pose asked for by the story -> the poses that will do, best first
const POSES: Dictionary = {
	"chop": ["work"], "kite": ["wave"], "lift": ["wave"], "hold": ["work"], "push": ["work"], "play": ["work"], "sleep": ["sit"],
	"drum": ["work"], "ginga": ["dance"], "photo": ["hold"], "float": ["swim"],
}
const MELT: float = 0.2

static var _known: Dictionary = {}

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
var studio: PhotoStudio = null       ## under whose lamps they stand (null: the sun of the place)
var fine: bool = false               ## for photographs: cut as finely as can be
var height: float = 1.1
var statue: bool = false             ## holding still, whatever happens

var _body: LiveBody
var _wears: String = ""
var _poses: Variant = null           ## what it knows how to do; null for people
var _pose: String = ""
var _was: Array = ["", false, "", false, false]      ## mode, is_moving, mood, is_talking and lantern, as its drawing knows them
var _lift_item_node: Node3D
var _indicator_node: Node3D
var _indicator_y: float = 1.35
var _rider_mount: Node3D
var _last_pos: Vector3 = Vector3.INF
var _speed: float = 0.0
var _spin_t: float = 0.0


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


## has somebody a drawing of their own?
static func is_drawn(who: String) -> bool:
	return HEIGHTS.has(str(WEARS.get(who, who)))


static func _poses_of(w: String) -> Variant:
	if not _known.has(w):
		var p: Variant = Easel.hand.poses(w) if Easel.hand != null else null
		_known[w] = str(p).split(" ", false) if p != null else null
	return _known[w]


func setup(look_id: String, custom_seed: float = 0.0, col_override: String = "") -> void:
	char_id = look_id
	seed_v = custom_seed
	creature_color = col_override
	_wears = str(WEARS.get(look_id, look_id))
	if not is_drawn(look_id):
		push_warning("No drawing for '%s'" % look_id)
		_wears = "lia"
	if _body == null:
		_body = LiveBody.new()
		_body.name = "Body"
		_body.rotation.y = -PI * 0.5          # drawn looking along x; the game looks along z
		_body.studio = studio
		add_child(_body)
		_rider_mount = Node3D.new()
		_rider_mount.name = "RiderMount"
		add_child(_rider_mount)
	var o: Dictionary = {"seed": custom_seed}
	if col_override != "":
		o["col"] = col_override
	if _wears.begins_with("marina"):          # her braids swing, and she cannot keep still for long
		o["spring"] = 1
		o["fidget"] = 1
	if fine:
		o["zoom"] = 4.0
	_body.start("someone", _wears, o)
	_poses = _poses_of(_wears)
	height = float(HEIGHTS[_wears])
	_indicator_y = height + 0.3
	_rider_mount.position = Vector3(0.0, 1.0 if _wears == "tortoise" else 0.22, 0.0)
	_pose = "idle"
	_look_alive(false)


## another set of clothes for the same person (Marina between chapters)
func wear(look_id: String) -> void:
	if str(WEARS.get(look_id, look_id)) != _wears:
		setup(look_id, seed_v, creature_color)


# ---------- poses ----------
func _knows(p: String) -> bool:
	return PEOPLE.has(p) if _poses == null else (_poses as PackedStringArray).has(p)


func _pose_wanted() -> String:
	if is_moving and mode != "swim" and mode != "roll":
		if mode == "flee" and _knows("flee"):
			return "flee"
		return "fly" if _knows("fly") and (mode == "fly" or not _knows("walk")) else "idle"
	if _knows(mode):
		return mode
	for p: String in POSES.get(mode, []):
		if _knows(p):
			return p
	return "idle"


func _play(p: String, melt: bool = true) -> void:
	if p == _pose:
		return
	_pose = p
	_body.pose(p, melt)


## a statue: whatever the pose was doing, it stays there until let go
func hold_still(on: bool) -> void:
	if on == statue or _body == null:
		return
	statue = on
	if _body.id >= 0:
		Easel.hand.hold(_body.id, on)


# ---------- the face ----------
func _show_face() -> void:
	var m: String = mood
	if mode == "sleep":
		m = "sleep"
	elif mode == "scared" and m == "normal":
		m = "scared"
	elif (mode == "dance" or mode == "wave" or mode == "lift" or mode == "hug") and m == "normal":
		m = "happy2" if mode != "wave" else "happy"
	_body.tell("mood", null if m == "normal" else m)
	_body.tell("talk", 1 if is_talking else 0)
	_body.tell("lamp", 5 if lantern else 0)


## the drawing is told only what has changed
func _look_alive(melt: bool = true) -> void:
	_was = [mode, is_moving, mood, is_talking, lantern]
	_play(_pose_wanted(), melt)
	_show_face()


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
	_body.show_through()


func face_toward(world_pos: Vector3) -> void:
	var d: Vector3 = world_pos - global_position
	if d.x * d.x + d.z * d.z > 0.001:
		target_yaw = atan2(d.x, d.z)


func _process(delta: float) -> void:
	if _body == null:
		return
	# (somebody who stands still is not moved, not even to the same place: that costs as much as moving them)
	var turn: float = angle_difference(rotation.y, target_yaw)
	if absf(turn) > 0.0005:
		rotation.y += turn * minf(1.0, delta * (14.0 if is_moving else 10.0))
	if is_moving:
		var at: Vector3 = global_position
		if _last_pos != Vector3.INF and delta > 0.0:
			_speed = lerpf(_speed, minf(Vector2(at.x - _last_pos.x, at.z - _last_pos.z).length() / delta, 8.0), minf(1.0, delta * 9.0))
		_last_pos = at
	else:
		_speed = 0.0
		_last_pos = Vector3.INF
	if statue:
		return
	if mode != _was[0] or is_moving != _was[1] or mood != _was[2] or is_talking != _was[3] or lantern != _was[4]:
		_look_alive()
	_body.step(delta, maxf(0.06, _speed) if is_moving else 0.0)
	if _lift_item_node != null:
		_spin_t += delta
		var u: float = _spin_t
		var pop: float = minf(1.0, u * 4.0)
		var s: float = pop * (1.0 + sin(minf(1.0, u * 3.0) * PI) * 0.35)
		_lift_item_node.scale = Vector3.ONE * maxf(0.02, s)
		_lift_item_node.rotation.y = -rotation.y + u * 1.5
		_lift_item_node.position.y = 1.36 + minf(1.0, u * 3.0) * 0.16 + sin(u * 3.0) * 0.02
