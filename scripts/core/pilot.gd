extends Node
## The game without a finger: arrows of a keyboard, a joystick, the remote control of a television.
##
## A remote control has four arrows and a thumb that presses one at a time, so for it there is something between two arrows:
## whoever walks to the right and presses down goes down and to the right for as long as the key is held; down once more, and
## it is straight down. The opposite arrow always turns her round at once.
##
## It knows which hand is playing (on the glass, or on the keys), leads Marina with the arrows, and moves a golden ring
## between the things that can be chosen on whatever is open. The actions are in the Input Map of the project:
## go_left/right/up/down, act (the main key), back (the clever one: opens the menu, closes, gives up), open_map, open_bag,
## zoom_in/zoom_out (closer and further; a remote control has neither).
##
## Whoever has something to choose joins the group "pilot" and answers:
##   pilot_level() -> int                    0 while it is closed; the highest of all gets the keys
##   pilot_choices() -> Array[Dictionary]    where the ring may go: id, rect (on the screen), press (Callable),
##                                           main (where it starts), dim (seen, but it is not the time to press it),
##                                           row (left and right never leave it), slide (Callable: what left and
##                                           right do there, -1 or 1, instead of going to another one)
##   pilot_back()                            the key that goes back
##   pilot_act() -> bool                     (optional) something the main key does before pressing what is in the ring
##   pilot_key(action)                       (optional) open_map, open_bag
##   pilot_turn(way)                         (optional) the two buttons on the shoulders of a joystick, + and -: turn the page
##   pilot_side(way) -> bool                 (optional) an arrow that has nowhere to go: true when the screen used it

signal hand_changed(by_keys: bool)

const GROUP: StringName = &"pilot"
const WAYS: Dictionary = {"go_left": Vector2i.LEFT, "go_right": Vector2i.RIGHT, "go_up": Vector2i.UP, "go_down": Vector2i.DOWN}
const SOON: float = 0.5              ## seconds: an arrow that comes this soon after the last one belongs to the same walk
const FIRST_WAIT: float = 0.42       ## an arrow held down starts to repeat after this
const NEXT_WAIT: float = 0.14
const BREATH: float = 0.05
const GOLD: Color = Color("#ffc62e")

## what the game says to a finger, and what it says to the keys instead
const WORDS: Dictionary = {
	"Toque no chão para a Marina andar. Toque nas pessoas e nas coisas para interagir.": "Use as *setas* para a Marina andar. Quando aparecer uma *estrelinha*, aperte *{act}* para interagir. *{back}* abre o menu.",
	"Toque na *Marina* sempre que precisar de uma ideia.": "Sempre que precisar de uma ideia, aperte *{act}* longe das estrelinhas.",
	"Toque num lugar que você já visitou para ir até lá.": "Escolha com as setas um lugar que você já visitou.",
	"Toque nos luminhos, bem de levinho": "Escolha um luminho, bem de levinho",
	"Para ver mais de perto ou mais de longe, abra ou feche *dois dedos* na tela.": "Para ver mais de perto ou mais de longe, use *{in}* e *{out}*.",
}

## what the keys are called on each thing one can hold: {act}, {back}, {in} and {out} in the words
const NAMES: Dictionary = {
	"keyboard": {"pt": ["Espaço", "Esc", "+", "−"], "en": ["Space", "Esc", "+", "−"], "fr": ["Espace", "Échap", "+", "−"], "ja": ["スペース", "Esc", "+", "−"]},
	"joystick": {"pt": ["A", "B", "R", "L"], "en": ["A", "B", "R", "L"], "fr": ["A", "B", "R", "L"], "ja": ["A", "B", "R", "L"]},
	"remote": {"pt": ["OK", "Voltar"], "en": ["OK", "Back"], "fr": ["OK", "Retour"], "ja": ["OK", "もどる"]},
}

var device: String = "keyboard"       ## what was used last: keyboard, joystick, remote
var by_keys: bool = false:            ## the last thing used was a key, not a finger or a mouse
	set(v):
		if v != by_keys:
			by_keys = v
			hand_changed.emit(v)

var presses: int = 0                  ## how many times an arrow was pressed: whoever waits for a new one looks here

var _down: Array[Vector2i] = []       ## the arrows that are down, the newest last. The engine keeps a list too, but when a key is
									  ## let go and nobody says so (an emulator, a window that loses the keyboard) it stays there for ever
var _course: Vector2i = Vector2i.ZERO ## where they lead
var _let_go: float = -9.0             ## when the last of them was let go
var _screen: Node = null
var _level: int = 0
var _marks: Dictionary = {}           ## where the ring was on each screen that is still open underneath
var _chosen: Dictionary = {}
var _seen_ids: PackedStringArray = PackedStringArray()
var _ring: Control
var _shown: Rect2 = Rect2()
var _t: float = 0.0
var _pop: float = 0.0
var _hit: float = 0.0
var _nudge: Vector2 = Vector2.ZERO
var _drawn: float = 0.0
var _held: Vector2i = Vector2i.ZERO
var _wait: float = 0.0
var _stick: Vector2i = Vector2i.ZERO
var _back_at: int = -1000


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 50
	_ring = Control.new()
	_ring.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ring.z_index = 4000              # over everything else
	_ring.draw.connect(_draw_ring)
	add_child(_ring)
	if PaceManager.on_tv():           # nobody touches a television
		device = "remote"
		by_keys = true


# ---------- what the hand does ----------
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:       # the Back of Android: a remote control, a gesture on a phone
		# a key held down asks again and again: only the first time counts
		var now: int = Time.get_ticks_msec()
		var again: bool = now - _back_at < 180
		_back_at = now
		if not again:
			_back()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_hands_off()                  # what is let go now nobody will tell us


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		if event.is_pressed():
			by_keys = false
			_hands_off()
		return
	if event is InputEventJoypadMotion:
		_read_stick()
		return
	if not (event is InputEventKey or event is InputEventJoypadButton) or event.is_echo():
		return
	if not event.is_pressed():
		for a: String in WAYS:
			if event.is_action(a):
				_release(WAYS[a])
		return
	device = "joystick" if event is InputEventJoypadButton else ("remote" if PaceManager.on_tv() else "keyboard")
	for a: String in WAYS:
		if event.is_action(a):
			_press(WAYS[a])
			_go(WAYS[a])
			get_viewport().set_input_as_handled()
			return
	if event.is_action("act"):
		_act()
	elif event.is_action("back"):
		by_keys = true
		_back()
	elif event.is_action("open_map") or event.is_action("open_bag"):
		by_keys = true
		_find_screen()
		if _screen != null and _screen.has_method("pilot_key"):
			_screen.call("pilot_key", "open_map" if event.is_action("open_map") else "open_bag")
	elif event.is_action("zoom_in") or event.is_action("zoom_out"):
		by_keys = true
		_find_screen()
		if _screen != null and _screen.has_method("pilot_turn"):
			_screen.call("pilot_turn", 1 if event.is_action("zoom_in") else -1)
	else:
		return
	get_viewport().set_input_as_handled()


## where the arrows point, for `who` walks with them when nothing is open over it: up to one long
func heading(who: Node) -> Vector2:
	if not by_keys or _screen != who:
		return Vector2.ZERO
	return _lean() if _down.is_empty() else Vector2(_course).normalized()


func _press(way: Vector2i) -> void:
	presses += 1
	if device == "remote":            # one key at a time: whatever was down before is not any more
		_course = between(_course if not _down.is_empty() or _t - _let_go < SOON else Vector2i.ZERO, way)
		_down.assign([way])
		return
	_down.erase(way)
	_down.erase(-way)                 # nobody goes both ways: the newest is the one that is meant
	_down.append(way)
	_add_up()


func _release(way: Vector2i) -> void:
	if not _down.has(way):
		return
	_down.erase(way)
	if _down.is_empty():
		_let_go = _t                  # where she was going is remembered for a moment
	else:
		_add_up()


