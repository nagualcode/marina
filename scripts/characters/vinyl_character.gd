class_name VinylCharacter
extends Node3D
## Articulated procedural vinyl-toy characters & creatures for all of Chapter 1.

const LOOKS: Dictionary = {
	"marina": {
		"size": "kid", "skin": "#ffdcc6", "cheek": "#ff8f86", "hair": "#6b3a26", "hair2": "#8a5236",
		"hair_style": "braids", "ribbon": "#ff4f5e", "top": "#fffaf0", "low": "dress",
		"dress": "#ee4f3f", "dress2": "#c93a2c", "legs": "#fff6ea", "shoes": "#7a4632",
		"bag": "#c4874a", "scarf": "#ffcf3f", "eye": "#2a1712", "name": "Marina",
	},
	"vovo": {
		"size": "old", "skin": "#f6cdb0", "cheek": "#f29a8a", "hair": "#f4f1ea",
		"hair_style": "bald", "beard": "big", "glasses": true, "top": "#fff6e6",
		"vest": "#5f9e64", "low": "pants", "pants": "#7b5a44", "shoes": "#5a3a2a", "eye": "#3b2218", "name": "Vovô",
	},
	"tito": {
		"size": "kid", "skin": "#ffd7bb", "cheek": "#ff9a86", "hair": "#3f2a22",
		"hair_style": "cap", "hat": "flatcap", "hat_col": "#4f7fc9", "top": "#7fc0ee",
		"low": "shorts", "pants": "#8a6a4e", "legs": "#ffd7bb", "shoes": "#6b4532", "eye": "#2b1a12", "name": "Tito",
	},
	"lia": {
		"size": "kid", "skin": "#ffd7bb", "cheek": "#ff9a86", "hair": "#3f2a22", "hair2": "#5a3d2e",
		"hair_style": "bob", "ribbon": "#7fc0ee", "top": "#fffaf0", "low": "dress",
		"dress": "#ffcf3f", "dress2": "#e3aa24", "legs": "#ffffff", "shoes": "#c9412f", "eye": "#2b1a12", "name": "Lia",
	},
	"broa": {
		"size": "big", "skin": "#ffd2b8", "cheek": "#ff8f86", "hair": "#c46a3c",
		"hair_style": "short", "hat": "chef", "top": "#ffe7d6", "low": "skirt",
		"skirt": "#e98aa0", "apron": "#ffffff", "shoes": "#8a5a3a", "eye": "#3b2218", "name": "Dona Broa",
	},
	"prego": {
		"size": "adult", "skin": "#f4c9a8", "cheek": "#ef9a86", "hair": "#55463f",
		"hair_style": "short", "mustache": "#55463f", "glasses": true, "top": "#d9e6ee",
		"apron": "#5d7f99", "low": "pants", "pants": "#4f5560", "shoes": "#3f3a3a", "eye": "#2b1a12", "name": "Seu Prego",
	},
	"cepilho": {
		"size": "big", "skin": "#e9b58e", "cheek": "#e08a72", "hair": "#2f2622",
		"hair_style": "short", "hat": "bandana", "hat_col": "#e8453c", "beard": "stubble",
		"top": "#f3e2c4", "straps": "#5a6f8a", "low": "pants", "pants": "#5a6f8a", "shoes": "#4a3328", "eye": "#2b1a12", "name": "Mestre Cepilho",
	},
	"flor": {
		"size": "old", "skin": "#f8d4bb", "cheek": "#f59a9a", "hair": "#e9e4dc",
		"hair_style": "bun", "hat": "sun", "hat_col": "#f4d27a", "top": "#9ed27a",
		"low": "skirt", "skirt": "#5fae6a", "apron": "#fff4e0", "shoes": "#7a4a33", "glasses": true, "eye": "#3b2218", "name": "Dona Flor",
	},
	"anzol": {
		"size": "adult", "skin": "#e8b48c", "cheek": "#e08a72", "hair": "#cfc8bd",
		"hair_style": "short", "hat": "sailor", "hat_col": "#2f4f7f", "beard": "short",
		"top": "#ffffff", "stripes": "#3f6fbf", "low": "pants", "pants": "#e3c79a", "shoes": "#5a3a2a", "eye": "#2b1a12", "name": "Seu Anzol",
	},
	"mare": {
		"size": "adult", "skin": "#f6cdb2", "cheek": "#f29a8a", "hair": "#bfbab4",
		"hair_style": "bun", "glasses": true, "top": "#5c8fc7", "shawl": "#e9775a",
		"low": "skirt", "skirt": "#3f5f8f", "shoes": "#4a3328", "parrot": true, "eye": "#2b1a12", "name": "Dona Maré",
	},
	"zeca": {
		"size": "kid", "skin": "#f0bf96", "cheek": "#f08a72", "hair": "#6b4a2f",
		"hair_style": "short", "top": "#fff6e6", "scarf": "#e8453c",
		"low": "shorts", "pants": "#6b8a4e", "straps": "#6b8a4e", "legs": "#f0bf96", "shoes": "#7a5234", "eye": "#2b1a12", "name": "Zeca",
	},
	"mochibu": {"name": "Mochibu"},
	"raposo": {"name": "Raposo"},
	"tartaruga": {"name": "Dona Tartaruga"},
	"mingau": {"name": "Mingau"},
	"sopro": {"name": "Sopro"},
	"capitao": {"name": "Capitão"},
	# ---- Chapter 2: O sonho das estrelas ----
	"bolinha": {
		"size": "kid", "skin": "#9ef2d8", "cheek": "#ff8fd8", "hair": "#ff7ff0",
		"hair_style": "bob", "top": "#78d8ff", "low": "dress", "dress": "#a878ff", "dress2": "#8050d8", "shoes": "#ffe27a", "eye": "#221238", "name": "Bolinha",
	},
	"parafuso": {
		"size": "old", "skin": "#c8d6e8", "cheek": "#ff9e78", "hair": "#e8f0f8",
		"hair_style": "bald", "beard": "big", "glasses": true, "top": "#e09a44",
		"vest": "#5c7ca8", "low": "pants", "pants": "#465878", "shoes": "#3a3f4a", "eye": "#1c2838", "name": "Seu Parafuso",
	},
	"grave": {
		"size": "big", "skin": "#8264d8", "cheek": "#ff88c8", "hair": "#3a2278",
		"hair_style": "short", "glasses": true, "top": "#ffd23f", "low": "pants", "pants": "#2e2458", "shoes": "#ff6b8b", "eye": "#180f30", "name": "Grave",
	},
	"tumtum": {
		"size": "adult", "skin": "#ff9e6b", "cheek": "#ff6b6b", "hair": "#ffe27a",
		"hair_style": "cap", "hat": "bandana", "hat_col": "#ff4f8b", "top": "#4fd8b8",
		"low": "pants", "pants": "#3c4a8a", "shoes": "#ffd23f", "eye": "#2a1612", "name": "Tum-Tum",
	},
	"quitute": {
		"size": "big", "skin": "#ffb8d8", "cheek": "#ff7aa8", "hair": "#fff0b0",
		"hair_style": "bun", "hat": "chef", "top": "#fff6e6", "low": "skirt", "skirt": "#a878f0", "apron": "#ffe27a", "shoes": "#6b4a8a", "eye": "#2a1638", "name": "Dona Quitute",
	},
	"tuti": {
		"size": "kid", "skin": "#8ef0c8", "cheek": "#ff9ec2", "hair": "#5caee8",
		"hair_style": "short", "top": "#ff8fb1", "low": "shorts", "pants": "#5c7cd8", "legs": "#8ef0c8", "shoes": "#ffd23f", "eye": "#1c2238", "name": "Tuti",
	},
	"vodisco": {
		"size": "old", "skin": "#d6b8ff", "cheek": "#ff92d0", "hair": "#ffffff",
		"hair_style": "bun", "glasses": true, "top": "#ff7ff0", "low": "skirt", "skirt": "#5ec8ff", "shoes": "#ffd23f", "eye": "#281442", "name": "Vó Disco",
	},
	"calmo": {
		"size": "big", "skin": "#8cc8f8", "cheek": "#a8e6ff", "hair": "#e8f6ff",
		"hair_style": "bald", "beard": "big", "top": "#5b7ad8", "shawl": "#ffe27a", "low": "pants", "pants": "#4258a8", "shoes": "#3a4888", "eye": "#1a2444", "name": "Gigante Calmo",
	},
	"bebe": {
		"size": "kid", "skin": "#a8e0ff", "cheek": "#ff9ec8", "hair": "#fff0a8",
		"hair_style": "short", "top": "#ffe27a", "low": "shorts", "pants": "#78b8f0", "legs": "#a8e0ff", "shoes": "#ff8fb1", "eye": "#1a2444", "name": "Bebê Gigante",
	},
	"pernalta": {
		"size": "adult", "skin": "#ffe078", "cheek": "#ff8c5a", "hair": "#ff6b6b",
		"hair_style": "cap", "hat": "flatcap", "hat_col": "#5ec8ff", "top": "#ff7a5c",
		"low": "shorts", "pants": "#4f8fd8", "legs": "#ffaa44", "shoes": "#ee4f3f", "eye": "#2a1612", "name": "Pernalta",
	},
	"duna": {
		"size": "old", "skin": "#f5c2a8", "cheek": "#ff8f86", "hair": "#f8e8d8",
		"hair_style": "bun", "shawl": "#d9689a", "top": "#ffe8c8", "low": "skirt", "skirt": "#b85888", "shoes": "#7a4258", "eye": "#3a1e28", "name": "Vó Duna",
	},
	"lux": {
		"size": "adult", "skin": "#c8d4e6", "cheek": "#7ff6ff", "hair": "#5ec8ff",
		"hair_style": "cap", "hat": "flatcap", "hat_col": "#ff7ff0", "glasses": true, "top": "#3a2e6e",
		"low": "pants", "pants": "#2a2054", "shoes": "#7ff6ff", "eye": "#7ff6ff", "name": "DJ Lux",
	},
	"volt": {
		"size": "adult", "skin": "#e6d4a8", "cheek": "#ffd23f", "hair": "#ff9a3a",
		"hair_style": "cap", "hat": "flatcap", "hat_col": "#ffd23f", "glasses": true, "top": "#4a3878",
		"low": "pants", "pants": "#2e2458", "shoes": "#ffd23f", "eye": "#ffd23f", "name": "DJ Volt",
	},
	# ---- Chapter 3: O colar do tempo (Paris 1906) ----
	"celeste": {
		"size": "old", "skin": "#f6d2bc", "cheek": "#f29a9a", "hair": "#f0ece4",
		"hair_style": "bun", "glasses": true, "top": "#88b88a", "shawl": "#f4d8a8",
		"low": "skirt", "skirt": "#5c7a62", "apron": "#fff6e6", "shoes": "#6b4a3a", "eye": "#3b2218", "name": "Vovó Celeste",
	},
	"gaspard": {
		"size": "kid", "skin": "#ffd4b8", "cheek": "#ff9a86", "hair": "#7a4a2a",
		"hair_style": "cap", "hat": "flatcap", "hat_col": "#5c4a3a", "top": "#e8d8be",
		"vest": "#7a5c44", "low": "shorts", "pants": "#5c4838", "legs": "#ffd4b8", "shoes": "#4a3222", "eye": "#2a1712", "name": "Gaspard",
	},
	"margot": {
		"size": "adult", "skin": "#ffd6c0", "cheek": "#ff8f9c", "hair": "#5a3224",
		"hair_style": "bun", "top": "#fff6ea", "low": "skirt", "skirt": "#b5483c", "apron": "#ffffff", "shoes": "#4a2a22", "eye": "#2a1712", "name": "Margot",
	},
	"anatole": {
		"size": "old", "skin": "#f2c6a6", "cheek": "#e89282", "hair": "#dcd6cc",
		"hair_style": "cap", "hat": "flatcap", "hat_col": "#3f4f6b", "mustache": "#dcd6cc",
		"top": "#ebe4d8", "vest": "#5c6a7a", "low": "pants", "pants": "#4a525e", "shoes": "#3a322e", "eye": "#2b1a12", "name": "Anatole",
	},
	"aristides": {
		"size": "old", "skin": "#eec2a0", "cheek": "#e89282", "hair": "#cfc8be",
		"hair_style": "bald", "beard": "short", "top": "#f2e8d4", "vest": "#7a5842",
		"low": "pants", "pants": "#5a4638", "shoes": "#3a2a20", "eye": "#2b1a12", "name": "Aristides",
	},
	"odette": {
		"size": "old", "skin": "#f5ceb4", "cheek": "#f09a96", "hair": "#e2dcd4",
		"hair_style": "bun", "glasses": true, "top": "#5c7a9e", "shawl": "#d9a86c",
		"low": "skirt", "skirt": "#3f526e", "shoes": "#4a362c", "eye": "#2b1a12", "name": "Odette",
	},
	"maurice": {
		"size": "old", "skin": "#f0c6a4", "cheek": "#e89080", "hair": "#d8d2c8",
		"hair_style": "short", "mustache": "#d8d2c8", "glasses": true, "top": "#e6edf2",
		"apron": "#2f4f8f", "low": "pants", "pants": "#384252", "shoes": "#2e2a28", "eye": "#2b1a12", "name": "Seu Maurice",
	},
	"loire": {
		"size": "big", "skin": "#e8b48c", "cheek": "#e08a72", "hair": "#7a6658",
		"hair_style": "cap", "hat": "sailor", "hat_col": "#3a5a7a", "beard": "short",
		"top": "#ffffff", "stripes": "#4a78a8", "low": "pants", "pants": "#5a6a78", "shoes": "#3e3228", "eye": "#2b1a12", "name": "Seu Loire",
	},
	"jeanne": {
		"size": "adult", "skin": "#f4cbb0", "cheek": "#f0948a", "hair": "#8a5232",
		"hair_style": "bob", "hat": "sailor", "hat_col": "#2f4f7f", "top": "#fff6e6",
		"scarf": "#e85444", "low": "skirt", "skirt": "#3a5a8a", "shoes": "#4a3228", "eye": "#2b1a12", "name": "Jeanne",
	},
	"violeta": {
		"size": "adult", "skin": "#ffd6be", "cheek": "#ff96aa", "hair": "#4a2c22",
		"hair_style": "bun", "top": "#f2e4f8", "shawl": "#9a6ec4", "low": "skirt", "skirt": "#6e4c9a", "shoes": "#4a3248", "eye": "#2b1a12", "name": "Violeta",
	},
	"anselmo": {
		"size": "old", "skin": "#e8be9e", "cheek": "#de8a78", "hair": "#c8c2b8",
		"hair_style": "bald", "beard": "short", "top": "#d8d0c4", "vest": "#5a524c",
		"low": "pants", "pants": "#46403c", "shoes": "#342e2a", "eye": "#2b1a12", "name": "Seu Anselmo",
	},
	"filomena": {
		"size": "big", "skin": "#b4afa6", "cheek": "#9e988e", "hair": "#989288",
		"hair_style": "short", "top": "#a8a298", "low": "skirt", "skirt": "#8e887e", "shoes": "#78726a", "eye": "#3a3632", "name": "Filomena",
	},
	"felix": {
		"size": "adult", "skin": "#f0c4a2", "cheek": "#e68e7c", "hair": "#4a382c",
		"hair_style": "short", "mustache": "#4a382c", "glasses": true, "top": "#e6dfd2",
		"vest": "#6e4e3a", "low": "pants", "pants": "#4a3e36", "shoes": "#322822", "eye": "#2b1a12", "name": "Félix",
	},
	"hipolito": {
		"size": "big", "skin": "#f4c8a8", "cheek": "#ef8e82", "hair": "#5a3c28",
		"hair_style": "cap", "hat": "flatcap", "hat_col": "#c93a2c", "mustache": "#5a3c28",
		"top": "#fff2d8", "vest": "#d94e3f", "low": "pants", "pants": "#3e4a66", "shoes": "#2e2420", "eye": "#2b1a12", "name": "Seu Hipólito",
	},
	"berta": {
		"size": "adult", "skin": "#f6d0b6", "cheek": "#f2948c", "hair": "#7a3c28",
		"hair_style": "bun", "hat": "bandana", "hat_col": "#3f6fbf", "top": "#e8eef5",
		"apron": "#547aa8", "low": "skirt", "skirt": "#465878", "shoes": "#4a3428", "eye": "#2b1a12", "name": "Dona Berta",
	},
	"claude": {
		"size": "adult", "skin": "#f2c8ae", "cheek": "#e6948a", "hair": "#3a2e28",
		"hair_style": "short", "beard": "short", "top": "#2f3448", "scarf": "#8ab8d8",
		"low": "pants", "pants": "#262a3a", "shoes": "#1e202a", "eye": "#2b1a12", "name": "Claude",
	},
	"mimi": {
		"size": "adult", "skin": "#ffd8c2", "cheek": "#ff88a2", "hair": "#a84432",
		"hair_style": "bob", "ribbon": "#ff6b8b", "top": "#ff9ec2", "low": "dress",
		"dress": "#e8547a", "dress2": "#b83658", "shoes": "#3a222c", "eye": "#2b1a12", "name": "Mimi",
	},
	"santos": {
		"size": "adult", "skin": "#f2c6a4", "cheek": "#ea9484", "hair": "#4a3222",
		"hair_style": "cap", "hat": "sun", "hat_col": "#f0e2c2", "mustache": "#4a3222",
		"top": "#fff6e6", "vest": "#5c544c", "low": "pants", "pants": "#7a7064", "shoes": "#4a3424", "eye": "#2b1a12", "name": "Santos Dumont",
	},
	"chapin": {
		"size": "adult", "skin": "#e8bc98", "cheek": "#e08c78", "hair": "#5a4636",
		"hair_style": "cap", "hat": "flatcap", "hat_col": "#4a5a6a", "top": "#d8e2e8",
		"apron": "#6e5a44", "low": "pants", "pants": "#46505a", "shoes": "#3a2e24", "eye": "#2b1a12", "name": "Chapin",
	},
	"cuigno": {"name": "Kuigno"},
	"pega": {"name": "Dona Pega"},
	"pavao": {"name": "Pavão"},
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
}

