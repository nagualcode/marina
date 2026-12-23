extends "res://tools/art_import/import_art.gd"
## Takes the photographs the interface shows: the things of the bag, the little models of the map, Marina's face.
## It needs a picture card (or xvfb and Mesa), because it really photographs them; photos.py then trims them.
## xvfb-run godot --rendering-driver opengl3 --path . res://tools/art_import/photos.tscn && python3 tools/art_baker/photos.py

const OUT: String = "res://tools/art_baker/out/photos/"
const SIDE: float = 640.0
const TURN: Dictionary = {"machadinha": -1.15, "pena": -1.0, "penaazul": -1.0, "toras": 0.5, "manivela": -0.9}

var _studio: PhotoStudio


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var clock: ArtStage = ArtStage.new()
	add_child(clock)
	clock.time = 1.2
	_studio = PhotoStudio.new()
	_studio.size = Vector2i(int(SIDE), int(SIDE))
	_studio.msaa_3d = Viewport.MSAA_4X
	_studio.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_studio)
	for f in DirAccess.get_files_at("res://art/toys"):
		if f.begins_with("item_") and f.ends_with(".res"):
			var what: String = f.trim_suffix(".res")
			var n: MeshInstance3D = ToyModels.toy(what)
			n.rotation.y = -(PI * 0.25 + float(TURN.get(what.trim_prefix("item_"), 0.0)))
			_studio.show_thing(n, 0.6)
			_studio.frame(Vector2(SIDE, SIDE), SIDE * 1.28, SIDE * 0.5, SIDE * 0.5125, 0.42)
			await _shoot(what)
	for f in DirAccess.get_files_at(SRC):
		if f.begins_with("page_mini_") and f.ends_with(".json"):
			var j: Dictionary = _read(f.trim_suffix(".json"))
			var n: MeshInstance3D = MeshInstance3D.new()
			n.mesh = _model(j["model"])
			n.custom_aabb = _box(j["model"])
			n.rotation.y = PI * 0.25
			_studio.show_thing(n, 1.5, Vector3(0.0, 0.5, 0.0))
			_studio.frame(Vector2(SIDE, SIDE), SIDE * 0.44, SIDE * 0.5, SIDE * 0.72, 0.42, 10.0)
			await _shoot(f.trim_prefix("page_").trim_suffix(".json"))
	for who: String in ["marina", "marina2", "marina3", "marina4"]:
		var c: VinylCharacter = VinylCharacter.new()
		c.in_studio = true
		c.setup(who)
		c.mood = "happy"
		_studio.show_person(c, "marina", Vector2(SIDE, SIDE))
		for m in c.studio_materials():
			m.set_shader_parameter("lids", Vector4.ZERO)          # not in the middle of a blink
		await _shoot("face_" + who)
	get_tree().quit()


func _shoot(what: String) -> void:
	for _i in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	_studio.get_texture().get_image().save_png(OUT + what + ".png")
	print("photo ", what)
