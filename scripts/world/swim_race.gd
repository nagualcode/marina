class_name SwimRace
extends Control
## The race in the sea (chapter 4). Marina swims by herself; whoever plays gives her the strokes and the way:
##   - a ring closes around her in time with the song: a touch (or the main key) when it closes is a good stroke;
##   - a touch above or below her, or the arrows, takes her to that side of the lane: starfish give breath, logs and
##     jellyfish take it away, and the current carries her.
## The first time, half way along, somebody very small needs help, and then nobody minds who is ahead.
## Nobody loses here: every race ends at the arch, with a time and some stars.

signal _arrived()

const LANES: Dictionary = {"kaue": 5.7, "marina": 7.9, "iara": 10.1}
const SIDE: float = 0.62                 ## from the middle of the lane to each side
const FROM: float = 8.5
const SHORE: float = 67.9                ## the last beach: from here on one runs
const CHEST: float = 0.46             ## how deep one stands in the water when one only floats
const GOAL: float = 70.6
const NET: float = 37.6                  ## where the baby turtle is caught
const SEA: float = -0.47
const BEAT: float = 1.2                  ## one closing of the ring: two beats of the song, one turn of both arms
const GOOD: float = 0.30                 ## how far from the beat a stroke may fall (seconds) and still be a good one
const PERFECT: float = 0.15
const PULLS: int = 6                     ## how many tugs free the turtle

var hud: GameHUD
var marina: VinylCharacter
var camera: DioramaCamera
var terrain: DioramaTerrain
var fx: FxManager
var on: bool = false

var _story: bool = true
var _swim: bool = false                  ## she is swimming; between that there are words
var _pull: int = -1                      ## tugs given to the net; -1: no net now
var _t: float = 0.0
var _race_t: float = 0.0
var _x: float = FROM
var _side: int = 0
var _z: float = 7.9
var _v: float = 0.0
var _push: float = 0.0
var _slow: float = 0.0
var _carried: float = 0.0
var _stars: int = 0
var _many: int = 0
var _last_beat: int = -1
var _good: int = 0
var _row: int = 0                        ## good strokes one after the other: they climb the scale of the song
var _things: Array[Dictionary] = []      ## {what, x, side, node, taken}
var _mates: Dictionary = {}              ## iara, kaue: {body, x, v}
var _pingo: VinylCharacter
var _mother: VinylCharacter
var _net: MeshInstance3D
var _dolphin: VinylCharacter
var _dolphin_t: float = 0.0
var _home: Node3D
var _eye: Node3D
var _words: Array = []                   ## [text, where, when, colour]
var _flash: float = -9.0
var _flash_good: bool = false
var _fish: bool = false
var _done: bool = false
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	name = "SwimRace"
	top_level = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_to_group(Pilot.GROUP)
	visible = false
	set_process(false)


# ---------- without a finger ----------
func pilot_level() -> int:
	return 10 if on and (_swim or _pull >= 0) else 0


func pilot_choices() -> Array[Dictionary]:
	return [] as Array[Dictionary]


func pilot_act() -> bool:
	_stroke()
	return true


func pilot_back() -> void:
	hud.open_menu()


# ---------- from the start to the arch ----------
## with the story (the first time) or only for the joy of it. Gives back {time, stars, many, place}
func run(with_story: bool) -> Dictionary:
	_story = with_story
	_set_out()
	on = true
	size = get_viewport_rect().size
	visible = true
	set_process(true)
	hud.allow_map(false)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var now: float = SynthAudio.song_clock()
	_t = fposmod(now, BEAT) if now >= 0.0 else 0.0
	for n in [3, 2, 1]:                       # counted on the beat of the song
		await get_tree().create_timer(maxf(0.05, 0.6 - fposmod(_t, 0.6))).timeout
		_say_here(str(n), marina.position + Vector3(1.2, 1.2, 0.0), Color("#ffd23f"))
		SynthAudio.play_sfx("tick")
	await get_tree().create_timer(maxf(0.05, 0.6 - fposmod(_t, 0.6))).timeout
	_say_here(I18n.t("Já!"), marina.position + Vector3(1.2, 1.2, 0.0), Color("#ff5f7e"))
	SynthAudio.play_sfx("splash")
	_swim = true
	await _arrived
	_swim = false
	await get_tree().create_timer(1.9).timeout
	var out: Dictionary = {"time": _race_t, "stars": _stars, "many": _many, "place": _place()}
	_clear()
	return out


