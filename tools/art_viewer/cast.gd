extends Node3D
## The whole cast in a row: … res://tools/art_viewer/cast.tscn -- out=/tmp/c.png who=marina,vovo mode=idle mood=happy t=3 cols=6

func _ready() -> void:
	var o: Dictionary = {}
	for a in OS.get_cmdline_user_args():
		var q: PackedStringArray = a.split("=")
		o[q[0]] = q[1]
	PaceManager.enabled_adaptive = false
	var stage: ArtStage = ArtStage.new()
	add_child(stage)
	stage.frozen = true
	stage.time = float(o.get("t", 3.0))
	ArtStage.now = stage.time
	var place: PlaceArt = stage.open_place(str(o.get("place", "feira")))
	for n in ["Still", "Movers", "Words", "Air"]:
		if place.has_node(n):
			(place.get_node(n) as Node3D).visible = false
	var cam: Camera3D = Camera3D.new()
	add_child(cam)
	cam.current = true
	var who: PackedStringArray = str(o.get("who", "marina")).split(",")
	var cols: int = int(o.get("cols", 6))
	var gap: float = float(o.get("gap", 1.25))
	var c0: Vector3 = Vector3(13.0, 0.0, 10.0)
	var rows: int = ceili(float(who.size()) / cols)
	for i in who.size():
		var v: VinylCharacter = VinylCharacter.new()
		v.mode = str(o.get("mode", "idle"))
		v.mood = str(o.get("mood", "normal"))
		v.is_talking = o.has("talk")
		v.is_moving = o.has("walk")
		v.setup(who[i], float(i) * 0.7)
		if o.has("signs"):
			v.set_indicator_visible(true)
		var a: float = (float(i % cols) - (cols - 1) * 0.5) * gap
		var b: float = (float(i / cols) - (rows - 1) * 0.5) * gap * 1.5
		v.position = c0 + Vector3(0.7071, 0, -0.7071) * a + Vector3(0.7071, 0, 0.7071) * b
		v.target_yaw = PI * 0.25 + float(o.get("yaw", 0.0))
		v.rotation.y = v.target_yaw
		stage.add_child(v)
	var sz: Vector2 = get_viewport().get_visible_rect().size
	stage.aim(cam, c0 + Vector3(0, 0.5, 0), sz.x / (cols * gap + 0.6), sz)
	for k in 4:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(str(o.get("out", "/tmp/cast.png")))
	if o.has("deep"):
		(stage.get_node("MovingShadows") as SubViewport).get_texture().get_image().save_png(str(o["deep"]))
	get_tree().quit()
