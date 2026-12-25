extends Node
## Photographs what the icon of the app is made of; tools/photos/icons.py puts it together (the banner of Android TV
## comes from tools/loja/arte.tscn).
## xvfb-run godot --rendering-driver opengl3 --resolution 1280x720 --path . res://tools/photos/icons.tscn && python3 tools/photos/icons.py

const OUT: String = "res://tools/photos/out/icons/"
const SIDE: int = 1024


func _ready() -> void:
	call_deferred("_run")


func _wait(n: int) -> void:
	for _i in n:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw


func _run() -> void:
	for n: Node in [GameState, I18n, PaceManager, SynthAudio]:
		n.set("persistence_enabled", false)
	PaceManager.enabled_adaptive = false
	PaceManager.set_tier(0)
	I18n.set_lang("pt")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var only: PackedStringArray = OS.get_cmdline_user_args()
	if only.is_empty() or only.has("fundo"):
		await _background()
	if only.is_empty() or only.has("gente"):
		await _people()
	get_tree().quit()


## the two of them from the shoulders up, on nothing
func _people() -> void:
	var clock: ArtStage = ArtStage.new()
	add_child(clock)
	clock.time = 1.2
	var studio: PhotoStudio = PhotoStudio.new()
	studio.open(Vector2i(SIDE, SIDE))
	studio.msaa_3d = Viewport.MSAA_4X
	studio.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(studio)
	for q: Array in [["marina", 0.86, 1.18, "happy"], ["mingau", 1.12, 0.92, "happy"]]:
		var c: VinylCharacter = VinylCharacter.new()
		c.studio = studio
		c.fine = true                            # they will be as big as a hand
		c.setup(q[0], 1.0)
		c.mood = q[3]
		studio.show_person(c, q[0], Vector2(SIDE, SIDE))
		studio.frame(Vector2(SIDE, SIDE), float(SIDE) * float(q[1]), float(SIDE) * 0.5, float(SIDE) * float(q[2]), 0.12)
		await _wait(5)
		studio.get_texture().get_image().save_png(OUT + str(q[0]) + ".png")
		print("foto ", q[0])
	studio.queue_free()
	clock.queue_free()


## a green hill, the sky and its clouds
func _background() -> void:
	GameState.reset_chapter(1)
	GameState.flags["intro_seen"] = true
	GameState.place = "colina"
	var w: WorldScene = WorldScene.new()
	w.preview_mode = true
	add_child(w)
	await _wait(3)
	w.load_place("colina")
	await _wait(12)
	w.marina.visible = false
	for id: String in w.npcs:
		(w.npcs[id] as Node3D).visible = false
	var at: Vector2 = get_viewport().get_visible_rect().size
	for k in 4:
		var p: Vector3 = [Vector3(4.0, 0.0, 3.0), Vector3(9.0, 0.0, 2.0), Vector3(14.0, 0.0, 2.0), Vector3(3.0, 0.0, 9.0)][k]
		w.camera_rig.pose(p, w.camera_rig.base_scale() * 1.15, at * Vector2(0.5, 0.55))
		await _wait(4)
		get_viewport().get_texture().get_image().save_png(OUT + "fundo%d.png" % k)
	print("foto fundo")
	w.queue_free()
	await _wait(2)
