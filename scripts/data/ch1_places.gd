class_name Ch1Places
extends RefCounted
## Complete data definitions for all 5 playable Chapter 1 ("O gatinho e o vento") locations.

const BIOMES: Dictionary = {
	"vila": {
		"g": Color("#8fda62"), "g2": Color("#7ec952"), "m": Color("#78c356"), "m2": Color("#6ab24a"),
		"f": Color("#94e068"), "s": Color("#f0da9e"), "p": Color("#e5d7be"), "p2": Color("#d8c8ab"),
		"r": Color("#c8c0b4"), "d": Color("#d6a56e"),
		"path": Color("#ebd098"), "path_edge": Color("#caa362"),
		"soil_top": Color("#d99e62"), "soil_mid": Color("#bd7f45"), "soil_bot": Color("#9a6034"),
		"sea_shallow": Color("#46c2e8"), "sea_deep": Color("#2489c9"),
	},
	"bosque": {
		"g": Color("#78c256"), "g2": Color("#68b048"), "m": Color("#5da84d"), "m2": Color("#4e9640"),
		"f": Color("#82cc60"), "s": Color("#e6d29c"), "p": Color("#d8ccb4"), "p2": Color("#c7baa2"),
		"r": Color("#9d988f"), "d": Color("#a47d56"),
		"path": Color("#e2cb92"), "path_edge": Color("#b4945a"),
		"soil_top": Color("#a67c52"), "soil_mid": Color("#85603e"), "soil_bot": Color("#62452d"),
		"sea_shallow": Color("#42a4b8"), "sea_deep": Color("#26758a"),
	},
	"praia": {
		"g": Color("#8cd45e"), "g2": Color("#78be4e"), "m": Color("#7ec55a"), "m2": Color("#69b04a"),
		"f": Color("#98df6c"), "s": Color("#f0d89a"), "p": Color("#ebe0c4"), "p2": Color("#ddd0b4"),
		"r": Color("#c4bcb0"), "d": Color("#dab078"),
		"path": Color("#f5e3b0"), "path_edge": Color("#d6b572"),
		"soil_top": Color("#e2bd80"), "soil_mid": Color("#c89a5c"), "soil_bot": Color("#a67840"),
		"sea_shallow": Color("#46cde0"), "sea_deep": Color("#2192c4"),
	},
	"tunel": {
		"g": Color("#6c6272"), "g2": Color("#5c5262"), "m": Color("#645a6a"), "m2": Color("#564c5c"),
		"f": Color("#746a7a"), "s": Color("#786d70"), "p": Color("#7a707a"), "p2": Color("#6c626c"),
		"r": Color("#776b78"), "d": Color("#685a5e"),
		"path": Color("#8a8072"), "path_edge": Color("#60574d"),
		"soil_top": Color("#4c4252"), "soil_mid": Color("#382f40"), "soil_bot": Color("#241c2c"),
		"sea_shallow": Color("#2c506c"), "sea_deep": Color("#1b344a"),
	},
	"colina": {
		"g": Color("#9cde68"), "g2": Color("#8bc95a"), "m": Color("#90d160"), "m2": Color("#7ebe50"),
		"f": Color("#aae676"), "s": Color("#efe0b4"), "p": Color("#e8dcc4"), "p2": Color("#dad0b6"),
		"r": Color("#cdc6ba"), "d": Color("#c9a276"),
		"path": Color("#eed9a4"), "path_edge": Color("#c9aa6e"),
		"soil_top": Color("#c89f72"), "soil_mid": Color("#a67f58"), "soil_bot": Color("#826143"),
		"sea_shallow": Color("#c8e8fa"), "sea_deep": Color("#a2d4f2"),
	},
	# ---- Chapter 2: O sonho das estrelas ----
	"cratera": {
		"g": Color("#9e82e0"), "g2": Color("#8a6ecc"), "m": Color("#7c62c4"), "m2": Color("#6850b0"),
		"f": Color("#b498f2"), "s": Color("#c4a8f0"), "p": Color("#a894dc"), "p2": Color("#927ec8"),
		"r": Color("#6d5c9a"), "d": Color("#7a5a9e"),
		"path": Color("#ceb8f8"), "path_edge": Color("#8e72c4"),
		"soil_top": Color("#6c4ea6"), "soil_mid": Color("#4d357e"), "soil_bot": Color("#2c1c52"),
		"sea_shallow": Color("#5ce0ff"), "sea_deep": Color("#3088d8"),
	},
	"feira": {
		"g": Color("#68d6b8"), "g2": Color("#54c2a4"), "m": Color("#58bfa8"), "m2": Color("#46a892"),
		"f": Color("#84e6ca"), "s": Color("#98e8d4"), "p": Color("#4c3e82"), "p2": Color("#3e326e"),
		"r": Color("#5c4c8e"), "d": Color("#78529e"),
		"path": Color("#7a68b8"), "path_edge": Color("#54448e"),
		"soil_top": Color("#4a3a7a"), "soil_mid": Color("#32265c"), "soil_bot": Color("#1d143c"),
		"sea_shallow": Color("#ff88e8"), "sea_deep": Color("#6842b8"),
	},
	"jardim": {
		"g": Color("#64b4f0"), "g2": Color("#52a0de"), "m": Color("#589ce0"), "m2": Color("#4688cc"),
		"f": Color("#82c8f8"), "s": Color("#a4d8f8"), "p": Color("#92b8e8"), "p2": Color("#7ca4d6"),
		"r": Color("#6a84b8"), "d": Color("#7090c4"),
		"path": Color("#c4e4fc"), "path_edge": Color("#78a8dc"),
		"soil_top": Color("#5274b8"), "soil_mid": Color("#385492"), "soil_bot": Color("#203468"),
		"sea_shallow": Color("#7ff2ff"), "sea_deep": Color("#3e8ce0"),
	},
	"deserto2": {
		"g": Color("#f4b6c4"), "g2": Color("#e4a2b2"), "m": Color("#eba6b8"), "m2": Color("#d890a4"),
		"f": Color("#ffc8d4"), "s": Color("#f7becc"), "p": Color("#e6a8b8"), "p2": Color("#d494a6"),
		"r": Color("#b47a96"), "d": Color("#df9aae"),
		"path": Color("#ffdae2"), "path_edge": Color("#d48ea4"),
		"soil_top": Color("#c87e9a"), "soil_mid": Color("#9e5a78"), "soil_bot": Color("#6e3856"),
		"sea_shallow": Color("#ff9ae0"), "sea_deep": Color("#6b3a8a"),
	},
	"piramide": {
		"g": Color("#6a58b8"), "g2": Color("#5c4ca6"), "m": Color("#5a48a6"), "m2": Color("#4a3a90"),
		"f": Color("#8270d0"), "s": Color("#7e6cc8"), "p": Color("#3e2e78"), "p2": Color("#322464"),
		"r": Color("#2e2458"), "d": Color("#4a3a82"),
		"path": Color("#5c4aa6"), "path_edge": Color("#3a2a72"),
		"soil_top": Color("#3a2c6e"), "soil_mid": Color("#261c4e"), "soil_bot": Color("#161032"),
		"sea_shallow": Color("#7ff6ff"), "sea_deep": Color("#322068"),
	},
	# ---- Chapter 3: O colar do tempo (Paris 1906) ----
	"sotao": {
		"g": Color("#b88856"), "g2": Color("#a87a4a"), "m": Color("#b08050"), "m2": Color("#9e7244"),
		"f": Color("#c49664"), "s": Color("#c49664"), "p": Color("#b98755"), "p2": Color("#a87848"),
		"r": Color("#8a623c"), "d": Color("#9a6e44"),
		"path": Color("#c89866"), "path_edge": Color("#9a6e42"),
		"soil_top": Color("#7a5434"), "soil_mid": Color("#5c3e26"), "soil_bot": Color("#3e2818"),
		"sea_shallow": Color("#2a1e28"), "sea_deep": Color("#1a121c"),
	},
	"paris": {
		"g": Color("#7ab45e"), "g2": Color("#6aa050"), "m": Color("#72a858"), "m2": Color("#62964a"),
		"f": Color("#88c26a"), "s": Color("#e4d4b2"), "p": Color("#d8cebe"), "p2": Color("#cac0ae"),
		"r": Color("#b8b0a4"), "d": Color("#c8b89e"),
		"path": Color("#e8dec8"), "path_edge": Color("#bfb4a0"),
		"soil_top": Color("#a89e90"), "soil_mid": Color("#887e72"), "soil_bot": Color("#625a52"),
		"sea_shallow": Color("#569ab0"), "sea_deep": Color("#326c84"),
	},
	"torres": {
		"g": Color("#c4bcb0"), "g2": Color("#b4aca0"), "m": Color("#bcb4a8"), "m2": Color("#aca498"),
		"f": Color("#d0c8bc"), "s": Color("#d0c8bc"), "p": Color("#c8c0b4"), "p2": Color("#b8b0a4"),
		"r": Color("#beb6aa"), "d": Color("#afa69a"),
		"path": Color("#d4ccc0"), "path_edge": Color("#a8a094"),
		"soil_top": Color("#9e968a"), "soil_mid": Color("#7e766c"), "soil_bot": Color("#5a544c"),
		"sea_shallow": Color("#c69882"), "sea_deep": Color("#987066"),
	},
	"parque": {
		"g": Color("#82be58"), "g2": Color("#72ac4a"), "m": Color("#8ac45e"), "m2": Color("#78b24e"),
		"f": Color("#92cc66"), "s": Color("#e6d4a6"), "p": Color("#dad0bc"), "p2": Color("#ccc2ae"),
		"r": Color("#b8b0a4"), "d": Color("#c8b288"),
		"path": Color("#efe0b8"), "path_edge": Color("#cab88c"),
		"soil_top": Color("#b89a6e"), "soil_mid": Color("#967a52"), "soil_bot": Color("#70583a"),
		"sea_shallow": Color("#529cb4"), "sea_deep": Color("#2e6d88"),
	},
}

