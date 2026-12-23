class_name PlaceProps
extends Node3D
## What the story may touch in a place. The art is baked (ArtStage, PlaceArt); here it is shown, hidden, shaken and
## blown on by the names the stories use.

var stage: ArtStage
var fx: FxManager
var terrain: DioramaTerrain
var place_key: String = ""
var trolinho_node: VinylCharacter
var trolinho_rider: Node3D
var bridge_sway_amp: float = 0.0

var _shaking: Tween


## how the story stands, in the words of the art
static func art_flags(f: Dictionary) -> Dictionary:
	var a: Dictionary = {}
	for k: String in f:
		a[k] = f[k]
	a["portao"] = f.get("portao_ok", false)
	a["tele"] = f.get("tele_ok", false)
	a["rosto_acordado"] = f.get("rosto_ok", false)
	a["cilindro_saiu"] = f.get("rosto_ok", false)
	a["topo_aberto"] = f.get("festa", false)
	a["bau"] = f.get("bau_aberto", false)
	a["tela"] = f.get("pega_info", false)
	var lvl: int = int(f.get("castelo_lvl", 0))
	for k in 3:
		a["castelo%d" % (k + 1)] = lvl > k
	for p: String in ["manivela", "mola", "cilindro", "estrela"]:
		a["p_" + p] = f.get("inst_" + p, false)
	a["laranjas_colhidas"] = GameState.item_count("laranja") >= 3 or GameState.has_item("machadinha") or bool(f.get("tronco_cortado", false)) or bool(f.get("final", false))
	a["colar"] = GameState.has_item("colar") or bool(f.get("bau_aberto", false))
	a["pedra"] = GameState.has_item("pedra") or bool(f.get("cap3", false))
	return a


## opens the place, or puts it in order again after something changed
func build_place(key: String, p_terrain: DioramaTerrain, flags: Dictionary) -> void:
	terrain = p_terrain
	var f: Dictionary = art_flags(flags)
	if stage.place == null or place_key != key:
		place_key = key
		var art: PlaceArt = stage.open_place(key, f)
		terrain.use_art(art, f)
		_clear_ride()
		if key == "tunel":
			_put_cart(bool(flags.get("trol_fim", false)))
	else:
		stage.apply_flags(f)
		terrain.set_flags(f)


func refresh() -> void:
	if stage.place != null:
		build_place(place_key, terrain, GameState.flags)


func _clear_ride() -> void:
	if trolinho_node != null:
		trolinho_node.queue_free()
	trolinho_node = null
	trolinho_rider = null


func _put_cart(at_end: bool) -> void:
	trolinho_node = VinylCharacter.new()
	trolinho_node.name = "Trolinho"
	trolinho_node.setup("cart", 0.0)
	trolinho_node.position = Vector3(20.2, 0.0, 10.3) if at_end else Vector3(2.6, 0.0, 7.0)
	trolinho_node.target_yaw = PI * 0.5
	trolinho_node.rotation.y = PI * 0.5
	add_child(trolinho_node)
	trolinho_rider = trolinho_node.get_rider_mount()


# ---------- by name ----------
## the middle of a moving thing, or where the art says it stands
func spot(prop: String) -> Vector3:
	if stage.place != null:
		for m in stage.place.movers(prop):
			return m.position
	return Vector3.INF


func set_bridge_repaired(_ok: bool = true) -> void:
	refresh()
	if fx != null:
		fx.puff(Vector3(14.25, 0.2, 17.5), 14, Color("#fff3dc"), 1.0, 0.8, 5.0)
		fx.chips(Vector3(14.25, 0.4, 17.5), 10)


func set_trunk_cut(_cut: bool = true) -> void:
	refresh()
	if fx != null:
		fx.puff(Vector3(6.7, 0.2, 15.6), 12, Color("#fff3dc"), 0.9, 0.7, 4.6)
		fx.chips(Vector3(6.7, 0.4, 15.6), 14)


func hide_collected_oranges() -> void:
	refresh()


func set_castle_level(lvl: int) -> void:
	if lvl < 0 and fx != null:
		fx.splash(Vector3(10.6, 0.15, 11.4), true)
	var f: Dictionary = art_flags(GameState.flags)
	for k in 3:
		f["castelo%d" % (k + 1)] = lvl > k
	stage.apply_flags(f)
	if lvl > 0 and fx != null:
		fx.puff(Vector3(10.6, 0.3, 11.4), 8, Color("#f6e2b8"), 0.6, 0.5, 3.4)


func hide_shell() -> void:
	refresh()
	if fx != null:
		fx.burst(Vector3(13.4, 0.2, 13.6), 8, [Color("#ffe3d6"), Color("#ffb6a0")], 0.8)


func set_lever_state(_right: bool) -> void:
	refresh()


func shake_orange_tree() -> void:
	shake("laranjeira", 0.05)
	if fx != null:
		fx.leaves(Vector3(20.5, 1.7, 13.6), 10)


## a thing trembles on its feet for a moment
func shake(prop: String, amount: float = 0.05, dur: float = 0.55) -> void:
	if stage.place == null:
		return
	var L: Array[MeshInstance3D] = stage.place.movers(prop)
	if L.is_empty():
		return
	if _shaking != null and _shaking.is_running():
		_shaking.kill()
	_shaking = create_tween()
	_shaking.tween_method(func(u: float) -> void:
		var a: float = sin(u * 26.0) * amount * (1.0 - u)
		for n in L:
			if is_instance_valid(n):
				n.rotation = Vector3(a, 0.0, a * 0.8)
	, 0.0, 1.0, dur)


## the film of a thing runs ahead for a while: a mill spun by a strong breath
func hurry(prop: String, seconds: float, dur: float) -> void:
	if stage.place == null:
		return
	var mats: Array[ShaderMaterial] = []
	for n in stage.place.movers(prop):
		for s in n.mesh.get_surface_count():
			var m: ShaderMaterial = n.get_active_material(s) as ShaderMaterial
			if n.get_surface_override_material(s) == null:
				m = m.duplicate() as ShaderMaterial
				n.set_surface_override_material(s, m)
			mats.append(m)
	if mats.is_empty():
		return
	var from: float = float(mats[0].get_shader_parameter("shift")) if mats[0].get_shader_parameter("shift") != null else 0.0
	var tw: Tween = create_tween()
	tw.tween_method(func(v: float) -> void:
		for m in mats:
			m.set_shader_parameter("shift", v)
	, from, from + seconds, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished
