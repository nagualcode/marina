extends Node
## Plays a chapter by itself, touching what a player would touch, and says what it saw:
## godot --headless --path . res://tools/art_viewer/bot.tscn -- ch=1 fast=10 most=900
## It follows the stars over people's heads, then whatever it has touched the least, and changes place when nothing new happens.

var w: WorldScene
var ch: int = 1
var touched: Dictionary = {}
var stay: int = 0
var quiet: float = 0.0
var said: int = 0
var told: Dictionary = {}
var flags_before: String = ""
var clock: float = 0.0
var most: float = 900.0
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var log_all: bool = false
var shots: String = ""
var last_what: String = ""
var patience: int = 2                      ## how many times it tries the same thing: grows while nothing new happens
var visits: int = 0
var stuck: float = 0.0


func _ready() -> void:
	var o: Dictionary = {}
	for a in OS.get_cmdline_user_args():
		var k: int = a.find("=")
		o[a.substr(0, k)] = a.substr(k + 1)
	ch = int(o.get("ch", 1))
	most = float(o.get("most", 900))
	log_all = o.has("log")
	rng.seed = int(o.get("seed", 1))
	for n: Node in [GameState, I18n, PaceManager, SynthAudio]:
		n.set("persistence_enabled", false)
	PaceManager.enabled_adaptive = false
	GameState.reset_chapter(ch)
	for f in str(o.get("flags", "")).split(",", false):
		GameState.flags[f] = true
	for i in str(o.get("items", "")).split(",", false):
		GameState.give_item(i, 1)
	if o.has("place"):
		GameState.place = str(o["place"])
	w = (load("res://scenes/world_scene.tscn") as PackedScene).instantiate() as WorldScene
	add_child(w)
	Engine.time_scale = float(o.get("fast", 10))
	Engine.max_physics_steps_per_frame = 64
	process_priority = -50


func _say(s: String) -> void:
	print("[%6.1f] %s" % [clock, s])


func _click(target: Control, p: Vector2) -> void:
	var e: InputEventMouseButton = InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = p
	target.gui_input.emit(e)


func _process(delta: float) -> void:
	clock += delta
	if w == null or w.hud == null:
		return
	if clock > most:
		_end("tempo esgotado")
		return
	var f: String = ",".join(GameState.flags.keys())
	if f != flags_before:
		var new_ones: Array = GameState.flags.keys().filter(func(k: Variant) -> bool: return not flags_before.split(",").has(str(k)))
		flags_before = f
		_say("%s: %s   (na mochila: %s)" % [w.current_place, " ".join(new_ones), " ".join(GameState.ITEM_ORDER.filter(func(i: String) -> bool: return GameState.item_count(i) > 0))])
		stay = 0
		visits = 0
		patience = 2
		touched.clear()
	var hud: GameHUD = w.hud
	var mg: MinigameOverlay = w.minigames
	stuck += delta
	if hud._dlg_active:
		quiet = 0.0
		if not hud._dlg_done_typing:
			if log_all or not told.has(hud._dlg_text.get_parsed_text()):
				told[hud._dlg_text.get_parsed_text()] = true
				said += 1
				if log_all:
					_say("   %s: %s" % [hud.speaker, hud._dlg_text.get_parsed_text()])
			hud._finish_typing()
		elif hud._dlg_waiting_choice:
			(hud._dlg_choices.get_child(0) as Button).pressed.emit()
		else:
			_click(hud._dlg_catcher, Vector2.ZERO)
		stuck = 0.0
		return
	if hud._story_backdrop.visible and hud._story_btns.get_child_count() > 0:
		quiet = 0.0
		if stuck > 1.0:
			stuck = 0.0
			_say("página: %s" % hud._story_title.text)
			var last: bool = hud._story_btns.get_child_count() > 1
			(hud._story_btns.get_child(0) as Button).pressed.emit()
			if last:
				_end("fim do capítulo")
		return
	if mg.is_open():
		quiet = 0.0
		if mg._kind == "luminhos":
			if stuck > 0.6 and mg._lum.size() > 0 and mg._lum_caught < 5:
				stuck = 0.0
				for l in mg._lum:
					if float(l["caught"]) < 0.0:
						_click(mg._backdrop, mg._studio.on_screen(l["at"]) / mg._dots())
						break
		elif mg._input_enabled:
			stuck = 0.0
			var k: int = int((mg._rounds[mg._round_idx] as Array)[mg._step])
			var before: int = mg._step
			_click(mg._backdrop, mg._studio.spot(k) / mg._dots())
			if mg._step == before and mg._input_enabled:
				_say("ERRO: o toque na peça %d de %s não pegou" % [k, mg._kind])
				mg._on_pad_pressed(k)
		elif stuck > 30.0:
			_say("ERRO: desafio %s parado" % mg._kind)
			stuck = 0.0
		return
	if w._transitioning or w._is_story_busy() or w._held_by_gust or not w._pending.is_empty() or not w._walk_path.is_empty():
		quiet = 0.0
		if stuck > 60.0:
			_say("ERRO: parada em %s depois de %s (transição %s, história %s, vento %s, caminho %d)" % [w.current_place, last_what, w._transitioning, w._is_story_busy(), w._held_by_gust, w._walk_path.size()])
			stuck = 0.0
			w._stop_walking()
			w._pending = {}
		return
	quiet += delta
	if quiet < 0.35:
		return
	quiet = 0.0
	stuck = 0.0
	_act()


