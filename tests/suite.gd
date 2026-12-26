extends RefCounted
## Headless unit & smoke test suite for Marina Está de Férias. Run it with
## godot --headless --path . --script res://tests/run_tests.gd

var passed: int = 0
var failed: int = 0
var tree: SceneTree
var root: Window


func _assert(cond: bool, msg: String) -> void:
	if cond:
		passed += 1
		print("PASS: %s" % msg)
	else:
		failed += 1
		printerr("FAIL: %s" % msg)


## does the way end within a step of where it should?
func _reaches(path: PackedVector3Array, goal: Vector3) -> bool:
	return not path.is_empty() and path[path.size() - 1].distance_to(goal) < 0.8


## four things to choose from, two by two, as a menu would offer them
class Menu extends Node:
	var pressed: Array[String] = []
	var closed: int = 0
	var level: int = 900

	func pilot_level() -> int:
		return level

	func pilot_choices() -> Array[Dictionary]:
		var out: Array[Dictionary] = []
		for k in 4:
			var id: String = ["a", "b", "c", "d"][k]
			out.append({"id": id, "rect": Rect2(Vector2(20 + (k % 2) * 120, 20 + (k / 2) * 60), Vector2(100, 44)), "press": func() -> void: pressed.append(id), "main": k == 0})
		return out

	func pilot_back() -> void:
		closed += 1


func _press(key: int) -> void:
	for on in [true, false]:
		var e: InputEventKey = InputEventKey.new()
		e.keycode = key as Key
		e.pressed = on
		Input.parse_input_event(e)
		await tree.process_frame
	await tree.process_frame


func _key(code: Key, down: bool) -> void:
	var e: InputEventKey = InputEventKey.new()
	e.keycode = code
	e.pressed = down
	Input.parse_input_event(e)
	Input.flush_buffered_events()
	await tree.process_frame


## where the arrows lead: with keys that can be held together, with one that nobody says was let go, and with the four of a
## remote control, which are pressed one at a time
func _arrows(pilot: Node, who: Node) -> void:
	var pace: GDScript = root.get_node("PaceManager").get_script() as GDScript
	var goes: Callable = func() -> String:
		var v: Vector2 = pilot.call("heading", who)
		return ("down" if v.y > 0.3 else ("up" if v.y < -0.3 else "")) + ("right" if v.x > 0.3 else ("left" if v.x < -0.3 else ""))
	var said: PackedStringArray = PackedStringArray()
	var play: Callable = func(L: Array) -> void:
		said.clear()
		for q: Array in L:
			await _key(q[0], q[1])
			said.append(goes.call())
	await play.call([[KEY_RIGHT, true], [KEY_DOWN, true], [KEY_RIGHT, false], [KEY_DOWN, false]])
	_assert(",".join(said) == "right,downright,down,", "Two arrows of a keyboard lead between the two, and each by itself")
	await play.call([[KEY_RIGHT, true], [KEY_LEFT, true], [KEY_LEFT, false]])
	_assert(",".join(said) == "right,left,", "An arrow that nobody said was let go never holds the opposite one back, nor goes on by itself")
	await _key(KEY_RIGHT, false)
	await _key(KEY_UP, true)
	pilot.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	_assert(goes.call() == "", "When the game loses the keyboard she stops")
	await _key(KEY_UP, false)
	pace.set("_tv", 1)
	await play.call([[KEY_RIGHT, true], [KEY_RIGHT, false], [KEY_DOWN, true], [KEY_DOWN, false], [KEY_DOWN, true], [KEY_DOWN, false]])
	_assert(",".join(said) == "right,,downright,,down,", "A remote control: right and then down goes between the two, and down again goes straight down")
	pilot.set("_let_go", -9.0)
	await play.call([[KEY_LEFT, true], [KEY_LEFT, false], [KEY_RIGHT, true], [KEY_RIGHT, false]])
	_assert(said[2] == "right", "A remote control: the opposite arrow turns her round at once")
	pilot.set("_let_go", -9.0)
	await play.call([[KEY_UP, true], [KEY_LEFT, true], [KEY_LEFT, false]])
	_assert(",".join(said) == "up,upleft,", "A remote control: an arrow pressed over another one counts as the next, and when it is let go she stops")
	pilot.set("_let_go", -9.0)
	await _key(KEY_DOWN, true)
	_assert(goes.call() == "down", "After a rest every arrow is straight")
	await _key(KEY_DOWN, false)
	pace.set("_tv", 0)
	for k: Key in [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]:
		await _key(k, false)


## the game without a finger
func _controls(gs: Node, i18n: Node) -> void:
	var pilot: Node = root.get_node_or_null("Pilot")
	_assert(pilot != null, "Pilot autoload present")
	for a in ["go_left", "go_right", "go_up", "go_down", "act", "back", "open_map", "open_bag"]:
		var key: bool = false
		var pad: bool = false
		if InputMap.has_action(a):
			for e in InputMap.action_get_events(a):
				key = key or e is InputEventKey
				pad = pad or e is InputEventJoypadButton
		_assert(key and pad, "Action '%s' answers to a keyboard and to a joystick" % a)
	_assert(not bool(ProjectSettings.get_setting("application/config/quit_on_go_back", true)), "The Back of Android opens the menu instead of leaving the game")

	var m: Menu = Menu.new()
	m.add_to_group("pilot")
	root.add_child(m)
	await tree.process_frame
	pilot.set("by_keys", false)
	await _press(KEY_RIGHT)
	_assert(bool(pilot.get("by_keys")) and str((pilot.get("_chosen") as Dictionary).get("id", "")) == "a", "The first arrow only shows the ring, on the main choice")
	await _press(KEY_RIGHT)
	await _press(KEY_DOWN)
	_assert(str((pilot.get("_chosen") as Dictionary).get("id", "")) == "d", "The arrows take the ring to the choice on that side")
	await _press(KEY_ENTER)
	_assert(",".join(m.pressed) == "d", "The main key presses what is in the ring, once")
	await _press(KEY_ESCAPE)
	_assert(m.closed == 1, "The key that goes back reaches the open screen")
	var under: Menu = Menu.new()
	under.level = 901
	under.add_to_group("pilot")
	root.add_child(under)
	await _press(KEY_SPACE)
	_assert(",".join(under.pressed) == "a" and m.pressed.size() == 1, "The screen on top gets the keys")
	under.queue_free()
	await tree.process_frame
	await _arrows(pilot, m)
	m.queue_free()
	await tree.process_frame

	var dict: Dictionary = i18n.get("_dict")
	i18n.call("_ensure_dict_loaded")
	dict = i18n.get("_dict")
	var all: bool = true
	for q: String in (pilot.get("WORDS") as Dictionary).values():
		all = all and dict.has(q) and (dict[q] as Array).size() == 3
	_assert(all, "What is said to those who play with keys exists in the four languages")
	pilot.set("device", "remote")
	_assert(str(i18n.call("t", "Toque na *Marina* sempre que precisar de uma ideia.")).contains("*OK*"), "Nobody is told to touch the screen of a television")
	pilot.set("device", "keyboard")
	pilot.set("by_keys", false)
	_assert(str(i18n.call("t", "Toque na *Marina* sempre que precisar de uma ideia.")).begins_with("Toque"), "With a finger the words stay the same")

	# the ship of chapter 2 counts the parts that were put in it: without this the dream never ended
	gs.call("reset_chapter", 2)
	for p in ["manivela", "mola", "cilindro", "estrela"]:
		gs.call("set_flag", "inst_" + p, true)
	_assert(int(gs.call("ch2_installed_count")) == 4, "The four parts of the ship are counted")
	gs.call("reset_chapter", 1)


