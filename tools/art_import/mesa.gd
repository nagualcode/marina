extends "res://tools/art_import/import_art.gd"
## Photographs, one by one and from above, the things that lie around the book of the title screen;
## tools/art_baker/mesa.py then lays them on the picnic cloth (art/tex/mesa_p.webp and mesa_l.webp).
## xvfb-run godot --rendering-driver opengl3 --path . res://tools/art_import/mesa.tscn && python3 tools/art_baker/mesa.py

const OUT: String = "res://tools/art_baker/out/mesa/"
const SIDE: float = 720.0
## [what, how it turns, how high one looks from, how big]
const THINGS: Array = [
	["item_pena", -0.6, 0.86, 1.2], ["item_concha", 0.5, 0.80, 1.2], ["item_estrela", 0.2, 0.55, 1.2], ["item_relogio", 0.3, 0.55, 1.2],
	["item_croissant", 0.8, 0.82, 1.2], ["item_pic_manga", 0.4, 0.45, 1.2], ["item_medalha", 0.1, 0.55, 1.2], ["item_coroa", 0.3, 0.72, 1.2],
	["item_br_carro", 0.9, 0.80, 1.0], ["item_br_bola", 0.4, 0.80, 1.0], ["item_br_dino", 1.1, 0.78, 0.8], ["item_br_pandeiro", 0.3, 0.86, 1.1],
	["item_paoestrela", 0.4, 0.80, 1.2], ["item_fita", 0.2, 0.7, 1.2], ["item_lente", 0.4, 0.75, 1.2], ["item_laranja", 0.2, 0.8, 1.2],
]


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var clock: ArtStage = ArtStage.new()
	add_child(clock)
	clock.time = 1.2
	var studio: PhotoStudio = PhotoStudio.new()
	studio.open(Vector2i(int(SIDE), int(SIDE)))
	studio.msaa_3d = Viewport.MSAA_4X
	studio.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(studio)
	for q: Array in THINGS:
		var n: MeshInstance3D = ToyModels.toy(q[0])
		n.rotation.y = -(PI * 0.25 + float(q[1]))
		studio.show_thing(n, 0.8)
		studio.frame(Vector2(SIDE, SIDE), SIDE * float(q[3]) * 0.8, SIDE * 0.5, SIDE * 0.56, float(q[2]))
		for _i in 4:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		studio.get_texture().get_image().save_png(OUT + str(q[0]).trim_prefix("item_") + ".png")
		print("photo ", q[0])
	get_tree().quit()