func _set_out() -> void:
	_rng.seed = 41
	_home = Node3D.new()
	_home.name = "RaceThings"
	marina.get_parent().add_child(_home)
	_eye = Node3D.new()
	_home.add_child(_eye)
	_x = FROM
	_side = 0
	_z = LANES["marina"]
	_v = 0.0
	_push = 0.0
	_slow = 0.0
	_race_t = 0.0
	_stars = 0
	_done = false
	_fish = false
	_pull = -1
	_last_beat = -1
	_row = 0
	_good = 0
	_words.clear()
	_things.clear()
	marina.wear("marina6")
	marina.mode = "swim"
	marina.mood = "happy"
	marina.target_yaw = PI * 0.5
	marina.rotation.y = PI * 0.5
	marina.position = Vector3(_x, SEA, _z)
	for who: String in ["iara", "kaue"]:
		var b: VinylCharacter = VinylCharacter.new()
		b.setup(who, 2.3 if who == "iara" else 4.1)
		b.mode = "swim"
		_home.add_child(b)
		b.target_yaw = PI * 0.5
		b.rotation.y = PI * 0.5
		b.position = Vector3(FROM, SEA, LANES[who])
		_mates[who] = {"body": b, "x": FROM, "v": 0.0}
	_dolphin = VinylCharacter.new()
	_dolphin.setup("golfinho", 1.0)
	_dolphin.visible = false
	_home.add_child(_dolphin)
	_dolphin_t = 0.0
	# what floats in her lane: always the same sea, so that one can learn it
	var x: float = 12.2
	var k: int = 0
	_many = 0
	while x < SHORE - 2.4:
		if not (_story and absf(x - NET) < 3.4):
			var s: int = [0, 1, -1, 1, 0, -1][k % 6]
			match k % 5:
				0, 2:
					_float("estrela", x, s)
				1:
					_float("estrela", x, s)
					_float("tronco" if k % 2 == 0 else "agua_viva", x + 0.2, -s if s != 0 else 1)
				3:
					_float("corrente", x, s)
					_float("estrela", x + 1.3, s)
				4:
					_float("agua_viva" if k % 2 == 0 else "tronco", x, s)
					_float("estrela", x + 0.1, 1 if s <= 0 else -1)
		x += 3.1
		k += 1
	if _story:
		_pingo = VinylCharacter.new()
		_pingo.setup("pingo", 0.4)
		_home.add_child(_pingo)
		_pingo.position = Vector3(NET + 0.95, SEA, LANES["marina"])
		_pingo.target_yaw = -PI * 0.5
		_pingo.rotation.y = -PI * 0.5
		_net = ToyModels.toy("rede")
		_net.position = _pingo.position + Vector3(0.0, 0.13, 0.0)
		_home.add_child(_net)
	camera.follow_target = _eye
	camera.follow_enabled = true
	camera.reset_pan()
	_eye.position = Vector3(_x + 1.9, 0.0, _z)


func _float(what: String, x: float, side: int) -> void:
	var n: MeshInstance3D = ToyModels.toy(what)
	if n == null:
		return
	n.position = Vector3(x, SEA + (0.3 if what == "estrela" else 0.04), LANES["marina"] + side * SIDE)
	n.rotation.y = 0.0 if what == "corrente" else _rng.randf_range(-0.5, 0.5)
	n.scale = Vector3.ONE * (0.92 if what == "tronco" else 1.0)
	_home.add_child(n)
	if what == "estrela":
		_many += 1
	_things.append({"what": what, "x": x, "side": side, "node": n, "taken": false})


func _clear() -> void:
	on = false
	hud.allow_map(true)
	visible = false
	set_process(false)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if is_instance_valid(_home):
		_home.queue_free()
	_home = null
	_mates.clear()
	_things.clear()
	_pingo = null
	_mother = null
	_net = null
	marina.mode = "idle"
	marina.mood = "normal"
	camera.follow_target = marina


