extends Node
## Plays a chapter by itself, touching what a player would touch, and says what it saw:
## godot --headless --path . res://tools/art_viewer/bot.tscn -- ch=1 fast=10 most=900
## With hand=keys it plays with a keyboard only (arrows, Enter, Esc), with hand=remote as a remote control does: one arrow at a time.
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
var hand: String = ""
var goal: Dictionary = {}                  ## where it is walking to with the arrows
var goal_t: float = 0.0
var way: PackedVector3Array = PackedVector3Array()
var way_t: float = 0.0
var down: Dictionary = {}                  ## keys held
var lift: Array[int] = []                  ## keys to let go in the next frame
var beat: float = 0.0
var tries: int = 0
var was_on: String = ""
var trip: String = ""                      ## a place to go over the map
var lost: Dictionary = {}
var last_what: String = ""
var patience: int = 2                      ## how many times it tries the same thing: grows while nothing new happens
var visits: int = 0
var stuck: float = 0.0
var pull_t: float = -1.0
var side_t: float = -1.0
var stroke_n: int = -1


func _ready() -> void:
	var o: Dictionary = {}
	for a in OS.get_cmdline_user_args():
		var k: int = a.find("=")
		o[a.substr(0, k)] = a.substr(k + 1)
	ch = int(o.get("ch", 1))
	most = float(o.get("most", 900))
	log_all = o.has("log")
	rng.seed = int(o.get("seed", 1))
	hand = str(o.get("hand", ""))
	for n: Node in [GameState, I18n, PaceManager, SynthAudio]:
		n.set("persistence_enabled", false)
	PaceManager.enabled_adaptive = false
	var sz: PackedStringArray = str(o.get("size", "720x1600")).split("x")
	get_window().size = Vector2i(int(sz[0]), int(sz[1]))
	PaceManager.forced_dots = float(mini(int(sz[0]), int(sz[1]))) / float(o.get("points", 400))
	PaceManager.refresh_layout()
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
	if DisplayServer.get_name() == "headless":
		Easel.paint()                      # without a screen nobody asks for pictures: everything is drawn anyway, to see that it can be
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
	if hand != "":
		_by_keys(delta)
		return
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
	if w.race != null and w.race.on:
		_race()
		return
	if w.story5 != null and w.story5._statues != null and w.story5._statues.on:
		_statues()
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
		if is_instance_valid(b) and b.visible and nid != "marina" and (nid != "mingau" or hand == "" or GameState.chapter == 1) and (nid != "dade" or hand == "" or not Ch5Story.with_papai(GameState.flags)):     # he is always at her heels: with keys only by chance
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
	if hand != "":
		_aim(best["t"])
		return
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
	# at the crossroads it knows the verse, but now and then it sings it wrong
	if w.current_place == "dunas" and not GameState.has_flag("cap4") and rng.randf() < 0.75:
		var way_on: String = str(Ch4Story.CROSSINGS[clampi(int(GameState.flags.get("enc", 1)), 1, 3)]["way"])
		for ex: Dictionary in X:
			if str(ex["id"]) == way_on:
				last_what = "encruzilhada " + way_on
				if hand != "":
					_aim({"exit": ex})
				else:
					w._interact({"exit": ex})
				return
	# through a road when there is one, over the map now and then
	if not X.is_empty() and (known.is_empty() or rng.randf() < 0.75):
		var ex: Dictionary = X[rng.randi() % X.size()]
		last_what = "saída " + str(ex["to"])
		if hand != "":
			_aim({"exit": ex})
			return
		w._interact({"exit": ex})
	elif not known.is_empty():
		last_what = "mapa"
		if hand != "":
			trip = known[rng.randi() % known.size()]
			return
		w.load_place(known[rng.randi() % known.size()])
	else:
		touched.clear()


## the race: strokes when the ring closes, towards the stars, and a hand for whoever is in the net
func _race() -> void:
	quiet = 0.0
	stuck = 0.0
	_let_go()
	goal = {}
	var r: SwimRace = w.race
	if r._race_t > 0.0 and not told.has("prova"):
		told["prova"] = true
		_say("prova: a largada")
	if r._pull >= 0:
		if clock - pull_t > 0.22:
			pull_t = clock
			_stroke_at(Vector2.ZERO)
		return
	if not r._swim:
		return
	var want: int = r._side
	for q: Dictionary in r._things:
		if not bool(q["taken"]) and float(q["x"]) > r._x + 0.2 and str(q["what"]) in ["estrela", "corrente"]:
			want = int(q["side"])
			break
	if want != r._side and clock - side_t > 0.3:
		side_t = clock
		if hand != "":
			_tap(KEY_DOWN if want > r._side else KEY_UP)
			return
		_stroke_at(r.camera.to_screen(Vector3(r._x, SwimRace.SEA, r._z + 0.8 * signf(float(want - r._side)))))
		return
	var n: int = int(roundf(r._t / SwimRace.BEAT))
	if n != stroke_n and absf(r._off_beat()) < 0.12:
		stroke_n = n
		_stroke_at(r.camera.to_screen(Vector3(r._x, SwimRace.SEA, r._z)))