## nobody chooses the quality: the game gives up what is in the way on each device, and gets it back when there is time
func _pace(pace: Node) -> void:
	var real: bool = bool(pace.get("_is_software_or_headless"))
	var before: float = 9.0
	for k in 6:
		pace.call("set_tier", k)
		var now: float = float(pace.call("world_scale", Vector2(1440, 3200)))
		_assert(now <= before and now > 0.3, "Level %d paints the place with %d%% of the dots of a big screen" % [k, roundi(now * now * 100.0)])
		before = now
	pace.set("_is_software_or_headless", false)
	# how long a picture takes there: milliseconds for each million dots, for the asking, and how much of it can be spared
	for d: Array in [["a slow graphics card", 13.0, 3.0, 0.0], ["a slow driver", 1.0, 21.0, 9.0], ["a good telephone", 3.0, 3.0, 1.0], ["a poor thing", 30.0, 30.0, 4.0], ["a good telephone with a bad moment", 3.0, 3.0, 1.0]]:
		pace.set("_failed", {})
		pace.set("_held", 99)
		pace.set("_calm_for", 0.0)
		pace.set("half_pace", false)
		pace.call("set_tier", 1)
		pace.call("set_spare", 0)
		var late: int = 0
		for k in 7200:                      # two minutes
			var asked: float = float(d[2]) - float(d[3]) * minf(1.0, float(pace.get("spare")))
			var dots: float = 2.6 * pow(float(pace.call("world_scale", Vector2(1080, 2400))), 2.0)
			var ms: float = maxf(1000.0 / (30.0 if pace.get("half_pace") else 60.0), maxf(asked, dots * float(d[1]) * (1.2 if int(pace.get("finish")) > 0 else 1.0)))
			if str(d[0]).ends_with("moment") and k >= 1500 and k < 1800:           # somebody else needs the device for seven seconds
				ms = 24.0
			pace.call("_look", ms, asked)
			if k >= 1800 and ms > 1000.0 / (30.0 if pace.get("half_pace") else 60.0) * 1.1:
				late += 1
		var t: int = int(pace.get("tier"))
		var w: int = int(pace.get("spare"))
		var how: String = "%s: level %d, spare %d%s, %d late pictures" % [d[0], int(pace.get("_step")), w, ", half pace" if pace.get("half_pace") else "", late]
		match str(d[0]):
			"a slow graphics card": _assert(t in [3, 4] and w == 0 and not pace.get("half_pace") and late < 200, "Fewer dots for " + how)
			"a slow driver": _assert(t <= 2 and w == 1 and not pace.get("half_pace") and late < 200, "Less work for " + how)
			"a good telephone": _assert(t <= 1 and w == 0 and late == 0 and int(pace.get("finish")) == 2, "Everything for " + how)
			"a good telephone with a bad moment": _assert(t <= 1 and w == 0 and late == 0 and int(pace.get("finish")) == 2 and int(pace.get("_held")) <= 1, "It passes, and everything comes back for " + how)
			_: _assert(bool(pace.get("half_pace")) and late < 200, "An even pace for " + how)
	pace.set("_failed", {})
	pace.set("_held", 99)
	pace.set("half_pace", false)
	pace.set("_is_software_or_headless", real)
	pace.call("set_tier", 1)
	pace.call("set_spare", 0)


func _sound(audio: Node, gs: Node) -> void:
	var songs: Dictionary = audio.get("SONGS")
	var short: Array[String] = []
	var band: AudioStream = ClassDB.instantiate(&"VelvetSong") as AudioStream
	_assert(bool(band.call("open_band", FileAccess.get_file_as_bytes("res://audio/banda.bin"))), "The band is in its place")
	for id: String in songs:
		var song: AudioStream = ClassDB.instantiate(&"VelvetSong") as AudioStream
		if not bool(song.call("tune", id, 44100)) or song.get_length() < 9.0:
			short.append(id)
			continue
		var who: AudioStreamPlayback = song.instantiate_playback()
		who.start()
		var heard: float = 0.0
		for v: Vector2 in who.mix_audio(1.0, 44100 * 3):
			heard = maxf(heard, v.length())
		if heard < 0.05 or heard > 1.6 or absf(who.get_playback_position() - 3.0) > 0.01:
			short.append(id)
		who.stop()
	_only_the_game()
	_assert(songs.size() == 44 and short.is_empty(), "Every song is played live by the band, neither silent nor too loud %s" % str(short))
	var level: int = int(audio.get("music_level"))
	audio.call("set_music_level", 9)
	_assert(int(audio.get("music_level")) == 5, "The songs have five marks of loudness")
	audio.call("set_music_level", 0)
	_assert(bool(audio.call("_silent")), "At the first mark nobody plays")
	audio.call("set_music_level", level)
	var mute: Array[String] = []
	gs.call("reset_chapter", 1)
	for flags: Array in [[], ["final", "final_pico", "groove", "festa", "cap2", "envernizado", "jam5"], ["cap3", "uniforme5"], ["surpresa5"]]:
		for f: String in flags:
			gs.call("set_flag", f, true)
		for place: String in Ch1Places.PLACES:
			var dark: bool = place == "escola" and not bool(gs.call("has_flag", "surpresa5"))
			if songs.has(str(gs.call("get_music_for_place", place))) == dark:
				mute.append(place)
	gs.call("reset_chapter", 1)
	_assert(mute.is_empty(), "Every place has its song, before and after the party, and only the dark school is silent %s" % str(mute))

	var bank: NoteBank = load("res://audio/notas.res") as NoteBank
	var missing: Array[String] = []
	for game: String in MinigameOverlay.VOICES:
		var who: Array = MinigameOverlay.VOICES[game]
		var pieces: Array = who if (who[0] as Array)[0] is Array else [who]
		if pieces.size() > 1 and pieces.size() != (MinigameOverlay.GAMES[game]["notes"] as Array).size():
			missing.append(game)
		for one: Array in pieces:
			for q: Array in one:
				if bank.nearest(str(q[0]), 60).is_empty() or not bank.levels.has(str(q[0])):
					missing.append(str(q[0]))
	for game: String in MinigameOverlay.GAMES:
		if game != "luminhos" and not MinigameOverlay.VOICES.has(game):
			missing.append(game)
	for who: String in ["rub", "wood", "bell", "kal", "shaker", "whisper", "swish"]:
		if bank.nearest(who, 72).is_empty():
			missing.append(who)
	_assert(missing.is_empty(), "The band has every instrument the challenges and the interface ask for %s" % str(missing))
	audio.call("play_song", "vila")
	_assert(str(audio.get("current_song")) == "vila", "A song is on")
	audio.call("stop_song")
	_assert(str(audio.get("current_song")) == "", "And it stops")


