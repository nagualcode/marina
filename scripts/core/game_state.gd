extends Node
## Persistent chapter progress, inventory, quest flags, and contextual Marina hints.

signal inventory_changed()
signal flag_changed(key: String, value: Variant)
signal item_received(item_id: String, amount: int)

const SAVE_PATH: String = "user://marina_cap1_v1.save"

const ITEM_ORDER: Array[String] = [
	"laranja", "machadinha", "toras", "broinha", "bolinho",
	"pena", "lanterna", "lanternaacesa", "concha", "penaazul", "carta",
]

const ITEMS: Dictionary = {
	"laranja": {"name": "Laranja", "desc": "Uma laranja doce do pomar da Dona Flor. O Seu Prego troca por ferramenta!", "color": "#ff9a2a"},
	"machadinha": {"name": "Machadinha", "desc": "Levinha e afiada, do tamanho certo pra cortar o tronco seco no Bosque.", "color": "#8a99a8"},
	"toras": {"name": "Toras de madeira", "desc": "Madeira firme e seca para o Mestre Cepilho consertar a ponte!", "color": "#b07644"},
	"broinha": {"name": "Broinha de milho", "desc": "Ainda quentinha! As galinhas da vila adoram migalhas.", "color": "#e8b454"},
	"bolinho": {"name": "Bolinhos de chuva", "desc": "Bolinhos de chuva que eu fiz com a Dona Broa! As galinhas da vila iam adorar as migalhas.", "color": "#f2be6b"},
	"pena": {"name": "Pena de galinha", "desc": "Uma pena branquinha e macia. Perfeita pra fazer cócegas em alguém.", "color": "#fff6ea"},
	"lanterna": {"name": "Lanterna da mina", "desc": "A lanterna do avô da Dona Maré. Não usa vela nem óleo: só acende com luminhos.", "color": "#e0a94f"},
	"lanternaacesa": {"name": "Lanterna de luminhos", "desc": "Cinco luminhos dançam aqui dentro. Ela faz tlim-tlim quando eu ando.", "color": "#ffe47a"},
	"concha": {"name": "Concha cantante", "desc": "Se eu encosto no ouvido, ouço o mar... e alguém cantarolando bem longe.", "color": "#ff9ec2"},
	"penaazul": {"name": "Pena do Vento", "desc": "O presente do Sopro. Leve como um assobio. Quando eu seguro, sinto um ventinho na mão.", "color": "#7fd8ff"},
	"carta": {"name": "Carta da mamãe", "desc": "\"Quando as pipas do outono voarem, procure o Porto das Nuvens. Estarei esperando.\" Eu já sei de cor.", "color": "#ff8f9c"},
}

var chapter: int = 1
var place: String = "vila"
var player_pos: Vector3 = Vector3(7.6, 0.0, 5.3)
var flags: Dictionary = {}
var inv: Dictionary = {}
var talk_counts: Dictionary = {}
var seen_places: Dictionary = {"vila": true}
var eggs: Dictionary = {}
var play_time: float = 0.0


func _process(delta: float) -> void:
	play_time += delta


func has_flag(key: String) -> bool:
	return bool(flags.get(key, false))


func set_flag(key: String, value: Variant = true) -> void:
	flags[key] = value
	flag_changed.emit(key, value)
	save_game()


func has_item(item_id: String) -> bool:
	return int(inv.get(item_id, 0)) > 0


func item_count(item_id: String) -> int:
	return int(inv.get(item_id, 0))


func give_item(item_id: String, amount: int = 1) -> void:
	var prev: int = int(inv.get(item_id, 0))
	inv[item_id] = prev + amount
	inventory_changed.emit()
	item_received.emit(item_id, amount)
	save_game()


func take_item(item_id: String, amount: int = 1) -> bool:
	var prev: int = int(inv.get(item_id, 0))
	if prev < amount:
		return false
	var nxt: int = prev - amount
	if nxt <= 0:
		inv.erase(item_id)
	else:
		inv[item_id] = nxt
	inventory_changed.emit()
	save_game()
	return true


