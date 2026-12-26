extends Node
## Photographs the game: every place, page, talk and challenge. See tools/capture_screenshots.sh.
## … res://tools/capture_screenshots.tscn -- [only=lugares,fim] [out=/tmp/fotos] [size=1080x2400] [points=393] [lang=en] [tier=2] [finish=1]
## keys=remote|joystick|keyboard: as whoever plays with arrows sees it (the ring, the little star); size: the window; points: how many points its short side has (360 = a narrow phone); tier: 0 ULTRA … 5 BATTERY

const DEFAULT_DIR: String = "res://screenshots"
const LONG: String = "Na Vila Ventania, onde o vento sopra até dentro dos bolsos, a Marina está passando as férias com o Vovô João, pai da mamãe. E na mala, é claro, veio a sua melhor amiga: uma gatinha branca chamada Safira."

## what to photograph: name -> what to open, in which chapter, place and moment
var _shots: Array[Dictionary] = [
	{"name": "abertura", "do": "title"},
	{"name": "conversa", "say": ["vovo", "Ah, e dá uma olhada na *caixinha de música* da sua mãe, ali na janela. A Safira dormia sempre do ladinho dela."]},
	{"name": "escolhas", "ask": ["broa", "Me ajuda, meu bem? Receita é que nem música: se troca a ordem, desanda. Olhe, escute e faça igual!", ["Vamos cozinhar!", "Agora não"]]},
	{"name": "narrador", "say": ["narr", "Toque no chão para a Marina andar. Toque nas pessoas e nas coisas para interagir."]},
	{"name": "dica", "do": "hint"},
	{"name": "pagina", "do": "page"},
	{"name": "fim-1", "do": "end", "ch": 1, "flags": "final"},
	{"name": "fim-2", "do": "end", "ch": 2},
	{"name": "fim-3", "do": "end", "ch": 3},
	{"name": "fim-4", "do": "end", "ch": 4},
	{"name": "pausa", "do": "menu", "items": "lanternaacesa,concha,machadinha,laranja,bolinho"},
	{"name": "mochila", "items": "lanternaacesa,concha,machadinha,laranja,bolinho,pena,toras"},
	{"name": "presente", "do": "got:lanternaacesa"},
	{"name": "mapa-1", "do": "map", "ch": 1},
	{"name": "mapa-2", "do": "map", "ch": 2, "place": "feira"},
	{"name": "mapa-3", "do": "map", "ch": 3, "place": "marte"},
	{"name": "mapa-4", "do": "map", "ch": 4, "place": "pelourinho"},
	{"name": "conversa-4", "ch": 4, "place": "barra", "say": ["nono", "Então é caso de cartela! Seis sabores da Bahia, seis carimbos. Quem completa, nada feito golfinho."]},
	{"name": "mochila-4", "ch": 4, "place": "mercado", "items": "cartela,pic_coco,pic_manga,pic_caja,pic_umbu,pic_mangaba,pic_cacau,fita"},
	{"name": "estrela-pessoa", "at": Vector3(7.7, 0.0, 6.6), "group": "teclas"},
	{"name": "estrela-coisa", "at": Vector3(14.6, 0.0, 12.0), "group": "teclas"},
	{"name": "estrela-sonho", "ch": 2, "place": "cratera", "at": Vector3(10.3, 0.0, 10.0), "group": "teclas"},
	{"name": "mochila-aberta", "do": "bag", "items": "lanternaacesa,concha,machadinha,laranja", "group": "teclas"},
]

var _o: Dictionary = {}
var _dir: String = ""


func _ready() -> void:
	call_deferred("_run")


func _frames(n: int) -> void:
	for _i in n:
		await get_tree().process_frame


func _save(shot: String) -> void:
	await RenderingServer.frame_post_draw
	var full: String = _dir.path_join(shot + ".png")
	var err: Error = get_viewport().get_texture().get_image().save_png(full)
	print("FOTO %s%s" % [full, "" if err == OK else " ERRO %d" % err])