const SIZES: Dictionary = {
	"kid": {"hip": 0.27, "sh": 0.54, "head": 0.84, "hr": 0.27, "w": 0.14, "arm": 0.24, "leg": 0.27},
	"adult": {"hip": 0.40, "sh": 0.79, "head": 1.09, "hr": 0.255, "w": 0.17, "arm": 0.35, "leg": 0.40},
	"big": {"hip": 0.36, "sh": 0.77, "head": 1.08, "hr": 0.268, "w": 0.225, "arm": 0.33, "leg": 0.36},
	"old": {"hip": 0.35, "sh": 0.73, "head": 1.01, "hr": 0.256, "w": 0.175, "arm": 0.325, "leg": 0.35},
}

const GHOST_SHADER: Shader = preload("res://shaders/ghost_silhouette.gdshader")

var char_id: String = "marina"
var mode: String = "idle"
var mood: String = "normal"
var is_talking: bool = false
var seed_v: float = 0.0
var is_moving: bool = false
var target_yaw: float = 0.0
var creature_color: String = "#ffffff"
var cloud_scale: float = 1.0

var _creature_kind: String = ""
var _body_pivot: Node3D
var _head_pivot: Node3D
var _arm_l: Node3D
var _arm_r: Node3D
var _leg_l: Node3D
var _leg_r: Node3D
var _wing_l: Node3D
var _wing_r: Node3D
var _tail_pivot: Node3D
var _eye_l: MeshInstance3D
var _eye_r: MeshInstance3D
var _mouth_node: MeshInstance3D
var _lift_item_node: Node3D
var _indicator_node: Node3D
var _shadow_disc: MeshInstance3D
var _rider_mount: Node3D
var _phase: float = 0.0
var _time: float = 0.0
var _blink_timer: float = 2.4
var _sz: Dictionary = {}


func setup(look_id: String, custom_seed: float = 0.0, col_override: String = "") -> void:
	char_id = look_id
	seed_v = custom_seed
	if not col_override.is_empty():
		creature_color = col_override
	_blink_timer = 1.6 + fmod(absf(custom_seed * 1.37), 2.5)

	match look_id:
		"hen", "mingau", "mochibu", "dog", "fox", "tortoise", "frog", "luminho", "crab", "bat", "goat", "sopro":
			_creature_kind = look_id
			_build_creature(look_id)
			return
		"cuigno":
			_creature_kind = "goat"
			creature_color = "#9e8672"
			_build_creature("goat")
			return
		"pega":
			_creature_kind = "hen"
			creature_color = "#323c58"
			_build_creature("hen")
			return
		"pavao":
			_creature_kind = "hen"
			creature_color = "#2e9a98"
			_build_creature("hen")
			return
		_:
			var look: Dictionary = LOOKS.get(look_id, LOOKS["marina"]) as Dictionary
			var skey: String = str(look.get("size", "kid"))
			_sz = SIZES.get(skey, SIZES["kid"]) as Dictionary
			_build_humanoid(look)


func _part(parent: Node3D, mesh: Mesh, hex_col: Variant, gloss: float = 0.45, pos: Vector3 = Vector3.ZERO, rot: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE, cast_sh: bool = true, em: float = 0.0) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = ToyMaterial.get_mat(hex_col, gloss, 0, 0.0, em)
	mi.position = pos
	mi.rotation = rot
	mi.scale = scl
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_sh else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _add_contact_shadow(rx: float, rz: float) -> void:
	var sm: MeshInstance3D = MeshInstance3D.new()
	sm.mesh = ProcMesh.contact_quad()
	sm.scale = Vector3(rx * 1.35, 1.0, rz * 1.35)
	sm.position = Vector3(0.0, 0.012, 0.0)
	sm.material_override = ToyMaterial.get_contact_ao_mat(0.38)
	sm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sm)
	_shadow_disc = sm