const MAP_KEYS: Array[String] = ["vila", "bosque", "praia", "tunel", "colina"]
const ALL_KEYS: Array[String] = [
	"vila", "bosque", "praia", "tunel", "colina",
	"cratera", "feira", "jardim", "deserto", "piramide",
	"sotao", "dauphine", "cais", "notredame", "torres", "marte", "montmartre", "bagatelle",
]
const MAP_LINKS: Array = [
	["vila", "bosque"],
	["vila", "praia"],
	["praia", "tunel"],
	["tunel", "colina"],
]
const MAP_SPOTS: Dictionary = {
	"vila": Vector2(0.50, 0.46),
	"bosque": Vector2(0.80, 0.34),
	"praia": Vector2(0.58, 0.78),
	"tunel": Vector2(0.22, 0.66),
	"colina": Vector2(0.22, 0.24),
}
const MAP_COLORS: Dictionary = {
	"vila": "#8fda62",
	"bosque": "#5da84d",
	"praia": "#f0d89a",
	"tunel": "#9f94a0",
	"colina": "#9cde68",
}

const CHAPTER_MAPS: Dictionary = {
	1: {
		"title": "Mapa da região",
		"bg": Color("#cbe8f8"),
		"keys": ["vila", "bosque", "praia", "tunel", "colina"],
		"links": [["vila", "bosque"], ["vila", "praia"], ["praia", "tunel"], ["tunel", "colina"]],
		"spots": {
			"vila": Vector2(0.50, 0.46), "bosque": Vector2(0.80, 0.34),
			"praia": Vector2(0.58, 0.78), "tunel": Vector2(0.22, 0.66), "colina": Vector2(0.22, 0.24),
		},
		"colors": {"vila": "#8fda62", "bosque": "#5da84d", "praia": "#f0d89a", "tunel": "#9f94a0", "colina": "#9cde68"},
	},
	2: {
		"title": "Mapa do sonho",
		"bg": Color("#26184c"),
		"keys": ["cratera", "feira", "jardim", "deserto", "piramide"],
		"links": [["cratera", "feira"], ["feira", "jardim"], ["jardim", "deserto"], ["deserto", "piramide"], ["piramide", "cratera"]],
		"spots": {
			"cratera": Vector2(0.20, 0.55), "feira": Vector2(0.42, 0.28),
			"jardim": Vector2(0.76, 0.30), "deserto": Vector2(0.74, 0.74), "piramide": Vector2(0.36, 0.80),
		},
		"colors": {"cratera": "#c9a8f2", "feira": "#86e6c6", "jardim": "#86c4ff", "deserto": "#ffcdb0", "piramide": "#8270d0"},
	},
	3: {
		"title": "Mapa de Paris",
		"bg": Color("#f3e3c4"),
		"keys": ["dauphine", "cais", "notredame", "torres", "marte", "montmartre", "bagatelle"],
		"links": [["cais", "dauphine"], ["dauphine", "notredame"], ["notredame", "torres"], ["cais", "marte"], ["marte", "bagatelle"], ["marte", "montmartre"]],
		"spots": {
			"bagatelle": Vector2(0.16, 0.36), "marte": Vector2(0.36, 0.72),
			"montmartre": Vector2(0.42, 0.20), "cais": Vector2(0.52, 0.46),
			"dauphine": Vector2(0.68, 0.60), "notredame": Vector2(0.84, 0.40), "torres": Vector2(0.82, 0.80),
		},
		"colors": {"bagatelle": "#82be58", "marte": "#e6d4a6", "montmartre": "#8e78b8", "cais": "#78a8c4", "dauphine": "#e8c8a2", "notredame": "#d4c8b4", "torres": "#c4bcb0"},
	},
}