func _add_up() -> void:
	_course = Vector2i.ZERO
	for w: Vector2i in _down:
		_course += w


## she goes to `was` and the arrow `way` is pressed: first what is between the two, and then, if it is pressed again, straight there
static func between(was: Vector2i, way: Vector2i) -> Vector2i:
	var along: int = was.x * way.x + was.y * way.y
	var side: Vector2i = was - way * along
	return way if along > 0 else way + side


func _hands_off() -> void:
	_down.clear()
	_let_go = -9.0
	_held = Vector2i.ZERO
	_stick = Vector2i.ZERO


## the stick of a joystick, whichever leans the most
static func _lean() -> Vector2:
	var v: Vector2 = Vector2.ZERO
	for j: int in Input.get_connected_joypads():
		var q: Vector2 = Vector2(Input.get_joy_axis(j, JOY_AXIS_LEFT_X), Input.get_joy_axis(j, JOY_AXIS_LEFT_Y))
		if q.length() > v.length():
			v = q
	var l: float = v.length()
	return v / l * minf(1.0, inverse_lerp(0.3, 1.0, l)) if l > 0.3 else Vector2.ZERO


static func _one_way(v: Vector2, least: float) -> Vector2i:
	if maxf(absf(v.x), absf(v.y)) < least:
		return Vector2i.ZERO
	return Vector2i(int(signf(v.x)), 0) if absf(v.x) > absf(v.y) else Vector2i(0, int(signf(v.y)))


func _read_stick() -> void:
	var w: Vector2i = _one_way(_lean(), 0.12 if _stick != Vector2i.ZERO else 0.36)
	if w == _stick:
		return
	_stick = w
	device = "joystick"
	if w != Vector2i.ZERO:
		_go(w)


func _go(way: Vector2i) -> void:
	var fresh: bool = not by_keys
	by_keys = true
	_held = way
	_wait = FIRST_WAIT
	_find_screen()
	if not fresh:                     # the first arrow only shows where the ring is
		_step(way)


func _act() -> void:
	var fresh: bool = not by_keys
	by_keys = true
	_find_screen()
	if _screen == null or _screen.has_method("pilot_act") and bool(_screen.call("pilot_act")):
		return
	var L: Array = _choices()
	_settle(L)
	if _chosen.is_empty() or fresh and L.size() > 1:
		return
	_hit = 1.0
	if not bool(_chosen.get("dim", false)):
		(_chosen["press"] as Callable).call()


func _back() -> void:
	_find_screen()
	if _screen != null and _screen.has_method("pilot_back"):
		_screen.call("pilot_back")


# ---------- who has the keys ----------
func _find_screen() -> void:
	var best: Node = null
	var most: int = 0
	for n: Node in get_tree().get_nodes_in_group(GROUP):
		var l: int = n.call("pilot_level")
		if l > most:
			most = l
			best = n
	if best == _screen and most == _level:
		return
	if is_instance_valid(_screen) and most > _level and not _chosen.is_empty():
		_marks["%d|%d" % [_screen.get_instance_id(), _level]] = _chosen["id"]
	elif most < _level:
		for k: String in _marks.keys():
			if int(k.get_slice("|", 1)) >= _level:
				_marks.erase(k)
	_screen = best
	_level = most
	_chosen = {}
	_pop = 1.0


func _choices() -> Array:
	return _screen.call("pilot_choices") if _screen != null and _screen.has_method("pilot_choices") else []


