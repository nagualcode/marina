extends Node3D
## Things of the bag and of the story, side by side, all of them about as big:
## … res://tools/art_viewer/toys.tscn -- out=/tmp/t.png names=mala,item_estrela cols=12 t=3 place=feira yaw=0.6

func _ready() -> void:
	var o: Dictionary = {}
	for a in OS.get_cmdline_user_args():
		var k: int = a.find("=")
		o[a.substr(0, k)] = a.substr(k + 1)
	PaceManager.enabled_adaptive = false
	var stage: ArtStage = ArtStage.new()
	add_child(stage)
	stage.frozen = true
	stage.time = float(o.get("t", 3.0))
	ArtStage.now = stage.time
	var place: PlaceArt = stage.open_place(str(o.get("place", "feira")))
	for n in place.get_children():
		if not str(n.name) in ["Ground", "Water"]:
			(n as Node3D).visible = false
	var cam: Camera3D = Camera3D.new()
	add_child(cam)
	cam.current = true
	var names: PackedStringArray = str(o.get("names", "mala")).split(",")
	var cols: int = int(o.get("cols", 12))
	var gap: float = float(o.get("gap", 1.3))
	var c0: Vector3 = Vector3(13.0, 0.0, 10.0)
	var rows: int = ceili(float(names.size()) / cols)
	var holds: Array[Node3D] = []
	for i in names.size():
		var q: PackedStringArray = names[i].split(":")          # name:how big it is
		var hold: Node3D = Node3D.new()
		var a: float = (float(i % cols) - (cols - 1) * 0.5) * gap
		var b: float = (float(i / cols) - (rows - 1) * 0.5) * gap * 1.55
		hold.position = c0 + Vector3(0.7071, 0, -0.7071) * a + Vector3(0.7071, 0, 0.7071) * b + Vector3(0, 0.55, 0)
		hold.rotation.y = float(o.get("yaw", 0.6))
		hold.scale = Vector3.ONE * (1.0 / float(q[1]) if q.size() > 1 else 1.0)
		stage.add_child(hold)
		var n: MeshInstance3D = ToyModels.toy(q[0])
		if n != null:
			hold.add_child(n)
		holds.append(hold)
	var sz: Vector2 = get_viewport().get_visible_rect().size
	stage.aim(cam, c0 + Vector3(0, 0.5, 0), sz.x / (cols * gap + 0.4), sz)
	for k in 5:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(str(o.get("out", "/tmp/toys.png")))
	get_tree().quit()