const SUBTITLES: Dictionary = {
	# Chapter 1
	"vila": "onde o vento mora nos bolsos",
	"bosque": "onde as folhas conversam baixinho",
	"praia": "onde o mar traz recados",
	"tunel": "debaixo do morro, bem quietinho",
	"colina": "acima das nuvens",
	# Chapter 2
	"cratera": "onde a caixinha caiu",
	"feira": "domos, neon e um baixo grave",
	"jardim": "flores maiores que casas",
	"deserto": "dunas que cantam",
	"piramide": "uma festa esperando",
	# Chapter 3
	"sotao": "férias, chuva e um baú",
	"dauphine": "22 de outubro de 1906",
	"cais": "o rio, os livros e as horas",
	"notredame": "pedra, vidro e pombos",
	"torres": "o telhado de Paris",
	"marte": "a Torre amarela",
	"montmartre": "a hora azul",
	"bagatelle": "onde um avião aprende a voar",
}


static func get_chapter_map(ch: int) -> Dictionary:
	return CHAPTER_MAPS.get(ch, CHAPTER_MAPS[1]) as Dictionary


static func has_place(key: String) -> bool:
	return ALL_KEYS.has(key)


static func get_place(key: String) -> Dictionary:
	match key:
		"bosque":
			return _bosque()
		"praia":
			return _praia()
		"tunel":
			return _tunel()
		"colina":
			return _colina()
		"cratera":
			return _cratera()
		"feira":
			return _feira()
		"jardim":
			return _jardim()
		"deserto":
			return _deserto()
		"piramide":
			return _piramide()
		"sotao":
			return _sotao()
		"dauphine":
			return _dauphine()
		"cais":
			return _cais()
		"notredame":
			return _notredame()
		"torres":
			return _torres()
		"marte":
			return _marte()
		"montmartre":
			return _montmartre()
		"bagatelle":
			return _bagatelle()
		_:
			return _vila()