func _build_humanoid(look: Dictionary) -> void:
	var hip_y: float = float(_sz["hip"])
	var sh_y: float = float(_sz["sh"])
	var head_y: float = float(_sz["head"])
	var hr: float = float(_sz["hr"])
	var w: float = float(_sz["w"])
	var leg_len: float = float(_sz["leg"])
	var arm_len: float = float(_sz["arm"])

	_add_contact_shadow(w * 1.68, w * 1.68)

	var low_type: String = str(look.get("low", "pants"))
	var leg_col: String = str(look.get("pants", look.get("legs", look.get("skin", "#ffdcc6"))))
	if low_type == "dress" or low_type == "skirt":
		leg_col = str(look.get("legs", look.get("skin", "#ffdcc6")))
	var shoe_col: String = str(look.get("shoes", "#7a4632"))

	for i in 2:
		var side: float = -1.0 if i == 0 else 1.0
		var lp: Node3D = Node3D.new()
		lp.position = Vector3(side * w * 0.46, hip_y, 0.0)
		add_child(lp)
		_part(lp, ProcMesh.tapered_capsule(0.056, 0.048, leg_len - 0.03, 10), leg_col, 0.35, Vector3(0, -leg_len + 0.03, 0))
		_part(lp, ProcMesh.sphere(0.072, 0.058, 0.105, 10), shoe_col, 0.62, Vector3(0, -leg_len + 0.052, 0.032))
		if i == 0:
			_leg_l = lp
		else:
			_leg_r = lp

	_body_pivot = Node3D.new()
	_body_pivot.position = Vector3(0.0, hip_y, 0.0)
	add_child(_body_pivot)
	var torso_h: float = sh_y - hip_y

	if low_type == "pants" or low_type == "shorts":
		var pc: String = str(look.get("pants", "#5a6f8a"))
		_part(_body_pivot, ProcMesh.cylinder(w * 0.94, w * 0.88, 0.16, 0.05, 14), pc, 0.38, Vector3(0, -0.05, 0))
		if look.has("straps"):
			var sc: String = str(look["straps"])
			for s in [-1.0, 1.0]:
				_part(_body_pivot, ProcMesh.tapered_capsule(0.025, 0.022, torso_h * 0.9, 8), sc, 0.4, Vector3(s * w * 0.45, 0.05, w * 0.66))

	if low_type == "dress":
		var dc: String = str(look.get("dress", "#ee4f3f"))
		var dc2: String = str(look.get("dress2", "#c93a2c"))
		_part(_body_pivot, ProcMesh.mould("skirt", 1), dc, 0.46, Vector3(0, -0.09, 0), Vector3.ZERO, Vector3(w * 1.56, torso_h * 1.02, w * 1.56))
		_part(_body_pivot, ProcMesh.torus(w * 1.48, 0.02, 18, 8), dc2, 0.45, Vector3(0, -0.08, 0))
		_part(_body_pivot, ProcMesh.cylinder(w * 1.05, w * 0.82, torso_h * 0.95, 0.06, 16), str(look.get("top", "#fffaf0")), 0.36, Vector3(0, 0.06, 0))
		_part(_body_pivot, ProcMesh.cylinder(w * 0.96, w * 0.86, torso_h * 0.56, 0.05, 16), dc, 0.44, Vector3(0, 0.04, 0))
	elif low_type == "skirt":
		var skc: String = str(look.get("skirt", "#e98aa0"))
		_part(_body_pivot, ProcMesh.mould("skirt", 1), skc, 0.4, Vector3(0, -0.22, 0), Vector3.ZERO, Vector3(w * 1.45, 0.34, w * 1.45))
		_part(_body_pivot, ProcMesh.cylinder(w * 1.02, w * 0.82, torso_h * 0.96, 0.06, 16), str(look.get("top", "#fff6e6")), 0.35, Vector3(0, 0.04, 0))
	else:
		_part(_body_pivot, ProcMesh.cylinder(w * 1.0, w * 0.82, torso_h * 0.98, 0.06, 16), str(look.get("top", "#fff6e6")), 0.35, Vector3(0, 0.02, 0))

	if look.has("stripes"):
		var stc: String = str(look["stripes"])
		for k in 3:
			_part(_body_pivot, ProcMesh.torus(w * (0.97 - float(k) * 0.05), 0.022, 16, 6), stc, 0.35, Vector3(0, 0.08 + float(k) * 0.11, 0))

	_part(_body_pivot, ProcMesh.sphere(w * 0.95, 0.08, w * 0.78, 12), str(look.get("top", "#fff6e6")), 0.35, Vector3(0, torso_h * 0.94, 0))

	if look.has("apron"):
		_part(_body_pivot, ProcMesh.rounded_box(Vector3(w * 1.25, 0.34, 0.05), 0.02, 2), str(look["apron"]), 0.34, Vector3(0, 0.03, w * 0.78))
		_part(_body_pivot, ProcMesh.torus(w * 1.02, 0.018, 16, 8), str(look["apron"]), 0.34, Vector3(0, 0.12, 0))

	if look.has("vest"):
		_part(_body_pivot, ProcMesh.cylinder(w * 1.06, w * 0.92, torso_h * 0.86, 0.05, 14), str(look["vest"]), 0.36, Vector3(0, 0.02, 0))
		for bz in [0.09, 0.18]:
			_part(_body_pivot, ProcMesh.sphere(0.018, 0.018, 0.018, 8), "#ffcf4a", 0.85, Vector3(0, bz, w * 0.98))

	if look.has("shawl"):
		_part(_body_pivot, ProcMesh.torus(w * 0.88, 0.068, 16, 8), str(look["shawl"]), 0.36, Vector3(0, torso_h * 0.88, 0))

	if look.has("scarf"):
		var sfc: String = str(look["scarf"])
		_part(_body_pivot, ProcMesh.torus(w * 0.78, 0.046, 16, 8), sfc, 0.42, Vector3(0, torso_h * 0.98, 0))
		_part(_body_pivot, ProcMesh.rounded_box(Vector3(0.075, 0.18, 0.035), 0.016, 2), sfc, 0.42, Vector3(0.09, torso_h * 0.72, w * 0.80), Vector3(0.18, 0.0, -0.22))

	if look.has("bag"):
		var bgc: String = str(look["bag"])
		_part(_body_pivot, ProcMesh.rounded_box(Vector3(w * 1.55, 0.22, 0.12), 0.045, 2), bgc, 0.52, Vector3(0, torso_h * 0.48, -w * 0.86))
		_part(_body_pivot, ProcMesh.sphere(0.025, 0.025, 0.025, 8), "#ffcf4a", 0.85, Vector3(0, torso_h * 0.52, -w * 0.96 - 0.05))

	# Companion parrot Capitão perched on Dona Maré's shoulder!
	if bool(look.get("parrot", false)):
		var pr: Node3D = Node3D.new()
		pr.position = Vector3(w * 1.15, torso_h * 1.05, 0.04)
		_body_pivot.add_child(pr)
		_part(pr, ProcMesh.sphere(0.08, 0.10, 0.08, 8), "#54b848", 0.55, Vector3.ZERO)
		_part(pr, ProcMesh.sphere(0.06, 0.06, 0.06, 8), "#ffd23f", 0.55, Vector3(0, 0.11, 0.02))
		_part(pr, ProcMesh.mould("cone", 0), "#ee5844", 0.6, Vector3(0, 0.10, 0.09), Vector3(PI * 0.5, 0, 0), Vector3(0.03, 0.06, 0.03))
		_part(pr, ProcMesh.sphere(0.04, 0.08, 0.03, 6), "#468cd9", 0.55, Vector3(0.06, -0.02, -0.03))

	var slv_col: String = str(look.get("vest", look.get("top", "#fffaf0")))
	var skin_col: String = str(look.get("skin", "#ffdcc6"))
	for i in 2:
		var side: float = -1.0 if i == 0 else 1.0
		var ap: Node3D = Node3D.new()
		ap.position = Vector3(side * (w * 0.98), torso_h * 0.88, 0.0)
		_body_pivot.add_child(ap)
		_part(ap, ProcMesh.tapered_capsule(0.052, 0.044, arm_len * 0.82, 10), slv_col, 0.36, Vector3(0, -arm_len * 0.82, 0))
		_part(ap, ProcMesh.sphere(0.048, 0.048, 0.048, 10), skin_col, 0.48, Vector3(0, -arm_len * 0.92, 0))
		if i == 0:
			_arm_l = ap
		else:
			_arm_r = ap

	_head_pivot = Node3D.new()
	_head_pivot.position = Vector3(0.0, head_y - hip_y, 0.0)
	_body_pivot.add_child(_head_pivot)
	_part(_head_pivot, ProcMesh.mould("skull", 1), skin_col, 0.42, Vector3.ZERO, Vector3(0, -PI * 0.5, 0), Vector3(hr, hr, hr))

	for s in [-1.0, 1.0]:
		_part(_head_pivot, ProcMesh.sphere(hr * 0.14, hr * 0.21, hr * 0.15, 8), skin_col, 0.42, Vector3(s * hr * 0.96, -hr * 0.06, -hr * 0.04))

	var eye_col: String = str(look.get("eye", "#2a1712"))
	for i in 2:
		var s: float = -1.0 if i == 0 else 1.0
		var eye: MeshInstance3D = _part(_head_pivot, ProcMesh.sphere(hr * 0.115, hr * 0.145, hr * 0.08, 10), eye_col, 0.95, Vector3(s * hr * 0.34, -hr * 0.02, hr * 0.92), Vector3.ZERO, Vector3.ONE, false)
		_part(eye, ProcMesh.sphere(hr * 0.045, hr * 0.045, hr * 0.03, 6), "#ffffff", 0.95, Vector3(-s * hr * 0.028, hr * 0.055, hr * 0.068), Vector3.ZERO, Vector3.ONE, false)
		if i == 0:
			_eye_l = eye
		else:
			_eye_r = eye
		_part(_head_pivot, ProcMesh.sphere(hr * 0.15, hr * 0.10, hr * 0.05, 8), str(look.get("cheek", "#ff8f86")), 0.22, Vector3(s * hr * 0.56, -hr * 0.18, hr * 0.80), Vector3(0, s * 0.45, 0), Vector3.ONE, false)

	_part(_head_pivot, ProcMesh.sphere(hr * 0.08, hr * 0.065, hr * 0.08, 8), ToyMaterial.shade(skin_col, 0.94), 0.45, Vector3(0, -hr * 0.14, hr * 0.99), Vector3.ZERO, Vector3.ONE, false)
	_mouth_node = _part(_head_pivot, ProcMesh.torus(hr * 0.15, hr * 0.026, 12, 6), "#9a3b42", 0.45, Vector3(0, -hr * 0.28, hr * 0.90), Vector3(PI * 0.5, 0, 0), Vector3(1.0, 0.45, 0.6), false)

	if bool(look.get("glasses", false)):
		for s in [-1.0, 1.0]:
			_part(_head_pivot, ProcMesh.torus(hr * 0.21, hr * 0.025, 14, 6), "#6a4834", 0.78, Vector3(s * hr * 0.34, -hr * 0.02, hr * 0.96), Vector3(PI * 0.5, 0, 0))
		_part(_head_pivot, ProcMesh.rounded_box(Vector3(hr * 0.26, hr * 0.032, hr * 0.03), 0.006, 1), "#6a4834", 0.78, Vector3(0, -hr * 0.01, hr * 0.97))

	var beard_kind: String = str(look.get("beard", ""))
	if beard_kind == "big":
		var bc: String = str(look.get("hair", "#f4f1ea"))
		_part(_head_pivot, ProcMesh.sphere(hr * 0.72, hr * 0.48, hr * 0.52, 12), bc, 0.38, Vector3(0, -hr * 0.55, hr * 0.42))
		_part(_head_pivot, ProcMesh.sphere(hr * 0.48, hr * 0.42, hr * 0.42, 10), bc, 0.38, Vector3(0, -hr * 0.90, hr * 0.48))
	elif beard_kind == "short":
		_part(_head_pivot, ProcMesh.sphere(hr * 0.74, hr * 0.34, hr * 0.58, 12), str(look.get("hair", "#d7d0c4")), 0.38, Vector3(0, -hr * 0.52, hr * 0.30))
	elif beard_kind == "stubble":
		_part(_head_pivot, ProcMesh.sphere(hr * 0.84, hr * 0.52, hr * 0.70, 12), ToyMaterial.shade(skin_col, 0.78), 0.25, Vector3(0, -hr * 0.42, hr * 0.22))
	if look.has("mustache"):
		var mc: String = str(look["mustache"])
		for s in [-1.0, 1.0]:
			_part(_head_pivot, ProcMesh.sphere(hr * 0.26, hr * 0.11, hr * 0.13, 8), mc, 0.45, Vector3(s * hr * 0.20, -hr * 0.28, hr * 0.96), Vector3(0, 0, -s * 0.28))

	_build_hair(look, hr)
	_build_hat(look, hr)

	_lift_item_node = Node3D.new()
	_lift_item_node.position = Vector3(0.0, head_y + hr * 1.85, 0.0)
	_lift_item_node.visible = false
	add_child(_lift_item_node)

	if char_id != "marina":
		_add_indicator(head_y + hr * 2.15)


