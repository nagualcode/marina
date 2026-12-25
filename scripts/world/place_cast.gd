class_name PlaceCast
extends Node3D
## Who lives in each place, where they stand and what they do with their time: villagers who stretch their legs and
## look up when Marina comes near, hens and pigeons that run from her, ducks, crabs, snails, jellyfish of the sky,
## walkers of Paris, and the kitten who follows her everywhere. All of it as in the web version.

const PEOPLE_LOOK: float = 2.4       ## how near she has to come for them to look at her

## one of those who live here, and what is on their mind
class Soul:
	var id: String = ""
	var body: VinylCharacter
	var kind: String = "person"
	var home: Vector3 = Vector3.ZERO
	var yaw: float = 0.0
	var area: Rect2 = Rect2()
	var shy: float = 0.0
	var fast: float = 2.6
	var slow: float = 0.8
	var path: PackedVector3Array = PackedVector3Array()
	var spd: float = 0.8
	var rest: float = 1.0
	var watching: bool = false
	var swims: bool = false
	var flee: float = -9.0
	var step: int = 0
	var stops: Array = []
	var seed_v: float = 0.0
	var mode0: String = "idle"
	var turns: bool = true
	var held: bool = false
	var y0: float = 0.0
	var up: float = 0.0
	var late: float = 0.0        ## since when nobody has asked them what they want to do


var marina: VinylCharacter
var terrain: DioramaTerrain
var fx: FxManager
var npcs: Dictionary = {}              ## those the story knows by name, and those who only wave back
var hens: Array[VinylCharacter] = []
var frogs: Array[VinylCharacter] = []
var luminhos: Array[VinylCharacter] = []
var bats: Array[VinylCharacter] = []
var goats: Array[VinylCharacter] = []
var crabs: Array[VinylCharacter] = []
var souls: Array[Soul] = []
var place_key: String = ""
var story_on: bool = false             ## a scene is being played: nobody wanders off
var _gulls: Array[Node3D] = []
var _over: Vector2 = Vector2(12.0, 9.0)  ## what the gulls fly around
var _dive_to: Vector3 = Vector3.ZERO   ## where one of them comes down for a fish
var _dive_t: float = -1.0
var _signs: MultiMeshInstance3D        ## the stars over the heads of those who have something to say
var dark_feet: bool = false            ## a round shade under everybody, when there are no pictures of moving shadows
var _feet: MultiMeshInstance3D
var _singer: Soul = null               ## the kiskadee that knows the way
var _song_t: float = 0.0
var _whale: Node3D
var _whale_up: float = 0.0
var _toys: Dictionary = {}             ## what the story puts here and there: {node, solid}
var _cars: Array[Dictionary] = []      ## the traffic of the street of chapter 5
var _halt: bool = false                ## the cars wait at the crossing
var _cars_from: int = 0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func clear() -> void:
	for ch in get_children():
		if ch == _signs or ch == _feet:
			continue
		remove_child(ch)
		ch.queue_free()
	npcs.clear()
	hens.clear()
	frogs.clear()
	luminhos.clear()
	bats.clear()
	goats.clear()
	crabs.clear()
	souls.clear()
	_gulls.clear()
	_toys.clear()
	_cars.clear()
	_halt = false
	_whale = null
	_singer = null


func soul_of(id: String) -> Soul:
	for s in souls:
		if s.id == id:
			return s
	return null


func _r(a: float = 0.0, b: float = 1.0) -> float:
	return _rng.randf_range(a, b)


## x and y as in the web version (y is Godot's z); face: where they look; o: mode, z, sign, solid, col, kind, area, shy...
func _put(id: String, look: String, x: float, y: float, face: Vector2 = Vector2(1, 1), o: Dictionary = {}) -> Soul:
	var v: VinylCharacter = VinylCharacter.new()
	v.name = id.capitalize().replace(" ", "")
	v.mode = str(o.get("mode", "idle"))
	v.setup(look, float(o.get("seed", fmod(x * 3.0 + y, 9.0))), str(o.get("col", "")))
	var z: float = float(o.get("z", 0.0))
	v.position = Vector3(x, z if o.has("z") else terrain.get_ground_y(x, y), y)
	v.target_yaw = atan2(face.x, face.y)
	v.rotation.y = v.target_yaw
	add_child(v)
	v.set_indicator_visible(bool(o.get("sign", false)))
	var s: Soul = Soul.new()
	s.id = id
	s.body = v
	s.kind = str(o.get("kind", "person"))
	s.home = v.position
	s.yaw = v.target_yaw
	s.mode0 = v.mode
	s.seed_v = v.seed_v
	s.y0 = v.position.y
	s.rest = _r(0.0, 2.0) if s.kind == "wander" else _r(3.0, 11.0)
	s.area = o.get("area", Rect2()) as Rect2
	s.shy = float(o.get("shy", 0.0))
	s.fast = float(o.get("fast", 2.6))
	s.slow = float(o.get("slow", 0.8))
	s.swims = bool(o.get("swims", false))
	s.turns = bool(o.get("turns", s.kind == "person"))
	s.stops = o.get("stops", []) as Array
	souls.append(s)
	if o.has("solid"):
		terrain.register_obstacle_circle(Vector2(x, y), float(o["solid"]))
	if bool(o.get("named", true)):
		npcs[id] = v
	return s


func _who(id: String, x: float, y: float, face: Vector2 = Vector2(1, 1), o: Dictionary = {}) -> Soul:
	var d: Dictionary = {"sign": true, "solid": 0.38}
	d.merge(o, true)
	return _put(id, str(d.get("look", id)), x, y, face, d)


func _beast(id: String, look: String, x: float, y: float, area: Rect2, o: Dictionary = {}) -> Soul:
	var d: Dictionary = {"kind": "wander", "area": area, "seed": _r(0.0, 9.0), "named": false}
	d.merge(o, true)
	return _put(id, look, x, y, Vector2.from_angle(_r() * TAU), d)


func _walker(id: String, stops: Array) -> Soul:
	return _put(id, id, stops[0].x, stops[0].y, Vector2(1, 1), {"kind": "walker", "stops": stops, "turns": false})


func _cat() -> void:
	var p: Vector3 = marina.position
	var q: Vector3 = terrain.nearest_walkable(p + Vector3(0.7, 0.0, 0.5))
	_put("mingau", "mingau", q.x, q.z, Vector2(1, 1), {"kind": "cat"})


## papai walks beside her, a step behind, and stops when she stops
func _papai() -> void:
	var p: Vector3 = marina.position
	var q: Vector3 = terrain.nearest_walkable(p + Vector3(-0.9, 0.0, 0.7))
	_put("dade", "dade", q.x, q.z, Vector2(1, 1), {"kind": "cat", "sign": false})


## something the story leaves in the place: which one, where, turned how much (as on paper: clockwise from the right)
func put_toy(id: String, what: String, at: Vector3, turn: float = 0.0, size: float = 1.0, solid: float = 0.0) -> MeshInstance3D:
	drop_toy(id)
	var n: MeshInstance3D = ToyModels.toy(what)
	if n == null:
		return null
	n.position = at
	n.rotation.y = -turn
	n.scale = Vector3.ONE * size
	add_child(n)
	var c: Vector3 = Vector3(at.x, at.z, solid)
	if solid > 0.0:
		terrain.register_obstacle_circle(Vector2(at.x, at.z), solid)
	_toys[id] = {"node": n, "solid": c}
	return n


func drop_toy(id: String) -> void:
	if not _toys.has(id):
		return
	var c: Vector3 = _toys[id]["solid"]
	(_toys[id]["node"] as Node).queue_free()
	_toys.erase(id)
	if c.z > 0.0:
		terrain.forget_obstacle_circle(c)


func toy_of(id: String) -> MeshInstance3D:
	return _toys[id]["node"] if _toys.has(id) else null


# ---------- the cars ----------
const LANES: Array = [[8.2, -1.0], [9.6, 1.0]]         ## where each lane runs, and which way
const STOP: Array = [15.55, 11.05]                     ## where the nose of the first one waits
const CAR_LONG: Dictionary = {"onibus5": 1.75, "van5": 1.0, "taxi5": 0.86, "carro5a": 0.86, "carro5b": 0.86, "carro5c": 0.86}

func _traffic(list: Array) -> void:
	for q: Array in list:
		var n: MeshInstance3D = ToyModels.toy(q[0])
		if n == null:
			continue
		var lane: int = q[1]
		n.position = Vector3(q[2], 0.0, LANES[lane][0])
		n.rotation.y = 0.0 if LANES[lane][1] > 0.0 else PI
		add_child(n)
		_cars.append({"node": n, "lane": lane, "v": 2.4, "top": q[3], "long": CAR_LONG[q[0]]})


func _drive(delta: float) -> void:
	for c in _cars:
		var n: Node3D = c["node"]
		var way: float = LANES[c["lane"]][1]
		var nose: float = n.position.x * way + float(c["long"])          # everything as if it went to the right
		var stop: float = float(STOP[c["lane"]]) * way
		var room: float = INF
		if _halt and nose <= stop + 0.12:
			room = stop - nose
		for o in _cars:
			if o != c and o["lane"] == c["lane"]:
				var tail: float = (o["node"] as Node3D).position.x * way - float(o["long"])
				if tail > nose - 0.5:
					room = minf(room, tail - nose - 0.5)
		var wish: float = minf(float(c["top"]), maxf(0.0, room) * 1.7)
		c["v"] = move_toward(float(c["v"]), wish, delta * (5.2 if wish < float(c["v"]) else 1.7))
		if room < 0.04:
			c["v"] = 0.0
		n.position.x += float(c["v"]) * way * delta
		if n.position.x * way > (40.0 if way > 0.0 else 12.0):            # out of the picture: it comes round again
			var last: float = -12.0 if way > 0.0 else -40.0
			for o in _cars:
				if o != c and o["lane"] == c["lane"]:
					last = minf(last, (o["node"] as Node3D).position.x * way - float(o["long"]) - 3.2)
			n.position.x = last * way
			c["v"] = float(c["top"])


## the button was pressed: the wait ends when nobody is on the crossing any more
func stop_traffic() -> void:
	_halt = true
	for k in 90:
		var clear_way: bool = true
		for c in _cars:
			var x: float = (c["node"] as Node3D).position.x
			var long: float = float(c["long"])
			var nose: float = x * LANES[c["lane"]][1] + long
			if x + long > 11.3 and x - long < 15.3 or float(c["v"]) > 0.3 and nose <= float(STOP[c["lane"]]) * LANES[c["lane"]][1] + 0.12 and nose > float(STOP[c["lane"]]) * LANES[c["lane"]][1] - 3.0:
				clear_way = false
		if clear_way and k > 6:
			return
		await get_tree().create_timer(0.1).timeout
		if not is_inside_tree():
			return


func free_traffic() -> void:
	_halt = false


func _flock(n: int, cx: float, cy: float, rx: float, ry: float, area: Rect2) -> void:
	for k in n:
		var a: float = k * 2.4 + _r() * 0.8
		var q: float = sqrt((k + 0.4) / n) * (0.8 + _r() * 0.4)
		_beast("pombo%d" % k, "pigeon", cx + cos(a) * q * rx, cy + sin(a) * q * ry, area, {"shy": 1.9, "fast": 4.2, "slow": 0.6, "kind": "bird"})


func _seagulls(n: int, over: Vector2 = Vector2(12.0, 9.0)) -> void:
	_over = over
	for k in n:
		var g: MeshInstance3D = ToyModels.toy("gaivota")
		if g != null:
			g.layers = 1
			add_child(g)
			_gulls.append(g)


## one of the gulls comes down for something and goes back to its round; the wait ends when it is there
func gull_dive(to: Vector3) -> void:
	if _gulls.is_empty():
		return
	_dive_to = to
	_dive_t = 0.0
	await get_tree().create_timer(1.1).timeout


## what stands beside a road at the crossroads of the dunes, while the verse is being followed
func put_mark(what: String, at: Vector3) -> void:
	match what:
		"canta", "quieto":
			var post: MeshInstance3D = ToyModels.toy("fitas1")
			var b: Soul = _put("bemtevi" if what == "canta" else "passaro%d" % souls.size(), "bemtevi", at.x, at.z, Vector2(-1, 0.3), {"kind": "still", "z": 0.0, "mode": "sing" if what == "canta" else "idle"})
			b.body.scale = Vector3.ONE * 1.7
			b.body.position.y = 0.72
			b.y0 = 0.72
			if post != null:
				post.free()
			var stump: MeshInstance3D = ToyModels.toy("tronco")
			if stump != null:
				stump.position = Vector3(at.x, 0.42, at.z)
				stump.rotation = Vector3(0.0, 0.6, PI * 0.5)
				add_child(stump)
			if what == "canta":
				_singer = b
		_:
			var n: MeshInstance3D = ToyModels.toy(what)
			if n == null:
				return
			n.position = Vector3(at.x, 0.0, at.z)
			n.scale = Vector3.ONE * (0.82 if what in ["torto", "reto"] else 1.35)
			add_child(n)
	terrain.register_obstacle_circle(Vector2(at.x, at.z), 0.3)
	terrain.rebuild_nav()