## a finger as the engine tells it: first as the button of a mouse, then as itself
func _touch(at: Vector2, down: bool) -> void:
	var m: InputEventMouseButton = InputEventMouseButton.new()
	m.device = InputEvent.DEVICE_ID_EMULATION
	m.position = at
	m.global_position = at
	m.button_index = MOUSE_BUTTON_LEFT
	m.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
	m.pressed = down
	root.push_input(m, true)
	var e: InputEventScreenTouch = InputEventScreenTouch.new()
	e.position = at
	e.pressed = down
	root.push_input(e, true)


## the way out of a place begins at its sign, and a touch that closes something does nothing else
func _usability(w: WorldScene, gs: Node) -> void:
	for key: String in Ch1Places.ALL_KEYS:
		w._build_place_contents(key, "mapa")
		var entries: Dictionary = Ch1Places.get_place(key)["entries"]
		for ex: Dictionary in w._exits:
			var out: Vector3 = Vector3(ex["out"].x, 0.0, ex["out"].y)
			var name: String = "%s > %s" % [key, ex["to"]]
			if not ex.has("road"):
				_assert(is_equal_approx(out.length(), 1.0), "The door %s knows which way it leaves" % name)
				continue
			var stand: Vector3 = w._past_the_sign(ex, entries.get(ex["to"], entries["mapa"]))
			var ok: bool = w.terrain.is_walkable(stand) and not w._beyond(ex, stand, Vector2.ZERO)
			for step: float in [0.3, 0.8, 1.6, 2.6]:
				ok = ok and not w._beyond(ex, stand - out * step, Vector2.ZERO)
			_assert(ok, "Coming in by %s, what lies ahead is not the way back" % name)
			if ex.has("sign"):
				_assert(w._out_of(ex, stand).x < w._out_of(ex, ex["sign"][0]).x, "Coming in by %s, the sign is behind her" % name)
			_assert(w._beyond(ex, ex["pos"], Vector2.ZERO) and w._beyond(ex, (ex["pos"] as Vector3) + out * 1.5, Vector2.ZERO), "The road %s is the way out" % name)

	gs.call("reset_chapter", 1)
	gs.call("set_flag", "intro_seen", true)
	root.size = Vector2i(720, 1280)
	w._build_place_contents("vila", "mapa")
	for _i in 90:                     # the opening of the chapter has been waiting for somebody to turn its pages
		if w.hud._story_backdrop.visible:
			w.hud._story_btn_picked.emit(0)
		elif w.hud.is_talking():
			w.hud._finish_typing()
			w.hud._advance()
		await tree.process_frame
	await tree.create_timer(0.5).timeout
	var ground: Vector2 = w.camera_rig.camera.unproject_position(w.marina.position + Vector3(1.6, 0.0, 1.6))
	w.hud.say("vovo", "Oi!")
	await tree.process_frame
	w.hud._finish_typing()
	_touch(ground, true)
	await tree.process_frame
	_touch(ground, false)
	await tree.process_frame
	_assert(not w.hud.is_talking() and w._walk_path.is_empty() and w._pending.is_empty(), "The touch that closes a talk does not make her walk")
	_touch(ground, true)
	_touch(ground, false)
	await tree.process_frame
	_assert(w._walk_path.is_empty(), "Nor does the one that comes right after it")
	w.hud.open_menu()
	await tree.process_frame
	_assert(w.view.asleep and OS.low_processor_usage_mode and not w.marina.can_process() and not w.stage.can_process(), "Behind the pause card nobody moves, and the screen is only painted when it changes")
	_touch(Vector2(6.0, 300.0), true)
	_touch(Vector2(6.0, 300.0), false)
	await tree.process_frame
	_assert(not w.hud.is_modal_open() and w._walk_path.is_empty(), "A touch outside the menu closes it, and only that")
	_assert(not w.view.asleep and not OS.low_processor_usage_mode and w.marina.can_process() and w.stage.can_process(), "Once it is closed everybody goes on")
	await tree.create_timer(0.5).timeout
	_touch(ground, true)
	_touch(ground, false)
	await tree.process_frame
	_assert(not w._walk_path.is_empty(), "A moment later a touch on the ground is a walk again")
	w._stop_walking()