## the party game: a step now and then while there is music, and quite still when there is none
func _statues() -> void:
	quiet = 0.0
	stuck = 0.0
	_let_go()
	goal = {}
	var d: StatueDance = w.story5._statues
	if not told.has("estátuas"):
		told["estátuas"] = true
		_say("dança das estátuas: começou")
	if d._playing and clock - pull_t > 0.3:
		pull_t = clock
		if hand != "":
			_tap(KEY_ENTER)
		else:
			var e: InputEventMouseButton = InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT
			e.pressed = true
			d._gui_input(e)


func _stroke_at(p: Vector2) -> void:
	if hand != "":
		_tap(KEY_ENTER)
		return
	var e: InputEventMouseButton = InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = p
	w.race._gui_input(e)


func _end(why: String) -> void:
	_say("%s. Falas diferentes: %d. Lugares: %s" % [why, said, " ".join(GameState.seen_places.keys())])
	if hand != "":
		_say("não chegou com as setas: %s" % (str(lost) if not lost.is_empty() else "a nada deixou de chegar"))
	get_tree().quit()


# ---------- with keys only: every press goes through the same door as the player's ----------
func _key(k: int, on: bool) -> void:
	if bool(down.get(k, false)) == on:
		return
	down[k] = on
	var e: InputEventKey = InputEventKey.new()
	e.keycode = k as Key
	e.physical_keycode = k as Key
	e.pressed = on
	Input.parse_input_event(e)


func _tap(k: int) -> void:
	_key(k, true)
	lift.append(k)


func _let_go() -> void:
	for k in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]:
		_key(k, false)


func _by_keys(delta: float) -> void:
	for k in lift:
		_key(k, false)
	var just: bool = not lift.is_empty()
	lift.clear()
	if just:
		return
	beat += delta
	var hud: GameHUD = w.hud
	var mg: MinigameOverlay = w.minigames
	if hud._dlg_active:
		quiet = 0.0
		stuck = 0.0
		_let_go()
		goal = {}
		if not told.has(hud._dlg_text.get_parsed_text()):
			told[hud._dlg_text.get_parsed_text()] = true
			said += 1
			if log_all:
				_say("   %s: %s" % [hud.speaker, hud._dlg_text.get_parsed_text()])
		if beat > 0.1:
			beat = 0.0
			_tap(KEY_ENTER)
		return
	if w.race != null and w.race.on:
		_race()
		return
	if w.story5 != null and w.story5._statues != null and w.story5._statues.on:
		_statues()
		return
	if hud._story_backdrop.visible and hud._story_btns.get_child_count() > 0:
		if stuck > 1.0:
			stuck = 0.0
			_say("página: %s" % hud._story_title.text)
			if hud._story_btns.get_child_count() > 1:
				_say("anel em %s" % ("botão principal" if str(Pilot._chosen.get("id", "")) == "b%d" % hud._story_btns.get_child(0).get_instance_id() else "ERRO: outro lugar"))
				_end("fim do capítulo, só com teclas (%s)" % hand)
				return
			_tap(KEY_SPACE)
		return
	if mg.is_open():
		quiet = 0.0
		_let_go()
		goal = {}
		if beat < 0.1:
			return
		beat = 0.0
		var now: String = str(Pilot._chosen.get("id", ""))
		if mg._kind == "luminhos":
			stuck = 0.0
			if mg._lum_caught < 5:
				if now.begins_with("l"):
					_tap(KEY_ENTER)
				else:
					_towards("l")
		elif mg._input_enabled:
			stuck = 0.0
			var k: int = int((mg._rounds[mg._round_idx] as Array)[mg._step])
			if now == "p%d" % k:
				tries = 0
				_tap(KEY_ENTER)
			else:
				tries += 1
				if tries > 24:
					_say("ERRO: em %s o anel não chega à peça %d (parou em %s)" % [mg._kind, k, now])
					tries = 0
					mg._on_pad_pressed(k)
				else:
					_towards("p%d" % k)
		elif stuck > 30.0:
			_say("ERRO: desafio %s parado" % mg._kind)
			stuck = 0.0
		return
	if w.region_map.is_open() or hud._menu_backdrop.visible or trip != "" and w.pilot_level() == 1:
		_travel()
		return
	if w._transitioning or w._is_story_busy() or w._held_by_gust or not w._pending.is_empty() or not w._walk_path.is_empty():
		quiet = 0.0
		if w._transitioning:
			_let_go()
			goal = {}
		if stuck > 60.0:
			_say("ERRO: parada em %s depois de %s (transição %s, história %s, vento %s)" % [w.current_place, last_what, w._transitioning, w._is_story_busy(), w._held_by_gust])
			stuck = 0.0
			w._stop_walking()
			w._pending = {}
		return
	stuck = 0.0
	if not goal.is_empty():
		_steer(delta)
		return
	quiet += delta
	if quiet > 0.35:
		quiet = 0.0
		_act()


