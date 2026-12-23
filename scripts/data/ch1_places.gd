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
}

const MAP_KEYS: Array[String] = ["vila", "bosque", "praia", "tunel", "colina"]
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

const SUBTITLES: Dictionary = {
	"vila": "onde o vento mora nos bolsos",
	"bosque": "onde as folhas conversam baixinho",
	"praia": "onde o mar traz recados",
	"tunel": "debaixo do morro, bem quietinho",
	"colina": "acima das nuvens",
}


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
