class_name Ch1Places
## Every place of the five chapters: names, ways in and out, what can be used and from where.
## Where things stand comes from the web version, like the art (tools/art_baker), so that a tap finds what the eye sees.
## Exits with a "road" (which way it leaves, where the land ends, across which line) go on past the edge of the screen.

const MAP_KEYS: Array[String] = ["vila", "bosque", "praia", "tunel", "colina"]
const ALL_KEYS: Array[String] = [
	"vila", "bosque", "praia", "tunel", "colina",
	"cratera", "feira", "jardim", "deserto", "piramide",
	"sotao", "dauphine", "cais", "notredame", "torres", "marte", "montmartre", "bagatelle",
	"barra", "mercado", "pelourinho", "porto", "raia", "dunas", "aeroporto",
	"casa", "quarto", "rua", "farmacia", "praca", "escola",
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
			"vila": Vector2(0.52, 0.47), "bosque": Vector2(0.79, 0.30),
			"praia": Vector2(0.64, 0.78), "tunel": Vector2(0.23, 0.66), "colina": Vector2(0.23, 0.26),
		},
		"wide": {
			"vila": Vector2(0.49, 0.46), "bosque": Vector2(0.81, 0.33),
			"praia": Vector2(0.62, 0.79), "tunel": Vector2(0.25, 0.74), "colina": Vector2(0.17, 0.34),
		},
		"sizes": {"vila": 1.15, "bosque": 1.0, "praia": 1.0, "tunel": 0.85, "colina": 0.9},
		"clouds": ["colina"],
		"colors": {"vila": "#8fda62", "bosque": "#5da84d", "praia": "#f0d89a", "tunel": "#9f94a0", "colina": "#9cde68"},
	},
	2: {
		"title": "Mapa do sonho",
		"bg": Color("#26184c"),
		"keys": ["cratera", "feira", "jardim", "deserto", "piramide"],
		"links": [["cratera", "feira"], ["feira", "jardim"], ["jardim", "deserto"], ["deserto", "piramide"], ["piramide", "cratera"]],
		"spots": {
			"cratera": Vector2(0.22, 0.53), "feira": Vector2(0.38, 0.27),
			"jardim": Vector2(0.77, 0.34), "deserto": Vector2(0.74, 0.69), "piramide": Vector2(0.36, 0.80),
		},
		"wide": {
			"cratera": Vector2(0.17, 0.56), "feira": Vector2(0.39, 0.34),
			"jardim": Vector2(0.72, 0.33), "deserto": Vector2(0.82, 0.72), "piramide": Vector2(0.49, 0.77),
		},
		"sizes": {"cratera": 1.0, "feira": 1.05, "jardim": 1.05, "deserto": 1.0, "piramide": 0.9},
		"colors": {"cratera": "#c9a8f2", "feira": "#86e6c6", "jardim": "#86c4ff", "deserto": "#ffcdb0", "piramide": "#8270d0"},
	},
	3: {
		"title": "Mapa de Paris",
		"bg": Color("#f3e3c4"),
		"keys": ["dauphine", "cais", "notredame", "torres", "marte", "montmartre", "bagatelle"],
		"links": [["cais", "dauphine"], ["dauphine", "notredame"], ["notredame", "torres"], ["cais", "marte"], ["marte", "bagatelle"], ["marte", "montmartre"]],
		"spots": {
			"bagatelle": Vector2(0.16, 0.36), "marte": Vector2(0.37, 0.76),
			"montmartre": Vector2(0.42, 0.2), "cais": Vector2(0.49, 0.45),
			"dauphine": Vector2(0.655, 0.595), "notredame": Vector2(0.83, 0.42), "torres": Vector2(0.82, 0.82),
		},
		"wide": {
			"bagatelle": Vector2(0.12, 0.44), "marte": Vector2(0.34, 0.78),
			"montmartre": Vector2(0.33, 0.33), "cais": Vector2(0.5, 0.5),
			"dauphine": Vector2(0.62, 0.73), "notredame": Vector2(0.78, 0.6), "torres": Vector2(0.88, 0.3),
		},
		"colors": {"bagatelle": "#82be58", "marte": "#e6d4a6", "montmartre": "#8e78b8", "cais": "#78a8c4", "dauphine": "#e8c8a2", "notredame": "#d4c8b4", "torres": "#c4bcb0"},
	},
	4: {
		"title": "Mapa de Salvador",
		"bg": Color("#8fe0ea"),
		"keys": ["barra", "mercado", "pelourinho", "porto", "dunas", "aeroporto"],
		"links": [["barra", "porto"], ["barra", "mercado"], ["mercado", "pelourinho"], ["pelourinho", "dunas"], ["dunas", "aeroporto"]],
		"spots": {
			"barra": Vector2(0.35, 0.80), "porto": Vector2(0.24, 0.58), "mercado": Vector2(0.27, 0.37),
			"pelourinho": Vector2(0.52, 0.23), "dunas": Vector2(0.76, 0.55), "aeroporto": Vector2(0.80, 0.29),
		},
		"wide": {
			"barra": Vector2(0.30, 0.79), "porto": Vector2(0.15, 0.56), "mercado": Vector2(0.31, 0.38),
			"pelourinho": Vector2(0.52, 0.35), "dunas": Vector2(0.67, 0.69), "aeroporto": Vector2(0.84, 0.40),
		},
		"colors": {"barra": "#8fd45c", "mercado": "#e8cfa8", "pelourinho": "#f0b890", "porto": "#ffe2a0", "dunas": "#fff2d8", "aeroporto": "#a9d47c"},
	},
	5: {
		"title": "Mapa do bairro",
		"bg": Color("#cfe9c4"),
		"keys": ["casa", "quarto", "rua", "farmacia", "praca", "escola"],
		"links": [["quarto", "casa"], ["casa", "rua"], ["rua", "farmacia"], ["rua", "praca"], ["praca", "escola"]],
		"spots": {
			"casa": Vector2(0.27, 0.79), "quarto": Vector2(0.24, 0.57), "rua": Vector2(0.56, 0.62),
			"farmacia": Vector2(0.40, 0.37), "praca": Vector2(0.78, 0.43), "escola": Vector2(0.66, 0.20),
		},
		"wide": {
			"casa": Vector2(0.26, 0.79), "quarto": Vector2(0.13, 0.52), "rua": Vector2(0.46, 0.62),
			"farmacia": Vector2(0.34, 0.37), "praca": Vector2(0.72, 0.70), "escola": Vector2(0.84, 0.38),
		},
		"sizes": {"casa": 1.1, "quarto": 0.9, "rua": 1.05, "farmacia": 0.95, "praca": 1.05, "escola": 1.05},
		"colors": {"casa": "#ffd9a8", "quarto": "#c9ddf6", "rua": "#e2d6c4", "farmacia": "#bfe6d0", "praca": "#9ad468", "escola": "#ffe7a8"},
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
	# Chapter 4
	"barra": "onde a baía encontra o mar aberto",
	"mercado": "frutas, fitas e saveiros",
	"pelourinho": "ladeiras, cores e tambores",
	"porto": "água mansa para nadar",
	"raia": "coração, fôlego e braçada",
	"dunas": "areia branca, água escura",
	"aeroporto": "no fim do túnel de bambu",
	# Chapter 5
	"casa": "um piano, uma cozinha e muito cochicho",
	"quarto": "duas camas e mil brinquedos",
	"rua": "vitrines, faixa de pedestres e pão quente",
	"farmacia": "cem gavetas e um relógio calmo",
	"praca": "ipês, pombos e um trio de jazz",
	"escola": "que silêncio esquisito...",
}