func populate(key: String, f: Dictionary) -> void:
	clear()
	if _signs == null:
		_signs = ToyModels.crowd("sinal", 24, 1)
		add_child(_signs)
	place_key = key
	_rng.seed = hash(key)
	match key:
		"vila":
			if bool(f.get("final", false)):
				_who("vovo", 13.2, 12.1, Vector2(1, 0))
				_who("tito", 16.4, 8.8, Vector2(1, 1), {"mode": "wave"})
				_who("lia", 17.1, 9.5, Vector2(1, 1), {"mode": "wave"})
				_who("broa", 12.2, 9.4)
				_who("prego", 17.8, 11.3)
				_who("cepilho", 12.4, 10.8)
				# Marina lands in the middle: nobody with a big hat stands before her
				_who("flor", 16.0, 11.0)
				_who("mochibu", 13.1, 13.0)
				_put("mingau", "mingau", 15.35, 12.95, Vector2(1, 1), {"kind": "cat"})
				_put("sopro", "sopro", 14.6, 12.4, Vector2(1, 1), {"z": 1.12, "kind": "orbit"})
			else:
				_who("vovo", 6.95, 6.05, Vector2(1, 0.2), {"mode": "sit"})
				_who("tito", 20.3, 7.5, Vector2(1, 1), {"mode": "kite"})
				_who("lia", 21.3, 8.2)
				_who("broa", 11.7, 8.5, Vector2(1, 1), {"mode": "work"})
				_who("prego", 18.6, 8.5)
				_who("cepilho", 12.6, 15.1, Vector2(1, 1), {"mode": "work"})
				_who("flor", 22.9, 14.8, Vector2(1, 1), {"mode": "work"})
				_who("mochibu", 12.1, 12.7)
			_put("biscoito", "dog", 16.2, 12.2, Vector2(-1, 1), {"mode": "sleep", "solid": 0.5, "kind": "still"})
			var yard: Rect2 = Rect2(5.8, 9.2, 4.4, 3.0)
			for q: Array in [[7.6, 10.6, ""], [8.6, 11.6, "#e8a05a"], [9.4, 10.2, ""]]:
				var h: Soul = _beast("hen%d" % hens.size(), "hen", q[0], q[1], yard, {"shy": 1.6, "col": q[2], "named": true})
				hens.append(h.body)
			for k in 3:
				_beast("pardal%d" % k, "sparrow", 13.4 + k * 0.7, 8.6 + k * 0.5, Rect2(12.6, 8.4, 4.0, 3.6), {"shy": 2.2, "fast": 4.0, "kind": "bird"})
		"bosque":
			_who("raposo", 11.0, 7.0, Vector2(1, 1), {"look": "fox", "solid": 0.4})
			var island: bool = bool(f.get("tart_ilha", false))
			var t: Soul = _put("tartaruga", "tortoise", 15.3 if island else 11.1, 13.4 if island else 13.3, Vector2(1, 1) if island else Vector2(1, 0), {"sign": true, "kind": "still", "mode": "swim" if island else ("idle" if bool(f.get("tartaruga_acordada", false)) else "sleep")})
			if not island:
				terrain.register_obstacle_circle(Vector2(t.home.x, t.home.z), 1.15)
			for k in 6:
				if bool(f.get("luminhos", false)) and k > 2:
					continue
				var l: Soul = _put("lum%d" % k, "luminho", 18.6 + cos(k) * 1.4, 11.9 + sin(k * 1.3) * 1.2, Vector2(1, 1), {"z": 1.0, "kind": "luminho", "seed": k * 2.3, "named": false})
				luminhos.append(l.body)
			var col: Array = ["#4fae74", "#7cc84a", "#b6d23e", "#f0b43a"]
			var pads: Array = [Vector2(13.4, 16.2), Vector2(15.4, 17.4), Vector2(11.6, 14.6), Vector2(14.5, 16.7)]
			for k in 4:
				var s: Soul = _put("frog%d" % k, "frog", pads[k].x, pads[k].y, Vector2(1, -0.4) if k != 2 else Vector2(1, 0.6), {"kind": "still", "col": col[k], "seed": k * 1.7})
				frogs.append(s.body)
			for q: Vector2 in [Vector2(15.0, 11.0), Vector2(20.5, 10.4)]:
				_beast("pato%d" % int(q.x), "duck", q.x, q.y, Rect2(13.4, 9.2, 8.2, 6.4), {"swims": true})
			_beast("ourico", "hedgehog", 8.4, 13.6, Rect2(6.0, 12.2, 4.6, 4.8), {"shy": 1.4})
			_put("coruja", "owl", 2.75, 15.75, Vector2(1, 1), {"kind": "still"})
		"praia":
			_who("anzol", 17.5, 17.9, Vector2(0, 1), {"mode": "sit", "turns": false})
			_who("mare", 20.9, 6.5)
			for q: Vector2 in [Vector2(9.4, 13.6), Vector2(14.6, 14.4), Vector2(6.0, 11.6)]:
				crabs.append(_beast("siri%d" % crabs.size(), "crab", q.x, q.y, Rect2(4.6, 10.6, 11.4, 4.8), {"shy": 1.3, "fast": 2.2}).body)
			_seagulls(3)
		"tunel":
			for q: Vector2 in [Vector2(16.6, 2.0), Vector2(17.6, 3.4), Vector2(18.4, 2.2), Vector2(15.8, 3.2), Vector2(17.2, 1.4)]:
				bats.append(_put("bat%d" % bats.size(), "bat", q.x, q.y, Vector2(1, 1), {"z": 1.25, "kind": "bat", "named": false, "seed": _r(0, 9)}).body)
		"colina":
			_who("zeca", 9.6, 9.3)
			for q: Array in [[8.4, 11.2, ""], [10.6, 12.6, "#e8e0d2"], [11.6, 10.2, "#d9c3a0"], [9.2, 13.4, ""]]:
				var g: Soul = _beast("goat%d" % goats.size(), "goat", q[0], q[1], Rect2(7.0, 9.4, 5.6, 4.8), {"shy": 1.5, "fast": 2.2, "col": q[2], "named": true})
				goats.append(g.body)
			if not bool(f.get("final_pico", false)):
				_put("mingau", "mingau", 22.6, 6.4, Vector2(1, 1), {"z": 3.893, "mode": "scared", "kind": "still"})
				_put("sopro", "sopro", 21.6, 7.4, Vector2(1, 1), {"z": 2.87, "kind": "whirl"})
		"cratera":
			_cat()
			_who("bolinha", 14.4, 7.4)
			_beast("lesma0", "slug", 15.0, 13.6, Rect2(12, 12, 7, 4), {"slow": 0.22, "fast": 0.25})
			_beast("lesma1", "slug", 5.6, 7.0, Rect2(3, 5, 5, 4), {"slow": 0.22, "fast": 0.25})
			_adrift("jelly0", "jelly", 18.6, 8.0, 2.6)
			_adrift("jelly1", "jelly", 4.6, 16.0, 2.2)
			if bool(f.get("cap2", false)):
				_put("bolinha2", "bolinha", 12.4, 13.4, Vector2(1, 1), {"seed": 7.0})
		"feira":
			_cat()
			_who("parafuso", 6.4, 6.8)
			_who("grave", 19.4, 4.4, Vector2(1, 1), {"z": 0.312, "turns": false, "mode": "play" if bool(f.get("groove", false)) else "idle"})
			_who("tumtum", 21.2, 3.4, Vector2(1, 1), {"z": 0.312, "turns": false})
			_who("quitute", 12.4, 6.0)
			_who("tuti", 15.4, 15.0, Vector2(1, 1), {"mode": "kite"})
			_put("lili", "lili", 16.3, 15.6, Vector2(1, 1), {"solid": 0.38})
			_who("vodisco", 13.4, 11.4, Vector2(-1, 0.4), {"mode": "dance" if bool(f.get("groove", false)) else "idle", "seed": 4.0})
			_put("mochibu", "mochibu", 8.6, 17.6, Vector2(1, 1), {"solid": 0.38})
			_put("onibus", "bus", 25.2, 16.9, Vector2(1, 1), {"kind": "still", "named": false})
			if bool(f.get("groove", false)):
				for q: Array in [["danca1", 12.2, 12.6], ["danca2", 15.8, 10.2], ["danca3", 16.4, 12.4]]:
					_put(q[0], q[0], q[1], q[2], Vector2(1, 1), {"mode": "dance", "seed": q[1]})
			for k in 4:
				_adrift("bolha%d" % k, "bubble", 12.0 + k * 1.6, 9.0 + k * 0.8, 1.2 + k * 0.3)
		"jardim":
			_cat()
			_who("calmo", 7.4, 7.4, Vector2(1, 1), {"solid": 1.6, "turns": false, "kind": "still"})
			_who("bebe", 15.4, 12.0, Vector2(1, 1), {"solid": 0.8, "turns": false, "kind": "still"})
			_who("pernalta", 23.4, 17.6, Vector2(1, 1), {"solid": 0.5})
			_put("onibus", "bus", 2.2, 18.3, Vector2(1, 1), {"kind": "still", "named": false})
			_adrift("jelly0", "jelly", 20.0, 10.0, 3.0)
			_adrift("jelly1", "jelly", 6.0, 13.0, 2.6)
			_adrift("jelly2", "jelly", 13.0, 6.0, 3.4)
			for k in 4:
				_adrift("bolha%d" % k, "bubble", 15.0 + k, 14.0 + k * 0.6, 0.8 + k * 0.3)
		"deserto":
			_cat()
			_who("duna", 6.6, 7.2)
			_put("pernalta", "pernalta", 2.4, 9.8, Vector2(1, 1), {"solid": 0.5})
			_beast("besouro0", "beetle", 10.0, 14.0, Rect2(7, 12, 6, 5), {"slow": 0.5})
			_beast("besouro1", "beetle", 24.0, 11.0, Rect2(21, 9, 6, 3), {"slow": 0.5})
			_whale = ToyModels.toy("baleia")
			if _whale != null:
				(_whale as MeshInstance3D).layers = 1
				_whale.position = Vector3(22.0, -3.0, 17.6)
				add_child(_whale)
		"piramide":
			_cat()
			_who("lux", 12.1, 8.1, Vector2(1, 1), {"z": 0.56, "turns": false})
			_who("volt", 13.4, 8.1, Vector2(1, 1), {"z": 0.56, "turns": false})
			if bool(f.get("festa", false)):
				for q: Array in [["danca1", 7.6, 12.6], ["danca2", 16.4, 11.2], ["danca3", 15.8, 15.6], ["vodisco", 8.6, 15.8]]:
					_put(q[0], q[0], q[1], q[2], Vector2(1, 1), {"mode": "dance", "seed": q[1] * 2.0})
			for k in 7:
				_adrift("vaga%d" % k, "firefly", 3.0 + _r() * 18.0, 4.0 + _r() * 15.0, 1.4)
		"sotao":
			_cat()
			_who("celeste", 11.0, 8.6, Vector2(-1, -0.4))
		"dauphine":
			_who("margot", 8.2, 3.5, Vector2(0, 1))
			_who("gaspard", 14.4, 7.4, Vector2(-0.4, 1), {"mode": "wave"})
			_who("anatole", 7.3, 11.0, Vector2(1, 0.4))
			_who("aristides", 9.6, 12.4, Vector2(-1, -0.4))
			_put("baguete", "basset", 9.9, 4.6, Vector2(1, 0.3), {"kind": "still", "solid": 0.3})
			_walker("dama1", [Vector2(3.0, 13.0), Vector2(3.0, 6.4), Vector2(3.4, 4.4), Vector2(3.0, 16.0)])
			_walker("senhor1", [Vector2(12.4, 3.4), Vector2(17.4, 3.4), Vector2(19.2, 3.5)])
			_flock(5, 12.5, 9.7, 1.3, 1.0, Rect2(9.4, 6.6, 3.6, 4.8))
		"cais":
			_who("odette", 9.0, 6.7, Vector2(0, -1))
			_who("maurice", 11.1, 3.1, Vector2(0, 1))
			_who("loire", 19.2, 6.9, Vector2(0, 1))
			_who("jeanne", 16.7, 6.5, Vector2(-0.3, -1))
			_walker("senhor2", [Vector2(13.6, 4.4), Vector2(22.6, 4.2), Vector2(24.0, 5.2)])
			_walker("dama2", [Vector2(6.6, 4.2), Vector2(2.4, 4.4), Vector2(3.6, 5.6)])
			for q: Vector2 in [Vector2(9.4, 10.4), Vector2(12.6, 12.2), Vector2(20.0, 10.8)]:
				_beast("pato%d" % int(q.x), "duck", q.x, q.y, Rect2(7.4, 9.0, 16.6, 4.6), {"kind": "glide", "z": -0.778})
			_seagulls(2, Vector2(8.6, 9.0))
		"notredame":
			_who("violeta", 6.6, 15.6, Vector2(1, 0))
			_who("anselmo", 9.7, 9.0, Vector2(0, 1))
			_put("guarda", "guarda", 15.4, 12.2, Vector2(-1, 0.3), {"solid": 0.38})
			_walker("dama2", [Vector2(16.6, 18.4), Vector2(8.0, 18.2), Vector2(5.0, 17.4)])
			_walker("senhor1", [Vector2(4.0, 9.6), Vector2(4.4, 13.4), Vector2(7.6, 10.6)])
			_flock(14, 10.9, 14.0, 2.9, 1.9, Rect2(7.0, 10.4, 9.4, 6.0))
		"torres":
			_who("filomena", 4.4, 7.6, Vector2(1, 0.2), {"mode": "idle" if bool(f.get("ninho", false)) else "sleep", "solid": 0.5, "kind": "still", "turns": bool(f.get("ninho", false))})
		"marte":
			_who("felix", 7.6, 15.0, Vector2(1, -0.6))
			_who("hipolito", 22.4, 15.6, Vector2(-1, 0.2), {"mode": "wave"})
			_who("jeanne", 3.4, 14.6, Vector2(1, 0))
			_put("lulu", "lulu", 19.5, 12.5, Vector2(1, 0.2), {"solid": 0.38})
			_put("pipo", "pipo", 20.6, 12.1, Vector2(1, 0.4), {"solid": 0.38})
			_walker("dama1", [Vector2(7.8, 20.9), Vector2(16.4, 21.0), Vector2(19.8, 18.0)])
			_walker("senhor2", [Vector2(12.1, 13.4), Vector2(6.6, 8.4), Vector2(17.0, 8.8)])
			_flock(5, 11.7, 14.6, 1.6, 0.9, Rect2(8.4, 12.6, 7.6, 3.8))
			_beast("pato0", "duck", -0.8, 14.0, Rect2(-2.0, 8.0, 1.6, 16.0), {"kind": "glide", "z": -0.778})
		"montmartre":
			_who("berta", 6.6, 7.6, Vector2(1, -0.2), {"mode": "work"})
			_who("claude", 4.6, 16.9, Vector2(0, -1), {"mode": "play"})
			_who("mimi", 5.8, 13.8, Vector2(1, 0), {"mode": "dance"})
			_walker("dama2", [Vector2(8.6, 21.4), Vector2(17.0, 21.0), Vector2(19.4, 20.0)])
			_walker("senhor1", [Vector2(16.0, 15.6), Vector2(9.6, 16.6), Vector2(7.4, 18.6)])
		"bagatelle":
			var met: bool = bool(f.get("santos1", false))
			_who("santos", 13.4 if met else 12.8, 12.4 if met else 14.2, Vector2(1, 0.6))
			_who("chapin", 9.8, 8.4, Vector2(0.2, 1), {"mode": "work"})
			_who("cuigno", 19.4, 12.4, Vector2(-1, 0.5), {"solid": 0.6})
			_put("pavao", "pavao", 21.6, 13.2, Vector2(1, 1), {"kind": "peacock", "area": Rect2(19.4, 11.4, 5.0, 5.0), "slow": 0.5})
		"barra":
			_who("dani", 11.4, 13.0, Vector2(1, -0.5), {"sign": not bool(f.get("dia_prova", false)) or bool(f.get("cap4", false))})
			_who("otto", 15.2, 12.8, Vector2(-0.4, -1), {"mode": "photo"})
			_who("nono", 12.5, 10.8, Vector2(0.2, 1), {"mode": "wave"})
			_who("mico", 19.7, 9.1, Vector2(0.4, 1), {"kind": "still", "solid": 0.3, "sign": not bool(f.get("mico_ok", false))})
			_walker("bia", [Vector2(4.4, 12.6), Vector2(9.8, 11.4), Vector2(18.6, 12.6), Vector2(23.4, 11.2)])
			_walker("raul", [Vector2(22.6, 12.4), Vector2(17.8, 10.9), Vector2(6.8, 12.4)])
			for q: Vector2 in [Vector2(8.0, 16.2), Vector2(13.6, 16.4)]:
				crabs.append(_beast("siri%d" % crabs.size(), "crab", q.x, q.y, Rect2(5.4, 14.6, 12.0, 2.2), {"shy": 1.3, "fast": 2.2}).body)
			_seagulls(3, Vector2(13.0, 9.0))
		"mercado":
			_who("zefa", 11.2, 9.2, Vector2(-0.1, 1), {"mode": "work"})
			_who("bento", 22.2, 11.4, Vector2(-1, -0.4))
			_who("valdir", 3.4, 5.4, Vector2(0.8, 1))
			_who("juca", 18.9, 8.3, Vector2(-0.4, 1), {"sign": not bool(f.get("fita", false)), "mode": "wave"})
			_walker("bia", [Vector2(13.0, 6.0), Vector2(20.8, 6.6), Vector2(24.6, 9.8), Vector2(16.0, 10.4)])
			_walker("raul", [Vector2(3.8, 8.4), Vector2(11.4, 11.2), Vector2(17.8, 9.8)])
			_flock(7, 15.4, 9.6, 1.5, 0.9, Rect2(12.6, 8.6, 7.0, 3.0))
			_seagulls(3, Vector2(15.0, 13.0))
		"pelourinho":
			if bool(f.get("festa", false)):
				_who("tiao", 9.6, 14.2, Vector2(0.6, 1), {"mode": "drum"})
				_who("nina", 7.2, 13.9, Vector2(0.8, 1), {"mode": "drum"})
				_who("dudu", 10.9, 16.0, Vector2(-0.2, 1), {"mode": "drum"})
				_who("caco", 6.9, 17.0, Vector2(1, 0.6), {"mode": "drum"})
				_who("dani", 13.2, 14.6, Vector2(-0.6, 1), {"mode": "dance", "sign": bool(f.get("tambores_ok", false))})
				_who("otto", 14.6, 13.2, Vector2(-1, 0.6), {"mode": "dance"})
				_who("jacira", 8.8, 9.8, Vector2(0.4, 1), {"mode": "dance"})
				_who("andorinha", 12.8, 7.6, Vector2(0.4, 1), {"mode": "play"})
				_who("grilo", 13.8, 9.2, Vector2(1, 0), {"mode": "ginga"})
				_who("pitanga", 15.3, 9.2, Vector2(-1, 0), {"mode": "ginga"})
				_who("iara", 12.2, 17.2, Vector2(-0.4, -1), {"mode": "dance"})
				_who("kaue", 13.8, 16.4, Vector2(-1, 0.2), {"mode": "dance"})
				_who("nono", 16.2, 15.0, Vector2(-1, 0.4), {"mode": "wave"})
				_who("zefa", 16.8, 11.2, Vector2(-0.6, 1), {"mode": "dance"})
				_who("bento", 18.4, 12.6, Vector2(-1, 0.6))
				_who("valdir", 19.0, 7.6, Vector2(-0.6, 1), {"mode": "dance"})
			else:
				var leaving: bool = bool(f.get("manha", false))
				_who("jacira", 8.9, 9.8, Vector2(0.3, 1), {"mode": "work"})
				_who("andorinha", 12.8, 7.5, Vector2(0.5, 1), {"mode": "play"})
				_who("grilo", 13.7, 8.9, Vector2(1, 0), {"mode": "ginga"})
				_who("pitanga", 15.2, 8.9, Vector2(-1, 0), {"mode": "ginga"})
				_who("tiao", 10.4, 14.8, Vector2(0.4, 1))
				_who("nina", 6.8, 14.4, Vector2(1, 0.8), {"mode": "drum", "sign": false})
				_who("dudu", 7.4, 17.2, Vector2(1, 0.2), {"mode": "drum", "sign": false})
				if leaving:
					_who("otto", 7.8, 21.2, Vector2(1, -0.4))
					_who("dani", 8.4, 19.6, Vector2(-0.2, 1))
				_walker("bia", [Vector2(5.4, 5.6), Vector2(11.4, 5.0), Vector2(20.0, 5.0), Vector2(19.0, 10.6)])
				_walker("raul", [Vector2(16.6, 14.6), Vector2(10.6, 17.8), Vector2(5.4, 12.6)])
				_flock(6, 16.6, 16.6, 1.4, 1.0, Rect2(14.4, 14.8, 5.4, 4.4))
			_put("caramelo", "caramelo", 10.2, 12.0, Vector2(1, 0.4), {"kind": "still", "solid": 0.32, "turns": true})
		"porto":
			var today: bool = bool(f.get("dia_prova", false))
			_who("nara", 13.3, 12.6, Vector2(0.5, -1), {"mode": "wave" if today else "idle"})
			_who("iara", 17.8, 12.6, Vector2(-0.4, -1))
			_who("kaue", 18.6, 10.2, Vector2(-1, 0.4))
			if today and not bool(f.get("cap4", false)):
				_who("otto", 11.7, 9.6, Vector2(0.6, 1), {"mode": "photo"})
				_who("dani", 15.4, 8.8, Vector2(-0.2, 1), {"mode": "wave"})
				_who("nono", 21.6, 10.4, Vector2(-1, 0.4), {"mode": "wave"})
				if bool(f.get("prova_ok", false)):
					_who("tiao", 12.6, 11.0, Vector2(-0.6, -0.4))
			for q: Vector2 in [Vector2(6.0, 12.6), Vector2(21.6, 13.4), Vector2(12.0, 13.6)]:
				crabs.append(_beast("siri%d" % crabs.size(), "crab", q.x, q.y, Rect2(4.6, 11.8, 18.0, 2.0), {"shy": 1.3, "fast": 2.2}).body)
			_walker("bia", [Vector2(5.0, 4.4), Vector2(14.0, 4.8), Vector2(24.0, 4.2)])
			_seagulls(3, Vector2(14.0, 12.0))
		"dunas":
			_who("otto", 8.2, 11.2, Vector2(1, 0.2))
			_who("dani", 11.2, 13.4, Vector2(0.4, -1))
			if bool(f.get("cap4", false)):
				_put("bemtevi", "bemtevi", 14.0, 13.6, Vector2(-1, 0.4), {"kind": "still", "mode": "sing"})
		"aeroporto":
			var gone: bool = bool(f.get("cap4", false))
			_who("rosa4", 21.6, 9.4, Vector2(-1, 0.3), {"mode": "wave"})
			if not gone:
				_who("otto", 9.8, 10.8, Vector2(1, 0), {"mode": "photo"})
				_who("dani", 18.6, 9.0, Vector2(-1, 0.4))
				_who("nono", 12.2, 11.0, Vector2(0.4, -1), {"mode": "wave"})
				_who("jacira", 14.2, 11.4, Vector2(0.2, -1), {"mode": "wave"})
				_who("tiao", 12.0, 8.0, Vector2(0.6, 1), {"mode": "drum"})
				_who("iara", 16.2, 11.0, Vector2(-0.4, -1), {"mode": "wave"})
				_who("juca", 15.4, 7.6, Vector2(0, 1), {"mode": "wave"})
			_walker("raul", [Vector2(11.0, 6.4), Vector2(17.0, 7.0), Vector2(20.4, 11.6)])
		"casa", "quarto", "rua", "farmacia", "praca", "escola":
			_whispers(key, f)
	terrain.rebuild_nav()