## the ring stays on its thing while the thing is there; a new screen starts on the main one
func _settle(L: Array) -> void:
	if L.is_empty():
		_chosen = {}
		_seen_ids.clear()
		return
	# another page in the same place: nothing of what was there is here any more, so it starts on the main thing again
	var ids: PackedStringArray = PackedStringArray()
	var known: bool = false
	for c: Dictionary in L:
		ids.append(str(c["id"]))
		known = known or _seen_ids.has(str(c["id"]))
	if not known:
		_chosen = {}
	_seen_ids = ids
	var want: String = str(_chosen["id"]) if not _chosen.is_empty() else str(_marks.get("%d|%d" % [_screen.get_instance_id(), _level], ""))
	var first: Dictionary = {}
	var near: Dictionary = {}
	for c: Dictionary in L:
		if str(c["id"]) == want:
			_chosen = c
			return
		if first.is_empty() or bool(c.get("main", false)) and not bool(first.get("main", false)):
			first = c
		if not _chosen.is_empty() and (near.is_empty() or (c["rect"] as Rect2).get_center().distance_to((_chosen["rect"] as Rect2).get_center()) < (near["rect"] as Rect2).get_center().distance_to((_chosen["rect"] as Rect2).get_center())):
			near = c
	_chosen = near if not near.is_empty() else first


## the nearest thing on that side: what is straight ahead comes before what is off to a side
func _step(way: Vector2i) -> void:
	var L: Array = _choices()
	_settle(L)
	if _chosen.is_empty():
		if L.is_empty() and _screen != null and _screen.has_method("pilot_side"):
			_screen.call("pilot_side", way)          # nothing to choose for a moment (a page is in the air): the screen takes note
		return
	if way.x != 0 and _chosen.has("slide"):
		(_chosen["slide"] as Callable).call(way.x)
		return
	var a: Rect2 = _chosen["rect"]
	var d: Vector2 = Vector2(way)
	var best: Dictionary = {}
	var bs: float = INF
	for c: Dictionary in L:
		if str(c["id"]) == str(_chosen["id"]):
			continue
		if way.x != 0 and str(c.get("row", "")) != str(_chosen.get("row", "")):
			continue
		var b: Rect2 = c["rect"]
		var ahead: float = (b.get_center() - a.get_center()).dot(d)
		if ahead < 5.0:
			continue
		var gap: float
		var off: float
		if way.x != 0:
			gap = maxf(0.0, b.position.x - a.end.x if way.x > 0 else a.position.x - b.end.x)
			off = maxf(0.0, maxf(a.position.y, b.position.y) - minf(a.end.y, b.end.y))
		else:
			gap = maxf(0.0, b.position.y - a.end.y if way.y > 0 else a.position.y - b.end.y)
			off = maxf(0.0, maxf(a.position.x, b.position.x) - minf(a.end.x, b.end.x))
		var side: float = absf((b.get_center() - a.get_center()).dot(Vector2(d.y, d.x)))
		if off > gap * 2.6 + 90.0:
			continue
		var s: float = gap + off * 2.4 + side * 0.22 + ahead * 0.05
		if s < bs:
			bs = s
			best = c
	if best.is_empty():
		if not (_screen.has_method("pilot_side") and bool(_screen.call("pilot_side", way))):
			_nudge = d * 5.0
		return
	_chosen = best
	SynthAudio.play_sfx("tick")


## in which of the rows of the screen the ring is
func row() -> String:
	return str(_chosen.get("row", "")) if not _chosen.is_empty() else ""


## a screen may ask for the ring to start somewhere
func choose(id: String) -> void:
	for c: Dictionary in _choices():
		if str(c["id"]) == id:
			_chosen = c


