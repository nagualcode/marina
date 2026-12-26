extends Node
# who draws how many triangles, in each viewport: the main picture and the shadows
func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	for n: Node in [GameState, I18n, PaceManager, SynthAudio]:
		n.set("persistence_enabled", false)
	PaceManager.enabled_adaptive = false
	var o: Dictionary = {}
	for a in OS.get_cmdline_user_args():
		o[a.get_slice("=", 0)] = a.substr(a.find("=") + 1)
	PaceManager.forced_dots = float(mini(get_window().size.x, get_window().size.y)) / float(o.get("points", 393))
	PaceManager.refresh_layout()
	var key: String = str(o.get("place", "vila"))
	GameState.reset_chapter(Ch1Places.chapter_of(key))
	for f in ["intro_seen", "intro2", "intro3", "intro4", "intro5", "viu_" + key]:
		GameState.flags[f] = true
	GameState.place = key
	GameState.entry_key = "mapa"
	GameState.player_pos = Ch1Places.get_place(key)["entries"]["mapa"]
	var w = (load("res://scenes/world_scene.tscn") as PackedScene).instantiate()
	add_child(w)
	for i in 30:
		await get_tree().process_frame
	var say = func(what: String) -> void:
		for i in 3:
			await RenderingServer.frame_post_draw
		var s: String = "%-26s" % what
		var L: Array = [get_viewport()] + get_tree().root.find_children("*", "SubViewport", true, false)
		for v in L:
			var t: int = RenderingServer.viewport_get_render_info(v.get_viewport_rid(), RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)
			var d: int = RenderingServer.viewport_get_render_info(v.get_viewport_rid(), RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
			if t > 1000: s += "  %s %dk/%d" % [v.name, t / 1000, d]
		print(s)
	await say.call("tudo")
	for n in w.find_children("*", "VinylCharacter", true, false):
		(n as Node3D).visible = false
	await say.call("sem gente")
	var place = w.stage.place
	for n in place.get_children():
		if str(n.name).begins_with("Movers") or n.name == "Air":
			n.visible = false
	await say.call("sem o que se mexe")
	for n in place.get_children():
		if not str(n.name) in ["Ground", "Water"]:
			n.visible = false
	await say.call("só o chão")
	get_tree().quit()
