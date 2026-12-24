extends Node
## Photographs the game for the stores: … res://tools/loja/vitrine.tscn -- size=1080x1920 langs=pt,en,fr,ja out=/tmp/loja [only=cap1,mapa] [tier=0] [points=393] [keys=remote]
## One picture for each scene and language, called <scene>_<language>.png. tools/loja/moldura.py puts the captions on them.

const SCENES: Array[Dictionary] = [
	{"name": "livro", "do": "book:0"},
	{"name": "pagina", "do": "book:3"},
	{"name": "cap1", "ch": 1, "place": "vila", "at": Vector3(8.6, 0.0, 7.6), "zoom": 0.8, "talk": "vovo", "say": ["vovo", "Hmm. Ontem à noite o vento soprou diferente... assobiava feito criança chamando pra brincar."]},
	# "look": where the camera looks; "wide" and "zoom_wide": the same on a screen that lies down
	{"name": "praia", "ch": 1, "place": "praia", "at": Vector3(19.6, 0.0, 7.8), "look": Vector3(21.6, 0.0, 7.0), "zoom": 0.56},
	{"name": "cap2", "ch": 2, "place": "piramide", "flags": "festa", "at": Vector3(12.6, 0.0, 12.4), "look": Vector3(13.8, 0.0, 10.4), "mode": "dance", "zoom": 0.56},
	{"name": "feira", "ch": 2, "place": "feira", "flags": "groove", "at": Vector3(12.4, 0.0, 9.6), "mode": "dance", "zoom": 0.6},
	{"name": "cap3", "ch": 3, "place": "marte", "at": Vector3(12.0, 0.0, 14.6), "look": Vector3(13.4, 0.0, 12.0), "zoom": 0.46},
	{"name": "voo", "ch": 3, "place": "bagatelle", "flags": "envernizado", "at": Vector3(11.2, 0.0, 14.8), "face": Vector3(15.0, 0.0, 16.4), "look": Vector3(13.6, 0.0, 15.0), "zoom": 0.62},
	{"name": "cap4", "ch": 4, "place": "pelourinho", "at": Vector3(11.0, 0.0, 9.6), "zoom": 0.5},
	{"name": "farol", "ch": 4, "place": "barra", "at": Vector3(14.6, 0.0, 9.8), "wide": Vector3(13.0, 0.0, 8.2), "zoom": 0.6, "zoom_wide": 0.50},
	{"name": "prova", "ch": 4, "place": "raia", "flags": "dia_prova,maio,nara1", "do": "race"},
	{"name": "cap5", "ch": 5, "place": "praca", "flags": "berco5,movel5,lista5,jam5", "at": Vector3(9.4, 0.0, 11.6), "look": Vector3(10.0, 0.0, 10.4), "wide": Vector3(9.6, 0.0, 8.4), "zoom": 0.74, "zoom_wide": 0.80},
	{"name": "castelo", "ch": 5, "place": "quarto", "flags": "berco5,movel5,lista5,cha5,torre5", "at": Vector3(7.6, 0.0, 7.6), "mode": "lift", "zoom": 0.8},
	{"name": "rua", "ch": 5, "place": "rua", "flags": "berco5,movel5,lista5", "at": Vector3(10.6, 0.0, 5.0), "zoom": 0.6},
	{"name": "desafio", "ch": 5, "place": "praca", "flags": "berco5,movel5,lista5,lola5", "do": "game:jam"},
	{"name": "ervas", "ch": 5, "place": "farmacia", "flags": "berco5,movel5,lista5,jam5,volta5", "do": "game:ervas"},
	{"name": "mapa", "ch": 3, "place": "marte", "do": "map"},
]

var _o: Dictionary = {}
var _dir: String = ""


func _ready() -> void:
	call_deferred("_run")


func _frames(n: int) -> void:
	for _i in n:
		await get_tree().process_frame


func _run() -> void:
	for a in OS.get_cmdline_user_args():
		_o[a.get_slice("=", 0)] = a.substr(a.find("=") + 1)
	for n: Node in [GameState, I18n, PaceManager, SynthAudio]:
		n.set("persistence_enabled", false)
	PaceManager.enabled_adaptive = false
	SynthAudio.set_enabled(true)
	if _o.has("size"):
		get_window().size = Vector2i(int(str(_o["size"]).get_slice("x", 0)), int(str(_o["size"]).get_slice("x", 1)))
	if _o.has("keys"):
		Pilot.by_keys = true
		Pilot.device = str(_o["keys"])
	PaceManager.forced_dots = float(mini(get_window().size.x, get_window().size.y)) / float(_o.get("points", 393))
	PaceManager.refresh_layout()
	_dir = str(_o.get("out", "/tmp/loja"))
	DirAccess.make_dir_recursive_absolute(_dir)
	var only: PackedStringArray = str(_o.get("only", "")).split(",", false)
	for s: Dictionary in SCENES:
		if only.is_empty() or only.has(str(s["name"])):
			for lang: String in str(_o.get("langs", "pt")).split(","):
				I18n.set_lang(lang)
				await _take(s, lang)
	get_tree().quit()