# ---------- what the hand asks ----------
func _gui_input(event: InputEvent) -> void:
	if not on or not (event is InputEventMouseButton):
		return
	var b: InputEventMouseButton = event as InputEventMouseButton
	if not b.pressed or b.button_index != MOUSE_BUTTON_LEFT:
		return
	accept_event()
	if _swim:
		var w: Variant = camera.project_ray_to_ground(b.position, SEA)
		if w is Vector3:
			var off: float = (w as Vector3).z - _z
			if absf(off) > 0.42:
				_go_side(signi(int(signf(off))))
	_stroke()


func _go_side(d: int) -> void:
	var was: int = _side
	_side = clampi(_side + d, -1, 1)
	if _side != was:
		SynthAudio.play_note("swish", 60, 0.5)


## how far we are from the closing of the ring, in seconds (before: negative)
func _off_beat() -> float:
	var p: float = fposmod(_t, BEAT)
	return p if p < BEAT * 0.5 else p - BEAT


func _stroke() -> void:
	if _pull >= 0:
		_tug()
		return
	if not _swim or _x > SHORE:
		return
	var beat: int = int(roundf(_t / BEAT))
	var off: float = absf(_off_beat())
	if beat == _last_beat:
		return
	if off <= GOOD:
		_last_beat = beat
		var best: bool = off <= PERFECT
		_push = minf(_push + (0.62 if best else 0.4), 1.2)
		_flash = _t
		_flash_good = true
		var step: int = _row % 8 if _row % 16 < 8 else 8 - _row % 8
		_row += 1
		_good += 1
		SynthAudio.play_note("bell" if best else "kal", SynthAudio.degree([1, 2, 3, 5, 6][step % 5], 1 + floori(step / 5.0)), 0.4 if best else 0.55)
		if fx != null:
			fx.splash(marina.position + Vector3(0.5, 0.1, 0.25))
		if best:
			_say_here(I18n.t(["Isso!", "Perfeito!", "Que braçada!"][beat % 3]), marina.position + Vector3(0.1, 0.9, 0.0), Color("#ffe27a"))
	else:
		_push = minf(_push + 0.08, 1.2)
		_row = 0
		_flash = _t
		_flash_good = false
		SynthAudio.play_note("swish", 60, 0.5)


func _tug() -> void:
	_pull += 1
	SynthAudio.play_sfx("shake")
	if is_instance_valid(_net):
		var tw: Tween = _net.create_tween()
		tw.tween_property(_net, "position:x", _net.position.x - 0.1, 0.07)
		tw.tween_property(_net, "position:x", _net.position.x, 0.12)
	if fx != null:
		fx.splash(marina.position + Vector3(0.6, 0.1, 0.0))


# ---------- the sea goes by ----------
func _process(delta: float) -> void:
	if not on:
		return
	size = get_viewport_rect().size
	queue_redraw()
	if hud.is_modal_open() and _swim:         # the pause card: the sea waits
		return
	_t += delta
	var now: float = SynthAudio.song_clock()
	if now >= 0.0:                            # the ring belongs to the drums: it never drifts away from them
		var off: float = fposmod(now - _t + BEAT * 0.5, BEAT) - BEAT * 0.5
		_t += clampf(off, -0.12 * delta, 0.12 * delta)
	if _swim:
		_race_t += delta
		for q: Array in [["go_up", -1], ["go_right", -1], ["go_down", 1], ["go_left", 1]]:
			if Input.is_action_just_pressed(q[0]):
				_go_side(q[1])
		_advance(delta)
	_z = lerpf(_z, LANES["marina"] + _side * SIDE, 1.0 - exp(-delta * 5.0))
	marina.position = Vector3(_x, _level(_x, _z, 0.0) - _sunk(marina, delta), _z)
	marina.rotation.x = 0.0
	if _swim:
		marina.mode = "run" if _x > SHORE else "swim"
	marina.target_yaw = PI * 0.5 - clampf((LANES["marina"] + _side * SIDE - _z) * 0.9, -0.5, 0.5)
	_others(delta)
	_leap(delta)
	_eye.position = _eye.position.lerp(Vector3(_x + (1.9 if _swim else 0.5), 0.0, lerpf(LANES["marina"], _z, 0.4)), 1.0 - exp(-delta * 5.0))
	if _swim and _x < SHORE and _t - fposmod(_t, 0.6) > _t - delta and fx != null:      # hands that enter the water
		fx.splash(marina.position + Vector3(0.62, 0.06, 0.2 if int(_t / 0.6) % 2 == 0 else -0.2))