func get_item_info(item_id: String) -> Dictionary:
	if ITEMS.has(item_id):
		return ITEMS[item_id] as Dictionary
	return {"name": item_id, "desc": "", "color": "#ffd23f"}


func inc_talk(key: String) -> int:
	var n: int = int(talk_counts.get(key, 0)) + 1
	talk_counts[key] = n
	return n


func talked(key: String) -> int:
	return int(talk_counts.get(key, 0))


func get_hint() -> String:
	var n_orange: int = item_count("laranja")
	if not has_flag("vovo1"):
		return "O Vovô está no banco lá fora. Ele sempre sabe por onde começar."
	if not has_flag("kids1") and not has_flag("ponte_vista"):
		return "Alguém na vila deve ter visto o Mingau... O Tito e a Lia vivem soltando pipa lá no alto do moinho!"
	if not has_flag("ponte_ok"):
		if not has_flag("ponte_vista"):
			return "A praia fica do outro lado do rio, descendo pela ponte."
		if has_item("toras"):
			return "Toras! O Mestre Cepilho precisa delas pra consertar a ponte."
		if not has_flag("cepilho_pediu"):
			return "A ponte quebrou... Quem conserta coisas de madeira aqui na vila?"
		if has_item("machadinha"):
			return "Com a machadinha, dá pra cortar o tronco seco lá no Bosque."
		if not has_flag("prego_pediu"):
			return "Preciso de uma ferramenta pra cortar o tronco. A loja do Seu Prego tem de tudo!"
		if n_orange >= 3:
			return "Já tenho três laranjas! Agora é trocar com o Seu Prego."
		if not has_flag("flor_ok"):
			return "Laranjas... O pomar da Dona Flor fica perto do rio. Melhor pedir antes de pegar."
		return "A Dona Flor deixou: é só chacoalhar a Dona Laranjona, a laranjeira grande!"
	return "A ponte está pronta! Na praia, alguém deve ter visto o Mingau."


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func save_game() -> void:
	var data: Dictionary = {
		"v": 1,
		"ch": chapter,
		"place": place,
		"pos": [player_pos.x, player_pos.y, player_pos.z],
		"flags": flags,
		"inv": inv,
		"talk": talk_counts,
		"seen": seen_places,
		"eggs": eggs,
		"time": play_time,
	}
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(data))
	f.close()


func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return false
	var txt: String = f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(txt)
	if not (parsed is Dictionary):
		return false
	var d: Dictionary = parsed as Dictionary
	chapter = int(d.get("ch", 1))
	place = str(d.get("place", "vila"))
	var pos_arr: Variant = d.get("pos", null)
	if pos_arr is Array and (pos_arr as Array).size() >= 3:
		var pa: Array = pos_arr as Array
		player_pos = Vector3(float(pa[0]), float(pa[1]), float(pa[2]))
	var fl: Variant = d.get("flags", {})
	flags = (fl as Dictionary).duplicate() if fl is Dictionary else {}
	var iv: Variant = d.get("inv", {})
	inv = (iv as Dictionary).duplicate() if iv is Dictionary else {}
	var tk: Variant = d.get("talk", {})
	talk_counts = (tk as Dictionary).duplicate() if tk is Dictionary else {}
	var sn: Variant = d.get("seen", {"vila": true})
	seen_places = (sn as Dictionary).duplicate() if sn is Dictionary else {"vila": true}
	var eg: Variant = d.get("eggs", {})
	eggs = (eg as Dictionary).duplicate() if eg is Dictionary else {}
	play_time = float(d.get("time", 0.0))
	inventory_changed.emit()
	return true


func reset_chapter() -> void:
	chapter = 1
	place = "vila"
	player_pos = Vector3(7.6, 0.0, 5.3)
	flags.clear()
	inv.clear()
	talk_counts.clear()
	seen_places = {"vila": true}
	eggs.clear()
	play_time = 0.0
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	inventory_changed.emit()