var _indicator_base_y: float = 1.05


func _add_indicator(y_pos: float) -> void:
	_indicator_base_y = y_pos
	_indicator_node = Node3D.new()
	_indicator_node.position = Vector3(0.0, y_pos, 0.0)
	_indicator_node.visible = false
	_part(_indicator_node, ProcMesh.mould("star5", 0), "#ffd23f", 0.85, Vector3.ZERO, Vector3(PI * 0.5, 0, 0), Vector3(0.18, 0.18, 0.18), false)
	add_child(_indicator_node)


func _build_hair(look: Dictionary, hr: float) -> void:
	var hc: String = str(look.get("hair", "#6b3a26"))
	var hc2: String = str(look.get("hair2", hc))
	var style: String = str(look.get("hair_style", "short"))
	match style:
		"bald":
			for s in [-1.0, 1.0]:
				_part(_head_pivot, ProcMesh.sphere(hr * 0.28, hr * 0.36, hr * 0.42, 10), hc, 0.42, Vector3(s * hr * 0.82, -hr * 0.06, -hr * 0.16))
			_part(_head_pivot, ProcMesh.sphere(hr * 0.72, hr * 0.34, hr * 0.38, 10), hc, 0.42, Vector3(0, -hr * 0.12, -hr * 0.68))
		"braids":
			_part(_head_pivot, ProcMesh.sphere(hr * 1.08, hr * 0.99, hr * 1.02, 14), hc, 0.58, Vector3(0, hr * 0.16, -hr * 0.12))
			for bx in [-0.52, -0.18, 0.18, 0.52]:
				_part(_head_pivot, ProcMesh.sphere(hr * 0.30, hr * 0.24, hr * 0.22, 8), hc2 if absf(bx) < 0.3 else hc, 0.58, Vector3(bx * hr, hr * 0.66, hr * 0.68))
			var rib: String = str(look.get("ribbon", "#ff4f5e"))
			for s in [-1.0, 1.0]:
				_part(_head_pivot, ProcMesh.sphere(hr * 0.22, hr * 0.15, hr * 0.15, 8), rib, 0.65, Vector3(s * hr * 1.02, -hr * 0.16, -hr * 0.06))
				for k in 4:
					var fk: float = float(k)
					var rr: float = hr * (0.28 - fk * 0.032)
					_part(_head_pivot, ProcMesh.sphere(rr, rr * 0.88, rr, 8), hc2 if k % 2 == 1 else hc, 0.58, Vector3(s * hr * (1.04 + fk * 0.05), -hr * (0.38 + fk * 0.28), -hr * (0.10 + fk * 0.06)))
		"bob":
			_part(_head_pivot, ProcMesh.sphere(hr * 1.08, hr * 0.96, hr * 1.04, 14), hc, 0.58, Vector3(0, hr * 0.16, -hr * 0.12))
			_part(_head_pivot, ProcMesh.sphere(hr * 1.06, hr * 0.58, hr * 0.82, 12), hc, 0.58, Vector3(0, -hr * 0.32, -hr * 0.24))
			for bx in [-0.46, 0.0, 0.46]:
				_part(_head_pivot, ProcMesh.sphere(hr * 0.36, hr * 0.22, hr * 0.22, 8), hc2 if bx == 0.0 else hc, 0.58, Vector3(bx * hr, hr * 0.66, hr * 0.66))
			if look.has("ribbon"):
				_part(_head_pivot, ProcMesh.sphere(hr * 0.26, hr * 0.14, hr * 0.16, 8), str(look["ribbon"]), 0.62, Vector3(hr * 0.62, hr * 0.78, hr * 0.24))
		"bun":
			_part(_head_pivot, ProcMesh.sphere(hr * 1.05, hr * 0.92, hr * 1.02, 14), hc, 0.52, Vector3(0, hr * 0.15, -hr * 0.10))
			_part(_head_pivot, ProcMesh.sphere(hr * 0.40, hr * 0.38, hr * 0.38, 10), hc, 0.52, Vector3(0, hr * 0.18, -hr * 1.06))
		_:
			var has_hat: bool = look.has("hat")
			var hy_scl: float = 0.68 if has_hat else 0.88
			var hy_off: float = 0.06 if has_hat else 0.16
			_part(_head_pivot, ProcMesh.sphere(hr * (0.96 if has_hat else 1.04), hr * hy_scl, hr * (0.94 if has_hat else 1.00), 12), hc, 0.52, Vector3(0, hr * hy_off, -hr * 0.12))


func _build_hat(look: Dictionary, hr: float) -> void:
	if not look.has("hat"):
		return
	var kind: String = str(look["hat"])
	var col: String = str(look.get("hat_col", "#4f7fc9"))
	match kind:
		"flatcap":
			_part(_head_pivot, ProcMesh.mould("cap", 1), col, 0.48, Vector3(0, hr * 0.36, -hr * 0.06), Vector3(-0.1, 0, 0), Vector3(hr * 1.08, hr * 0.82, hr * 1.08))
			_part(_head_pivot, ProcMesh.sphere(hr * 0.66, hr * 0.09, hr * 0.45, 10), ToyMaterial.shade(col, 0.82), 0.48, Vector3(0, hr * 0.38, hr * 0.82), Vector3(0.14, 0, 0))
		"chef":
			_part(_head_pivot, ProcMesh.cylinder(hr * 0.88, hr * 0.92, hr * 0.64, 0.04, 16), "#ffffff", 0.38, Vector3(0, hr * 0.38, -hr * 0.06))
			for k in 6:
				var a: float = TAU * float(k) / 6.0
				_part(_head_pivot, ProcMesh.sphere(hr * 0.48, hr * 0.42, hr * 0.48, 10), "#ffffff", 0.38, Vector3(cos(a) * hr * 0.52, hr * 1.12, -hr * 0.06 + sin(a) * hr * 0.52))
			_part(_head_pivot, ProcMesh.torus(hr * 0.92, hr * 0.09, 16, 8), "#ffd9e0", 0.4, Vector3(0, hr * 0.48, -hr * 0.06))
		"bandana":
			_part(_head_pivot, ProcMesh.mould("cap", 1), col, 0.42, Vector3(0, hr * 0.28, -hr * 0.06), Vector3.ZERO, Vector3(hr * 1.08, hr * 0.92, hr * 1.08))
			_part(_head_pivot, ProcMesh.torus(hr * 1.02, hr * 0.10, 16, 8), ToyMaterial.shade(col, 0.84), 0.42, Vector3(0, hr * 0.36, -hr * 0.04))
		"sun":
			_part(_head_pivot, ProcMesh.cylinder(hr * 1.66, hr * 1.72, hr * 0.10, 0.025, 22), col, 0.35, Vector3(0, hr * 0.42, -hr * 0.04), Vector3(-0.08, 0, 0))
			_part(_head_pivot, ProcMesh.mould("cap", 1), col, 0.35, Vector3(0, hr * 0.44, -hr * 0.04), Vector3.ZERO, Vector3(hr * 0.98, hr * 0.92, hr * 0.98))
			_part(_head_pivot, ProcMesh.torus(hr * 0.96, hr * 0.085, 18, 8), "#ef5a4d", 0.5, Vector3(0, hr * 0.52, -hr * 0.04))
		"sailor":
			_part(_head_pivot, ProcMesh.cylinder(hr * 0.98, hr * 1.12, hr * 0.62, 0.08, 18), "#ffffff", 0.45, Vector3(0, hr * 0.40, -hr * 0.06))
			_part(_head_pivot, ProcMesh.cylinder(hr * 1.02, hr * 1.02, hr * 0.22, 0.04, 18), col, 0.50, Vector3(0, hr * 0.36, -hr * 0.06))
			_part(_head_pivot, ProcMesh.sphere(hr * 0.60, hr * 0.08, hr * 0.42, 10), col, 0.50, Vector3(0, hr * 0.38, hr * 0.78), Vector3(0.2, 0, 0))
			_part(_head_pivot, ProcMesh.sphere(hr * 0.12, hr * 0.12, hr * 0.08, 8), "#ffcf4a", 0.85, Vector3(0, hr * 0.70, hr * 1.02))


