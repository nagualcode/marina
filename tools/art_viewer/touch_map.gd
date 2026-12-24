extends Node
## Paints what a touch would do on each point of the screen, just after Marina comes in by each road:
## red takes the road, blue uses a person or a thing, nothing walks. One picture for each way in.
## … res://tools/art_viewer/touch_map.tscn -- out=/tmp/toques only=bosque,praia

func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	var o: Dictionary = {}
	for a in OS.get_cmdline_user_args():
		var k: int = a.find("=")
		o[a.substr(0, k)] = a.substr(k + 1)
	for n: Node in [GameState, I18n, PaceManager, SynthAudio]:
		n.set("persistence_enabled", false)
	PaceManager.enabled_adaptive = false
	I18n.set_lang(str(o.get("lang", "pt")))
	PaceManager.forced_dots = float(mini(get_window().size.x, get_window().size.y)) / float(o.get("points", 400))
	PaceManager._update_layout()
	DirAccess.make_dir_recursive_absolute(str(o.get("out", "/tmp/toques")))
	var only: PackedStringArray = str(o.get("only", "")).split(",", false)
	for key: String in Ch1Places.ALL_KEYS:
		if not only.is_empty() and not only.has(key):
			continue
		for ex: Dictionary in Ch1Places.get_place(key)["exits"]:
			await _paint(key, str(ex["to"]), str(o.get("out", "/tmp/toques")))
	get_tree().quit()


func _paint(key: String, from: String, out: String) -> void:
	GameState.reset_chapter(1 if key in ["vila", "bosque", "praia", "tunel", "colina"] else (2 if key in ["cratera", "feira", "jardim", "deserto", "piramide"] else 3))
	for f: String in ["intro_seen", "intro2", "intro3", "vovo1", "ponte_ok"]:
		GameState.flags[f] = true
	for k: String in Ch1Places.ALL_KEYS:
		GameState.seen_places[k] = true
	GameState.place = from
	GameState.entry_key = "mapa"
	GameState.player_pos = Ch1Places.get_place(from)["entries"]["mapa"]
	var w: WorldScene = (load("res://scenes/world_scene.tscn") as PackedScene).instantiate() as WorldScene
	add_child(w)
	for _i in 4:
		await get_tree().process_frame
	w.load_place(key, from)
	for _i in 130:
		await get_tree().process_frame
		if w.hud._dlg_active:
			w.hud._advance()
	w.hud._toast_panel.visible = false
	var size: Vector2 = get_viewport().get_visible_rect().size
	var veil: Control = Control.new()
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var step: float = 9.0
	var dots: Array = []
	var y: float = step * 0.5
	while y < size.y:
		var x: float = step * 0.5
		while x < size.x:
			var t: Dictionary = w._find_target(Vector2(x, y))
			if not t.is_empty():
				dots.append([Vector2(x, y), Color(1.0, 0.1, 0.1, 0.42) if t.has("exit") else Color(0.1, 0.3, 1.0, 0.3)])
			x += step
		y += step
	veil.draw.connect(func() -> void:
		for d: Array in dots:
			veil.draw_rect(Rect2((d[0] as Vector2) - Vector2(4, 4), Vector2(8, 8)), d[1])
	)
	var cl: CanvasLayer = CanvasLayer.new()
	cl.layer = 100
	cl.add_child(veil)
	add_child(cl)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s-de-%s.png" % [out, key, from])
	print("%s, vindo de %s: Marina em (%.1f, %.1f)" % [key, from, w.marina.position.x, w.marina.position.z])
	cl.queue_free()
	w.queue_free()
	await get_tree().process_frame