## the arrow that brings the ring closer to that choice (or to any whose name begins so)
func _towards(id: String) -> void:
	var a: Rect2 = Pilot._chosen.get("rect", Rect2())
	for c: Dictionary in Pilot._choices():
		if str(c["id"]) == id or id.length() < 2 and str(c["id"]).begins_with(id):
			var d: Vector2 = (c["rect"] as Rect2).get_center() - a.get_center()
			var flat: bool = absf(d.x) > absf(d.y)
			if str(Pilot._chosen.get("id", "")) == was_on:          # that way there was nothing: the other one
				flat = not flat
				was_on = ""
			else:
				was_on = str(Pilot._chosen.get("id", ""))
			_tap((KEY_RIGHT if d.x > 0.0 else KEY_LEFT) if flat else (KEY_DOWN if d.y > 0.0 else KEY_UP))
			return


func _travel() -> void:
	stuck = 0.0
	if beat < 0.12:
		return
	beat = 0.0
	_let_go()
	if w.region_map.is_open():
		if str(Pilot._chosen.get("id", "")) == trip:
			_say("mapa: de %s a %s" % [w.current_place, trip])
			trip = ""
			tries = 0
			_tap(KEY_ENTER)
		elif trip == "":
			_tap(KEY_ESCAPE)
		else:
			tries += 1
			if tries > 30:
				_say("ERRO: no mapa, o anel não chega a %s (parou em %s)" % [trip, Pilot._chosen.get("id", "")])
				trip = ""
				tries = 0
				return
			_towards(trip)
	elif w.hud._menu_backdrop.visible:
		var want: String = "b%d" % w.hud._menu_map.get_instance_id()
		if trip == "":
			_tap(KEY_ESCAPE)
		elif str(Pilot._chosen.get("id", "")) == want:
			_tap(KEY_ENTER)
		else:
			_towards(want)
	else:
		_tap(KEY_ESCAPE)


func _aim(t: Dictionary) -> void:
	var stand: Vector3 = w._stand_for(t)
	var m: Vector3 = w.marina.position
	var on_foot: PackedVector3Array = w.terrain.find_path(m, stand)
	if Vector2(stand.x - m.x, stand.z - m.z).length() > 1.5 and (on_foot.is_empty() or Vector2(stand.x - on_foot[-1].x, stand.z - on_foot[-1].z).length() > 1.2):
		return                                 # across the water: nobody walks there
	goal = t
	goal_t = 0.0
	way_t = 0.0


## walks to it as a person would: arrows towards the next corner of the way, until the little star says it is at hand
func _steer(delta: float) -> void:
	goal_t += delta
	way_t -= delta
	if goal.has("npc") and not is_instance_valid(goal["body"]):
		goal = {}
		_let_go()
		return
	var name: String = str(goal.get("npc", (goal.get("spot", {}) as Dictionary).get("id", "")))
	if name != "" and str(w._near.get("npc", (w._near.get("spot", {}) as Dictionary).get("id", ""))) == name:
		_let_go()
		goal = {}
		_tap(KEY_ENTER)
		return
	if goal_t > 40.0:
		var at: Vector3 = w._target_pos(goal)
		var k: String = "%s em %s" % [last_what, w.current_place]
		lost[k] = int(lost.get(k, 0)) + 1
		_say("NÃO CHEGOU: %s; ela em (%.1f, %.1f), a coisa em (%.1f, %.1f), estrela em %s" % [k, w.marina.position.x, w.marina.position.z, at.x, at.z, w._near.get("npc", (w._near.get("spot", {}) as Dictionary).get("id", "ninguém"))])
		goal = {}
		_let_go()
		return
	var m: Vector3 = w.marina.position
	if way_t <= 0.0 or way.is_empty():
		way_t = 0.4
		way = w.terrain.find_path(m, w._stand_for(goal))
	while way.size() > 1 and Vector2(way[0].x - m.x, way[0].z - m.z).length() < 0.25:
		way.remove_at(0)
	var to: Vector3 = way[0] - m if not way.is_empty() else w._target_pos(goal) - m
	if way.size() <= 1 and Vector2(to.x, to.z).length() < 0.2:
		to = w._target_pos(goal) - m
	var v: Vector2 = Vector2(to.x - to.z, to.x + to.z)
	if hand == "remote":
		# one arrow at a time: the long side first, and it does not change its mind at every step
		var flat: bool = absf(v.x) > absf(v.y) * (0.6 if bool(down.get(KEY_LEFT, false)) or bool(down.get(KEY_RIGHT, false)) else 1.6)
		v = Vector2(v.x, 0.0) if flat else Vector2(0.0, v.y)
	var u: Vector2 = v.normalized()
	_key(KEY_LEFT, u.x < -0.38)
	_key(KEY_RIGHT, u.x > 0.38)
	_key(KEY_UP, u.y < -0.38)
	_key(KEY_DOWN, u.y > 0.38)