## how high a body goes at this point: on the water, or on the sand of the beach
func _level(x: float, z: float, other: float) -> float:
	var sea: float = SEA + sin(_t * 2.6 + other) * 0.02
	if x < SHORE - 0.4 or terrain == null:
		return sea
	return maxf(sea, terrain.get_ground_y(x, z))


## who floats has the water up to the chest; who swims lies on top of it
func _sunk(b: VinylCharacter, delta: float) -> float:
	var s: float = lerpf(float(b.get_meta("sunk", 0.0)), CHEST if b.mode == "float" else 0.0, 1.0 - exp(-delta * 7.5))
	b.set_meta("sunk", s)
	return s


func _advance(delta: float) -> void:
	_push = maxf(0.0, _push - delta * 0.46)
	_slow = maxf(0.0, _slow - delta)
	_carried = maxf(0.0, _carried - delta)
	var want: float = (0.94 + _push * 0.76) * (0.42 if _slow > 0.0 else 1.0) + (0.8 if _carried > 0.0 else 0.0)
	if is_instance_valid(_mother):
		want += 0.6
	if _x > SHORE:
		want = 2.7
	_v = lerpf(_v, want, 1.0 - exp(-delta * 3.6))
	_x += _v * delta
	for q in _things:
		if bool(q["taken"]) or absf(float(q["x"]) - _x) > (0.95 if q["what"] == "corrente" else 0.42):
			continue
		if absf(LANES["marina"] + float(q["side"]) * SIDE - _z) > 0.4:
			continue
		_touch(q)
	if _story and _pull < 0 and is_instance_valid(_net) and _x > NET - 1.5:
		_v = minf(_v, 0.9)
		if _x > NET - 0.1:
			_rescue()
	if _x >= GOAL and not _done:
		_finish()


func _touch(q: Dictionary) -> void:
	q["taken"] = true
	var n: MeshInstance3D = q["node"]
	match str(q["what"]):
		"estrela":
			_stars += 1
			_push = minf(_push + 0.35, 1.3)
			SynthAudio.play_sfx("catch", _stars)
			if fx != null:
				fx.burst(n.position + Vector3(0, 0.1, 0), 7, ["#ffe27a", "#ffffff", "#ffd23f"], 0.8, 0.6)
			var tw: Tween = n.create_tween().set_parallel(true)
			tw.tween_property(n, "position:y", n.position.y + 0.8, 0.35).set_ease(Tween.EASE_OUT)
			tw.tween_property(n, "scale", Vector3.ONE * 0.05, 0.35)
			tw.chain().tween_callback(n.hide)
		"corrente":
			_carried = 1.25
			SynthAudio.play_sfx("wind")
			_say_here(I18n.t("Correnteza!"), marina.position + Vector3(0.2, 0.9, 0.0), Color("#bff2ff"))
		_:
			_slow = 0.95
			_push = 0.0
			SynthAudio.play_sfx("bonk")
			camera.shake(0.1, 0.25)
			_say_here(I18n.t("Ui! Fez cócegas!" if q["what"] == "agua_viva" else "Opa! Um tronco!"), marina.position + Vector3(0.2, 0.9, 0.0), Color("#ffd0dc"))
			var tb: Tween = n.create_tween()
			tb.tween_property(n, "position:z", n.position.z + (0.5 if float(q["side"]) >= 0.0 else -0.5), 0.6).set_ease(Tween.EASE_OUT)