# ---------- every frame ----------
func _process(delta: float) -> void:
	_t += delta
	if not by_keys:                   # (the first key looks for the screen by itself)
		if _ring.visible:
			_ring.visible = false
		_held = Vector2i.ZERO
		return
	_find_screen()
	for a: String in WAYS:            # (somebody else took the event of the key that was let go)
		if _down.has(WAYS[a]) and not Input.is_action_pressed(a):
			_release(WAYS[a])
	if _held != Vector2i.ZERO:
		if not _down.has(_held) and _stick != _held:
			_held = Vector2i.ZERO
		else:
			_wait -= delta
			if _wait <= 0.0:
				_wait = NEXT_WAIT
				_step(_held)
	_settle(_choices())
	_ring.visible = not _chosen.is_empty()
	if not _ring.visible:
		_shown = Rect2()
		return
	var to: Rect2 = _chosen["rect"]
	if _shown.size == Vector2.ZERO or _pop > 0.99:
		_shown = to
	var k: float = 1.0 - exp(-delta * 26.0)
	_shown = Rect2(_shown.position.lerp(to.position, k), _shown.size.lerp(to.size, k))
	_pop = maxf(0.0, _pop - delta * 5.0)
	_hit = maxf(0.0, _hit - delta * 6.0)
	_nudge = _nudge.lerp(Vector2.ZERO, 1.0 - exp(-delta * 16.0))
	# on a screen that rests the ring only breathes, and for that a picture now and then is enough
	if not OS.low_processor_usage_mode or _pop > 0.0 or _hit > 0.0 or _nudge.length_squared() > 0.01 or not _shown.is_equal_approx(to) or _t - _drawn >= BREATH:
		_drawn = _t
		_ring.queue_redraw()


func _draw_ring() -> void:
	if _chosen.is_empty():
		return
	var dim: bool = bool(_chosen.get("dim", false))
	var grow: float = 5.5 + 1.5 * sin(_t * 5.0) + _pop * 14.0 - _hit * 6.0
	var r: Rect2 = Rect2(_shown.position + _nudge, _shown.size).grow(grow)
	var round_by: float = minf(minf(r.size.x, r.size.y) * 0.5, float(_chosen.get("round", 999.0)) + grow)
	var a: float = (0.45 if dim else 1.0) * (1.0 - _pop * 0.6)
	_ring.draw_style_box(_line(round_by + 2.0, 8, Color(1.0, 1.0, 1.0, 0.96 * a), 5), r.grow(2.0))
	_ring.draw_style_box(_line(round_by, 4, Color(GOLD, a), 0), r)
	if dim:
		return
	var c: Vector2 = r.position + Vector2(round_by, round_by) * 0.293 + Vector2(-2.0, -3.0 - absf(sin(_t * 3.2)) * 2.5)
	var turn: float = -PI * 0.5 + sin(_t * 2.1) * 0.22
	_ring.draw_colored_polygon(UiIcon.star(c, 13.5, 6.6, turn), Color(1, 1, 1, a))
	_ring.draw_colored_polygon(UiIcon.star(c, 9.6, 4.5, turn), Color(GOLD, a))


func _line(radius: float, wide: int, col: Color, shade: int) -> StyleBoxFlat:
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.draw_center = false
	s.set_corner_radius_all(int(radius))
	s.set_border_width_all(wide)
	s.border_color = col
	s.corner_detail = 12
	if shade > 0:
		s.shadow_color = Color(0.25, 0.1, 0.12, 0.28 * col.a)
		s.shadow_size = shade
		s.shadow_offset = Vector2(0, 2)
	return s


# ---------- for those who answer ----------
## the buttons that can be seen, as choices
static func buttons(L: Array, main: Button = null) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for b: Button in L:
		if b != null and b.is_visible_in_tree() and not b.disabled:
			var box: StyleBox = b.get_theme_stylebox("normal")
			var corner: float = (box as PaperBox).radius if box is PaperBox else (float((box as StyleBoxFlat).corner_radius_top_left) if box is StyleBoxFlat else 999.0)
			out.append({"id": "b%d" % b.get_instance_id(), "rect": b.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, b.size), "press": b.pressed.emit, "main": b == main, "round": corner})
	return out


## the same thing said to whoever uses keys
func words(key: String) -> String:
	return str(WORDS.get(key, key)) if by_keys else key


## the names of the keys, on the thing that is in the hand
func fill(text: String, lang: String) -> String:
	var n: Array = (NAMES[device] as Dictionary).get(lang, NAMES[device]["pt"])
	return text.replace("{act}", str(n[0])).replace("{back}", str(n[1])).replace("{in}", str(n[2 % n.size()])).replace("{out}", str(n[3 % n.size()]))