## the world settles in a hurry, and only then is it painted with every care
func _shoot(s: Dictionary, lang: String) -> void:
	PaceManager.set_tier(int(_o.get("tier", 0)))
	await _frames(5)
	await RenderingServer.frame_post_draw
	var path: String = _dir.path_join("%s_%s.png" % [s["name"], lang])
	get_viewport().get_texture().get_image().save_png(path)
	print("FOTO ", path)
	PaceManager.set_tier(5)


func _take(s: Dictionary, lang: String) -> void:
	PaceManager.set_tier(5)
	var ch: int = int(s.get("ch", 1))
	GameState.reset_chapter(ch)
	var what: String = str(s.get("do", ""))
	if what.begins_with("book:"):
		TitleScreen.open_at = int(what.trim_prefix("book:"))
		var t: Node = (load("res://scenes/title_screen.tscn") as PackedScene).instantiate()
		add_child(t)
		await _frames(20)
		await _shoot(s, lang)
		t.queue_free()
		await _frames(2)
		return
	for f: String in ["intro_seen", "intro2", "intro3", "intro4", "intro5"] + Ch1Places.ALL_KEYS.map(func(k: String) -> String: return "viu_" + k):
		GameState.flags[f] = true
	for f in str(s.get("flags", "")).split(",", false):
		GameState.flags[f] = true
	for i in str(s.get("items", "")).split(",", false):
		GameState.give_item(i, 1)
	for k: String in Ch1Places.ALL_KEYS:
		GameState.seen_places[k] = true
	GameState.place = str(s["place"])
	GameState.entry_key = "mapa"
	var e: Dictionary = Ch1Places.get_place(GameState.place)["entries"]
	GameState.player_pos = s.get("at", e.get("mapa", e.values()[0]))
	var w: WorldScene = (load("res://scenes/world_scene.tscn") as PackedScene).instantiate() as WorldScene
	add_child(w)
	await _frames(3)
	w.hud._toast_timer = 0.0
	if s.has("talk"):
		var who: VinylCharacter = w.npcs.get(s["talk"], null)
		if is_instance_valid(who):
			w.marina.target_yaw = atan2(who.position.x - w.marina.position.x, who.position.z - w.marina.position.z)
	if s.has("say"):
		w.hud.say(s["say"][0], s["say"][1])
		w.hud._finish_typing()
	if s.has("mode"):
		w.marina.mode = str(s["mode"])
	if what == "map":
		w.region_map.open_preview(GameState.place)
	elif what.begins_with("game:"):
		w.minigames._start_memory(what.trim_prefix("game:"))
	elif what == "race":
		while not w.race._swim:
			await _frames(1)
		w.race._x = 36.6
		w.race._mates["iara"]["x"] = 37.4
		w.race._mates["kaue"]["x"] = 39.1
		w.race._eye.position.x = 38.5
		w.camera_rig._c = DioramaCamera.flat(w.race._eye.position + Vector3(0, 0.6, 0))
		for k in 24:
			await _frames(1)
			if w.race._swim and absf(w.race._off_beat()) < 0.1:
				w.race._stroke()
	if s.has("face"):
		w.marina.target_yaw = atan2(s["face"].x - w.marina.position.x, s["face"].z - w.marina.position.z)
	var lying: bool = get_window().size.x > get_window().size.y
	var near: float = float(s.get("zoom_wide", s.get("zoom", 1.0))) if lying else float(s.get("zoom", 1.0))
	w.camera_rig.zoom_user = near
	w.camera_rig._s = w.camera_rig.base_scale() * near
	var look: Variant = s.get("wide", s.get("look", null)) if lying else s.get("look", null)
	if look != null and what == "":                    # the camera is where the photographer wants it
		w.camera_rig.set_process(false)
		w.camera_rig._c = DioramaCamera.flat((look as Vector3) + Vector3(0.0, 0.6, 0.0))
		w.camera_rig._limit()
		w.camera_rig._apply()
	await _frames(int(_o.get("wait", 40)) if what != "race" else 2)
	await _shoot(s, lang)
	w.queue_free()
	await _frames(2)