## chapter 5: where everybody is at each hour of the day of whispers
func _whispers(key: String, f: Dictionary) -> void:
	var on: Callable = func(k: String) -> bool: return bool(f.get(k, false))
	var done: bool = on.call("cap5")
	var gone: bool = Ch5Story.all_gone(f)
	var papai: bool = Ch5Story.with_papai(f)
	match key:
		"casa":
			_cat()
			if papai:
				_papai()
			elif done or on.call("cha5") or not on.call("lista5"):
				_who("dade", 2.75, 3.35, Vector2(1, 0), {"mode": "piano", "z": 0.28, "turns": false, "sign": not on.call("berco5") or done})
			if done:
				_who("lise", 9.6, 6.2, Vector2(-0.4, 1))
				_put("tereza", "tereza", 6.2, 7.3, Vector2(1, 0.4), {"mode": "laugh", "solid": 0.3, "turns": false})
				_who("vovo", 1.75, 5.9, Vector2(1, 0.2), {"mode": "sit"})
				_who("celeste", 2.9, 6.9, Vector2(1, 0.1))
			elif on.call("uniforme5"):
				_who("lise", 4.0, 8.4, Vector2(-0.4, 1), {"mode": "wave"})
				_put("tereza", "tereza", 5.0, 9.0, Vector2(-0.4, 1), {"mode": "idle", "solid": 0.3, "turns": false})
			elif on.call("cha5"):
				_who("lise", 9.7, 6.4, Vector2(-0.4, 1), {"sign": not on.call("torre5")})
				if not on.call("torre5"):
					_put("tereza", "tereza", 6.2, 7.3, Vector2(1, 0.4), {"mode": "laugh", "solid": 0.3, "turns": false})
			elif on.call("ervas5") or not on.call("berco5"):
				_who("lise", 7.5, 6.5, Vector2(-0.6, 1), {"mode": "hold"})
				_put("tereza", "tereza", 6.2, 7.3, Vector2(1, 0.4), {"mode": "cry", "solid": 0.3, "turns": false})
		"quarto":
			_cat()
			if papai:
				_papai()
			if on.call("berco5") and not on.call("ervas5"):
				_who("lise", 4.15, 2.9, Vector2(-0.5, 0.8), {"sign": not on.call("movel5")})
				_put("tereza", "tereza", 2.75, 1.95, Vector2(1, 1), {"mode": "cry", "z": 0.21, "kind": "still"})
			elif on.call("torre5") and not on.call("caiu5"):
				_put("tereza", "tereza", 3.3, 8.6, Vector2(1, -0.4), {"mode": "idle", "kind": "still"})
			elif on.call("arruma5") and not on.call("uniforme5"):
				_who("lise", 3.4, 7.6, Vector2(1, 0.3))
				_put("tereza", "tereza", 7.7, 7.3, Vector2(0, 1), {"mode": "idle", "kind": "still", "sign": false})
			elif on.call("uniforme5") and not on.call("viu_escola"):
				_who("lise", 5.4, 7.0, Vector2(1, 0.6), {"sign": false})
		"rua":
			_traffic([["carro5a", 0, 9.0, 2.7], ["taxi5", 0, 24.0, 2.9], ["onibus5", 0, 35.0, 2.3], ["carro5b", 1, 18.0, 2.8], ["van5", 1, 4.0, 2.6], ["carro5c", 1, -8.0, 3.0]])
			if papai:
				_papai()
			if not gone:
				_who("cida", 5.7, 3.4, Vector2(0.2, 1), {"mode": "wave"})
				_who("nestor", 21.7, 14.5, Vector2(0.4, 1))
				_who("mochibu", 11.0, 13.4, Vector2(0.2, 1))
				_flock(6, 19.4, 14.4, 1.3, 0.7, Rect2(16.6, 13.6, 5.0, 1.8))
		"farmacia":
			if papai:
				_papai()
			if on.call("volta5") and not gone:
				_who("basilio", 5.0, 2.7, Vector2(0.1, 1), {"mode": "idle", "turns": false, "sign": not on.call("ervas5") or done})
		"praca":
			if papai:
				_papai()
			if not gone:
				var play: bool = on.call("jam5")
				_who("lola", 7.75, 8.95, Vector2(1, 0.8), {"z": 0.174, "mode": "solo" if play else "idle", "turns": false, "sign": not play or done})
				_who("dodo", 9.35, 7.75, Vector2(0.8, 1), {"z": 0.174, "mode": "baixo", "turns": false, "sign": false})
				_who("nico", 7.85, 7.0, Vector2(1, 0.9), {"z": 0.174, "mode": "drum", "turns": false, "sign": false})
				_who("milton", 18.3, 7.7, Vector2(0.2, 1), {"mode": "work", "sign": on.call("lola5") and not on.call("milho5") or done})
				if not on.call("volta5"):
					_who("basilio", 10.9, 11.3, Vector2(-0.6, -1), {"mode": "sit", "solid": 0.3})
				_who("bel", 19.5, 16.9, Vector2(-0.2, 1), {"mode": "chiu" if not done else "wave", "sign": false})
				_who("alice", 22.0, 16.9, Vector2(-0.6, 1), {"mode": "idle", "sign": false})
				_who("luisa", 11.5, 3.6, Vector2(0.3, 1), {"sign": false})
				var tie: bool = play or GameState.has_item("palheta")
				_put("pombo5", "pombo5", 14.9, 15.0, Vector2(1, 0.6), {"mode": "livre" if tie else "idle", "sign": on.call("lola5") and not tie, "solid": 0.25})
				_flock(9, 14.6, 11.0, 1.9, 1.0, Rect2(11.4, 9.8, 5.6, 2.2))
		"escola":
			if not on.call("surpresa5"):
				return
			for q: Array in [["dora", 10.2, 7.9, Vector2(-0.3, 1), "dance"], ["bel", 6.6, 7.6, Vector2(0.4, 1), "dance"], ["alice", 5.8, 10.0, Vector2(1, 0), "dance"], ["cecilia", 11.6, 9.4, Vector2(-1, 0.4), "dance"], ["yumi", 9.6, 10.9, Vector2(-0.2, -1), "dance"],
					["lise", 7.3, 5.6, Vector2(0.2, 1), "idle"], ["dade", 5.9, 5.8, Vector2(0.4, 1), "dance"], ["vovo", 13.2, 6.0, Vector2(-0.6, 1), "wave"], ["celeste", 14.3, 6.7, Vector2(-1, 0.4), "idle"], ["otto", 12.5, 11.7, Vector2(-1, -0.2), "photo"], ["dani", 14.3, 10.3, Vector2(-1, 0), "wave"],
					["luisa", 3.6, 5.2, Vector2(1, 0.6), "wave"], ["basilio", 3.1, 8.0, Vector2(1, 0.2), "idle"], ["cida", 10.6, 5.7, Vector2(-0.4, 1), "idle"], ["nestor", 4.0, 11.7, Vector2(1, -0.4), "wave"], ["milton", 14.6, 8.4, Vector2(-1, 0), "wave"], ["mochibu", 6.9, 11.9, Vector2(0.4, -1), "idle"]]:
				_who(q[0], q[1], q[2], q[3], {"mode": q[4], "sign": q[0] == "otto" and on.call("presente5") or q[0] == "lise" and on.call("estatuas5") and not on.call("velas5")})
			_who("nico", 7.0, 2.0, Vector2(0.6, 1), {"z": 0.25, "mode": "drum", "turns": false, "sign": not on.call("estatuas5")})
			_who("lola", 8.6, 2.6, Vector2(0.2, 1), {"z": 0.25, "mode": "solo", "turns": false, "sign": false})
			_who("dodo", 10.1, 2.1, Vector2(-0.3, 1), {"z": 0.25, "mode": "baixo", "turns": false, "sign": false})
			_put("tereza", "tereza", 8.3, 9.3, Vector2(-0.2, 1), {"mode": "laugh", "solid": 0.3, "turns": false})
			_put("mingau", "safira", 11.2, 11.9, Vector2(-0.6, -0.4), {"kind": "still", "solid": 0.25})