func _build_creature(kind: String) -> void:
	_body_pivot = Node3D.new()
	add_child(_body_pivot)
	match kind:
		"hen":
			_add_contact_shadow(0.22, 0.22)
			_part(_body_pivot, ProcMesh.sphere(0.18, 0.16, 0.22, 12), "#fff9f0", 0.45, Vector3(0, 0.21, 0))
			_part(_body_pivot, ProcMesh.sphere(0.11, 0.11, 0.12, 10), "#fff9f0", 0.45, Vector3(0, 0.36, 0.14))
			_part(_body_pivot, ProcMesh.mould("cone", 0), "#ff9e2c", 0.55, Vector3(0, 0.35, 0.26), Vector3(PI * 0.5, 0, 0), Vector3(0.05, 0.11, 0.05))
			_part(_body_pivot, ProcMesh.sphere(0.035, 0.065, 0.08, 8), "#ee4a3f", 0.55, Vector3(0, 0.47, 0.14))
			for s in [-1.0, 1.0]:
				_part(_body_pivot, ProcMesh.sphere(0.02, 0.022, 0.02, 6), "#2a1712", 0.95, Vector3(s * 0.06, 0.39, 0.22), Vector3.ZERO, Vector3.ONE, false)
				_part(_body_pivot, ProcMesh.cylinder(0.018, 0.014, 0.12, 0.0, 6), "#e8922d", 0.4, Vector3(s * 0.06, 0.0, 0.0))
			_part(_body_pivot, ProcMesh.sphere(0.12, 0.14, 0.08, 8), "#fff2e0", 0.4, Vector3(0, 0.28, -0.22), Vector3(-0.4, 0, 0))
		"mingau":
			_add_contact_shadow(0.24, 0.24)
			_part(_body_pivot, ProcMesh.sphere(0.16, 0.15, 0.24, 12), "#fffaf2", 0.48, Vector3(0, 0.20, 0))
			_part(_body_pivot, ProcMesh.sphere(0.15, 0.14, 0.14, 12), "#fffaf2", 0.48, Vector3(0, 0.35, 0.16))
			for s in [-1.0, 1.0]:
				_part(_body_pivot, ProcMesh.mould("cone", 0), "#fffaf2", 0.48, Vector3(s * 0.09, 0.45, 0.16), Vector3(0, 0, -s * 0.22), Vector3(0.055, 0.11, 0.055))
				_part(_body_pivot, ProcMesh.sphere(0.02, 0.024, 0.015, 6), "#2a1712", 0.95, Vector3(s * 0.055, 0.37, 0.29), Vector3.ZERO, Vector3.ONE, false)
			_part(_body_pivot, ProcMesh.torus(0.13, 0.026, 14, 6), "#4f8ff0", 0.65, Vector3(0, 0.28, 0.12))
			_part(_body_pivot, ProcMesh.sphere(0.032, 0.032, 0.032, 8), "#ffd23f", 0.9, Vector3(0, 0.25, 0.24))
			_tail_pivot = Node3D.new()
			_tail_pivot.position = Vector3(0, 0.22, -0.22)
			_body_pivot.add_child(_tail_pivot)
			_part(_tail_pivot, ProcMesh.tapered_capsule(0.035, 0.025, 0.28, 8), "#fffaf2", 0.48, Vector3.ZERO, Vector3(-0.6, 0, 0))
		"mochibu":
			_add_contact_shadow(0.32, 0.32)
			# Plump pink postman pig!
			_part(_body_pivot, ProcMesh.sphere(0.28, 0.26, 0.30, 14), "#ffb4c4", 0.50, Vector3(0, 0.32, 0))
			_part(_body_pivot, ProcMesh.cylinder(0.27, 0.25, 0.22, 0.04, 14), "#4f7fc9", 0.45, Vector3(0, 0.20, 0))
			_part(_body_pivot, ProcMesh.sphere(0.24, 0.22, 0.23, 14), "#ffb4c4", 0.50, Vector3(0, 0.58, 0.08))
			_part(_body_pivot, ProcMesh.sphere(0.10, 0.075, 0.08, 10), "#ff90a8", 0.55, Vector3(0, 0.54, 0.30))
			for s in [-1.0, 1.0]:
				_part(_body_pivot, ProcMesh.sphere(0.07, 0.10, 0.05, 8), "#ff98b0", 0.48, Vector3(s * 0.18, 0.72, 0.04), Vector3(0, 0, -s * 0.4))
				_part(_body_pivot, ProcMesh.sphere(0.026, 0.032, 0.02, 6), "#2a1712", 0.95, Vector3(s * 0.09, 0.62, 0.28), Vector3.ZERO, Vector3.ONE, false)
				_part(_body_pivot, ProcMesh.cylinder(0.055, 0.048, 0.14, 0.015, 8), "#ff98b0", 0.45, Vector3(s * 0.13, 0.0, 0.05))
			# Cute blue postman cap & mailbag
			_part(_body_pivot, ProcMesh.mould("cap", 1), "#3f6fbf", 0.50, Vector3(0, 0.74, 0.06), Vector3.ZERO, Vector3(0.22, 0.18, 0.22))
			_part(_body_pivot, ProcMesh.rounded_box(Vector3(0.12, 0.22, 0.24), 0.03, 1), "#c4874a", 0.50, Vector3(0.28, 0.30, 0.0))
			_add_indicator(1.08)
		"dog":
			_add_contact_shadow(0.38, 0.28)
			_part(_body_pivot, ProcMesh.sphere(0.22, 0.17, 0.34, 12), "#d99b52", 0.40, Vector3(0, 0.17, 0))
			_part(_body_pivot, ProcMesh.sphere(0.17, 0.15, 0.17, 12), "#d99b52", 0.40, Vector3(0, 0.24, 0.30))
			_part(_body_pivot, ProcMesh.sphere(0.08, 0.06, 0.09, 8), "#f5d7a8", 0.42, Vector3(0, 0.20, 0.44))
			_part(_body_pivot, ProcMesh.sphere(0.032, 0.025, 0.028, 6), "#3b2418", 0.9, Vector3(0, 0.23, 0.51))
			for s in [-1.0, 1.0]:
				_part(_body_pivot, ProcMesh.sphere(0.055, 0.11, 0.04, 8), "#9e6630", 0.38, Vector3(s * 0.16, 0.21, 0.28), Vector3(0, 0, s * 0.3))
			_tail_pivot = Node3D.new()
			_tail_pivot.position = Vector3(0, 0.20, -0.32)
			_body_pivot.add_child(_tail_pivot)
			_part(_tail_pivot, ProcMesh.tapered_capsule(0.04, 0.022, 0.24, 8), "#d99b52", 0.40, Vector3.ZERO, Vector3(-0.9, 0, 0))
		"fox":
			_add_contact_shadow(0.30, 0.34)
			_part(_body_pivot, ProcMesh.sphere(0.19, 0.19, 0.29, 12), "#d96b34", 0.46, Vector3(0, 0.26, 0))
			_part(_body_pivot, ProcMesh.sphere(0.14, 0.13, 0.12, 10), "#fff6ea", 0.42, Vector3(0, 0.25, 0.20))
			_part(_body_pivot, ProcMesh.sphere(0.18, 0.16, 0.19, 12), "#d96b34", 0.48, Vector3(0, 0.46, 0.18))
			_part(_body_pivot, ProcMesh.mould("cone", 0), "#fff6ea", 0.45, Vector3(0, 0.43, 0.34), Vector3(PI * 0.5, 0, 0), Vector3(0.08, 0.16, 0.08))
			_part(_body_pivot, ProcMesh.sphere(0.032, 0.025, 0.028, 6), "#2a1712", 0.9, Vector3(0, 0.44, 0.48))
			for s in [-1.0, 1.0]:
				_part(_body_pivot, ProcMesh.mould("cone", 0), "#d96b34", 0.48, Vector3(s * 0.11, 0.58, 0.18), Vector3(0, 0, -s * 0.2), Vector3(0.06, 0.15, 0.06))
				_part(_body_pivot, ProcMesh.sphere(0.024, 0.028, 0.018, 6), "#2a1712", 0.95, Vector3(s * 0.08, 0.49, 0.33), Vector3.ZERO, Vector3.ONE, false)
				_part(_body_pivot, ProcMesh.cylinder(0.04, 0.032, 0.20, 0.01, 8), "#3a2520", 0.42, Vector3(s * 0.10, 0.0, 0.14))
				_part(_body_pivot, ProcMesh.cylinder(0.04, 0.032, 0.20, 0.01, 8), "#3a2520", 0.42, Vector3(s * 0.10, 0.0, -0.14))
			_tail_pivot = Node3D.new()
			_tail_pivot.position = Vector3(0, 0.26, -0.26)
			_body_pivot.add_child(_tail_pivot)
			_part(_tail_pivot, ProcMesh.sphere(0.11, 0.11, 0.26, 10), "#d96b34", 0.45, Vector3(0, 0.10, -0.16), Vector3(0.4, 0, 0))
			_part(_tail_pivot, ProcMesh.sphere(0.08, 0.08, 0.10, 8), "#fff6ea", 0.45, Vector3(0, 0.18, -0.34))
			_add_indicator(0.95)
		"tortoise":
			_add_contact_shadow(1.15, 1.30)
			# Giant mossy shell + tiny tree growing on her back!
			_part(_body_pivot, ProcMesh.sphere(0.95, 0.62, 1.12, 16), "#557d4c", 0.42, Vector3(0, 0.28, 0))
			_part(_body_pivot, ProcMesh.torus(0.92, 0.11, 18, 8), "#9e885a", 0.38, Vector3(0, 0.24, 0), Vector3.ZERO, Vector3(1.0, 1.0, 1.16))
			# Cute sleepy head
			_part(_body_pivot, ProcMesh.sphere(0.28, 0.24, 0.34, 12), "#7ca668", 0.45, Vector3(0, 0.32, 1.24))
			for s in [-1.0, 1.0]:
				_part(_body_pivot, ProcMesh.sphere(0.036, 0.036, 0.025, 6), "#2a1712", 0.95, Vector3(s * 0.12, 0.38, 1.50), Vector3.ZERO, Vector3.ONE, false)
				for lz in [-0.55, 0.55]:
					_part(_body_pivot, ProcMesh.cylinder(0.18, 0.14, 0.28, 0.04, 10), "#769c62", 0.38, Vector3(s * 0.78, 0.0, lz))
			# Tiny green tree on shell!
			_part(_body_pivot, ProcMesh.cylinder(0.11, 0.07, 0.55, 0.02, 10), "#7e5234", 0.34, Vector3(-0.18, 0.80, -0.15))
			_part(_body_pivot, ProcMesh.sphere(0.42, 0.34, 0.40, 12), "#6ec95a", 0.40, Vector3(-0.18, 1.38, -0.15))
			_rider_mount = Node3D.new()
			_rider_mount.position = Vector3(0.22, 0.86, 0.16)
			_body_pivot.add_child(_rider_mount)
			_add_indicator(2.05)
		"frog":
			_add_contact_shadow(0.24, 0.24)
			var fc: String = creature_color if creature_color != "#ffffff" else "#5cb860"
			_part(_body_pivot, ProcMesh.sphere(0.20, 0.14, 0.20, 12), fc, 0.65, Vector3(0, 0.14, 0))
			_part(_body_pivot, ProcMesh.sphere(0.14, 0.09, 0.12, 10), "#fff2b0", 0.55, Vector3(0, 0.12, 0.12))
			for s in [-1.0, 1.0]:
				_part(_body_pivot, ProcMesh.sphere(0.065, 0.065, 0.065, 8), fc, 0.65, Vector3(s * 0.11, 0.26, 0.09))
				_part(_body_pivot, ProcMesh.sphere(0.032, 0.032, 0.025, 6), "#221814", 0.95, Vector3(s * 0.12, 0.27, 0.145), Vector3.ZERO, Vector3.ONE, false)
		"luminho":
			# Glowing golden-mint forest spirit!
			_part(_body_pivot, ProcMesh.sphere(0.18, 0.18, 0.18, 12), "#f2ff9e", 0.95, Vector3(0, 0.18, 0), Vector3.ZERO, Vector3.ONE, false, 1.35)
			for s in [-1.0, 1.0]:
				_part(_body_pivot, ProcMesh.sphere(0.028, 0.034, 0.02, 6), "#2a2018", 0.95, Vector3(s * 0.06, 0.21, 0.16), Vector3.ZERO, Vector3.ONE, false)
		"crab":
			_add_contact_shadow(0.26, 0.22)
			_part(_body_pivot, ProcMesh.sphere(0.20, 0.11, 0.16, 12), "#ee5844", 0.68, Vector3(0, 0.12, 0))
			for s in [-1.0, 1.0]:
				_part(_body_pivot, ProcMesh.sphere(0.075, 0.055, 0.08, 8), "#f26c56", 0.68, Vector3(s * 0.24, 0.18, 0.14))
				_part(_body_pivot, ProcMesh.sphere(0.022, 0.022, 0.022, 6), "#221814", 0.95, Vector3(s * 0.08, 0.24, 0.11), Vector3.ZERO, Vector3.ONE, false)
		"bat":
			_part(_body_pivot, ProcMesh.sphere(0.13, 0.14, 0.12, 10), "#543f66", 0.45, Vector3(0, 0.0, 0), Vector3.ZERO, Vector3.ONE, false)
			for s in [-1.0, 1.0]:
				_part(_body_pivot, ProcMesh.mould("cone", 0), "#543f66", 0.45, Vector3(s * 0.07, 0.14, 0.0), Vector3.ZERO, Vector3(0.04, 0.08, 0.04), false)
				_part(_body_pivot, ProcMesh.sphere(0.022, 0.022, 0.015, 6), "#ffd23f", 0.95, Vector3(s * 0.048, 0.03, 0.11), Vector3.ZERO, Vector3.ONE, false, 0.8)
				var wp: Node3D = Node3D.new()
				wp.position = Vector3(s * 0.12, 0.02, 0.0)
				_body_pivot.add_child(wp)
				_part(wp, ProcMesh.rounded_box(Vector3(0.26, 0.12, 0.03), 0.01, 1), "#3f2e52", 0.4, Vector3(s * 0.14, 0.0, 0.0), Vector3.ZERO, Vector3.ONE, false)
				if s < 0:
					_wing_l = wp
				else:
					_wing_r = wp
		"goat":
			_add_contact_shadow(0.32, 0.42)
			var gc: String = creature_color if creature_color != "#ffffff" else "#f5f1e6"
			_part(_body_pivot, ProcMesh.sphere(0.22, 0.22, 0.34, 12), gc, 0.38, Vector3(0, 0.38, 0))
			_part(_body_pivot, ProcMesh.sphere(0.14, 0.15, 0.20, 12), gc, 0.38, Vector3(0, 0.56, 0.28))
			for s in [-1.0, 1.0]:
				_part(_body_pivot, ProcMesh.mould("cone", 0), "#c4b094", 0.45, Vector3(s * 0.08, 0.72, 0.22), Vector3(-0.35, 0, -s * 0.2), Vector3(0.035, 0.14, 0.035))
				_part(_body_pivot, ProcMesh.sphere(0.022, 0.022, 0.018, 6), "#2a1712", 0.95, Vector3(s * 0.09, 0.59, 0.42), Vector3.ZERO, Vector3.ONE, false)
				for lz in [-0.18, 0.18]:
					_part(_body_pivot, ProcMesh.cylinder(0.042, 0.035, 0.28, 0.01, 8), "#d9cfc0", 0.36, Vector3(s * 0.12, 0.0, lz))
		"sopro":
			# Adorable floating cloud spirit with rosy cheeks & sparkling eyes!
			_part(_body_pivot, ProcMesh.mould("nuvem", 1), "#f2faff", 0.28, Vector3(0, 0, 0), Vector3.ZERO, Vector3(1.45, 1.35, 1.35), false, 0.22)
			for s in [-1.0, 1.0]:
				_part(_body_pivot, ProcMesh.sphere(0.046, 0.056, 0.035, 8), "#2a1712", 0.95, Vector3(s * 0.14, 0.05, 0.34), Vector3.ZERO, Vector3.ONE, false)
				_part(_body_pivot, ProcMesh.sphere(0.055, 0.035, 0.025, 6), "#ff9ec2", 0.3, Vector3(s * 0.22, -0.02, 0.30), Vector3.ZERO, Vector3.ONE, false)
			_rider_mount = Node3D.new()
			_rider_mount.position = Vector3(0, 0.22, 0)
			add_child(_rider_mount)
			_add_indicator(0.75)


