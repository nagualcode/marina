class_name Veil
extends CanvasLayer
## What is over the screen while something gets ready: a colour and the marks of the kitten's paws; at the very beginning also
## the name of the game. It stays when a scene goes and another one comes, and while it is there no key and no finger goes
## through it.

const SKY: Color = Color("#79c4ee")
const CREAM: Color = Color("#fff4dc")
const HONEY: Color = Color("#e8a55c")
const LOGO: Texture2D = preload("res://assets/abertura/logo.png")
const SMALL: float = 0.45             ## how much of the shorter side the name takes in the pictures that the engine and Android show

const LEAST: float = 0.7              ## seconds: less than this would be a flash

static var here: Veil = null

var _paper: ColorRect
var _name: TextureRect
var _under: Control                  ## the rest of the name, in the language of who plays
var _sign: LoadingSign
var _t: float = 0.0
var _since: int = 0                  ## when it came
var _tween: Tween = null


static func over(tree: SceneTree) -> Veil:
	if not is_instance_valid(here):
		here = Veil.new()
		here.name = "Veil"
		tree.root.add_child.call_deferred(here)
	return here


func _init() -> void:
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_paper = ColorRect.new()
	_paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_paper.color = SKY
	_paper.resized.connect(_place)
	add_child(_paper)
	_sign = LoadingSign.new()
	_paper.add_child(_sign)


func _ready() -> void:
	add_to_group(Pilot.GROUP)
	_place()


func pilot_level() -> int:
	return 1000 if visible else 0


# ---------- the beginning ----------
## The first thing on the screen. The engine and Android have been showing the same name, a little smaller, on the same sky:
## it grows from there
func open() -> void:
	_name = TextureRect.new()
	_name.texture = LOGO
	_name.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_paper.add_child(_name)
	_paper.color = SKY
	_paper.modulate.a = 1.0
	_sign.ink = Color.WHITE
	_sign.modulate.a = 0.0
	visible = true
	_since = Time.get_ticks_msec()
	_t = 0.0
	set_process(true)
	_place()


## the words that change with the language: they are written as soon as there is a moment for it
func say_the_rest() -> void:
	if _name == null or _under != null:
		return
	var px: int = maxi(16, roundi(_wide() * 0.066))
	var pill: PanelContainer = PanelContainer.new()
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.add_theme_stylebox_override("panel", UiTheme.paper(int(px * 0.66), int(px * 0.6), 2, 4, UiTheme.COL_GOLD))
	var l: Label = Label.new()
	l.text = I18n.t("Está de Férias")
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.style_label(l, UiTheme.COL_COCOA, px)
	pill.add_child(l)
	pill.rotation = -0.04
	_under = pill
	_paper.add_child(pill)
	pill.size = UiTheme.get_font().get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, px) + Vector2(px * 1.4, 8.0)
	pill.pivot_offset = pill.size * 0.5
	_place()
	pill.scale = Vector2.ZERO
	pill.create_tween().tween_property(pill, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _process(delta: float) -> void:
	_t += minf(delta, 0.05)
	_place()
	if _t > 0.6:
		set_process(false)


## how wide the name ends up
func _wide() -> float:
	return minf(_paper.size.x, _paper.size.y) * (0.66 if _paper.size.y > _paper.size.x else 0.6)


func _place() -> void:
	var sz: Vector2 = _paper.size
	var near: float = minf(sz.x, sz.y)
	var u: float = clampf(_t / 0.45, 0.0, 1.0)
	u = u * u * (3.0 - 2.0 * u)
	var mid: Vector2 = sz * 0.5
	var r: float = near * 0.095
	if _name == null:
		_sign.size = Vector2.ONE * r * 2.0
		_sign.position = mid - _sign.size * 0.5
		return
	var w: float = lerpf(near * SMALL, _wide(), u)
	var h: float = w * LOGO.get_height() / LOGO.get_width()
	mid.y -= lerpf(0.0, near * 0.10, u)
	_name.size = Vector2(w, h)
	_name.position = mid - _name.size * 0.5
	var y: float = mid.y + h * 0.5
	if _under != null:
		_under.position = Vector2(mid.x - _under.size.x * 0.5, y - 2.0)
	_sign.modulate.a = u
	_sign.size = Vector2.ONE * r * 2.0
	_sign.position = Vector2(mid.x - r, y + _wide() * 0.13 + near * 0.06)


# ---------- between one thing and the next ----------
## somebody goes into a chapter: the colour comes, and with it the paws
func cover(col: Color, ink: Color, sec: float) -> Tween:
	_forget_name()
	_paper.color = col
	_sign.ink = ink
	_sign.modulate.a = 1.0
	if not visible:
		_paper.modulate.a = 0.0
	visible = true
	_since = Time.get_ticks_msec()
	_place()
	return _to(1.0, sec)


## has it been there long enough to be seen?
func was_seen() -> bool:
	return Time.get_ticks_msec() - _since >= int(LEAST * 1000.0)


func lift(sec: float = 0.35) -> void:
	if not visible:
		return
	_to(0.0, sec).tween_callback(func() -> void:
		visible = false
		_forget_name())


func _to(a: float, sec: float) -> Tween:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_paper, "modulate:a", a, sec).set_trans(Tween.TRANS_SINE)
	return _tween


func _forget_name() -> void:
	for n: Control in [_name, _under]:
		if n != null:
			n.queue_free()
	_name = null
	_under = null