static func _vila() -> Dictionary:
	return {
		"id": 1, "key": "vila", "name": "Vila Ventania", "biome": "vila", "music": "vila",
		"W": 29, "H": 23, "cave": false, "sky": false,
		"ops": [
			["blob", 14.5, 11.2, 14.6, 11.6, "g", 0.05],
			["blob", 3.5, 4.0, 4.2, 4.2, "g", 0.0],
			["blob", 25.5, 4.5, 4.0, 4.0, "g", 0.0],
			["blob", 24.0, 19.0, 5.0, 3.2, "g", 0.0],
			["blob", 5.0, 19.0, 5.5, 3.3, "g", 0.0],
			["blob", 22.4, 5.0, 4.4, 3.4, "m", 0.0],
			["blob", 2.2, 13.2, 2.6, 3.0, "m", 0.0],
			["line", [Vector2(-1, 17.7), Vector2(5, 17.3), Vector2(10, 18.0), Vector2(14, 17.5), Vector2(19, 17.1), Vector2(24, 17.7), Vector2(30, 17.4)], 1.65, "w"],
			["coast", "s", 1, "gm", 18.6],
			["blob", 14.6, 10.2, 3.3, 3.0, "p", 0.0],
			["spray", "f", "g", 0.07],
			["blob", 4.2, 8.2, 2.2, 0.9, "f", 0.0],
		],
		"paths": [
			[Vector2(6.3, 5.2), Vector2(8.4, 7.2), Vector2(11.2, 8.4), Vector2(12.4, 9.1)],
			[Vector2(11.1, 7.9), Vector2(11.4, 8.5)],
			[Vector2(17.6, 8.1), Vector2(16.6, 9.0)],
			[Vector2(16.9, 10.2), Vector2(21.0, 9.9), Vector2(25.0, 9.4), Vector2(28.6, 9.6)],
			[Vector2(14.4, 12.6), Vector2(14.3, 15.4), Vector2(14.25, 16.2)],
			[Vector2(14.25, 18.9), Vector2(14.2, 20.6), Vector2(14.1, 22.6)],
			[Vector2(12.6, 11.4), Vector2(11.6, 12.1)],
			[Vector2(14.3, 14.0), Vector2(12.4, 14.9)],
			[Vector2(16.5, 12.1), Vector2(19.2, 13.6), Vector2(22.5, 14.5), Vector2(24.1, 13.9)],
			[Vector2(21.0, 9.9), Vector2(22.1, 7.3), Vector2(22.7, 5.9)],
			[Vector2(8.4, 7.2), Vector2(7.6, 9.9)],
		],
		"rails": [],
		"entries": {
			"start": Vector3(7.6, 0.0, 5.3),
			"bosque": Vector3(26.2, 0.0, 9.6),
			"praia": Vector3(14.15, 0.0, 20.8),
			"nuvem": Vector3(14.6, 0.0, 13.1),
			"mapa": Vector3(14.6, 0.0, 12.8),
		},
		"exits": [
			{"id": "exit_bosque", "pos": Vector3(28.1, 0.0, 9.6), "rad": 1.65, "to": "bosque", "entry": "vila", "label": "Bosque dos Sussurros"},
			{"id": "exit_praia", "pos": Vector3(14.1, 0.0, 22.0), "rad": 1.65, "to": "praia", "entry": "vila", "label": "Praia dos Búzios"},
		],
	}


static func _bosque() -> Dictionary:
	return {
		"id": 2, "key": "bosque", "name": "Bosque dos Sussurros", "biome": "bosque", "music": "bosque",
		"W": 26, "H": 22, "cave": false, "sky": false,
		"ops": [
			["blob", 13.0, 11.0, 13.4, 11.4, "m", 0.06],
			["blob", 3.0, 10.0, 3.5, 4.0, "m", 0.0],
			["blob", 13.0, 20.0, 6.0, 2.6, "m", 0.0],
			["blob", 17.2, 12.4, 5.8, 4.6, "w", 0.05],
			["blob", 18.3, 12.2, 2.3, 1.9, "f", 0.0],
			["blob", 7.0, 15.6, 3.0, 2.0, "g", 0.0],
			["blob", 8.0, 6.4, 3.0, 2.4, "g", 0.0],
			["spray", "f", "gm", 0.05],
			["blob", 3.4, 10.0, 2.6, 1.4, "g", 0.0],
		],
		"paths": [
			[Vector2(0.5, 10.0), Vector2(3.6, 10.2), Vector2(7.2, 11.0), Vector2(10.2, 12.4), Vector2(11.4, 13.1)],
			[Vector2(7.2, 11.0), Vector2(6.8, 13.2), Vector2(6.6, 14.9)],
			[Vector2(3.6, 10.2), Vector2(5.8, 8.4), Vector2(9.0, 7.1)],
		],
		"rails": [],
		"entries": {
			"vila": Vector3(2.4, 0.0, 10.1),
			"mapa": Vector3(3.0, 0.0, 10.1),
			"ilha": Vector3(17.4, 0.0, 13.1),
		},
		"exits": [
			{"id": "exit_vila", "pos": Vector3(0.8, 0.0, 10.0), "rad": 1.65, "to": "vila", "entry": "bosque", "label": "Vila Ventania"},
		],
	}


static func _praia() -> Dictionary:
	return {
		"id": 3, "key": "praia", "name": "Praia dos Búzios", "biome": "praia", "music": "praia",
		"W": 26, "H": 20, "cave": false, "sky": false,
		"ops": [
			["blob", 12.0, 8.4, 11.6, 7.6, "s", 0.06],
			["blob", 13.0, 2.0, 7.0, 2.6, "g", 0.0],
			["blob", 3.4, 9.0, 3.6, 4.6, "r", 0.08],
			["blob", 22.2, 5.0, 2.8, 2.4, "r", 0.0],
			["blob", 16.0, 12.0, 5.0, 3.0, "s", 0.0],
			["blob", 9.2, 13.0, 1.0, 0.6, "w", 0.0],
			["blob", 11.4, 14.0, 0.7, 0.5, "w", 0.0],
			["blob", 12.8, 1.6, 3.0, 1.6, "m", 0.0],
		],
		"paths": [
			[Vector2(13.0, 0.4), Vector2(13.0, 3.0), Vector2(12.4, 5.4), Vector2(10.0, 7.4), Vector2(6.2, 9.4)],
			[Vector2(12.4, 5.4), Vector2(15.6, 6.8), Vector2(19.4, 6.4), Vector2(20.4, 5.4)],
			[Vector2(15.6, 6.8), Vector2(17.4, 10.4), Vector2(17.5, 12.4)],
		],
		"rails": [
			[Vector2(3.6, 9.4), Vector2(6.4, 9.4)],
		],
		"entries": {
			"vila": Vector3(13.0, 0.0, 2.4),
			"tunel": Vector3(6.8, 0.0, 9.5),
			"mapa": Vector3(13.0, 0.0, 3.2),
		},
		"exits": [
			{"id": "exit_vila", "pos": Vector3(13.0, 0.0, 0.8), "rad": 1.6, "to": "vila", "entry": "praia", "label": "Vila Ventania"},
			{"id": "exit_tunel", "pos": Vector3(4.9, 0.0, 9.4), "rad": 1.55, "to": "tunel", "entry": "praia", "label": "Túnel da Velha Mina", "need": "lanternaacesa"},
		],
	}


