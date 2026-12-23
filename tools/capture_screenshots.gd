extends Node
## Visual verification screenshot harness for complete Chapter 1 (all 5 locations, festival dusk, and Region Map).

const OUT_DIR: String = "res://screenshots"


func _ready() -> void:
	call_deferred("_run")


func _wait_frames(n: int) -> void:
	for _i in n:
		await get_tree().process_frame


func _save_shot(filename: String) -> void:
	await _wait_frames(8)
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
	GameState.persistence_enabled = false
	I18n.persistence_enabled = false
	PaceManager.persistence_enabled = false
	SynthAudio.persistence_enabled = false
	GameState.reset_chapter()

	# 1. Title screen portrait 720x1280
	_set_window_size(Vector2i(720, 1280))
	var t_inst: Node = (load("res://scenes/title_screen.tscn") as PackedScene).instantiate()
	root.add_child(t_inst)
	await _wait_frames(10)
	await _save_shot("01_title_portrait.png")
	_set_window_size(Vector2i(1280, 720))
	I18n.set_lang("ja")
	await _wait_frames(8)
	await _save_shot("11_title_landscape_ja.png")
	I18n.set_lang("pt")
	t_inst.queue_free()
	await _wait_frames(2)

	# Mount WorldScene once and tour all 5 locations + Region Map
	GameState.flags["intro_seen"] = true
	GameState.flags["ponte_ok"] = true
	GameState.seen_places = {"vila": true, "bosque": true, "praia": true, "tunel": true, "colina": true}
	GameState.eggs = {"poco": true, "moinho": true, "sapos": true, "castelo": true}
	GameState.give_item("lanternaacesa", 1)
	GameState.give_item("concha", 1)

	var w_inst: WorldScene = (load("res://scenes/world_scene.tscn") as PackedScene).instantiate() as WorldScene
	root.add_child(w_inst)
	await _wait_frames(4)

	# 2. Vila Ventania twilight festival 1280x720
	_set_window_size(Vector2i(1280, 720))
	GameState.flags["final"] = true
	w_inst._build_place_contents("vila", "nuvem")
	w_inst.marina.position = Vector3(14.5, 0.0, 13.0)
	w_inst.camera_rig.yaw_deg = 0.0
	w_inst.camera_rig.focus_on(Vector3(14.8, 0.8, 11.2), 18.5)
	w_inst.hud.show_toast("Vila Ventania", 8.0)
	PaceManager.show_telemetry = false
	w_inst.hud._refresh_labels()
	await _save_shot("02_vila_dusk_festival.png")
	GameState.flags.erase("final")

	# 3. Bosque dos Sussurros lake, Dona Tartaruga, Raposo & Luminhos island 1280x720
	w_inst._build_place_contents("bosque", "vila")
	w_inst.marina.position = Vector3(10.0, 0.0, 12.6)
	w_inst.camera_rig.focus_on(Vector3(14.4, 0.7, 12.2), 20.5)
	w_inst.hud.show_toast("Bosque dos Sussurros", 8.0)
	await _save_shot("03_bosque_lake_tortoise.png")

	# 4. Praia dos Búzios lighthouse, pier, boats, mine mouth 1280x720
	GameState.flags["castelo_lvl"] = 2
	w_inst._build_place_contents("praia", "vila")
	w_inst.marina.position = Vector3(13.2, 0.0, 9.2)
	w_inst.camera_rig.focus_on(Vector3(13.4, 1.0, 9.8), 26.5)
	w_inst.hud.show_toast("Praia dos Búzios", 8.0)
	await _save_shot("04_praia_lighthouse_pier.png")

	# 5. Túnel da Velha Mina dark cavern lit by Marina's lantern + crystals + trolinho 1280x720
	w_inst._build_place_contents("tunel", "praia")
	w_inst.marina.position = Vector3(6.2, 0.0, 7.2)
	w_inst.camera_rig.focus_on(Vector3(9.6, 0.5, 6.8), 20.5)
	w_inst.hud.show_toast("Túnel da Velha Mina", 8.0)
	await _save_shot("05_tunel_minecart_lantern.png")

	# 6. Colina dos Ventos floating hilltop above clouds, rope bridge, wind chimes, Mingau & Sopro 1280x720
	w_inst._build_place_contents("colina", "tunel")
	w_inst.marina.position = Vector3(14.8, 0.0, 7.6)
	w_inst.camera_rig.focus_on(Vector3(16.6, 1.3, 8.6), 24.5)
	w_inst.hud.show_toast("Colina dos Ventos", 8.0)
	await _save_shot("06_colina_clouds_peak.png")

	# 7. Region Map portrait 720x1280
	_set_window_size(Vector2i(720, 1280))
	w_inst.region_map.open_preview("colina")
	await _save_shot("07_region_map_portrait.png")
	w_inst.region_map.close()

	# 8. Live 3D Dialogue Portrait + 3D Inventory Icons (portrait 720x1280)
	w_inst._build_place_contents("vila", "start")
	w_inst.camera_rig.focus_on(Vector3(9.5, 0.7, 7.0), 17.5)
	w_inst.hud.call("_set_dialogue_portrait", "marina")
	w_inst.hud._dlg_speaker_panel.visible = true
	w_inst.hud._dlg_speaker_label.text = "Marina"
	w_inst.hud._dlg_text.text = "Olha só! O vento trouxe cheirinho de *bolo* da Dona Broa!"
	w_inst.hud._dlg_text.visible_characters = -1
	w_inst.hud._dlg_next_hint.visible = true
	w_inst.hud._dlg_catcher.visible = true
	await _save_shot("08_dialogue_portrait_3d.png")
	w_inst.hud.call("_close_dialogue")

	# 9. 3D ART3 Illustrated Story Card (portrait 720x1280)
	w_inst.hud._story_title.text = "Vila Ventania"
	w_inst.hud._story_body.text = "Na Vila Ventania, onde o vento sopra até dentro dos bolsos, mora a Marina com o Vovô Tonico e o Mingau."
	w_inst.hud._story_meta.visible = false
	w_inst.hud.call("_mount_story_art", "hill")
	w_inst.hud._story_backdrop.visible = true
	await _save_shot("09_story_card_art3.png")
	w_inst.hud._story_backdrop.visible = false
	w_inst.hud.call("_mount_story_art", "")

	# 10. 3D Interactive Music Box Minigame (portrait 720x1280)
	w_inst.minigames.call("_setup_memory", "musicbox")
	w_inst.minigames._status_lbl.text = "Sua vez!"
	w_inst.minigames._backdrop.visible = true
	w_inst.minigames.call("_on_layout_changed", PaceManager.layout_info)
	await _save_shot("10_minigame_3d_musicbox.png")
	w_inst.minigames._backdrop.visible = false

	# 12. Chapter 2 — Feira Funk (landscape 1280x720)
	_set_window_size(Vector2i(1280, 720))
	GameState.reset_chapter(2)
	GameState.flags["groove"] = true
	w_inst._build_place_contents("feira", "mapa")
	w_inst.marina.position = Vector3(13.6, 0.0, 10.2)
	w_inst.camera_rig.yaw_deg = 0.0
	w_inst.camera_rig.focus_on(Vector3(14.2, 0.8, 7.6), 21.5)
	w_inst.hud.show_toast("Capítulo 2 — Feira Funk", 8.0)
	await _save_shot("12_ch2_feira_funk.png")

	# 13. Chapter 2 — Pirâmide do Ritmo (landscape 1280x720)
	GameState.flags["portao_ok"] = true
	GameState.flags["festa"] = true
	GameState.flags["tele_ok"] = true
	w_inst._build_place_contents("piramide", "mapa")
	w_inst.marina.position = Vector3(12.0, 0.0, 14.2)
	w_inst.camera_rig.focus_on(Vector3(12.0, 1.0, 9.5), 21.0)
	w_inst.hud.show_toast("Capítulo 2 — Pirâmide do Ritmo", 8.0)
	await _save_shot("13_ch2_piramide.png")

	# 14. Chapter 3 — Champ de Mars & Yellow Eiffel Tower 1906 (landscape 1280x720)
	GameState.reset_chapter(3)
	w_inst._build_place_contents("marte", "mapa")
	w_inst.marina.position = Vector3(12.1, 0.0, 16.4)
	w_inst.camera_rig.focus_on(Vector3(15.2, 1.6, 11.2), 24.5)
	w_inst.hud.show_toast("Capítulo 3 — Champ de Mars (1906)", 8.0)
	await _save_shot("14_ch3_marte_eiffel.png")

	# 15. Chapter 3 — Bagatelle & Santos Dumont's 14-bis (landscape 1280x720)
	GameState.flags["envernizado"] = true
	w_inst._build_place_contents("bagatelle", "mapa")
	w_inst.marina.position = Vector3(11.6, 0.0, 14.8)
	w_inst.camera_rig.focus_on(Vector3(13.8, 1.1, 13.8), 21.5)
	w_inst.hud.show_toast("Capítulo 3 — Bagatelle (14-bis)", 8.0)
	await _save_shot("15_ch3_bagatelle_14bis.png")

	GameState.reset_chapter(1)
	w_inst.queue_free()
	await _wait_frames(1)
	get_tree().quit(0)