func _act() -> void:
	var L: Array[Dictionary] = []
	for nid: String in w.npcs:
		var b: VinylCharacter = w.npcs[nid] as VinylCharacter
		if is_instance_valid(b) and b.visible and nid != "marina":
			L.append({"key": "n:" + nid, "t": {"npc": nid, "body": b}, "star": b._indicator_node != null and b._indicator_node.visible})
	for s: Dictionary in w._spots:
		if w._spot_on(str(s["id"])):
			L.append({"key": "s:" + str(s["id"]), "t": {"spot": s}, "star": false})
	L = L.filter(func(q: Dictionary) -> bool: return int(touched.get(w.current_place + q["key"], 0)) < (patience + 1 if q["star"] else patience))
	stay += 1
	if L.is_empty() or stay > 10 + patience * 4:
		_leave()
		return
	var best: Dictionary = {}
	var bs: float = INF
	for q in L:
		var n: float = float(touched.get(w.current_place + q["key"], 0)) * 3.0 - (2.0 if q["star"] else 0.0) + rng.randf()
		if n < bs:
			bs = n
			best = q
	touched[w.current_place + best["key"]] = int(touched.get(w.current_place + best["key"], 0)) + 1
	last_what = best["key"]
	w._interact(best["t"])


func _leave() -> void:
	stay = 0
	visits += 1
	if visits > 8:
		visits = 0
		patience += 1
		touched.clear()
	var X: Array = w._exits if w.get("_exits") != null else []
	var keys: Array = Ch1Places.get_chapter_map(ch)["keys"]
	var known: Array = keys.filter(func(k: String) -> bool: return bool(GameState.seen_places.get(k, false)) and k != w.current_place)
	# through a road when there is one, over the map now and then
	if not X.is_empty() and (known.is_empty() or rng.randf() < 0.75):
		var ex: Dictionary = X[rng.randi() % X.size()]
		last_what = "saída " + str(ex["to"])
		w._interact({"exit": ex})
	elif not known.is_empty():
		last_what = "mapa"
		w.load_place(known[rng.randi() % known.size()])
	else:
		touched.clear()


func _end(why: String) -> void:
	_say("%s. Falas diferentes: %d. Lugares: %s" % [why, said, " ".join(GameState.seen_places.keys())])
	get_tree().quit()
