extends Node3D
## Takes pictures of the baked places, to set beside the web version's.
## … res://tools/art_viewer/viewer.tscn -- out=/tmp/a.png place=vila at=14.6,12.6 s=1.86 [flags=final] [t=3]

var stage: ArtStage
var cam: Camera3D


func _ready() -> void:
	var o: Dictionary = {}
	for a in OS.get_cmdline_user_args():
		var q: PackedStringArray = a.split("=")
		o[q[0]] = q[1]
	PaceManager.enabled_adaptive = false
	stage = ArtStage.new()
	add_child(stage)
	cam = Camera3D.new()
	add_child(cam)
	cam.current = true
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#86daf3")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	cam.environment = env
	stage.frozen = true
	stage.time = float(o.get("t", 3.0))
	var flags: Dictionary = {}
	for f in str(o.get("flags", "")).split(",", false):
		flags[f] = true
	var at: PackedStringArray = str(o.get("at", "14,12")).split(",")
	for key in str(o.get("place", "vila")).split(","):
		stage.open_place(key, flags)
		var sz: Vector2 = get_viewport().get_visible_rect().size
		stage.aim(cam, Vector3(float(at[0]), 0, float(at[1])), float(o.get("s", 1.86)) * ArtStage.S3 * sz.x / float(o.get("w", 400.0)), sz)
		for k in 4:
			await RenderingServer.frame_post_draw
		var im: Image = get_viewport().get_texture().get_image()
		im.save_png(str(o.get("out", "/tmp/view_%s.png")).replace("%s", key))
	get_tree().quit()