## Iara keeps close, and Kauê swims fast while there is a fish about
func _others(delta: float) -> void:
	for who: String in _mates:
		var m: Dictionary = _mates[who]
		var b: VinylCharacter = m["body"]
		if not is_instance_valid(b):
			continue
		var v: float = 0.0
		if _swim or _done:
			if who == "iara":
				if _story:
					var ahead: float = (0.7 + 0.9 * sin(_t * 0.42)) if not is_instance_valid(_mother) else 0.12 * sin(_t * 0.9)
					v = clampf(_v + (_x + ahead - float(m["x"])) * 0.9, 0.5, 3.4)
				else:
					v = 1.26 + 0.2 * sin(_t * 0.5)
			else:
				v = (1.14 if not _story else 1.04) + 0.25 * sin(_t * 0.33 + 1.0)
				if absf(float(m["x"]) - 20.5) < 5.0:          # the fish
					v += 0.85
					if not _fish and float(m["x"]) > 15.6:
						_fish = true
						_say_here(I18n.t("UM PEIXE! UM PEIXEEE!"), b.position + Vector3(0.0, 0.95, 0.0), Color("#ffe27a"))
			if float(m["x"]) > SHORE:
				v = 2.5
			if float(m["x"]) > GOAL + 0.25:
				v = 0.0
		m["v"] = lerpf(float(m["v"]), v, 1.0 - exp(-delta * 3.0))
		m["x"] = minf(float(m["x"]) + float(m["v"]) * delta, GOAL + 0.3)
		b.position = Vector3(float(m["x"]), _level(float(m["x"]), LANES[who], b.seed_v) - _sunk(b, delta), LANES[who])
		if float(m["x"]) > SHORE:
			b.mode = "run" if float(m["v"]) > 0.4 else "dance"
	if is_instance_valid(_mother):
		_mother.position = _mother.position.lerp(Vector3(minf(_x - 1.0, SHORE - 2.2), SEA - 0.05, LANES["marina"] + 1.1), 1.0 - exp(-delta * 4.0))
		_pingo.position = _pingo.position.lerp(Vector3(minf(_x + 0.2 + 0.2 * sin(_t * 1.3), SHORE - 1.2), SEA + 0.02, LANES["marina"] - 0.95), 1.0 - exp(-delta * 4.0))


## a dolphin on the far side, every few seconds
func _leap(delta: float) -> void:
	_dolphin_t += delta
	var u: float = fposmod(_dolphin_t, 6.4) / 1.5
	if u > 1.0:
		if _dolphin.visible and fx != null:
			fx.splash(_dolphin.position)
		_dolphin.visible = false
		return
	if not _dolphin.visible:
		_dolphin.visible = true
		_dolphin.set_meta("x", _x + 2.0)
		if fx != null:
			fx.splash(Vector3(_x + 1.4, SEA, 3.0))
	_dolphin.position = Vector3(float(_dolphin.get_meta("x")) - 0.6 + u * 2.6, SEA - 0.25 + sin(u * PI) * 1.25, 3.0)
	_dolphin.target_yaw = PI * 0.5
	_dolphin.rotation = Vector3(0.0, PI * 0.5, 0.0)
	_dolphin.rotate_object_local(Vector3.RIGHT, -cos(u * PI) * 0.95)


# ---------- somebody very small ----------
func _rescue() -> void:
	_swim = false
	_v = 0.0
	_push = 0.0
	marina.mode = "float"
	await hud.say("pingo", "Piu... piiiu...")
	await hud.say("marina", "Tem uma tartaruguinha presa nesta rede! Calma, pequenininha. Eu te ajudo!")
	_pull = 0
	var helped: bool = false
	while _pull < PULLS:
		await get_tree().process_frame
		if not is_inside_tree():
			return
		if _pull >= 3 and not helped:
			helped = true
			var back: Dictionary = _mates["iara"]
			var b: VinylCharacter = back["body"]
			b.mode = "float"
			var tw: Tween = b.create_tween()
			tw.tween_method(func(x: float) -> void: back["x"] = x, float(back["x"]), NET + 1.5, 0.9).set_trans(Tween.TRANS_SINE)
			await tw.finished
			var held: int = _pull
			await hud.say("iara", "Espera, Marina! Eu seguro deste lado. Um, dois e...")
			_pull = held
	_pull = -1
	SynthAudio.play_sfx("lift")
	if fx != null:
		fx.splash(_pingo.position, true)
		fx.heart(_pingo.position + Vector3(0, 0.6, 0))
	_net.queue_free()
	_net = null
	_pingo.mode = "swim"
	_pingo.target_yaw = PI * 0.5
	await hud.say("marina", "Soltou! Vai, pequenininha!")
	_mother = VinylCharacter.new()
	_mother.setup("pingo", 3.0)
	_mother.scale = Vector3.ONE * 2.7
	_mother.mode = "swim"
	_home.add_child(_mother)
	_mother.position = Vector3(_x - 2.4, SEA - 0.5, LANES["marina"] + 1.6)
	_mother.target_yaw = PI * 0.5
	_mother.rotation.y = PI * 0.5
	if fx != null:
		fx.splash(_mother.position + Vector3(0, 0.4, 0), true)
	SynthAudio.play_sfx("splash")
	await get_tree().create_timer(0.7).timeout
	await hud.say("iara", "A mãe dela! E olha: ela trouxe a correnteza junto!")
	(_mates["iara"]["body"] as VinylCharacter).mode = "swim"
	marina.mode = "swim"
	_say_here(I18n.t("Já!"), marina.position + Vector3(1.0, 1.1, 0.0), Color("#ff5f7e"))
	_swim = true


