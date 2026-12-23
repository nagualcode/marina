extends Node
## Visual verification screenshot harness across mobile portrait, tall 20:9, landscape, and tablet layouts.

const OUT_DIR: String = "res://screenshots"


func _ready() -> void:
	call_deferred("_run")


func _wait_frames(n: int) -> void:
	for _i in n:
		await get_tree().process_frame


func _save_shot(filename: String) -> void:
	await _wait_frames(6)
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	var abs_dir: String = ProjectSettings.globalize_path(OUT_DIR)
	DirAccess.make_dir_recursive_absolute(abs_dir)
	var full: String = abs_dir.path_join(filename)
	var err: Error = img.save_png(full)
	print("SHOT: %s (%dx%d) err=%d" % [full, img.get_width(), img.get_height(), err])


func _set_window_size(sz: Vector2i) -> void:
	get_tree().root.size = sz
	DisplayServer.window_set_size(sz)
	PaceManager.refresh_layout()


func _run() -> void:
	var root: Window = get_tree().root

	# 1. Title screen portrait 720x1280
	_set_window_size(Vector2i(720, 1280))
	var t_inst: Node = (load("res://scenes/title_screen.tscn") as PackedScene).instantiate()
	root.add_child(t_inst)
	await _wait_frames(8)
	await _save_shot("01_title_portrait_720x1280.png")
	t_inst.queue_free()
	await _wait_frames(2)

	# 2. Vila gameplay portrait 720x1280
	GameState.flags["intro_seen"] = true
	GameState.give_item("laranja", 2)
	GameState.player_pos = Vector3(14.6, 0.0, 12.8)
	var v_inst: VilaScene = (load("res://scenes/vila_scene.tscn") as PackedScene).instantiate() as VilaScene
	root.add_child(v_inst)
	await _wait_frames(6)
	v_inst.camera_rig.resume_follow(19.5)
	v_inst.hud.show_toast("Cap. 1 — Vila Ventania", 10.0)
	PaceManager.show_telemetry = true
	v_inst.hud._refresh_labels()
	await _save_shot("02_vila_portrait_720x1280.png")

	# 3. Tall 20:9 phone with dialogue open
	_set_window_size(Vector2i(540, 1200))
	v_inst.marina.position = Vector3(7.9, 0.0, 6.4)
	v_inst.marina.face_toward(Vector3(6.95, 0.0, 6.05))
	v_inst.camera_rig.focus_on(Vector3(6.8, 0.6, 5.8), 14.5)
	v_inst.hud.show_dialogue_preview("vovo", "Ah, e dá uma olhada na *caixinha de música* da sua mãe, ali na janela. O Mingau dormia sempre do lado dela.")
	await _save_shot("03_vila_tall_540x1200.png")
	v_inst.hud._close_dialogue()

	# 4. Landscape phone 1280x720 overview showing windmill, fountain, bakery, bridge & sea
	_set_window_size(Vector2i(1280, 720))
	v_inst.camera_rig.focus_on(Vector3(14.5, 0.5, 11.2), 23.0)
	await _save_shot("04_vila_landscape_1280x720.png")

	# 5. Tablet 4:3 with Japanese Music Box minigame open (tests CJK font rendering!)
	_set_window_size(Vector2i(1024, 768))
	I18n.set_lang("ja")
	v_inst.minigames.show_preview("musicbox")
	await _save_shot("05_minigame_ja_tablet_1024x768.png")
	I18n.set_lang("pt")

	v_inst.queue_free()
	await _wait_frames(1)
	get_tree().quit(0)
