extends Node
## Opens the game itself at a chosen moment and photographs it:
## … res://tools/art_viewer/play.tscn -- out=/tmp/p.png place=vila entry=mapa flags=ponte_ok,groove items=concha ch=1 at=14,12 say=vovo:Olá! wait=40 do=title|map|card:hill|game:musicbox

func _ready() -> void:
	call_deferred("_run")


func _frames(n: int) -> void:
	for _i in n:
		await get_tree().process_frame


func _run() -> void:
	var o: Dictionary = {}
	for a in OS.get_cmdline_user_args():
		var k: int = a.find("=")
		o[a.substr(0, k)] = a.substr(k + 1)
	for n: Node in [GameState, I18n, PaceManager, SynthAudio]:
		n.set("persistence_enabled", false)
	PaceManager.enabled_adaptive = false
	I18n.set_lang(str(o.get("lang", "pt")))
	if o.has("tier"):
		PaceManager.set_tier(int(o["tier"]))
	if o.has("points"):                       # as if the short side of the screen had this many points
		PaceManager.forced_dots = float(mini(get_window().size.x, get_window().size.y)) / float(o["points"])
		PaceManager._update_layout()
	GameState.reset_chapter(int(o.get("ch", 1)))
	GameState.flags["intro_seen"] = true
	GameState.flags["intro2"] = true
	GameState.flags["intro3"] = true
	for f in str(o.get("flags", "")).split(",", false):
		var q: PackedStringArray = f.split(":")
		GameState.flags[q[0]] = int(q[1]) if q.size() > 1 else true
	for i in str(o.get("items", "")).split(",", false):
		GameState.give_item(i, 1)
	for k: String in Ch1Places.ALL_KEYS:
		GameState.seen_places[k] = not o.has("seen") or str(o["seen"]).split(",").has(k)
	GameState.place = str(o.get("place", "vila"))
	GameState.entry_key = str(o.get("entry", "mapa"))
	var e: Dictionary = Ch1Places.get_place(GameState.place)["entries"]
	GameState.player_pos = e.get(GameState.entry_key, e.values()[0])
	if o.has("at"):
		var q: PackedStringArray = str(o["at"]).split(",")
		GameState.player_pos = Vector3(float(q[0]), 0.0, float(q[1]))
	var what: String = str(o.get("do", ""))
	var t0: int = Time.get_ticks_msec()
	if o.has("saves"):                        # the title with adventures already begun
		for c in str(o["saves"]).split(","):
			var fa: FileAccess = FileAccess.open(GameState.save_path_for(int(c)), FileAccess.WRITE)
			fa.store_string("{}")
			fa.close()
	if what == "title":
		add_child((load("res://scenes/title_screen.tscn") as PackedScene).instantiate())
	else:
		var w: WorldScene = (load("res://scenes/world_scene.tscn") as PackedScene).instantiate() as WorldScene
		add_child(w)
		await _frames(2)
		if o.has("zoom"):
			w.camera_rig.zoom_by(1.0 / float(o["zoom"]))
		if o.has("mode"):
			w.marina.mode = str(o["mode"])
		if o.has("say"):
			var q: PackedStringArray = str(o["say"]).split(":", true, 1)
			w.hud.say(q[0], q[1])
			w.hud._finish_typing()
		if o.has("tap"):
			await _frames(4)
			var q: PackedStringArray = str(o["tap"]).split(",")
			w._handle_tap(Vector2(float(q[0]), float(q[1])))
		if what == "map":
			w.region_map.open_preview(GameState.place)
		elif what.begins_with("card:"):
			w.hud.show_story_page("Vila Ventania", "Na Vila Ventania, onde o vento sopra até dentro dos bolsos, a Marina está passando as férias com o Vovô João, pai da mamãe. E na mala, é claro, veio a sua melhor amiga: uma gatinha branca chamada Safira.", "Continuar", what.trim_prefix("card:"))
		elif what.begins_with("game:"):
			w.minigames.call("play_" + what.trim_prefix("game:"))
		elif what.begins_with("games:"):
			await _frames(6)
			for g in what.trim_prefix("games:").split("+"):
				w.minigames.call("play_" + g)
				await _frames(int(o.get("wait", 40)))
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png(str(o.get("out", "/tmp/play.png")).replace(".png", "_%s.png" % g))
				w.minigames._finish(false)
				await _frames(3)
			get_tree().quit()
			return
		elif what.begins_with("scene:"):
			# a scene of the story, photographed at the frames of film=20,60,100
			w.story.busy = true              # as when the player starts it: the others wait
			match what.trim_prefix("scene:"):
				"turtle": w.story._ride_turtle(w.npcs["tartaruga"], true)
				"cart": w.story._talk_trolinho()
				"bridge": w.story._fix_bridge()
				"finale": w.story._finale()
				"home": w.story._homecoming()
				"pico": w.story._arrive_pico()
			var film: PackedStringArray = str(o.get("film", "20,60,100")).split(",")
			for f in int(film[-1]) + 1:
				await get_tree().process_frame
				if w.hud._dlg_active and f % 12 == 0:
					w.hud._advance()
				if film.has(str(f)):
					await RenderingServer.frame_post_draw
					get_viewport().get_texture().get_image().save_png(str(o.get("out", "/tmp/play.png")).replace(".png", "_%d.png" % f))
			get_tree().quit()
			return
		elif what == "menu":
			w.hud.open_menu()
		elif what.begins_with("got:"):
			w.hud.show_got(what.trim_prefix("got:"), 1)
			w.marina.show_lift_item("", what.trim_prefix("got:"))
	print("ready in ", Time.get_ticks_msec() - t0, " ms")
	await _frames(int(o.get("wait", 12)))
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(str(o.get("out", "/tmp/play.png")))
	if o.has("then"):
		await _frames(int(o["then"]))
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(str(o.get("out", "/tmp/play.png")).replace(".png", "_2.png"))
	print("draw calls ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " triangles ", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	get_tree().quit()