func set_cloud_scale(sc: float) -> void:
	cloud_scale = sc
	if _body_pivot != null and _creature_kind == "sopro":
		_body_pivot.scale = Vector3(sc, sc, sc)
		if _rider_mount != null:
			_rider_mount.position = Vector3(0.0, 0.22 * sc, 0.0)


func get_rider_mount() -> Node3D:
	return _rider_mount


func set_indicator_visible(vis: bool) -> void:
	if _indicator_node != null:
		_indicator_node.visible = vis


func show_lift_item(color_hex: String) -> void:
	if _lift_item_node == null:
		return
	for ch in _lift_item_node.get_children():
		ch.queue_free()
	_part(_lift_item_node, ProcMesh.sphere(0.19, 0.19, 0.19, 12), color_hex, 0.78, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, false)
	_part(_lift_item_node, ProcMesh.mould("star5", 0), "#fff3a0", 0.95, Vector3(0.18, 0.20, 0.0), Vector3(PI * 0.5, 0, 0), Vector3(0.10, 0.10, 0.10), false)
	_lift_item_node.visible = true
	mode = "lift"


func hide_lift_item() -> void:
	if _lift_item_node != null:
		_lift_item_node.visible = false
	if mode == "lift":
		mode = "idle"


func enable_occluded_silhouette() -> void:
	if _body_pivot == null:
		return
	var ghost_mat: ShaderMaterial = ShaderMaterial.new()
	ghost_mat.shader = GHOST_SHADER
	_apply_ghost_recursive(_body_pivot, ghost_mat)


func _apply_ghost_recursive(node: Node, ghost_mat: ShaderMaterial) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.material_override != null:
			var dup: Material = mi.material_override.duplicate() as Material
			dup.next_pass = ghost_mat
			mi.material_override = dup
	for ch in node.get_children():
		_apply_ghost_recursive(ch, ghost_mat)