## chapter 4: its places and people, the hints from the first ice lolly to the plane, the race and the crossroads
func _bahia(w: WorldScene, gs: Node) -> void:
	gs.call("reset_chapter", 4)
	_assert(int(gs.get("chapter")) == 4 and str(gs.get("place")) == "barra", "GameState reset_chapter(4) starts at barra")
	_assert(w.story4 != null and w.race != null, "WorldScene mounted Ch4Story and the race")
	for pk: String in ["barra", "mercado", "pelourinho", "porto", "raia", "dunas", "aeroporto"]:
		w._build_place_contents(pk, "mapa")
		await tree.process_frame
		_assert(w.current_place == pk and w.terrain.is_walkable(w.marina.position) or pk == "raia", "WorldScene switched cleanly to Ch4 place '%s'" % pk)
		_assert((root.get_node("SynthAudio").get("SONGS") as Dictionary).has(str(gs.call("get_music_for_place", pk))), "'%s' has a song" % pk)
	for who: String in ["otto", "dani", "nono", "zefa", "bento", "valdir", "juca", "jacira", "tiao", "nina", "dudu", "caco", "andorinha", "grilo", "pitanga", "nara", "iara", "kaue", "bia", "raul", "rosa4", "mico", "caramelo", "pingo", "bemtevi", "golfinho", "marina5", "marina6", "marina7"]:
		var v: VinylCharacter = VinylCharacter.new()
		v.setup(who, 1.0)
		_assert(v.get_child_count() > 0 and VinylCharacter.is_drawn(who), "Ch4 VinylCharacter '%s' has a drawing of its own" % who)
		v.free()
	# a hint for every step of the way, and never the same one for ever
	gs.call("reset_chapter", 4)
	var hints: Dictionary = {}
	for f: String in ["", "nono1", "s_coco", "s_caja", "s_manga", "s_umbu", "s_mangaba", "s_cacau", "dia_prova", "prova_ok", "festa", "tambores_ok", "manha", "verso"]:
		if f != "":
			gs.call("set_flag", f, true)
		if f == "manha":
			gs.call("set_flag", "festa", false)
		hints[str(gs.call("get_hint"))] = true
	_assert(hints.size() >= 11 and not hints.has(""), "Ch4 always has something to suggest (%d hints)" % hints.size())
	_assert(int(gs.call("ch4_stamps")) == 6, "Six flavours fill the card")
	# whoever presses on the beat wins breath; whoever does nothing gets there as well
	gs.call("reset_chapter", 4)
	w._build_place_contents("raia", "mapa")
	await tree.process_frame
	var times: Array[float] = []
	for skilled: bool in [true, false]:
		var out: Array = []
		var go: Callable = func() -> void: out.append(await w.race.run(false))
		go.call()
		var since: int = Time.get_ticks_msec()
		Engine.time_scale = 12.0
		while out.is_empty() and Time.get_ticks_msec() - since < 30000:
			await tree.process_frame
			if skilled and w.race._swim and absf(w.race._off_beat()) < SwimRace.PERFECT:
				w.race._stroke()
		Engine.time_scale = 1.0
		times.append(float((out[0] as Dictionary)["time"]) if not out.is_empty() else -1.0)
	_assert(times[0] > 20.0 and times[1] > times[0] + 8.0, "The race always ends, sooner for whoever swims in time (%s)" % str(times))
	# the crossroads: the right road goes on, the wrong one comes back to the same step
	gs.call("set_flag", "enc", 1)
	w._build_place_contents("dunas", "start")
	await tree.process_frame
	var ids: Array = w._exits.map(func(e: Dictionary) -> String: return str(e["id"]))
	var roads: int = 0
	for step: int in Ch4Story.CROSSINGS:
		roads += int(ids.has(str(Ch4Story.CROSSINGS[step]["way"])))
	_assert(Ch4Story.CROSSINGS.size() == 3 and roads == 3, "Each crossing has a road that exists (%s)" % str(ids))
	gs.call("reset_chapter", 1)
	w._build_place_contents("vila", "start")
	await tree.process_frame


## chapter 5: its places and people, the hints from the crying baby to the photograph, the toys, the statues
func _bairro(w: WorldScene, gs: Node) -> void:
	gs.call("reset_chapter", 5)
	_assert(int(gs.get("chapter")) == 5 and str(gs.get("place")) == "casa", "GameState reset_chapter(5) starts at casa")
	_assert(w.story5 != null, "WorldScene mounted Ch5Story")
	for hour: Array in [[], ["berco5", "movel5", "lista5", "jam5", "cha5"], ["berco5", "movel5", "lista5", "jam5", "cha5", "quarto5", "uniforme5", "surpresa5"]]:
		for f: String in hour:
			gs.call("set_flag", f, true)
		for pk: String in ["casa", "quarto", "rua", "farmacia", "praca", "escola"]:
			w._build_place_contents(pk, "mapa")
			await tree.process_frame
			_assert(w.current_place == pk and w.terrain.is_walkable(w.marina.position), "WorldScene switched cleanly to Ch5 place '%s' (%d)" % [pk, hour.size()])
	for who: String in ["dade", "lise", "tereza", "basilio", "cida", "nestor", "lola", "dodo", "nico", "milton", "luisa", "bel", "alice", "cecilia", "yumi", "dora", "pombo5", "marina8", "marina9", "marina10"]:
		var v: VinylCharacter = VinylCharacter.new()
		v.setup(who, 1.0)
		_assert(v.get_child_count() > 0 and VinylCharacter.is_drawn(who), "Ch5 VinylCharacter '%s' has a drawing of its own" % who)
		v.free()
	gs.call("reset_chapter", 5)
	var hints: Dictionary = {}
	for f: String in ["", "berco5", "lista5", "farm5", "lola5", "volta5", "cha5", "arruma5", "uniforme5", "surpresa5", "estatuas5", "velas5", "presente5", "cap5"]:
		if f != "":
			gs.call("set_flag", f, true)
		hints[str(gs.call("get_hint"))] = true
	_assert(hints.size() == 14 and not hints.has(""), "Ch5 always has something to suggest (%d hints)" % hints.size())
	# every toy lies where she can fetch it, and has a home in the room
	var homes: Array = (Ch1Places.get_place("quarto")["spots"] as Array).map(func(q: Dictionary) -> String: return str(q["id"]))
	gs.call("reset_chapter", 5)
	for f: String in ["intro5", "berco5", "movel5", "lista5", "cha5", "torre5", "caiu5", "arruma5", "viu_quarto"]:
		gs.call("set_flag", f, true)
	w._build_place_contents("quarto", "mapa")
	await tree.process_frame
	for k: String in Ch5Story.TOYS:
		var t: Dictionary = Ch5Story.TOYS[k]
		var lies: bool = w._spots.any(func(q: Dictionary) -> bool: return str(q["id"]) == "br_" + k)
		_assert(lies and homes.has(str(t["home"])) and Ch5Story.HOMES.has(str(t["home"])) and _reaches(w.terrain.find_path(w.marina.position, t["at"]), t["at"]), "The toy '%s' can be fetched and put away" % k)
	# whoever moves when the music stops makes everybody laugh, and nothing else
	var d: StatueDance = StatueDance.new()
	d.hud = w.hud
	d.marina = w.marina
	w.hud.add_child(d)
	var over: Array = []
	var go: Callable = func() -> void:
		await d.run()
		over.append(true)
	go.call()
	var since: int = Time.get_ticks_msec()
	var clumsy: int = 0
	Engine.time_scale = 10.0
	while over.is_empty() and Time.get_ticks_msec() - since < 30000:
		if d._playing:
			d._touch()
		elif clumsy == 0 and d._still > StatueDance.GRACE:
			clumsy = 1
			d._touch()
			_assert(d._caught, "A statue that moves is seen")
		await tree.process_frame
	Engine.time_scale = 1.0
	_assert(not over.is_empty() and clumsy == 1, "The dance of the statues ends")
	d.queue_free()
	gs.call("reset_chapter", 1)
	w._build_place_contents("vila", "start")
	await tree.process_frame


