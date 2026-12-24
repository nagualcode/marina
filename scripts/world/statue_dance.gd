class_name StatueDance
extends Control
## The dance of the statues, at the party of chapter 5. While the trio plays, every touch (or the main key) is a step;
## when the music stops, nobody moves. Whoever moves makes everybody laugh, and the music starts again: nobody loses.

signal _over()

const ROUNDS: int = 3
const STEPS: Array[int] = [5, 6, 7]            ## the least steps of each round before the music may stop
const LONG: Array = [[3.4, 4.6], [2.6, 4.4], [2.2, 5.2]]
const HOLD: Array[float] = [1.7, 2.1, 2.5]     ## how long a statue has to last
const GRACE: float = 0.6                       ## nobody stops at once

var hud: GameHUD
var marina: VinylCharacter
var fx: FxManager
var guests: Array = []
var on: bool = false

var _panel: PanelContainer
var _title: Label
var _words: Label
var _beads: Control
var _playing: bool = false                     ## the music, and so the dance
var _round: int = 0
var _steps: int = 0
var _left: float = 0.0
var _still: float = 0.0
var _caught: bool = false
var _hop: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	name = "StatueDance"
	top_level = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	set_process(false)
	add_to_group(Pilot.GROUP)
	_panel = PanelContainer.new()
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_theme_stylebox_override("panel", UiTheme.paper(22, 20, 8, 5))
	add_child(_panel)
	var v: VBoxContainer = VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 2)
	_panel.add_child(v)
	_title = Label.new()
	_words = Label.new()
	for l: Label in [_title, _words]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.add_theme_font_override("font", UiTheme.get_font())
		v.add_child(l)
	_title.add_theme_font_size_override("font_size", 14)
	_title.add_theme_color_override("font_color", UiTheme.COL_COCOA)
	_words.add_theme_font_size_override("font_size", 21)
	_words.add_theme_color_override("font_color", UiTheme.COL_CORAL)
	_beads = Control.new()
	_beads.custom_minimum_size = Vector2(190, 18)
	_beads.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_beads.draw.connect(_draw_beads)
	v.add_child(_beads)


# ---------- without a finger ----------
func pilot_level() -> int:
	return 10 if on else 0


func pilot_choices() -> Array[Dictionary]:
	return [] as Array[Dictionary]


func pilot_act() -> bool:
	_touch()
	return true


func pilot_back() -> void:
	hud.open_menu()


func _gui_input(event: InputEvent) -> void:
	if not on or not (event is InputEventMouseButton):
		return
	var b: InputEventMouseButton = event as InputEventMouseButton
	if b.pressed and b.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		_touch()


# ---------- the dance ----------
## the wait ends when the last statue was held to the end
func run() -> void:
	_rng.randomize()
	on = true
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	hud.allow_map(false)
	_title.text = I18n.t("Dança das estátuas")
	_round = 0
	set_process(true)
	_strike_up()
	await _over
	SynthAudio.freeze_song(false)
	_everybody(false)
	on = false
	visible = false
	set_process(false)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.allow_map(true)
	marina.mode = "idle"
	marina.mood = "normal"


func _strike_up() -> void:
	_playing = true
	_caught = false
	_steps = 0
	_still = 0.0
	_left = _rng.randf_range(LONG[_round][0], LONG[_round][1])
	SynthAudio.freeze_song(false)
	_everybody(false)
	marina.mode = "dance"
	_say("Toque para dançar!" if _round == 0 else "Dance, dance!")


func _everybody(still: bool) -> void:
	marina.hold_still(still)
	for g: Variant in guests:
		if is_instance_valid(g):
			(g as VinylCharacter).hold_still(still)


func _say(text: String) -> void:
	_words.text = I18n.t(text)
	_hop = 1.0


func _touch() -> void:
	if _playing:
		_steps += 1
		_hop = 1.0
		marina.target_yaw += [1.1, -0.8, 1.6, -1.2][_steps % 4]
		marina.mode = ["dance", "lift", "dance", "wave"][_steps % 4]
		SynthAudio.play_note("vibe", SynthAudio.degree([1, 3, 5, 6, 5, 3, 2][_steps % 7], 1), 0.5)
		if fx != null:
			fx.note(marina.global_position + Vector3(0.0, marina.height + 0.2, 0.0), [Color("#ff5f7e"), Color("#ffd23f"), Color("#4fc3e8"), Color("#7fd05a")][_steps % 4])
	elif not _caught and _still > GRACE:
		_caught = true
		_still = 0.0
		marina.hold_still(false)
		marina.mode = "scared"
		SynthAudio.play_sfx("bad")
		_say("Mexeu! Todo mundo riu. De novo!")


func _process(delta: float) -> void:
	size = get_viewport_rect().size
	_hop = maxf(0.0, _hop - delta * 4.0)
	var want: Vector2 = _panel.get_combined_minimum_size()
	_panel.size = want
	_panel.position = Vector2(roundf((size.x - want.x) * 0.5), roundf(float((PaceManager.layout_info.get("safe_insets", {}) as Dictionary).get("top", 0.0)) + 12.0))
	_panel.pivot_offset = want * 0.5
	_panel.scale = Vector2.ONE * (1.0 + 0.05 * sin(_hop * PI))
	_beads.queue_redraw()
	if hud.is_modal_open():
		return
	if _playing:
		_left -= delta
		if _left <= 0.0 and _steps >= STEPS[_round]:
			_playing = false
			_still = 0.0
			SynthAudio.freeze_song(true)
			_everybody(true)
			_say("ESTÁTUA!")
		return
	_still += delta
	if _caught:
		if _still > 1.5:
			_strike_up()
	elif _still > GRACE + HOLD[_round]:
		SynthAudio.play_sfx("ok")
		_round += 1
		if _round >= ROUNDS:
			_over.emit()
			set_process(false)
		else:
			_strike_up()


## one bead for each statue; the one of now fills with the steps
func _draw_beads() -> void:
	var w: float = _beads.size.x
	for k in ROUNDS:
		var c: Vector2 = Vector2(w * 0.5 + (k - 1) * 34.0, 10.0)
		_beads.draw_circle(c, 9.0, Color("#6d5a80"), true, -1.0, true)
		if k < _round:
			_beads.draw_circle(c, 7.0, UiTheme.COL_CORAL, true, -1.0, true)
			_beads.draw_colored_polygon(UiIcon.star(c, 5.0, 2.3, 0.0), Color.WHITE)
		elif k == _round:
			var u: float = clampf(float(_steps) / float(STEPS[k]), 0.0, 1.0) if _playing else 1.0 - clampf((_still - GRACE) / HOLD[k], 0.0, 1.0)
			_beads.draw_circle(c, maxf(0.6, 7.0 * u), Color("#ffd23f") if _playing else Color("#8fd8f0"), true, -1.0, true)