func face_toward(world_pos: Vector3) -> void:
	var d: Vector3 = world_pos - global_position
	if d.x * d.x + d.z * d.z > 0.001:
		target_yaw = atan2(d.x, d.z)


func _process(delta: float) -> void:
	if _body_pivot == null:
		return
	_time += delta
	if _indicator_node != null and _indicator_node.visible:
		_indicator_node.rotation.y = _time * 1.8
		_indicator_node.position.y = _indicator_base_y + sin(_time * 4.0) * 0.08
	if _lift_item_node != null and _lift_item_node.visible:
		_lift_item_node.rotation.y = _time * 2.6

	rotation.y = lerp_angle(rotation.y, target_yaw, minf(1.0, delta * 9.0))

	if not _creature_kind.is_empty():
		_animate_creature(delta)
		return

	_blink_timer -= delta
	if _blink_timer <= 0.0:
		_blink_timer = 2.6 + fmod(absf(sin(_time + seed_v) * 10.0), 2.4)
	var blink: bool = _blink_timer < 0.11 or mood == "sleep"
	if _eye_l != null and _eye_r != null:
		var sy: float = 0.16 if blink else (1.24 if (mood == "surprised" or mood == "scared") else (0.82 if mood == "happy" else 1.0))
		var sx: float = 1.15 if (mood == "surprised" or mood == "scared") else 1.0
		_eye_l.scale = Vector3(sx, sy, 1.0)
		_eye_r.scale = Vector3(sx, sy, 1.0)
	if _mouth_node != null:
		if is_talking:
			var talk_open: float = 0.55 + absf(sin(_time * 18.0 + seed_v)) * 1.15
			_mouth_node.scale = Vector3(1.05, 0.45, talk_open)
		elif mood == "surprised" or mood == "scared":
			_mouth_node.scale = Vector3(0.75, 0.55, 1.35)
		elif mood == "happy":
			_mouth_node.scale = Vector3(1.22, 0.45, 0.72)
		else:
			_mouth_node.scale = Vector3(1.0, 0.45, 0.60)

	var hip_y: float = float(_sz.get("hip", 0.34))
	var b: float = sin(_time * 2.4 + seed_v)

	if is_moving:
		_phase += delta * 10.5
		var swing: float = sin(_phase)
		_leg_l.rotation.x = swing * 0.62
		_leg_r.rotation.x = -swing * 0.62
		_arm_l.rotation.x = -swing * 0.55
		_arm_r.rotation.x = swing * 0.55
		_arm_l.rotation.z = 0.18
		_arm_r.rotation.z = -0.18
		_body_pivot.position.x = 0.0
		_body_pivot.position.y = hip_y + absf(sin(_phase)) * 0.048
		_body_pivot.rotation.x = 0.10
		_body_pivot.rotation.z = swing * 0.055
		_body_pivot.scale = Vector3(1.0, 1.0 + absf(sin(_phase)) * 0.04, 1.0)
		_head_pivot.rotation.x = -0.05
		_head_pivot.rotation.z = -swing * 0.04
	else:
		_leg_l.rotation.x = lerpf(_leg_l.rotation.x, 1.2 if mode == "sit" else 0.0, minf(1.0, delta * 10.0))
		_leg_r.rotation.x = lerpf(_leg_r.rotation.x, 1.2 if mode == "sit" else 0.0, minf(1.0, delta * 10.0))
		_body_pivot.position.x = sin(_time * 32.0) * 0.02 if mode == "scared" else 0.0
		_body_pivot.position.y = hip_y - (0.08 if mode == "sit" else 0.0) + b * 0.008
		_body_pivot.rotation.x = 0.0
		_body_pivot.rotation.z = 0.0
		_body_pivot.scale = Vector3(1.0 - b * 0.012, 1.0 + b * 0.015, 1.0 - b * 0.012)
		_head_pivot.rotation.x = sin(_time * 1.4 + seed_v) * 0.04
		_head_pivot.rotation.z = sin(_time * 0.9 + seed_v) * 0.04
		match mode:
			"lift":
				_arm_l.rotation.x = -2.65
				_arm_r.rotation.x = -2.65
				_arm_l.rotation.z = 0.25
				_arm_r.rotation.z = -0.25
				_head_pivot.rotation.x = -0.24
			"scared":
				_arm_l.rotation.x = -1.75 + sin(_time * 24.0) * 0.14
				_arm_r.rotation.x = -1.75 - sin(_time * 24.0) * 0.14
				_arm_l.rotation.z = 0.35
				_arm_r.rotation.z = -0.35
			"hug":
				_arm_l.rotation.x = -1.2
				_arm_r.rotation.x = -1.2
				_arm_l.rotation.z = -0.35
				_arm_r.rotation.z = 0.35
			"hold":
				_arm_l.rotation.x = -1.4
				_arm_r.rotation.x = -1.4
				_body_pivot.rotation.x = 0.14
			"chop", "work":
				var w_osc: float = sin(_time * (11.0 if mode == "chop" else 6.5) + seed_v)
				_arm_l.rotation.x = -0.95 + w_osc * 0.45
				_arm_r.rotation.x = -1.05 - w_osc * 0.35
				_arm_l.rotation.z = 0.22
				_arm_r.rotation.z = -0.22
				_body_pivot.rotation.x = 0.10
			"wave":
				_arm_r.rotation.x = -2.5 + sin(_time * 8.0) * 0.22
				_arm_r.rotation.z = -0.45
				_arm_l.rotation.x = 0.0
				_arm_l.rotation.z = 0.16
			"kite":
				_arm_r.rotation.x = -1.65 + sin(_time * 3.0) * 0.18
				_arm_r.rotation.z = -0.25
				_arm_l.rotation.x = -0.75
				_arm_l.rotation.z = 0.2
				_head_pivot.rotation.x = -0.22
			"sit":
				_arm_l.rotation.x = -0.55
				_arm_r.rotation.x = -0.55
				_arm_l.rotation.z = 0.18
				_arm_r.rotation.z = -0.18
			_:
				_arm_l.rotation.x = lerpf(_arm_l.rotation.x, 0.0, minf(1.0, delta * 10.0))
				_arm_r.rotation.x = lerpf(_arm_r.rotation.x, 0.0, minf(1.0, delta * 10.0))
				_arm_l.rotation.z = 0.16 + b * 0.025
				_arm_r.rotation.z = -0.16 - b * 0.025


func _animate_creature(_delta: float) -> void:
	match _creature_kind:
		"hen":
			_body_pivot.position.y = absf(sin(_time * 5.2 + seed_v)) * (0.04 if is_moving else 0.015)
			_body_pivot.rotation.x = sin(_time * 6.5 + seed_v) * (0.14 if not is_moving else 0.05)
		"mingau":
			if mode == "scared":
				_body_pivot.position.x = sin(_time * 34.0) * 0.025
				_body_pivot.position.y = absf(sin(_time * 8.0)) * 0.03
			else:
				_body_pivot.position.x = 0.0
				_body_pivot.position.y = absf(sin(_time * 4.0 + seed_v)) * 0.025
			if _tail_pivot != null:
				_tail_pivot.rotation.z = sin(_time * 4.5) * 0.35
		"dog":
			_body_pivot.rotation.z = PI if mode == "roll" else 0.0
			_body_pivot.position.y = 0.34 if mode == "roll" else sin(_time * 2.0) * 0.012
			if _tail_pivot != null:
				_tail_pivot.rotation.y = sin(_time * (10.0 if mode == "roll" else 3.0)) * 0.45
		"fox":
			if mode == "dance":
				_body_pivot.rotation.y = _time * 6.0
			else:
				_body_pivot.rotation.y = 0.0
			_body_pivot.position.y = absf(sin(_time * 2.6 + seed_v)) * 0.02
			if _tail_pivot != null:
				_tail_pivot.rotation.y = sin(_time * 3.5) * 0.32
		"tortoise":
			_body_pivot.position.y = -0.14 if mode == "swim" else (sin(_time * 1.1) * 0.015 if mode == "sleep" else sin(_time * 1.8) * 0.025)
		"frog":
			_body_pivot.position.y = absf(sin(_time * 2.2 + seed_v)) * 0.04
		"luminho":
			_body_pivot.position.y = sin(_time * 3.2 + seed_v) * 0.14
		"bat":
			var flap: float = sin(_time * 14.0 + seed_v) * 0.65
			if _wing_l != null:
				_wing_l.rotation.z = flap
			if _wing_r != null:
				_wing_r.rotation.z = -flap
		"sopro":
			_body_pivot.position.y = sin(_time * 2.6 + seed_v) * 0.16
			_body_pivot.rotation.y = sin(_time * 1.1 + seed_v) * 0.18
		_:
			_body_pivot.position.y = absf(sin(_time * 3.8 + seed_v)) * (0.045 if is_moving else 0.015)