static func _tunel() -> Dictionary:
	return {
		"id": 4, "key": "tunel", "name": "Túnel da Velha Mina", "biome": "tunel", "music": "tunel",
		"W": 23, "H": 14, "cave": true, "sky": false,
		"ops": [
			["blob", 5.0, 7.0, 4.6, 3.2, "r", 0.0],
			["line", [Vector2(1.0, 7.0), Vector2(9.0, 7.0)], 2.6, "r"],
			["line", [Vector2(9.0, 7.0), Vector2(12.6, 4.4), Vector2(17.0, 2.8)], 2.2, "r"],
			["blob", 17.4, 2.8, 2.4, 1.8, "r", 0.0],
			["line", [Vector2(9.0, 7.0), Vector2(11.6, 9.0)], 2.4, "r"],
			["blob", 19.6, 10.4, 2.8, 2.0, "r", 0.0],
			["line", [Vector2(16.4, 10.0), Vector2(20.4, 10.4)], 2.2, "r"],
			["spray", "d", "r", 0.18],
		],
		"paths": [],
		"rails": [
			[Vector2(1.4, 7.0), Vector2(9.0, 7.0)],
			[Vector2(9.0, 7.0), Vector2(12.4, 4.8), Vector2(16.8, 3.0)],
			[Vector2(9.0, 7.0), Vector2(12.0, 8.8), Vector2(14.4, 9.5), Vector2(17.0, 10.0), Vector2(20.4, 10.3)],
		],
		"entries": {
			"praia": Vector3(2.8, 0.0, 7.6),
			"colina": Vector3(19.4, 0.0, 10.6),
			"mapa": Vector3(3.0, 0.0, 7.6),
		},
		"exits": [
			{"id": "exit_praia", "pos": Vector3(1.1, 0.0, 7.0), "rad": 1.4, "to": "praia", "entry": "tunel", "label": "Praia dos Búzios"},
		],
	}


static func _colina() -> Dictionary:
	return {
		"id": 5, "key": "colina", "name": "Colina dos Ventos", "biome": "colina", "music": "colina",
		"W": 26, "H": 20, "cave": false, "sky": true,
		"ops": [
			["blob", 9.6, 10.0, 9.6, 8.4, "m", 0.07],
			["blob", 4.0, 15.6, 3.6, 3.0, "m", 0.0],
			["blob", 14.0, 4.6, 3.6, 3.0, "m", 0.0],
			["blob", 21.9, 7.7, 2.7, 2.9, "r", 0.05],
			["blob", 21.6, 7.8, 1.7, 1.6, "g", 0.0],
			["blob", 2.4, 10.6, 2.2, 2.4, "r", 0.0],
			["spray", "f", "m", 0.09],
			["blob", 11.0, 12.0, 3.0, 2.0, "f", 0.0],
			["line", [Vector2(15.4, 7.3), Vector2(16.8, 7.3)], 1.4, "m"],
			["line", [Vector2(18.0, 3.0), Vector2(18.0, 13.0)], 1.9, "."],
		],
		"paths": [
			[Vector2(4.2, 10.8), Vector2(7.0, 10.4), Vector2(10.4, 9.4), Vector2(13.4, 8.0), Vector2(16.2, 7.3)],
			[Vector2(7.0, 10.4), Vector2(7.6, 7.4), Vector2(8.0, 5.9)],
			[Vector2(10.4, 9.4), Vector2(11.6, 13.6), Vector2(12.8, 15.7)],
		],
		"rails": [
			[Vector2(0.2, 11.0), Vector2(3.8, 11.0)],
		],
		"entries": {
			"tunel": Vector3(4.8, 0.0, 11.2),
			"mapa": Vector3(5.6, 0.0, 11.0),
			"pico": Vector3(20.6, 0.0, 8.4),
		},
		"exits": [
			{"id": "exit_tunel", "pos": Vector3(2.2, 0.0, 11.0), "rad": 1.45, "to": "tunel", "entry": "colina", "label": "Túnel da Velha Mina"},
		],
	}


# ==============================================================================
# CHAPTER 2 — O SONHO DAS ESTRELAS (5 space dioramas)
# ==============================================================================