func _adrift(id: String, look: String, x: float, y: float, z: float) -> void:
	_put(id, look, x, y, Vector2(1, 1), {"z": z * 0.6228, "kind": "drift", "named": false, "seed": _r(0.0, 9.0)})


# ---------- what they do ----------
const PATIENT: PackedStringArray = ["person", "walker", "wander", "cat"]     ## who, while going nowhere, is asked only now and then
var _round: int = 0

func _process(frame: float) -> void:
	var t: float = ArtStage.now
	var her: Vector3 = marina.global_position if is_instance_valid(marina) else Vector3.INF
	_round += 1
	for i in souls.size():
		var s: Soul = souls[i]
		s.late += frame
		if (i + _round) % 4 != 0 and s.path.is_empty() and PATIENT.has(s.kind):
			continue
		if not is_instance_valid(s.body) or s.held or s.body.get_parent() != self:
			s.late = 0.0
			continue
		var delta: float = s.late
		s.late = 0.0
		var d: float = Vector2(her.x - s.body.position.x, her.z - s.body.position.z).length()
		match s.kind:
			"person":
				_person(s, delta, d, her)
			"walker":
				_walk_route(s, delta, d)
			"wander":
				_wander(s, delta, d, her)
			"bird":
				_wander(s, delta, d, her)
				var high: bool = t - s.flee < 1.1
				s.up = clampf(s.up + (delta * 1.95 if high else -delta * 1.6), 0.0, 1.4)
				s.body.position.y = s.up + terrain.get_ground_y(s.body.position.x, s.body.position.z)
				s.body.mode = "fly" if s.up > 0.02 else "idle"
			"cat":
				_follow(s, delta, d, her)
			"glide":
				var u: float = t * 0.05 + s.seed_v * 9.0
				var p: Vector3 = Vector3(s.area.position.x + s.area.size.x * (0.5 + 0.5 * sin(u)), s.y0, s.area.position.y + s.area.size.y * (0.5 + 0.45 * sin(u * 1.7 + s.seed_v)))
				s.body.face_toward(p + (p - s.body.position) * 4.0 + Vector3(0.0001, 0, 0))
				s.body.position = p
			"drift":
				s.body.position.x += sin(t * 0.3 + s.seed_v) * delta * 0.18
				s.body.position.z += cos(t * 0.27 + s.seed_v * 2.0) * delta * 0.16
			"luminho":
				var w: float = t + s.seed_v
				s.body.position = Vector3(18.6 + cos(w * 0.45 + s.seed_v) * 1.7 + sin(w * 1.3) * 0.3, (1.4 + sin(w * 0.9 + s.seed_v) * 0.5) * 0.6228 + 0.12, 11.9 + sin(w * 0.38 + s.seed_v * 1.7) * 1.4)
			"orbit":
				if not story_on:
					var k: float = minf(1.0, delta * 2.0)
					s.body.position.x += (her.x + cos(t * 1.1) * 1.3 - s.body.position.x) * k
					s.body.position.z += (her.z + sin(t * 1.1) * 1.3 - 0.3 - s.body.position.z) * k
					s.body.position.y = (1.7 + sin(t * 2.0) * 0.3) * 0.6228
					s.body.target_yaw = atan2(-sin(t * 1.1), cos(t * 1.1))
			"whirl":
				if not story_on:
					s.body.position = Vector3(21.8 + cos(t * 1.6) * 1.1, (4.4 + sin(t * 2.3) * 0.6) * 0.6228, 7.2 + sin(t * 1.6) * 0.9)
					s.body.target_yaw = atan2(-sin(t * 1.6), cos(t * 1.6))
			"peacock":
				var on: bool = d < 3.4
				s.body.mode = "fan" if on else "idle"
				if on:
					s.path = PackedVector3Array()
					s.body.is_moving = false
					s.body.face_toward(her)
				else:
					_wander(s, delta, d, her)
	for k in _gulls.size():
		var q: Vector2 = [Vector2(0.0, 0.0), Vector2(-0.35, 0.25), Vector2(0.32, 0.4)][k]
		var a: float = t * 0.16 + q.x
		_gulls[k].position = Vector3(_over.x + cos(a) * (7.0 + q.y), 3.3 + q.y + sin(a * 2.0) * 0.3, _over.y + sin(a) * (5.4 + q.y))
		_gulls[k].rotation.y = -atan2(cos(a) * 5.4, -sin(a) * 7.0)
		if k == 0 and _dive_t >= 0.0:
			_dive_t += frame / 2.2
			var w: float = smoothstep(0.0, 1.0, sin(clampf(_dive_t, 0.0, 1.0) * PI))
			var way: Vector3 = (_dive_to - _gulls[k].position) * (1.0 if _dive_t < 0.5 else -1.0)
			_gulls[k].rotation.y = lerp_angle(_gulls[k].rotation.y, -atan2(way.z, way.x), minf(1.0, sin(clampf(_dive_t, 0.0, 1.0) * PI) * 2.0))
			_gulls[k].position = _gulls[k].position.lerp(_dive_to, w)
			if _dive_t >= 1.0:
				_dive_t = -1.0
	_sing(frame)
	if not _cars.is_empty():
		_drive(frame)
	_raise_signs()
	if dark_feet or _feet != null:
		_shade_feet()
	if _whale != null:
		var ph: float = fposmod(t + 3.0, 14.0) / 14.0
		_whale_up = sin(ph / 0.3 * PI) if ph < 0.3 else 0.0
		_whale.visible = _whale_up > 0.02
		_whale.position.y = (_whale_up - 1.0) * 0.72


