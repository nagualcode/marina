extends Control
## The illustrated pages and the sets of the challenges, side by side:
## … res://tools/art_viewer/pages.tscn -- out=/tmp/p.png names=colina,set_musicbox lit=2 cell=480x300 place=vila time=97.3

func _ready() -> void:
	var o: Dictionary = {}
	for a in OS.get_cmdline_user_args():
		var k: int = a.find("=")
		o[a.substr(0, k)] = a.substr(k + 1)
	var names: PackedStringArray = str(o.get("names", "colina")).split(",")
	var cs: PackedStringArray = str(o.get("cell", "480x300")).split("x")
	var cell: Vector2 = Vector2(float(cs[0]), float(cs[1]))
	var bg: ColorRect = ColorRect.new()
	bg.color = Color("#3b3452")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var stage: ArtStage = ArtStage.new()
	add_child(stage)
	if o.has("time"):                       # one moment, however late
		stage.frozen = true
		stage.time = float(o["time"])
		ArtStage.now = stage.time
		RenderingServer.global_shader_parameter_set("r3_env", Vector4(0.0, 0.0, stage.time, 0.0))
	var place: Dictionary = {}
	if o.has("place"):
		place = Easel.look_at(str(o["place"]), {})["light"]
	var cols: int = maxi(1, int(size.x / cell.x))
	for k in names.size():
		var a: StageArt = Easel.set_of(names[k].trim_prefix("set_")) if names[k].begins_with("set_") else Easel.page(names[k])
		var s: PhotoStudio = PhotoStudio.new()
		s.open(Vector2i(cell))
		s.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		var box: TextureRect = TextureRect.new()
		box.position = Vector2(float(k % cols) * cell.x, float(k / cols) * cell.y)
		box.size = cell
		add_child(s)
		if a.kind == "set":
			s.show_set(a, cell, place, Rect2(cell * 0.04, cell * 0.92))
			s.light_piece(int(o.get("lit", -1)))
		else:
			s.show_page(a, cell)
		box.texture = s.get_texture()
		box.material = PhotoStudio.over()
		add_child(box)
	for i in int(o.get("wait", 6)):
		await get_tree().process_frame
		if i == 1 and o.has("lit"):         # the piece that sounds is brightest a moment later
			stage.time += 0.12
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(str(o.get("out", "/tmp/pages.png")))
	get_tree().quit()