static func _cratera() -> Dictionary:
	return {
		"id": 11, "key": "cratera", "name": "Cratera do Pouso", "biome": "cratera", "music": "cratera",
		"W": 24, "H": 20, "cave": false, "sky": false, "space": true,
		"ops": [
			["blob", 12.0, 10.0, 11.4, 9.4, "g", 0.07],
			["blob", 8.6, 8.8, 3.9, 3.2, "d", 0.05],
			["blob", 16.6, 4.9, 2.2, 1.5, "w", 0.0],
			["blob", 18.2, 15.0, 3.2, 2.6, "m", 0.0],
			["blob", 4.6, 14.6, 3.0, 2.4, "m", 0.0],
			["blob", 19.8, 6.4, 1.8, 1.6, "r", 0.0],
			["spray", "f", "g", 0.06],
			["line", [Vector2(18.0, 11.2), Vector2(24.0, 11.2)], 2.6, "g"],
		],
		"paths": [
			[Vector2(11.6, 10.8), Vector2(14.0, 11.1), Vector2(17.4, 11.2), Vector2(21.0, 11.2), Vector2(23.4, 11.2)],
			[Vector2(14.0, 11.1), Vector2(15.2, 8.4), Vector2(16.1, 6.4)],
			[Vector2(11.6, 10.8), Vector2(10.0, 13.2), Vector2(8.6, 15.6), Vector2(6.8, 16.5)],
		],
		"entries": {
			"start": Vector3(11.4, 0.0, 10.8),
			"feira": Vector3(22.2, 0.0, 11.2),
			"mapa": Vector3(12.8, 0.0, 11.0),
			"tele": Vector3(7.4, 0.0, 16.2),
		},
		"exits": [
			{"id": "exit_feira", "pos": Vector3(23.2, 0.0, 11.2), "rad": 1.35, "to": "feira", "entry": "cratera", "label": "Feira Funk"},
		],
	}


static func _feira() -> Dictionary:
	return {
		"id": 12, "key": "feira", "name": "Feira Funk", "biome": "feira", "music": "feira",
		"W": 28, "H": 22, "cave": false, "sky": false, "space": true,
		"ops": [
			["blob", 14.0, 11.0, 13.6, 10.4, "g", 0.06],
			["blob", 14.2, 10.8, 5.2, 3.8, "p", 0.04],
			["line", [Vector2(0.0, 11.0), Vector2(9.6, 11.0)], 2.6, "p"],
			["blob", 23.6, 16.0, 3.4, 2.8, "p", 0.05],
			["blob", 4.6, 4.6, 3.0, 2.4, "d", 0.0],
			["spray", "f", "g", 0.05],
		],
		"paths": [
			[Vector2(18.4, 12.0), Vector2(20.6, 14.2), Vector2(22.8, 15.6)],
			[Vector2(14.2, 8.4), Vector2(14.2, 5.2)],
			[Vector2(11.6, 12.6), Vector2(9.0, 15.4), Vector2(8.2, 16.2)],
		],
		"entries": {
			"cratera": Vector3(1.8, 0.0, 11.0),
			"jardim": Vector3(22.8, 0.0, 15.8),
			"mapa": Vector3(12.4, 0.0, 11.8),
		},
		"exits": [
			{"id": "exit_cratera", "pos": Vector3(0.8, 0.0, 11.0), "rad": 1.35, "to": "cratera", "entry": "feira", "label": "Cratera do Pouso"},
		],
	}


static func _jardim() -> Dictionary:
	return {
		"id": 13, "key": "jardim", "name": "Jardim dos Gigantes", "biome": "jardim", "music": "jardim",
		"W": 28, "H": 24, "cave": false, "sky": false, "space": true,
		"ops": [
			["blob", 14.0, 12.0, 13.4, 11.4, "g", 0.07],
			["blob", 17.8, 15.8, 4.4, 3.4, "w", 0.06],
			["blob", 7.6, 7.4, 4.2, 3.4, "m", 0.05],
			["blob", 3.4, 17.2, 2.6, 2.2, "p", 0.0],
			["blob", 24.4, 20.4, 2.8, 2.4, "s", 0.05],
			["spray", "f", "g", 0.07],
		],
		"paths": [
			[Vector2(3.2, 17.2), Vector2(6.0, 15.4), Vector2(9.2, 12.8), Vector2(11.8, 11.6)],
			[Vector2(9.2, 12.8), Vector2(9.0, 10.2)],
			[Vector2(11.8, 11.6), Vector2(16.0, 9.8), Vector2(18.9, 8.2)],
			[Vector2(16.0, 9.8), Vector2(21.2, 11.8), Vector2(23.4, 16.4), Vector2(24.2, 19.6)],
		],
		"entries": {
			"feira": Vector3(4.0, 0.0, 16.6),
			"deserto": Vector3(23.4, 0.0, 19.0),
			"mapa": Vector3(11.2, 0.0, 11.8),
		},
		"exits": [],
	}


static func _deserto() -> Dictionary:
	return {
		"id": 14, "key": "deserto", "name": "Deserto Rosa", "biome": "deserto2", "music": "deserto",
		"W": 30, "H": 22, "cave": false, "sky": false, "space": true,
		"ops": [
			["blob", 15.0, 11.0, 14.4, 10.2, "s", 0.06],
			["blob", 5.8, 5.8, 3.0, 2.4, "d", 0.05],
			["blob", 20.6, 7.6, 4.0, 3.2, "d", 0.05],
			["blob", 24.2, 16.2, 3.0, 2.0, "r", 0.08],
			["blob", 14.4, 11.6, 3.4, 3.0, "d", 0.04],
			["line", [Vector2(0.0, 11.0), Vector2(3.4, 11.0)], 2.6, "s"],
			["line", [Vector2(25.6, 13.4), Vector2(30.0, 13.4)], 2.6, "s"],
		],
		"paths": [
			[Vector2(1.0, 11.0), Vector2(3.0, 10.8), Vector2(5.4, 9.0), Vector2(5.7, 7.2)],
			[Vector2(3.0, 10.8), Vector2(7.6, 11.6), Vector2(12.4, 11.7)],
			[Vector2(18.2, 11.9), Vector2(19.6, 10.4), Vector2(20.1, 9.0)],
			[Vector2(16.4, 11.4), Vector2(18.2, 11.9), Vector2(21.0, 13.6), Vector2(25.0, 13.6), Vector2(29.2, 13.4)],
		],
		"entries": {
			"jardim": Vector3(2.0, 0.0, 11.0),
			"piramide": Vector3(28.0, 0.0, 13.4),
			"mapa": Vector3(6.4, 0.0, 10.6),
		},
		"exits": [
			{"id": "exit_piramide", "pos": Vector3(29.2, 0.0, 13.4), "rad": 1.35, "to": "piramide", "entry": "deserto", "label": "Pirâmide do Ritmo"},
		],
	}