## the one that knows the way sings its own name now and then
func _sing(delta: float) -> void:
	if _singer == null or not is_instance_valid(_singer.body):
		return
	_song_t -= delta
	if _song_t > 0.0:
		return
	_song_t = 3.4
	var at: Vector3 = _singer.body.global_position + Vector3(0, 0.6, 0)
	var near: float = clampf(1.0 - at.distance_to(marina.global_position) / 16.0, 0.25, 1.0) if is_instance_valid(marina) else 0.6
	for q: Array in [[0.0, 79], [0.22, 84], [0.44, 81]]:
		get_tree().create_timer(maxf(0.01, q[0])).timeout.connect(func() -> void:
			if is_instance_valid(_singer.body) if _singer != null else false:
				SynthAudio.play_note("bell", q[1], 0.5 * near)
				if fx != null:
					fx.note(at, Color("#e0a020")))


## the little stars turn and breathe over the heads of those who have something to say, all in a single drawing
func _raise_signs() -> void:
	var n: int = 0
	var t: float = ArtStage.now
	for s in souls:
		var b: VinylCharacter = s.body
		if not is_instance_valid(b) or b._indicator_node == null or n >= 24 or not b._indicator_node.is_visible_in_tree():
			continue
		_signs.multimesh.set_instance_transform(n, Transform3D(Basis(Vector3.UP, fmod(t * 1.8 + b.seed_v, TAU)), b.global_position + Vector3(0.0, b._indicator_y + sin(t * 3.2 + b.seed_v) * 0.05, 0.0)))
		n += 1
	if _signs.multimesh.visible_instance_count != n:
		_signs.multimesh.visible_instance_count = n