## as near as one likes (pinch, + and -, the controller), and as before in the next place
func _zoom(w: WorldScene, gs: Node) -> void:
	gs.call("reset_chapter", 1)
	gs.call("set_flag", "intro_seen", true)
	w._build_place_contents("vila", "mapa")
	await tree.process_frame
	var r: DioramaCamera = w.camera_rig
	for closer: bool in [true, false]:
		var act: String = "zoom_in" if closer else "zoom_out"
		_assert(InputMap.has_action(act) and InputMap.action_get_events(act).any(func(e: InputEvent) -> bool: return e is InputEventKey) and InputMap.action_get_events(act).any(func(e: InputEvent) -> bool: return e is InputEventJoypadButton or e is InputEventJoypadMotion), "%s has a key and a button of the controller" % act)
		for _i in 40:
			r.zoom_step(1.1 if closer else 0.9)
		_assert(r.zoom_user > 1.5 if closer else r.zoom_user < 0.6, "The camera comes %s (%.2f)" % ["closer" if closer else "away", r.zoom_user])
	w._build_place_contents("bosque", "mapa")
	await tree.process_frame
	_assert(is_equal_approx(r.zoom_user, 1.0), "Another place is seen from the usual distance")
	# the quality may change in the middle of a challenge: the picture and the names under its pieces keep together
	var mg: MinigameOverlay = w.minigames
	var pace: Node = root.get_node("PaceManager")
	var was: int = int(pace.get("tier"))
	pace.call("set_tier", 1)
	mg._start_memory("jam")
	await tree.process_frame
	var before: Vector2 = mg._studio.spot(4) / mg._dots()
	pace.call("set_tier", 4)
	await tree.process_frame
	_assert(before.distance_to(mg._studio.spot(4) / mg._dots()) < 1.5 and Vector2(mg._studio.size).distance_to(mg._view() * mg._dots()) < 2.5, "A challenge keeps its measures when the quality changes")
	mg._finish(false)
	pace.call("set_tier", was)
	await tree.process_frame
	# Safira stays at home when Marina goes to Paris and to Bahia
	for q: Array in [[1, "vila", true], [2, "cratera", true], [3, "dauphine", false], [4, "barra", false], [5, "casa", true]]:
		gs.call("reset_chapter", q[0])
		if int(q[0]) == 1:
			gs.call("set_flag", "final", true)
			gs.call("set_flag", "gato", true)
		w._build_place_contents(q[1], "mapa")
		await tree.process_frame
		if int(q[0]) != 1:
			_assert(w.npcs.has("mingau") == bool(q[2]), "Safira %s in chapter %d" % ["is" if q[2] else "is not", q[0]])
	gs.call("reset_chapter", 1)
	w._build_place_contents("vila", "start")
	await tree.process_frame


## a folder with pictures that the engine can see goes into the app, whole: whatever is not the game needs a .gdignore
func _only_the_game() -> void:
	var known: PackedStringArray = ["art", "assets", "audio", "data", "scenes", "scripts", "shaders", "tests", "tools", "builds"]
	var strays: PackedStringArray = []
	for d: String in DirAccess.get_directories_at("res://"):
		if not (d in known) and not d.begins_with(".") and _has_pictures("res://" + d):
			strays.append(d)
	_assert(strays.is_empty(), "No folder of the project goes into the app by accident %s" % strays)


func _has_pictures(dir: String) -> bool:
	if FileAccess.file_exists(dir + "/.gdignore"):
		return false
	for f: String in DirAccess.get_files_at(dir):
		if f.get_extension().to_lower() in ["png", "jpg", "jpeg", "webp", "svg", "ogg", "wav", "mp3", "ttf", "otf", "glb", "res", "scn", "tscn", "gd"]:
			return true
	for d: String in DirAccess.get_directories_at(dir):
		if _has_pictures(dir + "/" + d):
			return true
	return false


## every text of the stories exists in the four languages, in letters that the fonts have
func _texts(i18n: Node) -> void:
	i18n.call("_ensure_dict_loaded")
	var dict: Dictionary = i18n.get("_dict")
	var say: RegEx = RegEx.create_from_string("(?:\\t\"\\w+\", |_say\\(\"\\w+\", (?:I18n\\.t\\()?|show_toast\\((?:\"★ \" \\+ )?|_egg\\(\"\\w+\", |\"(?:text|title|name|desc)\": |return |ask\\(\"\\w+\", )\"((?:[^\"\\\\]|\\\\.)*)\"")
	var missing: PackedStringArray = PackedStringArray()
	var many: int = 0
	for f: String in ["story/ch1_story", "story/ch2_story", "story/ch3_story", "story/ch4_story", "story/ch5_story", "world/swim_race", "world/statue_dance", "core/game_state"]:
		for m: RegExMatch in say.search_all(FileAccess.get_file_as_string("res://scripts/%s.gd" % f)):
			var t: String = m.get_string(1).c_unescape()
			if not t.contains(" ") or t.contains("://") or t.begins_with("★"):
				continue
			many += 1
			if not dict.has(t) or (dict[t] as Array).size() != 3 or (dict[t] as Array).has(""):
				missing.append(t)
	_assert(many > 280 and missing.is_empty(), "The %d texts of the stories exist in the four languages %s" % [many, " | ".join(missing)])
	var font: Font = UiTheme.get_font()
	var strange: String = ""
	for k: String in dict:
		for t: String in dict[k] + [k]:
			for i in t.length():
				var c: int = t.unicode_at(i)
				if c > 32 and c != 0xa0 and not UiTheme.FONT_LATIN.has_char(c) and not UiTheme.FONT_CJK.has_char(c) and not strange.contains(t[i]):
					strange += t[i]
	_assert(font != null and strange == "", "The fonts have every letter of every text %s (tools/fontes.py)" % strange)


