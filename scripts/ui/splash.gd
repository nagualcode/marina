extends CanvasLayer
## The first thing on the screen: the mark of the studio, on its own night blue. It is the same picture that the engine shows
## while it wakes up (application/boot_splash), so nothing jumps; behind it the title gets ready, and only when it has really
## been drawn does the mark melt into the night, and the night open.

const TITLE: String = "res://scenes/title_screen.tscn"
const LEAST: float = 1.5            ## seconds: long enough to be read
const MOST: float = 9.0             ## and no longer than this, however slow the card is at getting ready

@onready var _night: ColorRect = $Page/Night
@onready var _mark: TextureRect = $Page/Mark

var _t: float = 0.0
var _title: Node = null
var _drawn: int = 0
var _warm: WarmUp


func _ready() -> void:
	add_to_group(Pilot.GROUP)
	ResourceLoader.load_threaded_request(TITLE, "", true)
	_warm = WarmUp.new()
	add_child(_warm)


func pilot_level() -> int:           # no key goes through to what is behind
	return 1000


func _process(delta: float) -> void:
	_t += minf(delta, 0.5)
	if _t > 0.06 and _t < MOST:
		_warm.step()
	if _title == null:
		if _t < 0.06 or ResourceLoader.load_threaded_get_status(TITLE) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return
		var tree: SceneTree = get_tree()
		_title = (ResourceLoader.load_threaded_get(TITLE) as PackedScene).instantiate()
		tree.root.add_child(_title)
		tree.current_scene = _title
		return
	_drawn += 1                       # the first pictures of the title are the slow ones: shaders, textures on their way
	if _drawn < 5 or _t < LEAST or (not _warm.done and _t < MOST):
		return
	set_process(false)
	_warm.queue_free()
	var tw: Tween = create_tween()
	tw.tween_property(_mark, "modulate:a", 0.0, 0.28).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_night, "modulate:a", 0.0, 0.4).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func() -> void:
		print("Marina: a abertura acabou em %d ms" % Time.get_ticks_msec())       # for whoever reads the logcat
		queue_free())