static func get_chapter_map(ch: int) -> Dictionary:
	return CHAPTER_MAPS.get(ch, CHAPTER_MAPS[1]) as Dictionary


## the chapter a place belongs to
static func chapter_of(key: String) -> int:
	for ch: int in CHAPTER_MAPS:
		if (CHAPTER_MAPS[ch]["keys"] as Array).has(key):
			return ch
	return 4 if key == "raia" else 1


static func has_place(key: String) -> bool:
	return ALL_KEYS.has(key)


static func get_place(key: String) -> Dictionary:
	return PLACES.get(key, PLACES["vila"]) as Dictionary


const PLACES: Dictionary = {
	"vila": {
		"key": "vila", "name": "Vila Ventania", "biome": "vila", "music": "vila",
		"W": 29, "H": 23, "cave": false, "sky": false, "space": false, "city": false,
		"entries": {
			"start": Vector3(7.6, 0.0, 5.3),
			"bosque": Vector3(27.6, 0.0, 9.6),
			"praia": Vector3(14.15, 0.0, 21.3),
			"nuvem": Vector3(14.6, 0.0, 13.0),
			"mapa": Vector3(14.6, 0.0, 12.6),
		},
		"exits": [
			{"id": "exit_bosque", "pos": Vector3(28.4, 0.0, 9.6), "to": "bosque", "entry": "vila", "label": "Bosque dos Sussurros", "road": Vector4(1.0, 0.0, 29.0, 9.6)},
			{"id": "exit_praia", "pos": Vector3(14.1, 0.0, 22.3), "to": "praia", "entry": "vila", "label": "Praia dos Búzios", "road": Vector4(0.0, 1.0, 23.0, 14.1)},
		],
		"spots": [
			{"id": "musicbox", "pos": Vector3(4.05, 0.75, 6.25), "r": 26.0, "stand": Vector3(4.1, 0.0, 7.05)},
			{"id": "porta", "pos": Vector3(6.05, 0.44, 5.05), "r": 22.0, "stand": Vector3(6.6, 0.0, 5.4)},
			{"id": "bridge", "pos": Vector3(14.25, 0.19, 17.5), "r": 40.0, "stand": Vector3(14.25, 0.0, 15.55)},
			{"id": "orange_tree", "pos": Vector3(20.5, 1.37, 13.6), "r": 44.0, "stand": Vector3(21.35, 0.0, 14.55)},
			{"id": "fonte", "pos": Vector3(14.6, 0.5, 10.2), "r": 36.0},
			{"id": "poco", "pos": Vector3(25.6, 0.44, 14.6), "r": 26.0},
			{"id": "moinho", "pos": Vector3(22.8, 1.87, 4.6), "r": 44.0},
			{"id": "varal", "pos": Vector3(3.8, 0.81, 8.9), "r": 30.0},
			{"id": "horta", "pos": Vector3(3.6, 0.12, 7.2), "r": 26.0},
			{"id": "loja", "pos": Vector3(17.6, 0.56, 7.8), "r": 26.0},
			{"id": "padaria", "pos": Vector3(11.1, 0.56, 7.6), "r": 26.0},
			{"id": "correio", "pos": Vector3(11.2, 0.56, 12.1), "r": 24.0},
			{"id": "orange", "pos": Vector3(17.7, 1.12, 13.1), "r": 34.0},
			{"id": "coop", "pos": Vector3(7.0, 0.31, 10.2), "r": 30.0},
		],
	},
	"bosque": {
		"key": "bosque", "name": "Bosque dos Sussurros", "biome": "bosque", "music": "bosque",
		"W": 26, "H": 22, "cave": false, "sky": false, "space": false, "city": false,
		"entries": {
			"vila": Vector3(1.6, 0.0, 10.1),
			"mapa": Vector3(2.4, 0.0, 10.1),
			"ilha": Vector3(17.4, 0.0, 13.2),
		},
		"exits": [
			{"id": "exit_vila", "pos": Vector3(0.7, 0.0, 10.0), "to": "vila", "entry": "bosque", "label": "Vila Ventania", "road": Vector4(-1.0, 0.0, 0.0, 10.0)},
		],
		"spots": [
			{"id": "tronco", "pos": Vector3(6.7, 0.37, 15.6), "r": 40.0, "stand": Vector3(6.6, 0.0, 16.6)},
			{"id": "carvalho", "pos": Vector3(4.6, 1.62, 6.2), "r": 50.0, "stand": Vector3(5.6, 0.0, 7.4)},
			{"id": "altar", "pos": Vector3(2.4, 0.5, 13.1), "r": 26.0},
			{"id": "ancia", "pos": Vector3(18.6, 1.87, 11.9), "r": 60.0, "stand": Vector3(17.7, 0.0, 12.9)},
			{"id": "roda", "pos": Vector3(9.0, 0.06, 4.4), "r": 36.0, "stand": Vector3(9.0, 0.0, 4.5)},
			{"id": "sapos", "pos": Vector3(14.4, 0.19, 16.8), "r": 40.0},
			{"id": "coruja", "pos": Vector3(1.97, 1.0, 15.63), "r": 24.0},
		],
	},
	"praia": {
		"key": "praia", "name": "Praia dos Búzios", "biome": "praia", "music": "praia",
		"W": 26, "H": 20, "cave": false, "sky": false, "space": false, "city": false,
		"entries": {
			"vila": Vector3(13.0, 0.0, 1.5),
			"tunel": Vector3(6.2, 0.0, 9.5),
			"mapa": Vector3(13.0, 0.0, 2.4),
		},
		"exits": [
			{"id": "exit_vila", "pos": Vector3(13.0, 0.0, 0.6), "to": "vila", "entry": "praia", "label": "Vila Ventania", "road": Vector4(0.0, -1.0, 0.0, 13.0)},
			{"id": "exit_tunel", "pos": Vector3(4.9, 0.0, 9.4), "to": "tunel", "entry": "praia", "label": "Túnel da Velha Mina", "need": "lanternaacesa"},
		],
		"spots": [
			{"id": "castelo", "pos": Vector3(10.6, 0.25, 11.4), "r": 26.0},
			{"id": "concha", "pos": Vector3(13.4, 0.06, 13.6), "r": 18.0},
			{"id": "farol", "pos": Vector3(22.6, 2.86, 4.4), "r": 50.0},
			{"id": "barcos", "pos": Vector3(19.2, 0.12, 15.6), "r": 30.0},
			{"id": "redes", "pos": Vector3(14.4, 0.62, 10.6), "r": 30.0},
			{"id": "mina", "pos": Vector3(4.3, 0.75, 9.3), "r": 44.0, "stand": Vector3(5.7, 0.0, 9.5)},
		],
	},
	"tunel": {
		"key": "tunel", "name": "Túnel da Velha Mina", "biome": "tunel", "music": "tunel",
		"W": 23, "H": 14, "cave": true, "sky": false, "space": false, "city": false,
		"entries": {
			"praia": Vector3(1.9, 0.0, 7.6),
			"colina": Vector3(19.8, 0.0, 10.8),
			"mapa": Vector3(2.4, 0.0, 7.6),
		},
		"exits": [
			{"id": "exit_praia", "pos": Vector3(1.1, 0.0, 7.0), "to": "praia", "entry": "tunel", "label": "Praia dos Búzios"},
		],
		"spots": [
			{"id": "alavanca", "pos": Vector3(8.4, 0.37, 5.6), "r": 26.0},
			{"id": "placa", "pos": Vector3(7.2, 1.0, 5.4), "r": 26.0},
			{"id": "cristal", "pos": Vector3(3.4, 0.37, 4.6), "r": 24.0},
			{"id": "cristal2", "pos": Vector3(6.6, 0.37, 9.6), "r": 24.0},
			{"id": "cristal3", "pos": Vector3(11.2, 0.37, 6.2), "r": 24.0},
			{"id": "entulho", "pos": Vector3(17.8, 0.37, 2.4), "r": 40.0},
		],
	},
	"colina": {
		"key": "colina", "name": "Colina dos Ventos", "biome": "colina", "music": "colina",
		"W": 26, "H": 20, "cave": false, "sky": true, "space": false, "city": false,
		"entries": {
			"tunel": Vector3(4.4, 0.0, 11.2),
			"mapa": Vector3(5.0, 0.0, 11.0),
			"pico": Vector3(20.6, 0.0, 8.4),
		},
		"exits": [
			{"id": "exit_tunel", "pos": Vector3(2.6, 0.0, 11.0), "to": "tunel", "entry": "colina", "label": "Túnel da Velha Mina"},
		],
		"spots": [
			{"id": "sinos", "pos": Vector3(21.2, 0.87, 8.6), "r": 44.0, "stand": Vector3(20.5, 0.0, 9.7)},
			{"id": "cabana", "pos": Vector3(7.7, 0.62, 4.9), "r": 34.0},
			{"id": "moinhoc", "pos": Vector3(15.4, 1.87, 13.8), "r": 40.0},
		],
	},
	"cratera": {
		"key": "cratera", "name": "Cratera do Pouso", "biome": "cratera", "music": "cratera",
		"W": 24, "H": 20, "cave": false, "sky": false, "space": true, "city": false,
		"entries": {
			"start": Vector3(11.0, 0.0, 10.6),
			"feira": Vector3(22.4, 0.0, 11.2),
			"mapa": Vector3(12.8, 0.0, 11.0),
			"tele": Vector3(7.1, 0.0, 16.2),
		},
		"exits": [
			{"id": "exit_feira", "pos": Vector3(23.6, 0.0, 11.2), "to": "feira", "entry": "cratera", "label": "Feira Funk", "road": Vector4(1.0, 0.0, 24.0, 11.2)},
		],
		"spots": [
			{"id": "nave", "pos": Vector3(8.6, 1.0, 8.7), "r": 52.0, "stand": Vector3(10.1, 0.0, 9.8)},
			{"id": "tele", "pos": Vector3(6.1, 0.12, 16.9), "r": 36.0, "stand": Vector3(6.4, 0.0, 16.6)},
			{"id": "garrafa", "pos": Vector3(16.9, 0.12, 5.1), "r": 24.0, "stand": Vector3(15.6, 0.0, 6.4)},
		],
	},
	"feira": {
		"key": "feira", "name": "Feira Funk", "biome": "feira", "music": "feira",
		"W": 28, "H": 22, "cave": false, "sky": false, "space": true, "city": false,
		"entries": {
			"cratera": Vector3(1.6, 0.0, 11.0),
			"jardim": Vector3(23.0, 0.0, 15.8),
			"mapa": Vector3(12.4, 0.0, 11.8),
		},
		"exits": [
			{"id": "exit_cratera", "pos": Vector3(0.4, 0.0, 11.0), "to": "cratera", "entry": "feira", "label": "Cratera do Pouso", "road": Vector4(-1.0, 0.0, 0.0, 11.0)},
		],
		"spots": [
			{"id": "ponto", "pos": Vector3(24.4, 1.0, 14.6), "r": 34.0, "stand": Vector3(23.4, 0.0, 15.6)},
		],
	},
	"jardim": {
		"key": "jardim", "name": "Jardim dos Gigantes", "biome": "jardim", "music": "jardim",
		"W": 28, "H": 24, "cave": false, "sky": false, "space": true, "city": false,
		"entries": {
			"feira": Vector3(3.8, 0.0, 16.6),
			"deserto": Vector3(23.6, 0.0, 19.2),
			"mapa": Vector3(11.2, 0.0, 11.8),
		},
		"exits": [
		],
		"spots": [
			{"id": "arvorebolha", "pos": Vector3(19.8, 2.24, 6.6), "r": 56.0, "stand": Vector3(18.6, 0.0, 8.4)},
			{"id": "ponto2", "pos": Vector3(2.2, 1.0, 15.6), "r": 34.0, "stand": Vector3(3.4, 0.0, 16.4)},
		],
	},
	"deserto": {
		"key": "deserto", "name": "Deserto Rosa", "biome": "deserto2", "music": "deserto",
		"W": 30, "H": 22, "cave": false, "sky": false, "space": true, "city": false,
		"entries": {
			"jardim": Vector3(1.8, 0.0, 11.0),
			"piramide": Vector3(28.4, 0.0, 13.4),
			"mapa": Vector3(6.4, 0.0, 10.6),
		},
		"exits": [
			{"id": "exit_piramide", "pos": Vector3(29.6, 0.0, 13.4), "to": "piramide", "entry": "deserto", "label": "Pirâmide do Ritmo", "road": Vector4(1.0, 0.0, 30.0, 13.4)},
		],
		"spots": [
			{"id": "rosto", "pos": Vector3(20.8, 1.37, 7.0), "r": 60.0, "stand": Vector3(19.4, 0.0, 9.4)},
		],
	},
	"piramide": {
		"key": "piramide", "name": "Pirâmide do Ritmo", "biome": "piramide", "music": "piramide",
		"W": 24, "H": 22, "cave": false, "sky": false, "space": true, "city": false,
		"entries": {
			"deserto": Vector3(1.7, 0.0, 13.0),
			"tele": Vector3(18.8, 0.0, 17.4),
			"mapa": Vector3(2.6, 0.0, 13.0),
		},
		"exits": [
			{"id": "exit_deserto", "pos": Vector3(0.5, 0.0, 13.0), "to": "deserto", "entry": "piramide", "label": "Deserto Rosa", "road": Vector4(-1.0, 0.0, 0.0, 13.0)},
		],
		"spots": [
			{"id": "portao", "pos": Vector3(4.4, 1.0, 13.0), "r": 42.0, "stand": Vector3(3.2, 0.0, 13.0)},
			{"id": "tele", "pos": Vector3(19.8, 0.12, 18.2), "r": 36.0, "stand": Vector3(19.4, 0.0, 17.8)},
			{"id": "pista", "pos": Vector3(11.9, 0.06, 12.9), "r": 70.0, "stand": Vector3(11.9, 0.0, 10.6)},
		],
	},
	"sotao": {
		"key": "sotao", "name": "Sótão da Vovó", "biome": "sotao", "music": "sotao",
		"W": 13, "H": 11, "cave": false, "sky": false, "space": false, "city": false,
		"entries": {
			"start": Vector3(6.6, 0.0, 6.6),
			"mapa": Vector3(6.6, 0.0, 6.6),
		},
		"exits": [
		],
		"spots": [
			{"id": "bau", "pos": Vector3(6.6, 0.37, 4.4), "r": 46.0, "stand": Vector3(6.6, 0.0, 5.6)},
		],
	},
	"dauphine": {
		"key": "dauphine", "name": "Place Dauphine", "biome": "paris", "music": "dauphine",
		"W": 22, "H": 22, "cave": false, "sky": false, "space": false, "city": true,
		"entries": {
			"start": Vector3(10.9, 0.0, 9.7),
			"cais": Vector3(2.8, 0.0, 3.4),
			"notredame": Vector3(19.8, 0.0, 4.4),
			"mapa": Vector3(9.4, 0.0, 8.4),
		},
		"exits": [
			{"id": "exit_cais", "pos": Vector3(0.9, 0.0, 3.2), "to": "cais", "entry": "dauphine", "label": "Cais do Relógio", "road": Vector4(-1.0, 0.0, 0.0, 3.2)},
			{"id": "exit_notredame", "pos": Vector3(21.1, 0.0, 4.4), "to": "notredame", "entry": "dauphine", "label": "Notre-Dame", "road": Vector4(1.0, 0.0, 22.0, 4.4)},
		],
		"spots": [
		],
	},
	"cais": {
		"key": "cais", "name": "Cais do Relógio", "biome": "paris", "music": "cais",
		"W": 28, "H": 20, "cave": false, "sky": false, "space": false, "city": true,
		"entries": {
			"dauphine": Vector3(7.4, 0.0, 3.4),
			"notredame": Vector3(25.2, 0.0, 4.6),
			"marte": Vector3(15.6, 0.0, 6.6),
			"mapa": Vector3(16.2, 0.0, 5.3),
		},
		"exits": [
			{"id": "exit_dauphine", "pos": Vector3(7.4, 0.0, 0.9), "to": "dauphine", "entry": "cais", "label": "Place Dauphine", "road": Vector4(0.0, -1.0, 0.0, 7.4)},
			{"id": "exit_notredame", "pos": Vector3(27.1, 0.0, 4.6), "to": "notredame", "entry": "cais", "label": "Notre-Dame", "road": Vector4(1.0, 0.0, 28.0, 4.6)},
		],
		"spots": [
			{"id": "estatua", "pos": Vector3(3.2, 1.62, 8.9), "r": 44.0, "stand": Vector3(3.2, 0.0, 7.2)},
			{"id": "barco", "pos": Vector3(16.4, 0.19, 9.2), "r": 52.0, "stand": Vector3(16.0, 0.0, 6.9)},
		],
	},
	"notredame": {
		"key": "notredame", "name": "Notre-Dame", "biome": "paris", "music": "notredame",
		"W": 26, "H": 22, "cave": false, "sky": false, "space": false, "city": true,
		"entries": {
			"cais": Vector3(2.9, 0.0, 12.0),
			"dauphine": Vector3(4.4, 0.0, 12.4),
			"torres": Vector3(9.8, 0.0, 9.4),
			"mapa": Vector3(11.9, 0.0, 12.6),
		},
		"exits": [
			{"id": "exit_cais", "pos": Vector3(0.9, 0.0, 12.0), "to": "cais", "entry": "notredame", "label": "Cais do Relógio", "road": Vector4(-1.0, 0.0, 0.0, 12.0)},
			{"id": "exit_dauphine", "pos": Vector3(10.0, 0.0, 20.2), "to": "dauphine", "entry": "notredame", "label": "Place Dauphine"},
		],
		"spots": [
			{"id": "catedral", "pos": Vector3(11.9, 1.87, 8.2), "r": 60.0, "stand": Vector3(11.9, 0.0, 9.8)},
		],
	},
	"torres": {
		"key": "torres", "name": "Galeria das Quimeras", "biome": "torres", "music": "torres",
		"W": 18, "H": 11, "cave": false, "sky": false, "space": false, "city": false,
		"entries": {
			"notredame": Vector3(5.2, 0.0, 6.0),
			"mapa": Vector3(7.6, 0.0, 6.6),
		},
		"exits": [
			{"id": "exit_notredame", "pos": Vector3(5.6, 0.0, 5.0), "to": "notredame", "entry": "torres", "label": "Descer para Notre-Dame"},
		],
		"spots": [
			{"id": "sinos", "pos": Vector3(9.0, 1.12, 4.0), "r": 60.0, "stand": Vector3(9.0, 0.0, 5.4)},
		],
	},
	"marte": {
		"key": "marte", "name": "Champ de Mars", "biome": "parque", "music": "marte",
		"W": 32, "H": 28, "cave": false, "sky": false, "space": false, "city": true,
		"entries": {
			"cais": Vector3(3.0, 0.0, 15.8),
			"bagatelle": Vector3(29.2, 0.0, 20.6),
			"montmartre": Vector3(26.4, 0.0, 7.2),
			"mapa": Vector3(12.1, 0.0, 16.4),
		},
		"exits": [
			{"id": "exit_bagatelle", "pos": Vector3(31.1, 0.0, 21.0), "to": "bagatelle", "entry": "marte", "label": "Bagatelle", "road": Vector4(1.0, 0.0, 32.0, 21.0)},
		],
		"spots": [
			{"id": "metro", "pos": Vector3(26.4, 0.5, 5.0), "r": 46.0, "stand": Vector3(26.4, 0.0, 6.9)},
			{"id": "barco", "pos": Vector3(-0.2, 0.19, 15.8), "r": 50.0, "stand": Vector3(2.4, 0.0, 15.8)},
		],
	},
	"montmartre": {
		"key": "montmartre", "name": "Montmartre", "biome": "paris", "music": "montmartre",
		"W": 26, "H": 24, "cave": false, "sky": false, "space": false, "city": true,
		"entries": {
			"marte": Vector3(21.0, 0.0, 19.2),
			"mapa": Vector3(12.0, 0.0, 16.6),
		},
		"exits": [
		],
		"spots": [
			{"id": "metro", "pos": Vector3(21.0, 0.5, 17.0), "r": 46.0, "stand": Vector3(21.0, 0.0, 18.9)},
		],
	},
	"bagatelle": {
		"key": "bagatelle", "name": "Bagatelle", "biome": "parque", "music": "bagatelle",
		"W": 30, "H": 26, "cave": false, "sky": false, "space": false, "city": true,
		"entries": {
			"marte": Vector3(3.0, 0.0, 12.0),
			"mapa": Vector3(11.4, 0.0, 12.6),
		},
		"exits": [
			{"id": "exit_marte", "pos": Vector3(0.9, 0.0, 12.0), "to": "marte", "entry": "bagatelle", "label": "Champ de Mars", "road": Vector4(-1.0, 0.0, 0.0, 12.0)},
		],
		"spots": [
			{"id": "aero", "pos": Vector3(15.0, 0.62, 16.4), "r": 60.0, "stand": Vector3(13.4, 0.0, 14.4)},
		],
	},
	# ---------- chapter 4 ----------
	"barra": {
		"key": "barra", "name": "Farol da Barra", "biome": "orla", "music": "barra",
		"W": 27, "H": 21, "cave": false, "sky": false, "space": false, "city": false,
		"entries": {
			"start": Vector3(13.2, 0.0, 12.0),
			"mercado": Vector3(2.8, 0.0, 11.8),
			"porto": Vector3(24.2, 0.0, 11.8),
			"mapa": Vector3(13.2, 0.0, 12.0),
		},
		"exits": [
			{"id": "exit_mercado", "pos": Vector3(0.9, 0.0, 11.8), "to": "mercado", "entry": "barra", "label": "Mercado Modelo", "road": Vector4(-1.0, 0.0, 0.0, 11.8)},
			{"id": "exit_porto", "pos": Vector3(26.1, 0.0, 11.8), "to": "porto", "entry": "barra", "label": "Porto da Barra", "road": Vector4(1.0, 0.0, 27.0, 11.8)},
		],
		"spots": [
			{"id": "farol", "pos": Vector3(15.5, 0.6, 7.3), "r": 58.0, "stand": Vector3(15.6, 0.0, 8.8)},
			{"id": "cocos", "pos": Vector3(8.1, 0.35, 9.7), "r": 46.0, "stand": Vector3(8.6, 0.0, 10.9)},
			{"id": "quiosque", "pos": Vector3(6.2, 0.8, 8.8), "r": 58.0, "stand": Vector3(6.6, 0.0, 10.6)},
			{"id": "mangueira", "pos": Vector3(20.6, 1.7, 7.4), "r": 64.0, "stand": Vector3(20.9, 0.0, 9.3)},
			{"id": "castelinho", "pos": Vector3(10.6, 0.2, 16.2), "r": 40.0, "stand": Vector3(10.7, 0.0, 15.3)},
			{"id": "pedras", "pos": Vector3(24.6, 0.15, 15.7), "r": 44.0, "stand": Vector3(23.5, 0.0, 14.0)},
		],
	},
	"mercado": {
		"key": "mercado", "name": "Mercado Modelo", "biome": "salvador", "music": "mercado",
		"W": 28, "H": 20, "cave": false, "sky": false, "space": false, "city": true,
		"entries": {
			"barra": Vector3(2.8, 0.0, 9.4),
			"pelourinho": Vector3(5.2, 0.0, 6.4),
			"mapa": Vector3(12.6, 0.0, 10.0),
		},
		"exits": [
			{"id": "exit_barra", "pos": Vector3(0.9, 0.0, 9.4), "to": "barra", "entry": "mercado", "label": "Farol da Barra", "road": Vector4(-1.0, 0.0, 0.0, 9.4)},
			{"id": "exit_pelourinho", "pos": Vector3(5.2, 0.0, 4.5), "to": "pelourinho", "entry": "mercado", "label": "Pelourinho"},
		],
		"spots": [
			{"id": "banca", "pos": Vector3(9.4, 0.55, 8.5), "r": 58.0, "stand": Vector3(9.2, 0.0, 9.9)},
			{"id": "fitas", "pos": Vector3(17.8, 0.5, 7.2), "r": 50.0, "stand": Vector3(17.6, 0.0, 8.1)},
			{"id": "modelo", "pos": Vector3(15.3, 0.7, 4.8), "r": 56.0, "stand": Vector3(15.3, 0.0, 5.8)},
			{"id": "saveiro", "pos": Vector3(20.8, 0.1, 14.8), "r": 60.0, "stand": Vector3(20.6, 0.0, 11.9)},
			{"id": "canoinha", "pos": Vector3(14.0, -0.5, 14.6), "r": 46.0, "stand": Vector3(14.0, 0.0, 12.1)},
		],
	},
	"pelourinho": {
		"key": "pelourinho", "name": "Pelourinho", "biome": "salvador", "music": "pelourinho",
		"W": 24, "H": 24, "cave": false, "sky": false, "space": false, "city": true,
		"entries": {
			"mercado": Vector3(21.2, 0.0, 3.8),
			"dunas": Vector3(7.4, 0.0, 19.0),
			"mapa": Vector3(11.0, 0.0, 9.6),
			"festa": Vector3(10.2, 0.0, 13.8),
		},
		"exits": [
			{"id": "exit_mercado", "pos": Vector3(23.1, 0.0, 3.8), "to": "mercado", "entry": "pelourinho", "label": "Mercado Modelo", "road": Vector4(1.0, 0.0, 24.0, 3.8)},
		],
		"spots": [
			{"id": "igreja", "pos": Vector3(11.0, 0.8, 2.6), "r": 60.0, "stand": Vector3(11.0, 0.0, 3.7)},
			{"id": "berims", "pos": Vector3(12.0, 0.6, 6.2), "r": 44.0, "stand": Vector3(11.9, 0.0, 7.1)},
			{"id": "quadros", "pos": Vector3(3.0, 0.5, 12.0), "r": 48.0, "stand": Vector3(4.1, 0.0, 12.0)},
			{"id": "tambores", "pos": Vector3(8.6, 0.4, 15.7), "r": 54.0, "stand": Vector3(9.0, 0.0, 14.4)},
			{"id": "cruzeiro", "pos": Vector3(17.6, 1.2, 5.6), "r": 52.0, "stand": Vector3(17.4, 0.0, 7.0)},
			{"id": "kombi", "pos": Vector3(5.8, 0.6, 20.8), "r": 62.0, "stand": Vector3(7.2, 0.0, 19.8)},
		],
	},
	"porto": {
		"key": "porto", "name": "Porto da Barra", "biome": "orla", "music": "porto",
		"W": 28, "H": 25, "cave": false, "sky": false, "space": false, "city": false,
		"entries": {
			"barra": Vector3(2.9, 0.0, 4.3),
			"mapa": Vector3(13.8, 0.0, 7.6),
			"largada": Vector3(15.4, 0.0, 13.6),
			"podio": Vector3(10.6, 0.0, 9.8),
		},
		"exits": [
			{"id": "exit_barra", "pos": Vector3(0.9, 0.0, 4.3), "to": "barra", "entry": "porto", "label": "Farol da Barra", "road": Vector4(-1.0, 0.0, 0.0, 4.3)},
		],
		"spots": [
			{"id": "largada", "pos": Vector3(15.4, 0.1, 15.2), "r": 58.0, "stand": Vector3(15.4, 0.0, 14.2)},
			{"id": "podio", "pos": Vector3(9.0, 0.45, 8.6), "r": 48.0, "stand": Vector3(10.3, 0.0, 8.9)},
			{"id": "garrafa", "pos": Vector3(1.6, 0.15, 13.0), "r": 40.0, "stand": Vector3(2.3, 0.0, 12.5)},
			{"id": "fortim", "pos": Vector3(23.6, 0.8, 10.8), "r": 56.0, "stand": Vector3(23.4, 0.0, 11.7)},
			{"id": "salva", "pos": Vector3(19.4, 1.0, 11.8), "r": 46.0, "stand": Vector3(19.2, 0.0, 12.9)},
			{"id": "arquib", "pos": Vector3(4.6, 0.6, 8.6), "r": 56.0, "stand": Vector3(4.8, 0.0, 10.0)},
		],
	},
	"raia": {
		"key": "raia", "name": "A prova", "biome": "orla", "music": "prova",
		"W": 76, "H": 18, "cave": false, "sky": false, "space": false, "city": false,
		"entries": {
			"start": Vector3(7.4, 0.0, 7.9),
			"mapa": Vector3(7.4, 0.0, 7.9),
		},
		"exits": [],
		"spots": [],
	},
	"dunas": {
		"key": "dunas", "name": "Dunas de Itapuã", "biome": "duna", "music": "dunas",
		"W": 24, "H": 22, "cave": false, "sky": false, "space": false, "city": true,
		"entries": {
			"start": Vector3(9.8, 0.0, 10.6),
			"pelourinho": Vector3(3.0, 0.0, 11.0),
			"aeroporto": Vector3(12.0, 0.0, 12.6),
			"mapa": Vector3(11.4, 0.0, 11.4),
		},
		"exits": [
			{"id": "exit_volta", "pos": Vector3(0.9, 0.0, 11.0), "to": "pelourinho", "entry": "dunas", "label": "Pelourinho", "road": Vector4(-1.0, 0.0, 0.0, 11.0)},
			{"id": "exit_norte", "pos": Vector3(12.0, 0.0, 0.9), "to": "aeroporto", "entry": "dunas", "label": "Estrada da lagoa", "road": Vector4(0.0, -1.0, 0.0, 12.0)},
			{"id": "exit_leste", "pos": Vector3(23.1, 0.0, 11.0), "to": "aeroporto", "entry": "dunas", "label": "Estrada das dunas", "road": Vector4(1.0, 0.0, 24.0, 11.0)},
			{"id": "exit_sul", "pos": Vector3(12.0, 0.0, 21.1), "to": "aeroporto", "entry": "dunas", "label": "Estrada dos coqueiros", "road": Vector4(0.0, 1.0, 22.0, 12.0)},
		],
		"spots": [
			{"id": "lagoa", "pos": Vector3(7.6, 0.1, 6.8), "r": 56.0, "stand": Vector3(9.3, 0.0, 8.6)},
			{"id": "placa", "pos": Vector3(13.9, 0.95, 9.2), "r": 46.0, "stand": Vector3(13.1, 0.0, 9.9)},
			{"id": "kombi", "pos": Vector3(9.6, 0.6, 12.9), "r": 56.0, "stand": Vector3(10.4, 0.0, 11.8)},
		],
	},
	"aeroporto": {
		"key": "aeroporto", "name": "Aeroporto", "biome": "aero", "music": "aeroporto",
		"W": 28, "H": 20, "cave": false, "sky": false, "space": false, "city": true,
		"entries": {
			"dunas": Vector3(3.0, 0.0, 9.1),
			"mapa": Vector3(13.4, 0.0, 9.6),
			"start": Vector3(3.0, 0.0, 9.1),
		},
		"exits": [
			{"id": "exit_dunas", "pos": Vector3(0.9, 0.0, 9.1), "to": "dunas", "entry": "aeroporto", "label": "Dunas de Itapuã", "road": Vector4(-1.0, 0.0, 0.0, 9.1)},
		],
		"spots": [
			{"id": "bambu", "pos": Vector3(4.2, 1.3, 7.0), "r": 56.0, "stand": Vector3(4.6, 0.0, 8.8)},
			{"id": "terminal", "pos": Vector3(16.1, 0.7, 4.7), "r": 58.0, "stand": Vector3(16.1, 0.0, 6.5)},
			{"id": "malas", "pos": Vector3(20.2, 0.4, 8.5), "r": 46.0, "stand": Vector3(19.8, 0.0, 9.5)},
			{"id": "aviao", "pos": Vector3(25.6, 0.9, 9.0), "r": 84.0, "stand": Vector3(23.4, 0.0, 9.1)},
		],
	},
	# ---------- chapter 5 ----------
	"casa": {
		"key": "casa", "name": "Casa da Marina", "biome": "casa5", "music": "casa",
		"W": 15, "H": 12, "cave": false, "sky": false, "space": false, "city": false,
		"entries": {
			"start": Vector3(8.2, 0.0, 4.6),
			"rua": Vector3(2.9, 0.0, 9.7),
			"quarto": Vector3(6.65, 0.0, 2.9),
			"mapa": Vector3(8.2, 0.0, 4.6),
			"tapete": Vector3(7.7, 0.0, 7.2),
		},
		"exits": [
			{"id": "exit_rua", "pos": Vector3(1.6, 0.0, 9.7), "to": "rua", "entry": "casa", "label": "Rua das Flores Miúdas"},
			{"id": "exit_quarto", "pos": Vector3(6.65, 0.0, 1.7), "to": "quarto", "entry": "casa", "label": "Quarto das meninas"},
		],
		"spots": [
			{"id": "piano", "pos": Vector3(4.4, 0.95, 3.4), "r": 52.0, "stand": Vector3(4.6, 0.0, 4.8)},
			{"id": "estante", "pos": Vector3(8.75, 1.2, 1.4), "r": 44.0, "stand": Vector3(8.75, 0.0, 2.2)},
			{"id": "chaleira", "pos": Vector3(12.3, 1.0, 1.3), "r": 36.0, "stand": Vector3(12.0, 0.0, 2.4)},
			{"id": "geladeira", "pos": Vector3(13.5, 1.2, 1.5), "r": 34.0, "stand": Vector3(13.2, 0.0, 2.4)},
			{"id": "cafe", "pos": Vector3(11.3, 0.7, 5.0), "r": 42.0, "stand": Vector3(9.7, 0.0, 5.7)},
			{"id": "telefone", "pos": Vector3(1.5, 0.7, 8.0), "r": 34.0, "stand": Vector3(2.3, 0.0, 8.1)},
			{"id": "sofa", "pos": Vector3(1.7, 0.5, 6.3), "r": 40.0, "stand": Vector3(2.7, 0.0, 6.3)},
		],
	},
	"quarto": {
		"key": "quarto", "name": "Quarto das meninas", "biome": "quarto5", "music": "quarto",
		"W": 14, "H": 11, "cave": false, "sky": false, "space": false, "city": false,
		"entries": {
			"casa": Vector3(2.9, 0.0, 8.8),
			"mapa": Vector3(6.7, 0.0, 7.9),
			"start": Vector3(6.7, 0.0, 7.9),
		},
		"exits": [
			{"id": "exit_casa", "pos": Vector3(1.6, 0.0, 8.8), "to": "casa", "entry": "quarto", "label": "Casa da Marina"},
		],
		"spots": [
			{"id": "berco", "pos": Vector3(2.75, 0.9, 2.0), "r": 48.0, "stand": Vector3(2.9, 0.0, 3.1)},
			{"id": "casinha", "pos": Vector3(5.05, 0.6, 1.6), "r": 34.0, "stand": Vector3(5.1, 0.0, 2.5)},
			{"id": "roupeiro", "pos": Vector3(7.35, 1.1, 1.5), "r": 42.0, "stand": Vector3(7.4, 0.0, 2.4)},
			{"id": "cama", "pos": Vector3(10.7, 0.6, 2.5), "r": 46.0, "stand": Vector3(9.5, 0.0, 3.2)},
			{"id": "livros", "pos": Vector3(1.4, 0.8, 4.75), "r": 42.0, "stand": Vector3(2.3, 0.0, 4.75)},
			{"id": "mesinha", "pos": Vector3(1.5, 0.8, 6.9), "r": 34.0, "stand": Vector3(2.8, 0.0, 7.4)},
			{"id": "caixa", "pos": Vector3(10.7, 0.5, 5.6), "r": 44.0, "stand": Vector3(10.6, 0.0, 6.7)},
			{"id": "cesto", "pos": Vector3(4.1, 0.4, 8.3), "r": 38.0, "stand": Vector3(5.0, 0.0, 8.0)},
			{"id": "castelo5", "pos": Vector3(6.7, 0.7, 5.7), "r": 44.0, "stand": Vector3(6.7, 0.0, 7.1)},
		],
	},
	"rua": {
		"key": "rua", "name": "Rua das Flores Miúdas", "biome": "rua5", "music": "rua",
		"W": 28, "H": 20, "cave": false, "sky": false, "space": false, "city": true,
		"entries": {
			"casa": Vector3(4.4, 0.0, 14.1),
			"farmacia": Vector3(13.55, 0.0, 4.2),
			"praca": Vector3(25.4, 0.0, 4.8),
			"mapa": Vector3(9.6, 0.0, 13.9),
			"start": Vector3(4.4, 0.0, 14.1),
		},
		"exits": [
			{"id": "exit_casa", "pos": Vector3(2.95, 0.0, 14.1), "to": "casa", "entry": "rua", "label": "Casa da Marina"},
			{"id": "exit_farmacia", "pos": Vector3(13.55, 0.0, 2.95), "to": "farmacia", "entry": "rua", "label": "Farmácia do Seu Basílio"},
			{"id": "exit_praca", "pos": Vector3(27.1, 0.0, 4.8), "to": "praca", "entry": "rua", "label": "Praça do Ipê", "road": Vector4(1.0, 0.0, 28.0, 4.8)},
		],
		"spots": [
			{"id": "semaforo", "pos": Vector3(11.6, 1.0, 11.85), "r": 44.0, "stand": Vector3(11.4, 0.0, 12.7)},
			{"id": "semaforo2", "pos": Vector3(15.0, 1.0, 6.65), "r": 44.0, "stand": Vector3(14.9, 0.0, 5.8)},
			{"id": "vit_pao", "pos": Vector3(4.6, 0.8, 2.6), "r": 38.0, "stand": Vector3(4.8, 0.0, 3.7)},
			{"id": "vit_livros", "pos": Vector3(8.2, 0.8, 2.6), "r": 34.0, "stand": Vector3(8.0, 0.0, 4.2)},
			{"id": "vit_discos", "pos": Vector3(16.2, 0.8, 2.6), "r": 38.0, "stand": Vector3(16.0, 0.0, 4.2)},
			{"id": "vit_brinquedos", "pos": Vector3(19.0, 0.8, 2.6), "r": 38.0, "stand": Vector3(19.0, 0.0, 3.8)},
			{"id": "orelhao", "pos": Vector3(8.6, 1.2, 12.3), "r": 36.0, "stand": Vector3(8.8, 0.0, 13.1)},
			{"id": "correio", "pos": Vector3(10.2, 0.6, 12.2), "r": 30.0, "stand": Vector3(10.2, 0.0, 13.0)},
			{"id": "jornais", "pos": Vector3(23.4, 0.9, 13.7), "r": 48.0, "stand": Vector3(23.4, 0.0, 15.1)},
			{"id": "ponto", "pos": Vector3(18.0, 0.9, 12.5), "r": 44.0, "stand": Vector3(17.8, 0.0, 13.5)},
		],
	},
	"farmacia": {
		"key": "farmacia", "name": "Farmácia do Seu Basílio", "biome": "botica5", "music": "farmacia",
		"W": 12, "H": 10, "cave": false, "sky": false, "space": false, "city": false,
		"entries": {
			"rua": Vector3(2.9, 0.0, 7.2),
			"mapa": Vector3(5.4, 0.0, 6.6),
			"start": Vector3(5.4, 0.0, 6.6),
		},
		"exits": [
			{"id": "exit_rua", "pos": Vector3(1.6, 0.0, 7.2), "to": "rua", "entry": "farmacia", "label": "Rua das Flores Miúdas"},
		],
		"spots": [
			{"id": "gavetas", "pos": Vector3(3.3, 1.5, 1.4), "r": 56.0, "stand": Vector3(3.3, 0.0, 4.6)},
			{"id": "potes", "pos": Vector3(6.95, 1.6, 1.4), "r": 48.0, "stand": Vector3(7.0, 0.0, 4.6)},
			{"id": "balancona", "pos": Vector3(9.9, 1.1, 1.85), "r": 44.0, "stand": Vector3(9.7, 0.0, 3.0)},
		],
	},
	"praca": {
		"key": "praca", "name": "Praça do Ipê", "biome": "praca5", "music": "praca",
		"W": 26, "H": 24, "cave": false, "sky": false, "space": false, "city": true,
		"entries": {
			"rua": Vector3(2.8, 0.0, 4.6),
			"escola": Vector3(12.9, 0.0, 4.0),
			"mapa": Vector3(13.0, 0.0, 10.6),
			"start": Vector3(2.8, 0.0, 4.6),
		},
		"exits": [
			{"id": "exit_rua", "pos": Vector3(0.9, 0.0, 4.6), "to": "rua", "entry": "praca", "label": "Rua das Flores Miúdas", "road": Vector4(-1.0, 0.0, 0.0, 4.6)},
			{"id": "exit_escola", "pos": Vector3(12.9, 0.0, 2.6), "to": "escola", "entry": "praca", "label": "Escola"},
		],
		"spots": [
			{"id": "fonte5", "pos": Vector3(13.0, 0.7, 13.2), "r": 50.0, "stand": Vector3(13.0, 0.0, 14.7)},
			{"id": "balanco", "pos": Vector3(20.8, 0.8, 16.2), "r": 52.0, "stand": Vector3(20.5, 0.0, 17.4)},
			{"id": "escorrega", "pos": Vector3(18.2, 0.8, 18.3), "r": 48.0, "stand": Vector3(17.9, 0.0, 19.3)},
			{"id": "gira", "pos": Vector3(21.8, 0.4, 19.6), "r": 44.0, "stand": Vector3(20.5, 0.0, 20.2)},
			{"id": "bandeira", "pos": Vector3(8.2, 1.6, 2.1), "r": 34.0, "stand": Vector3(8.6, 0.0, 3.4)},
		],
	},
	"escola": {
		"key": "escola", "name": "Escola", "biome": "escola5", "music": "surpresa",
		"W": 17, "H": 14, "cave": false, "sky": false, "space": false, "city": false,
		"entries": {
			"praca": Vector3(2.9, 0.0, 11.2),
			"mapa": Vector3(8.6, 0.0, 10.4),
			"start": Vector3(2.9, 0.0, 11.2),
			"bolo": Vector3(8.6, 0.0, 8.0),
		},
		"exits": [
			{"id": "exit_praca", "pos": Vector3(1.6, 0.0, 11.2), "to": "praca", "entry": "escola", "label": "Praça do Ipê"},
		],
		"spots": [
			{"id": "escaninhos", "pos": Vector3(1.35, 0.8, 6.6), "r": 52.0, "stand": Vector3(2.4, 0.0, 6.6)},
			{"id": "lousa", "pos": Vector3(3.1, 1.6, 1.2), "r": 52.0, "stand": Vector3(3.2, 0.0, 2.5)},
			{"id": "bolo5", "pos": Vector3(8.6, 0.9, 6.5), "r": 50.0, "stand": Vector3(8.6, 0.0, 7.8)},
			{"id": "presentes", "pos": Vector3(13.7, 0.5, 3.2), "r": 46.0, "stand": Vector3(13.2, 0.0, 4.4)},
			{"id": "doces", "pos": Vector3(4.6, 0.55, 8.6), "r": 38.0, "stand": Vector3(5.5, 0.0, 9.1)},
		],
	},
}
