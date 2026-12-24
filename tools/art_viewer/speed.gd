extends Node
## How long a frame takes at each quality level, with the game standing in a place:
## … --resolution 1080x2400 res://tools/art_viewer/speed.tscn -- place=vila tiers=1,3,4,5 frames=24 [flags=surpresa5] [msaa=1] [points=393]

func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	var o: Dictionary = {}
	for a in OS.get_cmdline_user_args():
		o[a.get_slice("=", 0)] = a.substr(a.find("=") + 1)
	for n: Node in [GameState, I18n, PaceManager, SynthAudio]:
		n.set("persistence_enabled", false)
	PaceManager.enabled_adaptive = false
	PaceManager.forced_dots = float(mini(get_window().size.x, get_window().size.y)) / float(o.get("points", 393))
	PaceManager.refresh_layout()
	var key: String = str(o.get("place", "vila"))
	GameState.reset_chapter(Ch1Places.chapter_of(key))
	for f in ["intro_seen", "intro2", "intro3", "intro4", "intro5", "viu_" + key] + Array(str(o.get("flags", "")).split(",", false)):
		GameState.flags[f] = true
	GameState.place = key
	GameState.entry_key = "mapa"
	GameState.player_pos = Ch1Places.get_place(key)["entries"]["mapa"]
	add_child((load("res://scenes/world_scene.tscn") as PackedScene).instantiate())
	for t in str(o.get("tiers", "1,3,5")).split(","):
		PaceManager.set_tier(int(t))
		if o.has("msaa"):
			get_viewport().msaa_3d = int(o["msaa"]) as Viewport.MSAA
		for i in 5:
			await RenderingServer.frame_post_draw
		var t0: int = Time.get_ticks_usec()
		var many: int = int(o.get("frames", 20))
		for i in many:
			await RenderingServer.frame_post_draw
		print("%s %s: %.1f ms por quadro, %d desenhos, %d mil triângulos" % [key, PaceManager.get_tier_settings()["name"], float(Time.get_ticks_usec() - t0) / 1000.0 / float(many), Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)) / 1000])
	get_tree().quit()
