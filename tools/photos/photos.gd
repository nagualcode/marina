extends Node
## Takes the photographs the interface shows: the things of the bag, the little models of the map, Marina's face. The hand
## that draws the game poses them too. It needs a picture card (or xvfb and Mesa); photos.py then trims what it took.
## xvfb-run godot --rendering-driver opengl3 --path . res://tools/photos/photos.tscn && python3 tools/photos/photos.py

const OUT: String = "res://tools/photos/out/photos/"
const SIDE: float = 640.0
const SPIN: Dictionary = {"machadinha": -1.15, "pena": -1.0, "penaazul": -1.0, "toras": 0.5, "manivela": -0.9}
const BIGGER: Dictionary = {"casa": 1.3, "quarto": 1.4, "rua": 1.15, "farmacia": 1.4, "praca": 1.25, "escola": 1.35}     ## small models of small places
const NOT_ON_THE_MAP: PackedStringArray = ["sotao", "raia"]

var _studio: PhotoStudio


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var clock: ArtStage = ArtStage.new()
	add_child(clock)
	clock.time = 1.2
	_studio = PhotoStudio.new()
	_studio.open(Vector2i(int(SIDE), int(SIDE)))
	_studio.msaa_3d = Viewport.MSAA_4X
	_studio.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_studio)
	var some: PackedStringArray = OS.get_cmdline_user_args()              # only these: item_fita mini_vila face_marina5
	for id: String in GameState.ITEMS:
		var what: String = "item_" + id
		if some.is_empty() or some.has(what):
			var n: LiveBody = thing(what, _studio)
			n.rotation.y = -(PI * 0.25 + float(SPIN.get(id, 0.0)))
			_studio.show_thing(n, 0.6)
			_studio.frame(Vector2(SIDE, SIDE), SIDE * (1.28 if id != "chocalho" else 1.08), SIDE * 0.5, SIDE * (0.5125 if id != "chocalho" else 0.55), 0.42)
			await _shoot(what)
	for key: String in Ch1Places.ALL_KEYS:
		if NOT_ON_THE_MAP.has(key) or not some.is_empty() and not some.has("mini_" + key):
			continue
		var n: LiveBody = thing("mini_" + key, _studio)
		n.rotation.y = PI * 0.25
		_studio.show_thing(n, 1.5, Vector3(0.0, 0.5, 0.0))
		var big: float = float(BIGGER.get(key, 1.0))
		_studio.frame(Vector2(SIDE, SIDE), SIDE * 0.44 * big, SIDE * 0.5, SIDE * (0.72 + 0.10 * (big - 1.0)), 0.42, 10.0)
		await _shoot("mini_" + key)
	for who: String in ["marina", "marina2", "marina3", "marina4", "marina5", "marina6", "marina7", "marina8", "marina9", "marina10"]:
		if not some.is_empty() and not some.has("face_" + who):
			continue
		clock.time = 1.2                   # the moment when she looks at us with her eyes open
		var c: VinylCharacter = VinylCharacter.new()
		c.studio = _studio
		c.fine = FINE
		c.setup(who, 1.0)
		c.mood = "happy"
		_studio.show_person(c, "marina", Vector2(SIDE, SIDE))
		if who == "marina10":                             # room for the crown
			_studio.frame(Vector2(SIDE, SIDE), SIDE * 1.06, SIDE * 0.5, SIDE * 1.37, 0.12)
		elif who in ["marina4", "marina6"]:               # for the beret and for the cap
			_studio.frame(Vector2(SIDE, SIDE), SIDE * 1.24, SIDE * 0.5, SIDE * 1.5, 0.12)
		elif who in ["marina5", "marina7"]:               # and for the wide straw hat
			_studio.frame(Vector2(SIDE, SIDE), SIDE * 1.12, SIDE * 0.5, SIDE * 1.39, 0.12)
		await _shoot("face_" + who)
	get_tree().quit()


const FINE: float = 0.0008          ## a photograph is looked at from nearer than the game

static func thing(what: String, studio: PhotoStudio) -> LiveBody:
	var n: LiveBody = LiveBody.new()
	n.studio = studio
	n.start("thing", what, {"item": what.trim_prefix("item_"), "fine": FINE, "zoom": 4.0} if what.begins_with("item_") else {"fine": FINE, "zoom": 4.0})
	return n


func _shoot(what: String) -> void:
	for _i in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	_studio.get_texture().get_image().save_png(OUT + what + ".png")
	print("photo ", what)