static func _piramide() -> Dictionary:
	return {
		"id": 15, "key": "piramide", "name": "Pirâmide do Ritmo", "biome": "piramide", "music": "piramide",
		"W": 24, "H": 22, "cave": false, "sky": false, "space": true,
		"ops": [
			["blob", 12.0, 12.0, 11.6, 10.0, "p", 0.05],
			["blob", 12.0, 4.6, 6.4, 3.2, "r", 0.0],
			["line", [Vector2(0.0, 13.0), Vector2(5.4, 13.0)], 2.8, "p"],
			["blob", 19.6, 18.0, 2.4, 2.0, "r", 0.0],
			["blob", 4.0, 18.6, 2.6, 2.0, "g", 0.0],
			["blob", 20.4, 7.8, 2.2, 2.0, "g", 0.0],
		],
		"paths": [
			[Vector2(15.8, 14.0), Vector2(18.0, 16.4), Vector2(19.4, 17.6)],
		],
		"entries": {
			"deserto": Vector3(2.0, 0.0, 13.0),
			"tele": Vector3(18.4, 0.0, 17.2),
			"mapa": Vector3(2.6, 0.0, 13.0),
		},
		"exits": [
			{"id": "exit_deserto", "pos": Vector3(0.8, 0.0, 13.0), "rad": 1.35, "to": "deserto", "entry": "piramide", "label": "Deserto Rosa"},
		],
	}


# ==============================================================================
# CHAPTER 3 — O COLAR DO TEMPO (Paris, 22 de outubro de 1906 — 8 locations)
# ==============================================================================

static func _sotao() -> Dictionary:
	return {
		"id": 21, "key": "sotao", "name": "Sótão da Vovó", "biome": "sotao", "music": "sotao",
		"W": 13, "H": 11, "cave": true, "sky": false, "city": false,
		"ops": [
			["rect", 1, 1, 12, 10, "p"],
		],
		"paths": [],
		"entries": {
			"start": Vector3(6.6, 0.0, 6.8),
			"mapa": Vector3(6.6, 0.0, 6.8),
		},
		"exits": [],
	}


static func _dauphine() -> Dictionary:
	return {
		"id": 22, "key": "dauphine", "name": "Place Dauphine", "biome": "paris", "music": "dauphine",
		"W": 22, "H": 22, "cave": false, "sky": false, "city": true,
		"ops": [
			["rect", 1, 1, 21, 21, "p"],
			["rect", 2, 2, 21, 5, "r"],
			["rect", 2, 4, 5, 21, "r"],
			["blob", 9.6, 9.6, 5.4, 5.2, "s", 0.02],
		],
		"paths": [
			[Vector2(1.5, 3.3), Vector2(20.5, 3.6)],
			[Vector2(3.4, 3.5), Vector2(3.4, 19.6)],
		],
		"entries": {
			"start": Vector3(10.8, 0.0, 9.8),
			"cais": Vector3(3.0, 0.0, 3.5),
			"notredame": Vector3(19.4, 0.0, 4.2),
			"mapa": Vector3(9.4, 0.0, 8.6),
		},
		"exits": [
			{"id": "exit_cais", "pos": Vector3(1.4, 0.0, 3.3), "rad": 1.35, "to": "cais", "entry": "dauphine", "label": "Cais do Relógio"},
			{"id": "exit_notredame", "pos": Vector3(20.6, 0.0, 4.2), "rad": 1.35, "to": "notredame", "entry": "dauphine", "label": "Notre-Dame"},
		],
	}


static func _cais() -> Dictionary:
	return {
		"id": 23, "key": "cais", "name": "Cais do Relógio", "biome": "paris", "music": "cais",
		"W": 28, "H": 20, "cave": false, "sky": false, "city": true,
		"ops": [
			["rect", 0, 1, 28, 19, "p"],
			["rect", 0, 8, 28, 15, "w"],
			["rect", 0, 2, 28, 8, "r"],
			["rect", 2, 7, 5, 16, "p"],
		],
		"paths": [
			[Vector2(1.5, 5.4), Vector2(26.5, 5.4)],
			[Vector2(7.4, 1.5), Vector2(7.4, 5.4)],
		],
		"entries": {
			"dauphine": Vector3(7.4, 0.0, 3.6),
			"notredame": Vector3(24.8, 0.0, 4.8),
			"marte": Vector3(15.6, 0.0, 6.4),
			"mapa": Vector3(16.2, 0.0, 5.3),
		},
		"exits": [
			{"id": "exit_dauphine", "pos": Vector3(7.4, 0.0, 1.6), "rad": 1.35, "to": "dauphine", "entry": "cais", "label": "Place Dauphine"},
			{"id": "exit_notredame", "pos": Vector3(26.8, 0.0, 4.8), "rad": 1.35, "to": "notredame", "entry": "cais", "label": "Notre-Dame"},
		],
	}