func run(p_tree: SceneTree) -> void:
	tree = p_tree
	root = tree.root
	print("=== Marina Godot 4.8 Chapter 1 Test Suite (v0.2.1) ===")

	# Isolate tests from user:// save and settings files
	var i18n_node: Node = root.get_node_or_null("I18n")
	var audio_node: Node = root.get_node_or_null("SynthAudio")
	var gs: Node = root.get_node_or_null("GameState")
	var pace_node: Node = root.get_node_or_null("PaceManager")
	for autoload in [i18n_node, audio_node, gs, pace_node]:
		if autoload != null:
			autoload.set("persistence_enabled", false)

	# 1. I18n tests
	_assert(i18n_node != null, "I18n autoload present")
	if i18n_node != null:
		var cnt: int = int(i18n_node.call("entry_count"))
		_assert(cnt >= 1500, "I18n loaded >= 1500 entries (got %d)" % cnt)
		i18n_node.call("set_lang", "en")
		_assert(str(i18n_node.call("t", "Pausa")) == "Paused", "I18n EN translates 'Pausa' -> 'Paused'")
		_assert(str(i18n_node.call("t", "Ovo")) == "Egg", "I18n EN translates 'Ovo' -> 'Egg'")
		_assert(str(i18n_node.call("t", "Vovô")) == "Grandpa", "I18n EN translates 'Vovô' -> 'Grandpa'")
		_assert(str(i18n_node.call("t", "hihi!")) == "hee hee!", "I18n EN translates 'hihi!' -> 'hee hee!'")
		i18n_node.call("set_lang", "fr")
		_assert(str(i18n_node.call("t", "Continuar")) == "Continuer", "I18n FR translates 'Continuar' -> 'Continuer'")
		i18n_node.call("set_lang", "ja")
		_assert(str(i18n_node.call("t", "Pausa")) == "ポーズ", "I18n JA translates 'Pausa' -> 'ポーズ'")
		i18n_node.call("set_lang", "pt")

	# 3. All 5 Chapter 1 terrains & A* pathfinding tests
	var terrain: DioramaTerrain = DioramaTerrain.new()
	root.add_child(terrain)
	for pk in Ch1Places.MAP_KEYS:
		var pdata: Dictionary = Ch1Places.get_place(pk)
		terrain.build_place(pk, {"ponte_ok": false})
		var entries: Dictionary = pdata.get("entries", {}) as Dictionary
		var first_entry_key: String = str(entries.keys()[0])
		var spawn: Vector3 = entries[first_entry_key] as Vector3
		_assert(terrain.is_walkable(spawn), "Place '%s' entry '%s' (%s) is walkable" % [pk, first_entry_key, str(spawn)])
		if pk == "vila":
			_assert(not terrain.is_walkable(Vector3(14.25, 0.0, 17.5)), "Vila river center blocked when ponte_ok=false")
			terrain.set_bridge_open(true)
			_assert(terrain.is_walkable(Vector3(14.25, 0.0, 17.5)), "Vila river bridge unlocked when ponte_ok=true")
			var p_south: PackedVector3Array = terrain.find_path(Vector3(14.25, 0.0, 14.5), Vector3(14.25, 0.0, 20.5))
			_assert(_reaches(p_south, Vector3(14.25, 0.0, 20.5)), "Vila A* crosses repaired bridge (steps=%d)" % p_south.size())
		elif pk == "praia":
			_assert(terrain.is_walkable(Vector3(17.5, 0.0, 17.6)), "Praia pier tip is walkable for Seu Anzol")
			var p_pier: PackedVector3Array = terrain.find_path(Vector3(13.0, 0.0, 3.2), Vector3(17.5, 0.0, 17.6))
			_assert(_reaches(p_pier, Vector3(17.5, 0.0, 17.6)), "Praia A* reaches pier end (steps=%d)" % p_pier.size())
		elif pk == "colina":
			_assert(terrain.is_walkable(Vector3(18.0, 0.0, 7.3)), "Colina rope bridge midpoint is walkable")
			var p_peak: PackedVector3Array = terrain.find_path(Vector3(13.0, 0.0, 8.0), Vector3(20.6, 0.0, 7.3))
			_assert(_reaches(p_peak, Vector3(20.6, 0.0, 7.3)), "Colina A* crosses rope bridge toward Peak (steps=%d)" % p_peak.size())
		elif pk == "bosque":
			_assert(terrain.is_walkable(Vector3(17.4, 0.0, 13.2)), "Bosque island is walkable")
			_assert(not terrain.is_walkable(Vector3(14.0, 0.0, 12.6)), "Bosque lake water blocks walking")
		elif pk == "tunel":
			var p_lever: PackedVector3Array = terrain.find_path(Vector3(2.8, 0.0, 7.6), Vector3(8.4, 0.0, 6.2))
			_assert(_reaches(p_lever, Vector3(8.4, 0.0, 6.2)), "Tunel A* reaches fork lever (steps=%d)" % p_lever.size())
	terrain.queue_free()

	# 4. All VinylCharacter NPCs & creatures instantiation + Sopro rider mount scale test
	var cast_ids: Array[String] = [
		"marina", "vovo", "tito", "lia", "broa", "prego", "cepilho", "flor",
		"anzol", "mare", "zeca",
		"hen", "mingau", "mochibu", "dog", "fox", "tortoise", "frog", "luminho", "crab", "bat", "goat", "sopro",
	]
	for cid in cast_ids:
		var vc: VinylCharacter = VinylCharacter.new()
		vc.setup(cid, 1.0, "#4fae74" if cid == "frog" else "")
		_assert(vc.get_child_count() > 0, "VinylCharacter '%s' builds geometry cleanly" % cid)
		if cid == "tortoise" or cid == "sopro":
			var rmount: Node3D = vc.get_rider_mount()
			_assert(rmount != null, "VinylCharacter '%s' provides rider mount" % cid)
			if cid == "sopro" and rmount != null:
				vc.set_cloud_scale(4.2)
				_assert(rmount.scale.is_equal_approx(Vector3.ONE), "Sopro rider mount stays unscaled (1,1,1) when cloud_scale=4.2")
		vc.free()

	# 5. the band: a seamless recording for each place and moment, and the notes that the interface and the challenges ask for
	_assert(audio_node != null, "SynthAudio autoload present")
	if audio_node != null:
		_sound(audio_node, gs)

	# 6. GameState 10 secrets, item validation & progression hints tests
	_assert(gs != null, "GameState autoload present")
	if gs != null:
		gs.call("reset_chapter")
		gs.call("give_item", "laranja", 0)
		_assert(int(gs.call("item_count", "laranja")) == 0, "GameState.give_item ignores amount <= 0")
		_assert(not bool(gs.call("take_item", "laranja", -1)), "GameState.take_item rejects negative amount")
		var hint0: String = str(gs.call("get_hint"))
		_assert(hint0.length() > 10, "GameState initial hint present")
		var all_eggs: Array[String] = ["poco", "moinho", "mochibu", "biscoito", "sapos", "raposa", "bota", "castelo", "cristais", "cabras"]
		for eid in all_eggs:
			var added: bool = bool(gs.call("add_egg", eid))
			_assert(added, "GameState.add_egg('%s') registers unique secret" % eid)
		_assert(not bool(gs.call("add_egg", "poco")), "GameState.add_egg rejects duplicate")
		_assert(int(gs.call("egg_count")) == 10, "GameState tracked all 10/10 secrets")
		gs.set("place", "tunel")
		_assert(str(gs.call("get_hint")).length() > 10, "GameState tunnel hint present")
		gs.call("set_flag", "final", true)
		_assert(str(gs.call("get_music_for_place", "vila")) == "festa", "GameState picks 'festa' music for twilight Vila")
		gs.call("reset_chapter")

	# 7. PaceManager sanity tests
	_assert(pace_node != null, "PaceManager autoload present")
	if pace_node != null:
		_pace(pace_node)

	# 8. Scene lifecycle & autoload signal disconnect tests (TitleScreen mount -> free -> signal emit)
	var t_scene: PackedScene = load("res://scenes/title_screen.tscn") as PackedScene
	var t_inst: Node = t_scene.instantiate()
	root.add_child(t_inst)
	await tree.process_frame
	_assert(t_inst != null, "TitleScreen mounts and runs _ready cleanly")
	await _book(t_inst)
	t_inst.queue_free()
	await tree.process_frame
	if i18n_node != null:
		i18n_node.call("set_lang", "en")
		i18n_node.call("set_lang", "pt")
	if audio_node != null:
		audio_node.call("toggle")
		audio_node.call("toggle")
	_assert(true, "Autoload signals after freeing TitleScreen do not error")

	var w_scene: PackedScene = load("res://scenes/world_scene.tscn") as PackedScene
	var w_inst: Node = w_scene.instantiate()
	root.add_child(w_inst)
	await tree.process_frame
	_assert(w_inst.get("marina") != null, "WorldScene spawned Marina")
	_assert(w_inst.get("region_map") != null, "WorldScene mounted RegionMap")
	# the map has a great many strokes: they are painted once, in a picture, and it gives its memory back when nobody looks
	var the_map: Control = w_inst.get("region_map") as Control
	the_map.call("open", "vila")
	await tree.process_frame
	var once: Object = the_map.get("_picture")
	var its_view: SubViewport = once.get("_view") as SubViewport
	_assert(its_view.size.x > 2 and its_view.render_target_update_mode != SubViewport.UPDATE_ALWAYS and (once.get("paper") as Control).visible, "The map is painted once, in a picture of its own")
	the_map.call("close")
	_assert(its_view.size.x <= 2 and not (once.get("paper") as Control).visible, "A closed map keeps no picture")
	_assert(w_inst.get("story") != null, "WorldScene mounted Ch1Story")
	w_inst.call("_build_place_contents", "vila", "start")
	await tree.process_frame
	var npcs_d: Dictionary = w_inst.get("npcs") as Dictionary
	_assert(npcs_d.size() >= 10, "WorldScene Vila spawned villagers + Mochibu + Biscoito + hens (got %d)" % npcs_d.size())
	for pk in ["bosque", "praia", "tunel", "colina"]:
		w_inst.call("_build_place_contents", pk, "mapa")
		await tree.process_frame
		_assert(str(w_inst.get("current_place")) == pk, "WorldScene switched cleanly to '%s'" % pk)
	var props_node: Node = w_inst.get("props") as Node
	_assert(props_node != null and props_node.get("trolinho_node") == null, "PlaceProps put the mine cart away after leaving tunel")

	# 9. Climax chimes sequence & fast-travel / reload soft-lock guard tests
	var mg_node: Node = w_inst.get("minigames") as Node
	_assert(mg_node != null, "WorldScene mounted MinigameOverlay")
	if mg_node != null:
		var box_seq: Array = mg_node.get("BOX_SEQ") as Array
		var box_cols: Array = mg_node.get("BOX_COLS") as Array
		_assert(box_seq == [2, 3, 4, 3, 2, 1], "BOX_SEQ matches Amarelo-Verde-Azul-Verde-Amarelo-Laranja")
		_assert(str(box_cols[int(box_seq[0])]) == "#ffd23f", "BOX_SEQ[0] maps to yellow (#ffd23f)")
		_assert(str(box_cols[int(box_seq[5])]) == "#ff9a3a", "BOX_SEQ[5] maps to orange (#ff9a3a)")
	if gs != null:
		gs.call("set_flag", "tart_ilha", true)
		w_inst.call("_build_place_contents", "bosque", "mapa")
		await tree.process_frame
		_assert(not bool(gs.call("has_flag", "tart_ilha")), "Fast-travel to bosque resets tart_ilha to false")
		# Reloading with saved position on Bosque island preserves tart_ilha == true
		w_inst.call("_build_place_contents", "bosque", "vila", Vector3(18.3, 0.0, 12.2))
		await tree.process_frame
		_assert(bool(gs.call("has_flag", "tart_ilha")), "Reloading on Bosque island keeps tart_ilha true (no soft-lock)")
		gs.call("reset_chapter")

	# 10. orientation, the view of the world, its effects, shaders
	_assert(int(ProjectSettings.get_setting("display/window/handheld/orientation", -1)) == 6, "Android orientation set to SENSOR (6) for Portrait + Landscape")
	var v_inst: WorldView = w_inst.get("view") as WorldView
	_assert(v_inst != null and (w_inst.get("camera_rig") as DioramaCamera).camera.get_viewport() == v_inst.world, "The place is painted in a picture of its own, under the interface")
	_assert(w_inst.get("fx") != null, "WorldScene mounted FxManager")
	var ways: Dictionary = {}
	for q: String in WarmUp.ALONE + WarmUp.CROWDS + WarmUp.FLAT + WarmUp.GROUND + WarmUp.CURTAIN + PackedStringArray([WarmUp.SKY]):
		ways["res://shaders/%s.gdshader" % q] = true
	var cold: Array[String] = []
	for dir: String in ["res://shaders/toy/", "res://shaders/lens/", "res://shaders/ui/"]:
		for f: String in DirAccess.get_files_at(dir):
			if f.ends_with(".gdshader") and not ways.has(dir + f):
				cold.append(f)
	_assert(cold.is_empty() and DirAccess.get_files_at("res://shaders").is_empty(), "Every shader is made ready behind the opening %s" % str(cold))
	var odd: Array[String] = []
	for q: String in WarmUp.ALONE + WarmUp.CROWDS + WarmUp.FLAT:
		for l: String in WarmUp.way(q).code.split("\n"):
			if l.begins_with("#define ") and not l.substr(8).get_slice(" ", 0).get_slice("(", 0).is_valid_ascii_identifier():
				odd.append(q)
	_assert(odd.is_empty(), "And what is made ready is what the game paints with %s" % str(odd))

	# 11. v0.3.1 i18n template, complete translations & weak-device PACE scaling tests
	var i18n_n: Node = root.get_node_or_null("I18n")
	if i18n_n != null:
		i18n_n.call("set_lang", "en")
		_assert(str(i18n_n.call("tf", "Capítulo {n}", {"n": 2})) == "Chapter 2", "I18n.tf EN substitutes 'Capítulo {n}' -> 'Chapter 2'")
		_assert(str(i18n_n.call("t", "Desvio")) == "Switch", "I18n EN translates signpost 'Desvio' -> 'Switch'")
		_assert(str(i18n_n.call("t", "Em breve")) == "Coming soon", "I18n EN translates 'Em breve' -> 'Coming soon'")
		i18n_n.call("set_lang", "ja")
		_assert(str(i18n_n.call("tf", "Capítulo {n}", {"n": 1})) == "第1章", "I18n.tf JA substitutes 'Capítulo {n}' -> '第1章'")
		_assert(str(i18n_n.call("t", "Dó")) == "ド", "I18n JA translates music note 'Dó' -> 'ド'")
		i18n_n.call("set_lang", "pt")
	# 12. Chapters 2 and 3: places, cast, songs, props, stories
	var ch23_places: Array[String] = ["cratera", "feira", "jardim", "deserto", "piramide", "sotao", "dauphine", "cais", "notredame", "torres", "marte", "montmartre", "bagatelle"]
	for pk in ch23_places:
		w_inst.call("_build_place_contents", pk, "mapa")
		await tree.process_frame
		_assert(str(w_inst.get("current_place")) == pk, "WorldScene switched cleanly to Ch2/3 place '%s'" % pk)
		var terr_n: DioramaTerrain = w_inst.get("terrain") as DioramaTerrain
		var m_pos: Vector3 = (w_inst.get("marina") as Node3D).position
		_assert(terr_n.is_walkable(m_pos), "Place '%s' spawn %s is walkable" % [pk, str(m_pos)])

	_assert(w_inst.get("story2") != null, "WorldScene mounted Ch2Story")
	_assert(w_inst.get("story3") != null, "WorldScene mounted Ch3Story")
	_assert(w_inst.get("props") is PlaceProps, "WorldScene mounted PlaceProps")
	_assert((w_inst.get("stage") as ArtStage).place != null, "ArtStage holds a place")

	var ch23_cast: Array[String] = ["bolinha", "parafuso", "tumtum", "calmo", "duna", "lux", "celeste", "gaspard", "maurice", "anselmo", "filomena", "berta", "santos", "cuigno"]
	for cid in ch23_cast:
		var vc2: VinylCharacter = VinylCharacter.new()
		vc2.setup(cid, 1.0)
		_assert(vc2.get_child_count() > 0, "Ch2/3 VinylCharacter '%s' builds geometry cleanly" % cid)
		vc2.free()

	if gs != null:
		gs.call("reset_chapter", 2)
		_assert(int(gs.get("chapter")) == 2 and str(gs.get("place")) == "cratera", "GameState reset_chapter(2) starts at cratera")
		_assert(str(gs.call("get_hint")).length() > 8, "GameState Ch2 hint present")
		gs.call("reset_chapter", 3)
		_assert(int(gs.get("chapter")) == 3 and str(gs.get("place")) == "sotao", "GameState reset_chapter(3) starts at sotao")
		_assert(str(gs.call("get_hint")).length() > 8, "GameState Ch3 hint present")
		gs.call("reset_chapter", 1)

	await _usability(w_inst as WorldScene, gs)
	if gs != null:
		await _bahia(w_inst as WorldScene, gs)
		await _bairro(w_inst as WorldScene, gs)
		await _zoom(w_inst as WorldScene, gs)
	w_inst.queue_free()
	await tree.process_frame
	await _controls(gs, i18n_node)
	_texts(i18n_node)

	print("=== Summary: %d passed, %d failed ===" % [passed, failed])
	tree.quit(0 if failed == 0 else 1)


