extends SceneTree
## Headless unit & smoke test suite for Marina Está de Férias (Godot 4.8 port).

var passed: int = 0
var failed: int = 0


func _init() -> void:
	call_deferred("_run_all")


func _assert(cond: bool, msg: String) -> void:
	if cond:
		passed += 1
		print("PASS: %s" % msg)
	else:
		failed += 1
		printerr("FAIL: %s" % msg)


func _run_all() -> void:
	print("=== Marina Godot 4.8 Automated Test Suite ===")

	# 1. I18n tests
	var i18n_node: Node = root.get_node_or_null("I18n")
	_assert(i18n_node != null, "I18n autoload present")
	if i18n_node != null:
		var cnt: int = int(i18n_node.call("entry_count"))
		_assert(cnt >= 1400, "I18n loaded >= 1400 entries (got %d)" % cnt)
		i18n_node.call("set_lang", "en")
		_assert(str(i18n_node.call("t", "Pausa")) == "Paused", "I18n EN translates 'Pausa' -> 'Paused'")
		i18n_node.call("set_lang", "fr")
		_assert(str(i18n_node.call("t", "Continuar")) == "Continuer", "I18n FR translates 'Continuar' -> 'Continuer'")
		i18n_node.call("set_lang", "ja")
		_assert(str(i18n_node.call("t", "Pausa")) == "ポーズ", "I18n JA translates 'Pausa' -> 'ポーズ'")
		i18n_node.call("set_lang", "pt")

	# 2. ProcMesh tests
	var moulds: Array[String] = ["skull", "nuvem", "cap", "dome", "skirt", "pot", "cone", "bowl", "egg", "star5", "heart", "leaf"]
	for mname in moulds:
		var mm: ArrayMesh = ProcMesh.mould(mname, 1)
		_assert(mm != null and mm.get_surface_count() > 0, "ProcMesh.mould('%s') has surface" % mname)
		var arrs: Array = mm.surface_get_arrays(0)
		var verts: PackedVector3Array = arrs[Mesh.ARRAY_VERTEX] as PackedVector3Array
		var norms: PackedVector3Array = arrs[Mesh.ARRAY_NORMAL] as PackedVector3Array
		_assert(verts.size() > 10 and norms.size() == verts.size(), "ProcMesh '%s' verts=%d valid normals" % [mname, verts.size()])

	var rbox: ArrayMesh = ProcMesh.rounded_box(Vector3(1, 2, 1), 0.1, 2)
	_assert(rbox.get_surface_count() > 0, "ProcMesh.rounded_box builds cleanly")

	# 3. DioramaTerrain & A* navigation tests
	var terrain: DioramaTerrain = DioramaTerrain.new()
	root.add_child(terrain)
	terrain.build_vila(false)
	_assert(terrain.is_walkable(Vector3(7.6, 0.0, 5.3)), "Spawn (7.6, 5.3) is walkable")
	_assert(not terrain.is_walkable(Vector3(14.25, 0.0, 17.5)), "River center blocked when bridge is broken")
	var path_plaza: PackedVector3Array = terrain.find_path(Vector3(7.6, 0.0, 5.3), Vector3(14.6, 0.0, 13.0))
	_assert(path_plaza.size() > 2, "A* finds valid path from spawn to plaza (steps=%d)" % path_plaza.size())
	terrain.set_bridge_open(true)
	_assert(terrain.is_walkable(Vector3(14.25, 0.0, 17.5)), "River bridge crossing unlocked when ponte_ok=true")
	var path_south: PackedVector3Array = terrain.find_path(Vector3(14.25, 0.0, 14.5), Vector3(14.25, 0.0, 20.5))
	_assert(path_south.size() > 2, "A* crosses repaired bridge to south bank (steps=%d)" % path_south.size())
	terrain.queue_free()

	# 4. SynthAudio PCM synthesis tests
	var audio_node: Node = root.get_node_or_null("SynthAudio")
	_assert(audio_node != null, "SynthAudio autoload present")
	if audio_node != null:
		for inst in ["bell", "pno", "vibe", "bass", "kal"]:
			var wav: AudioStreamWAV = audio_node.call("synthesize_note", inst, 64) as AudioStreamWAV
			_assert(wav != null and wav.data.size() > 2000, "SynthAudio '%s' WAV bytes=%d" % [inst, wav.data.size() if wav != null else 0])

	# 5. PaceManager tests
	var pace_node: Node = root.get_node_or_null("PaceManager")
	_assert(pace_node != null, "PaceManager autoload present")
	if pace_node != null:
		for t_idx in 6:
			pace_node.call("set_tier", t_idx, false)
			var cfg: Dictionary = pace_node.call("get_tier_settings") as Dictionary
			_assert(float(cfg.get("scale", 0.0)) > 0.5, "PACE tier %d valid scale=%.2f" % [t_idx, float(cfg.get("scale", 0.0))])
		pace_node.call("set_tier", 1, false)

	# 6. Scene instantiation smoke tests
	var t_scene: PackedScene = load("res://scenes/title_screen.tscn") as PackedScene
	var t_inst: Node = t_scene.instantiate()
	_assert(t_inst != null, "TitleScreen instantiates cleanly")
	t_inst.free()

	var v_scene: PackedScene = load("res://scenes/vila_scene.tscn") as PackedScene
	var v_inst: Node = v_scene.instantiate()
	root.add_child(v_inst)
	await process_frame
	_assert(v_inst.get("marina") != null, "VilaScene spawned Marina")
	var npcs_d: Dictionary = v_inst.get("npcs") as Dictionary
	_assert(npcs_d.size() == 7, "VilaScene spawned all 7 villagers (got %d)" % npcs_d.size())
	v_inst.queue_free()

	print("=== Summary: %d passed, %d failed ===" % [passed, failed])
	quit(0 if failed == 0 else 1)