static func _notredame() -> Dictionary:
	return {
		"id": 24, "key": "notredame", "name": "Notre-Dame", "biome": "paris", "music": "notredame",
		"W": 26, "H": 22, "cave": false, "sky": false, "city": true,
		"ops": [
			["rect", 1, 2, 25, 21, "p"],
			["rect", 22, 0, 26, 22, "w"],
			["rect", 6, 9, 18, 18, "r"],
			["rect", 17, 2, 21, 9, "g"],
		],
		"paths": [
			[Vector2(1.6, 12.0), Vector2(10.0, 12.0), Vector2(18.0, 12.0)],
			[Vector2(10.0, 9.2), Vector2(10.0, 19.6)],
		],
		"entries": {
			"cais": Vector3(3.0, 0.0, 12.0),
			"dauphine": Vector3(4.6, 0.0, 12.6),
			"torres": Vector3(9.8, 0.0, 10.0),
			"mapa": Vector3(11.9, 0.0, 12.8),
		},
		"exits": [
			{"id": "exit_cais", "pos": Vector3(1.5, 0.0, 12.0), "rad": 1.35, "to": "cais", "entry": "notredame", "label": "Cais do Relógio"},
			{"id": "exit_dauphine", "pos": Vector3(10.0, 0.0, 20.0), "rad": 1.35, "to": "dauphine", "entry": "notredame", "label": "Place Dauphine"},
		],
	}


static func _torres() -> Dictionary:
	return {
		"id": 25, "key": "torres", "name": "Galeria das Quimeras", "biome": "torres", "music": "torres",
		"W": 18, "H": 11, "cave": false, "sky": true, "city": false,
		"ops": [
			["rect", 1, 3, 17, 9, "r"],
		],
		"paths": [
			[Vector2(2.2, 6.6), Vector2(15.8, 6.6)],
		],
		"entries": {
			"notredame": Vector3(4.8, 0.0, 6.4),
			"mapa": Vector3(7.6, 0.0, 6.6),
		},
		"exits": [
			{"id": "exit_notredame", "pos": Vector3(2.2, 0.0, 6.4), "rad": 1.35, "to": "notredame", "entry": "torres", "label": "Descer para Notre-Dame"},
		],
	}


static func _marte() -> Dictionary:
	return {
		"id": 26, "key": "marte", "name": "Champ de Mars", "biome": "parque", "music": "marte",
		"W": 32, "H": 28, "cave": false, "sky": false, "city": true,
		"ops": [
			["rect", 0, 2, 32, 27, "s"],
			["rect", 0, 0, 2, 28, "w"],
			["rect", 5, 2, 20, 13, "p"],
			["rect", 5, 15, 11, 20, "g"],
			["rect", 14, 15, 19, 20, "g"],
			["rect", 5, 22, 11, 26, "g"],
			["rect", 14, 22, 19, 26, "g"],
			["rect", 22, 2, 31, 7, "g"],
			["rect", 21, 20, 29, 26, "g"],
		],
		"paths": [
			[Vector2(2.8, 15.8), Vector2(12.1, 15.8), Vector2(22.0, 15.8), Vector2(30.5, 20.8)],
			[Vector2(12.1, 10.0), Vector2(12.1, 25.0)],
			[Vector2(22.0, 15.8), Vector2(26.4, 7.6)],
		],
		"entries": {
			"cais": Vector3(3.2, 0.0, 15.8),
			"bagatelle": Vector3(28.8, 0.0, 20.6),
			"montmartre": Vector3(26.2, 0.0, 7.8),
			"mapa": Vector3(12.1, 0.0, 16.4),
		},
		"exits": [
			{"id": "exit_bagatelle", "pos": Vector3(30.6, 0.0, 20.8), "rad": 1.35, "to": "bagatelle", "entry": "marte", "label": "Bagatelle"},
		],
	}


static func _montmartre() -> Dictionary:
	return {
		"id": 27, "key": "montmartre", "name": "Montmartre", "biome": "paris", "music": "montmartre",
		"W": 26, "H": 24, "cave": false, "sky": false, "city": true,
		"ops": [
			["rect", 2, 2, 24, 23, "p"],
			["rect", 2, 2, 24, 10, "r"],
			["rect", 2, 10, 5, 23, "r"],
		],
		"paths": [
			[Vector2(4.0, 16.0), Vector2(12.0, 16.0), Vector2(21.0, 18.6)],
			[Vector2(12.0, 16.0), Vector2(12.0, 6.8), Vector2(7.6, 6.8)],
		],
		"entries": {
			"marte": Vector3(20.6, 0.0, 19.2),
			"mapa": Vector3(12.0, 0.0, 16.6),
		},
		"exits": [],
	}


static func _bagatelle() -> Dictionary:
	return {
		"id": 28, "key": "bagatelle", "name": "Bagatelle", "biome": "parque", "music": "bagatelle",
		"W": 30, "H": 26, "cave": false, "sky": false, "city": true,
		"ops": [
			["rect", 1, 2, 29, 25, "g"],
			["spray", "f", "g", 0.05],
			["rect", 1, 10, 10, 14, "s"],
			["rect", 3, 7, 14, 12, "s"],
			["rect", 11, 14, 29, 20, "m"],
			["blob", 23.4, 7.4, 4.0, 3.0, "s", 0.0],
			["blob", 23.4, 7.4, 2.5, 1.8, "g", 0.0],
		],
		"paths": [
			[Vector2(1.8, 12.0), Vector2(11.4, 12.6), Vector2(15.2, 15.8), Vector2(26.0, 16.6)],
			[Vector2(11.4, 12.6), Vector2(19.0, 10.0), Vector2(23.4, 9.6)],
		],
		"entries": {
			"marte": Vector3(3.2, 0.0, 12.0),
			"mapa": Vector3(11.4, 0.0, 12.6),
		},
		"exits": [
			{"id": "exit_marte", "pos": Vector3(1.5, 0.0, 12.0), "rad": 1.35, "to": "marte", "entry": "bagatelle", "label": "Champ de Mars"},
		],
	}