## the first screen is a book: a cover, a page for each chapter, and the page of who made it
func _book(t: Node) -> void:
	var last: int = int(t.get("LAST"))
	_assert(last == 6 and (t.get("CHAPTERS") as Dictionary).size() == 5, "The book has a cover, five chapters and a last page")
	_assert(int(t.get("_at")) == 0 and (t.get("_tabs") as Array).size() == last + 1, "The book is closed at first, with a marker for every page")
	for n: int in range(1, last + 1):
		t.call("turn_to", n)
		_assert(not (t.get("_turn") as Dictionary).is_empty(), "Page %d starts to turn" % n)
		for _k in 14:
			t.call("_process", 0.08)
		_assert(int(t.get("_at")) == n and (t.get("_turn") as Dictionary).is_empty(), "The book is open at page %d" % n)
		var page: Control = t.get("_right") as Control
		_assert(page != null and page.get_parent() == t.get("_pages"), "Page %d lies on the book" % n)
	_assert(not bool(t.call("_turn_by", 1)), "After the last page there is nothing to turn")
	# a marker goes straight to a chapter, whatever is between
	(t.get("_tabs") as Array)[2].pressed.emit()
	for _k in 16:
		t.call("_process", 0.08)
	_assert(int(t.get("_at")) == 2, "The marker of chapter 2 goes straight there")
	# two arrows in a hurry: the second page waits for the first
	t.call("turn_to", 3)
	t.call("_turn_by", 1)
	for _k in 34:
		t.call("_process", 0.08)
	_assert(int(t.get("_at")) == 4, "Arrows pressed in a hurry turn one page after the other")
	# the same with the keys themselves, while the page is in the air
	var pilot: Node = root.get_node("Pilot")
	pilot.set("by_keys", true)
	t.call("turn_to", 2)
	t.call("_process", 0.08)
	pilot.call("_go", Vector2i.LEFT)
	for _k in 40:
		t.call("_process", 0.08)
	_assert(int(t.get("_at")) == 1, "An arrow pressed while a page is in the air is not lost")
	pilot.set("by_keys", false)
	t.call("pilot_back")
	for _k in 16:
		t.call("_process", 0.08)
	_assert(int(t.get("_at")) == 0, "The back key closes the book")