func _shade_feet() -> void:
	if _feet == null:
		var q: PlaneMesh = PlaneMesh.new()
		q.size = Vector2.ONE
		var m: ShaderMaterial = ShaderMaterial.new()
		m.shader = preload("res://shaders/toy/feet.gdshader")
		m.render_priority = 5
		q.material = m
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = q
		mm.instance_count = 40
		_feet = MultiMeshInstance3D.new()
		_feet.multimesh = mm
		_feet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_feet.custom_aabb = AABB(Vector3(-20, -5, -20), Vector3(90, 20, 90))
		add_child(_feet)
	_feet.visible = dark_feet
	if not dark_feet:
		return
	var n: int = 0
	var all: Array[VinylCharacter] = [marina]
	for s in souls:
		all.append(s.body)
	for v in all:
		if not is_instance_valid(v) or not v.is_visible_in_tree() or n >= 40:
			continue
		var p: Vector3 = v.global_position
		var y: float = terrain.get_ground_y(p.x, p.z)
		var up: float = clampf(1.0 - (p.y - y) / 1.8, 0.0, 1.0)
		var r: float = clampf(v.height * 0.82, 0.3, 1.5) * (1.25 - 0.25 * up)
		_feet.multimesh.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3(r, 1.0, r)), Vector3(p.x, y + 0.02, p.z)))
		_feet.multimesh.set_instance_custom_data(n, Color(up, 0.0, 0.0))
		n += 1
	if _feet.multimesh.visible_instance_count != n:
		_feet.multimesh.visible_instance_count = n