func _run() -> void:
	for a in OS.get_cmdline_user_args():
		_o[a.get_slice("=", 0)] = a.substr(a.find("=") + 1)
	for n: Node in [GameState, I18n, PaceManager, SynthAudio]:
		n.set("persistence_enabled", false)          # nothing of this is saved
	PaceManager.enabled_adaptive = false
	I18n.set_lang(str(_o.get("lang", "pt")))
	if _o.has("tier"):
		PaceManager.set_look(int(_o["tier"]), int(_o.get("finish", 0)))
	if _o.has("size"):
		get_window().size = Vector2i(int(str(_o["size"]).get_slice("x", 0)), int(str(_o["size"]).get_slice("x", 1)))
	Pilot.by_keys = _o.has("keys")
	if Pilot.NAMES.has(str(_o.get("keys", ""))):
		Pilot.device = str(_o["keys"])
	if _o.has("points"):
		PaceManager.forced_dots = float(mini(get_window().size.x, get_window().size.y)) / float(_o["points"])
	PaceManager.refresh_layout()
	_dir = ProjectSettings.globalize_path(str(_o.get("out", DEFAULT_DIR)))
	DirAccess.make_dir_recursive_absolute(_dir)
	for k: String in Ch1Places.ALL_KEYS:
		_shots.append({"name": "lugar-" + k, "group": "lugares", "place": k, "ch": Ch1Places.chapter_of(k)})
	_shots.append({"name": "vila-festa", "group": "lugares", "place": "vila", "flags": "final"})
	_shots.append({"name": "pelourinho-festa", "group": "lugares", "place": "pelourinho", "ch": 4, "flags": "festa"})
	for k in 8:                              # the painted pages of chapter 4
		_shots.append({"name": "pagina-4-%d" % k, "group": "paginas", "do": "card:%d" % k, "ch": 4, "place": "barra"})
	for g: String in MinigameOverlay.GAMES:
		_shots.append({"name": "desafio-" + g, "group": "desafios", "do": "game:" + g})
	var only: PackedStringArray = str(_o.get("only", "")).split(",", false)
	for s in _shots:
		if only.is_empty() or only.has(str(s["name"])) or only.has(str(s.get("group", "telas"))):
			await _take(s)
	get_tree().quit()


func _take(s: Dictionary) -> void:
	var ch: int = int(s.get("ch", 1))
	GameState.reset_chapter(ch)
	for f in ["intro_seen", "intro2", "intro3", "intro4", "viu_barra", "viu_mercado", "viu_pelourinho", "viu_porto", "viu_dunas", "viu_aeroporto"]:
		GameState.flags[f] = true
	for f in str(s.get("flags", "")).split(",", false):
		GameState.flags[f] = true
	for i in str(s.get("items", "")).split(",", false):
		GameState.give_item(i, 1)
	for k: String in Ch1Places.ALL_KEYS:
		GameState.seen_places[k] = true
	for k in ["poco", "moinho", "sapos", "castelo"]:
		GameState.eggs[k] = true
	if s.has("place"):
		GameState.place = str(s["place"])
	GameState.entry_key = "mapa"
	var e: Dictionary = Ch1Places.get_place(GameState.place)["entries"]
	GameState.player_pos = s.get("at", e.get("mapa", e.values()[0]))
	var what: String = str(s.get("do", ""))
	if what == "title":
		var t: Node = (load("res://scenes/title_screen.tscn") as PackedScene).instantiate()
		add_child(t)
		await _frames(30)
		await _save(str(s["name"]))
		t.queue_free()
		await _frames(2)
		return
	var w: WorldScene = (load("res://scenes/world_scene.tscn") as PackedScene).instantiate() as WorldScene
	add_child(w)
	await _frames(4)
	if s.has("say"):
		w.hud.say(s["say"][0], s["say"][1])
	elif s.has("ask"):
		var opts: Array[String] = []
		opts.assign(s["ask"][2])
		w.hud.ask(s["ask"][0], s["ask"][1], opts)
	elif what == "hint":
		w.hud.show_toast(GameState.get_hint())
	elif what == "page":
		w.hud.show_story_page("Vila Ventania", LONG, "Continuar", "hill")
	elif what == "end":
		match ch:
			1: w.hud.show_end_card(48, 7, GameState.TOTAL_EGGS)
			2: w.hud.show_end_card(35, 4, GameState.TOTAL_EGGS, "Fim do Capítulo 2", "A nave-caixinha voou de volta para casa e um grão de areia rosa ficou brilhando na tampa.", "Passear pelo sonho")
			4: w.hud.show_end_card(41, 6, GameState.TOTAL_EGGS, "Fim do Capítulo 4", "Marina provou seis sabores, dividiu o primeiro lugar, tocou com o Olodum e descobriu que se perder também é um jeito de chegar.", "Passear por Salvador")
			3: w.hud.show_end_card(52, 10, GameState.TOTAL_EGGS, "Fim do Capítulo 3", "Marina devolveu a pedra azul à Vovó Maria e voou nos céus de Paris de 1906 no 14-bis!", "Passear por Paris")
	elif what.begins_with("card:"):
		var first: Array[Dictionary] = [{"art": int(what.trim_prefix("card:")), "title": "Salvador, Bahia", "text": "A cidade apareceu inteira de uma vez: o mar de um lado, o farol na ponta e casinhas de todas as cores subindo a ladeira."}]
		w.hud.show_story_cards(first)
	elif what == "menu":
		w.hud.open_menu()
	elif what == "bag":
		w.hud.open_bag()
	elif what == "map":
		w.region_map.open_preview(GameState.place)
	elif what.begins_with("got:"):
		w.hud.show_got(what.trim_prefix("got:"), 1)
		w.marina.mode = "lift"
		w.marina.show_lift_item("", what.trim_prefix("got:"))
	elif what.begins_with("game:"):
		if what == "game:luminhos":
			w.minigames.play_luminhos()
		else:
			w.minigames._start_memory(what.trim_prefix("game:"))
	if w.hud._dlg_active:
		w.hud._finish_typing()
	await _frames(int(_o.get("wait", 34)))
	await _save(str(s["name"]))
	w.queue_free()
	await _frames(2)