func _place() -> int:
	var p: int = 1
	for who: String in _mates:
		if float(_mates[who]["x"]) > _x + 0.05:
			p += 1
	return p


func _finish() -> void:
	_done = true
	_swim = false
	_x = GOAL + 0.2
	if _story:
		_mates["iara"]["x"] = maxf(float(_mates["iara"]["x"]), GOAL + 0.15)
	marina.mode = "dance"
	marina.mood = "happy2"
	SynthAudio.play_sfx("item")
	_say_here(I18n.t("Chegada!"), marina.position + Vector3(0.4, 1.2, 0.0), Color("#ffd23f"))
	if fx != null:
		for k in 4:
			fx.burst(marina.position + Vector3(0.6 * k - 0.8, 1.0, 0.4 * (k % 2)), 12, ["#ff5f7e", "#ffd23f", "#4fc3e8", "#7fd05a", "#ffffff"], 1.5, 1.2)
	_arrived.emit()


# ---------- the ring, the words, the way that is left ----------
func _say_here(words: String, at: Vector3, col: Color) -> void:
	_words.append([words, at, _t, col])
	if _words.size() > 4:
		_words.pop_front()


func _draw() -> void:
	if not on or hud.is_modal_open():
		return
	var f: Font = UiTheme.get_font()
	var w: float = size.x
	# the way: a line with the three of them and the arch at its end
	var top: float = (18.0 if w > 640.0 else 74.0) + float((PaceManager.layout_info.get("safe_insets", {}) as Dictionary).get("top", 0.0))
	var wide: float = minf(w - 136.0, 400.0)
	var x0: float = (w - wide - 52.0) * 0.5
	draw_style_box(UiTheme.paper(16, 0, 0, 3, UiTheme.COL_CREAM), Rect2(x0 - 18, top - 6, wide + 88, 34))
	draw_line(Vector2(x0, top + 11), Vector2(x0 + wide, top + 11), Color("#bfe6ee"), 6.0, true)
	for q: Array in [["kaue", Color("#3f6fd0")], ["iara", Color("#24a08c")], ["marina", Color("#ee4f3f")]]:
		var at: float = _x if q[0] == "marina" else float((_mates.get(q[0], {}) as Dictionary).get("x", FROM))
		var u: float = clampf((at - FROM) / (GOAL - FROM), 0.0, 1.0)
		draw_circle(Vector2(x0 + wide * u, top + 11), 8.0 if q[0] == "marina" else 6.0, Color.WHITE, true, -1.0, true)
		draw_circle(Vector2(x0 + wide * u, top + 11), 6.2 if q[0] == "marina" else 4.6, q[1], true, -1.0, true)
	draw_string(f, Vector2(x0 + wide + 16.0, top + 18.0), "★", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, UiTheme.COL_GOLD_DARK)
	draw_string(f, Vector2(x0 + wide + 35.0, top + 17.5), str(_stars), HORIZONTAL_ALIGNMENT_LEFT, -1, 17, UiTheme.COL_COCOA)
	if _swim and _x < SHORE:
		var c: Vector2 = camera.to_screen(marina.position + Vector3(0.05, 0.25, 0.0))
		var p: float = fposmod(_t, BEAT) / BEAT
		var r0: float = 46.0
		var r: float = r0 + (1.0 - p) * 52.0
		var near: float = clampf(1.0 - absf(_off_beat()) / GOOD, 0.0, 1.0)
		draw_arc(c, r0, 0.0, TAU, 56, Color(1, 1, 1, 0.55), 3.0, true)
		draw_arc(c, r, 0.0, TAU, 64, Color(Color("#ffe27a") if near > 0.0 else Color.WHITE, 0.3 + 0.6 * p), 3.0 + 3.0 * near, true)
		# the first strokes and the first turns are shown: when, and to which side
		if _good < 4 and near > 0.0:
			var now: String = I18n.t("Agora!")
			var nw: float = f.get_string_size(now, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
			draw_string_outline(f, c + Vector2(-nw * 0.5, r0 + 34.0), now, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, 8, Color(0.36, 0.2, 0.25, near))
			draw_string(f, c + Vector2(-nw * 0.5, r0 + 34.0), now, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1.0, 0.89, 0.48, near))
		if _stars < 4:
			for q: Dictionary in _things:
				if bool(q["taken"]) or str(q["what"]) != "estrela" or float(q["x"]) < _x + 0.3:
					continue
				var to: int = signi(int(q["side"]) - _side)
				if to != 0 and float(q["x"]) < _x + 5.0:
					var u: Vector2 = (camera.to_screen(marina.position + Vector3(0.05, 0.25, float(to))) - c).normalized()
					var v: Vector2 = Vector2(-u.y, u.x)
					var e: Vector2 = c + u * (r0 + 20.0 + 5.0 * absf(sin(_t * 4.0)))
					draw_colored_polygon(PackedVector2Array([e + u * 15.0, e + v * 14.0 - u * 3.0, e - v * 14.0 - u * 3.0]), Color(0.36, 0.2, 0.25, 0.85))
					draw_colored_polygon(PackedVector2Array([e + u * 11.0, e + v * 9.0, e - v * 9.0]), Color("#ffe27a"))
				break
		var fl: float = (_t - _flash) / 0.35
		if fl < 1.0:
			draw_arc(c, r0 + 26.0 * fl, 0.0, TAU, 56, Color(Color("#ffd23f") if _flash_good else Color("#cfe9f0"), 1.0 - fl), 6.0 * (1.0 - fl) + 1.0, true)
	elif _pull >= 0 and is_instance_valid(_net):
		var c: Vector2 = camera.to_screen(_net.global_position + Vector3(0, 0.2, 0))
		draw_arc(c, 44.0, 0.0, TAU, 48, Color(1, 1, 1, 0.5), 5.0, true)
		draw_arc(c, 44.0, -PI * 0.5, -PI * 0.5 + TAU * float(_pull) / PULLS, 48, Color("#ffd23f"), 7.0, true)
		var how: String = I18n.t("Toque várias vezes para soltar a rede!")
		var px: int = 19
		var hw: float = f.get_string_size(how, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		if hw > w - 28.0:
			px = int(float(px) * (w - 28.0) / hw)
			hw = f.get_string_size(how, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		var hp: Vector2 = Vector2(clampf(c.x - hw * 0.5, 14.0, w - hw - 14.0), c.y + 84.0)
		draw_string_outline(f, hp, how, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 8, Color("#5b3b44"))
		draw_string(f, hp, how, HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color("#fff6dc"))
	for q: Array in _words:
		var u: float = (_t - float(q[2])) / 1.1
		if u >= 1.0:
			continue
		var at: Vector2 = camera.to_screen(q[1]) - Vector2(0, 34.0 * u)
		var fs: int = 21
		var ww: float = f.get_string_size(q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		at = Vector2(clampf(at.x - ww * 0.5, 8.0, w - ww - 8.0), maxf(at.y, top + 56.0))
		var a: float = clampf((1.0 - u) * 2.5, 0.0, 1.0)
		draw_string_outline(f, at, q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 8, Color(0.36, 0.2, 0.25, a))
		draw_string(f, at, q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(q[3] as Color, a))