func _go(s: Soul, delta: float) -> bool:
	if s.path.is_empty():
		s.body.is_moving = false
		return false
	var p: Vector3 = s.path[0]
	var b: Vector3 = s.body.position
	var d: Vector2 = Vector2(p.x - b.x, p.z - b.z)
	var l: float = d.length()
	var v: float = s.spd * delta
	if l <= v + 0.0001:
		s.body.position = Vector3(p.x, b.y, p.z)
		s.path.remove_at(0)
	else:
		s.body.position += Vector3(d.x, 0.0, d.y) / l * v
		s.body.target_yaw = atan2(d.x, d.y)
	s.body.is_moving = not s.path.is_empty()
	return true


func _person(s: Soul, delta: float, d: float, her: Vector3) -> void:
	if s.body.is_moving and s.path.is_empty():
		return                                   # a scene is walking them somewhere
	if not s.turns:
		return
	if d < PEOPLE_LOOK or story_on:
		if not s.path.is_empty():
			s.path = PackedVector3Array()
			s.body.is_moving = false
		if d < PEOPLE_LOOK and not s.watching:
			s.watching = true
		if s.watching and d < PEOPLE_LOOK:
			s.body.face_toward(her)
		return
	if s.watching:
		s.watching = false
		s.body.target_yaw = s.yaw
	if s.path.is_empty():
		s.rest -= delta
		if s.rest > 0.0 or s.mode0 != "idle":
			return
		s.rest = 5.0 + _r() * 9.0
		var away: bool = Vector2(s.body.position.x - s.home.x, s.body.position.z - s.home.z).length() > 0.4
		var a: float = _r() * TAU
		var p: Vector3 = s.home if away else s.home + Vector3(cos(a) * 0.85, 0.0, sin(a) * 0.85)
		var mid: Vector3 = (s.body.position + p) * 0.5 + Vector3(cos(a) * 0.2, 0.0, sin(a) * 0.2)
		if away or terrain.is_walkable(p) and terrain.is_walkable(mid):
			s.path = PackedVector3Array([p])
			s.spd = 0.65
	elif _go(s, delta) and s.path.is_empty() and Vector2(s.body.position.x - s.home.x, s.body.position.z - s.home.z).length() < 0.1:
		s.body.target_yaw = s.yaw


func _walk_route(s: Soul, delta: float, d: float) -> void:
	if story_on or d < 1.5:
		s.body.is_moving = false
		if d < 1.5:
			s.body.face_toward(marina.global_position)
		return
	if s.path.is_empty():
		s.step = (s.step + 1) % s.stops.size()
		var q: Vector2 = s.stops[s.step]
		s.path = PackedVector3Array([Vector3(q.x, 0.0, q.y)])
		s.spd = 0.75
	_go(s, delta)
	s.body.position.y = terrain.get_ground_y(s.body.position.x, s.body.position.z)


func _in(s: Soul, p: Vector3) -> bool:
	return s.area.grow(0.5).has_point(Vector2(p.x, p.z))


func _wander(s: Soul, delta: float, d: float, her: Vector3) -> void:
	var b: Vector3 = s.body.position
	if s.shy > 0.0 and d < s.shy and s.path.is_empty() and (marina.is_moving or d < s.shy * 0.6):
		var off: Vector3 = Vector3(b.x - her.x, 0.0, b.z - her.z).normalized()
		var p: Vector3 = b + off * 1.6
		if terrain.is_walkable(p) and _in(s, p):
			s.path = PackedVector3Array([p])
			s.spd = s.fast
			s.flee = ArtStage.now
			s.body.mode = "flee"
			if fx != null and s.kind == "wander" and s.id.begins_with("hen"):
				fx.puff(b + Vector3(0, 0.15, 0), 2, Color("#fffaf0"), 0.4, 0.5, 2.6, 0.5)
	if s.path.is_empty():
		if s.body.mode == "flee":
			s.body.mode = "idle"
		s.rest -= delta
		if s.rest <= 0.0:
			for k in 6:
				var p: Vector3 = Vector3(s.area.position.x + _r() * s.area.size.x, 0.0, s.area.position.y + _r() * s.area.size.y)
				if Vector2(p.x - b.x, p.z - b.z).length() < 0.4:
					continue
				if s.swims or terrain.is_walkable(p) and terrain._clear(Vector3(b.x, 0, b.z), p):
					s.path = PackedVector3Array([p])
					s.spd = s.slow
					break
			s.rest = 1.5 + _r() * 3.5
	_go(s, delta)


func _follow(s: Soul, delta: float, d: float, her: Vector3) -> void:
	s.rest -= delta
	var far: float = 1.45 if s.id == "mingau" else 1.75          # papai takes more room than a kitten
	if d > far and (s.path.is_empty() or s.rest <= 0.0) and not story_on:
		s.rest = 1.2
		var b: Vector3 = s.body.position
		var a: Vector3 = Vector3(b.x - her.x, 0.0, b.z - her.z).normalized() * (far - 0.65)
		var w: PackedVector3Array = terrain.find_path(b, her + a)
		if not w.is_empty():
			s.path = w
			s.spd = 4.4 if d > 4.0 else 3.0
		elif d > 6.0:
			var q: Vector3 = terrain.nearest_walkable(her + a)
			s.body.position = Vector3(q.x, terrain.get_ground_y(q.x, q.z), q.z)
	if story_on and not s.path.is_empty() and d < 3.0:
		s.path = PackedVector3Array()
	if _go(s, delta):
		s.body.position.y = terrain.get_ground_y(s.body.position.x, s.body.position.z)
	elif d < 2.4 and s.path.is_empty() and not story_on:
		s.body.face_toward(her)


## somebody was touched who has nothing to tell: they answer in their own way
func greet(id: String) -> void:
	var s: Soul = soul_of(id)
	if s == null or not is_instance_valid(s.body):
		return
	var b: VinylCharacter = s.body
	if marina != null:
		b.face_toward(marina.global_position)
	var top: Vector3 = b.global_position + Vector3(0, b.height + 0.15, 0)
	if fx != null:
		fx.heart(top)
	match id:
		"baguete", "biscoito":
			SynthAudio.play_sfx("bark")
		"mochibu":
			SynthAudio.play_sfx("oink")
		"coruja":
			SynthAudio.play_sfx("pop")
			b.mode = "peek"
			_later(b, 1.8, "peek")
			return
		_:
			SynthAudio.play_sfx("pop")
	if b.mode == "idle":
		b.mode = "wave"
		_later(b, 2.2, "wave")


## goes back to rest after a while, unless something else came up; the wait ends with the character
func _later(b: VinylCharacter, seconds: float, mode: String) -> void:
	var tw: Tween = b.create_tween()
	tw.tween_interval(seconds)
	tw.tween_callback(func() -> void:
		if b.mode == mode:
			b.mode = "idle")
