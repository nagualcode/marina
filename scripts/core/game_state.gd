extends Node
## Persistent Chapter 1 progress, inventory, quest flags, 10 secrets, and contextual Marina hints.

signal inventory_changed()
signal flag_changed(key: String, value: Variant)
signal item_received(item_id: String, amount: int)
signal egg_found(egg_id: String, total: int)

const SAVE_PATH: String = "user://marina_cap1_v2.save"
const TOTAL_EGGS: int = 10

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
var entry_key: String = "start"
var player_pos: Vector3 = Vector3(7.6, 0.0, 5.3)
var flags: Dictionary = {}
var inv: Dictionary = {}
var talk_counts: Dictionary = {}
var seen_places: Dictionary = {"vila": true}
var eggs: Dictionary = {}
var play_time: float = 0.0
var is_playing: bool = false
var persistence_enabled: bool = true
var _save_dirty: bool = false
var _save_timer: float = 0.0


func _process(delta: float) -> void:
	if is_playing:
		play_time += delta
	if _save_dirty:
		_save_timer += delta
		if _save_timer >= 0.35:
			flush_save()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if _save_dirty:
			flush_save()


func request_save() -> void:
	if not persistence_enabled:
		return
	_save_dirty = true
	_save_timer = 0.0


func flush_save() -> void:
	_save_dirty = false
	_save_timer = 0.0
	if persistence_enabled:
		save_game()


func has_flag(key: String) -> bool:
	return bool(flags.get(key, false))


func set_flag(key: String, value: Variant = true) -> void:
	flags[key] = value
	flag_changed.emit(key, value)
	request_save()


func has_item(item_id: String) -> bool:
	return int(inv.get(item_id, 0)) > 0


func item_count(item_id: String) -> int:
	return int(inv.get(item_id, 0))


func give_item(item_id: String, amount: int = 1) -> void:
	if amount <= 0:
		return
	var prev: int = int(inv.get(item_id, 0))
	inv[item_id] = prev + amount
	inventory_changed.emit()
	item_received.emit(item_id, amount)
	request_save()


func take_item(item_id: String, amount: int = 1) -> bool:
	if amount <= 0:
		return false
	var prev: int = int(inv.get(item_id, 0))
	if prev < amount:
		return false
	var nxt: int = prev - amount
	if nxt <= 0:
		inv.erase(item_id)
	else:
		inv[item_id] = nxt
	inventory_changed.emit()
	request_save()
	return true


func add_egg(egg_id: String) -> bool:
	if bool(eggs.get(egg_id, false)):
		return false
	eggs[egg_id] = true
	egg_found.emit(egg_id, eggs.size())
	request_save()
	return true


func egg_count() -> int:
	return eggs.size()


func mark_place_seen(place_key: String) -> void:
	seen_places[place_key] = true
	place = place_key
	request_save()


func get_music_for_place(place_key: String) -> String:
	if place_key == "vila":
		return "festa" if has_flag("final") else "vila"
	if place_key == "colina":
		return "title" if has_flag("final_pico") else "colina"
	return place_key


func get_item_info(item_id: String) -> Dictionary:
	if ITEMS.has(item_id):
		return ITEMS[item_id] as Dictionary
	return {"name": item_id, "desc": "", "color": "#ffd23f"}


func inc_talk(key: String) -> int:
	var n: int = int(talk_counts.get(key, 0)) + 1
	talk_counts[key] = n
	request_save()
	return n


func talked(key: String) -> int:
	return int(talk_counts.get(key, 0))


func get_hint() -> String:
	var n_orange: int = item_count("laranja")
	if has_flag("final"):
		return "O Porto das Nuvens... Será que a mamãe sabe que o Mingau voltou?"
	if place == "colina" or place == "tunel":
		if place == "tunel":
			return "Os trilhos agora vão pra saída do morro. Vamos de trolinho!" if has_flag("desvio") else "O trolinho anda nos trilhos... mas pra que lado fica a saída do morro?"
		if not has_flag("zeca1"):
			return "Aquele menino com as cabras deve saber do Mingau!"
		if not has_flag("pico"):
			return "O Mingau está no Pico do Vento, do outro lado da ponte de cordas."
		if not has_flag("caixinha"):
			return "A canção dos sinos... é a canção da caixinha de música da mamãe! Preciso ouvi-la de novo, lá em casa, na janela."
		return "A música da caixinha: amarelo, verde, azul, verde, amarelo, laranja!"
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
		if not has_flag("tronco_visto"):
			return "O Mestre Cepilho disse que tem um tronco seco caído no Bosque, perto da trilha."
		if not has_flag("prego_pediu"):
			return "Preciso de uma ferramenta pra cortar o tronco. A loja do Seu Prego tem de tudo!"
		if n_orange >= 3:
			return "Já tenho três laranjas! Agora é trocar com o Seu Prego."
		if not has_flag("flor_ok"):
			return "Laranjas... O pomar da Dona Flor fica perto do rio. Melhor pedir antes de pegar."
		return "A Dona Flor deixou: é só chacoalhar a Dona Laranjona, a laranjeira grande!"
	if not has_flag("anzol1"):
		return "A ponte está pronta! Na praia, alguém deve ter visto o Mingau."
	if has_item("lanternaacesa"):
		return "Com a lanterna acesa, o túnel da mina não me assusta mais. Quase."
	if not has_flag("tunel_escuro"):
		return "O Seu Anzol disse que o Mingau entrou no Túnel da Velha Mina, nas pedras da praia."
	if not has_flag("mare1"):
		return "O túnel é escuro demais... A Dona Maré, do farol, cuida de luzes a vida inteira."
	if not has_flag("ilha_vista"):
		return "Os luminhos vivem na ilha do lago, no Bosque. Será que dá pra chegar lá?"
	if not has_flag("tartaruga_acordada"):
		if has_item("pena"):
			return "Uma pena! Perfeita pra fazer cócegas no nariz da Dona Tartaruga."
		if has_item("broinha") or has_item("bolinho"):
			return "As galinhas fogem de mim... talvez com migalhas de bolinho da Dona Broa!"
		if not has_flag("tartaruga_vista"):
			return "A ilha fica no meio do lago... Aquela pedra enorme na beira da água é mesmo uma pedra?"
		return "A Dona Tartaruga dorme tão fundo... Cócegas no nariz! Uma pena seria perfeita."
	return "Os luminhos estão na ilha. Vou pedir um pouquinho de luz pra lanterna!"


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH) or FileAccess.file_exists("user://marina_cap1_v1.save")


func save_game() -> void:
	if not persistence_enabled:
		return
	_save_dirty = false
	_save_timer = 0.0
	var data: Dictionary = {
		"v": 2,
		"ch": chapter,
		"place": place,
		"entry": entry_key,
		"pos": [player_pos.x, player_pos.y, player_pos.z],
		"flags": flags,
		"inv": inv,
		"talk": talk_counts,
		"seen": seen_places,
		"eggs": eggs,
		"time": play_time,
	}
	var tmp_path: String = SAVE_PATH + ".tmp"
	var f: FileAccess = FileAccess.open(tmp_path, FileAccess.WRITE)
	if f == null:
		push_warning("GameState: failed to open temp save file")
		return
	f.store_string(JSON.stringify(data))
	f.close()
	var err: int = DirAccess.rename_absolute(
		ProjectSettings.globalize_path(tmp_path),
		ProjectSettings.globalize_path(SAVE_PATH)
	)
	if err != OK:
		# Fallback direct write if rename fails on a platform filesystem
		var f2: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		if f2 != null:
			f2.store_string(JSON.stringify(data))
			f2.close()


func load_game() -> bool:
	var path: String = SAVE_PATH if FileAccess.file_exists(SAVE_PATH) else "user://marina_cap1_v1.save"
	if not FileAccess.file_exists(path):
		return false
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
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
	entry_key = str(d.get("entry", "start"))
	player_pos = Vector3(7.6, 0.0, 5.3)
	var pos_arr: Variant = d.get("pos", null)
	if pos_arr is Array and (pos_arr as Array).size() >= 3:
		var pa: Array = pos_arr as Array
		player_pos = Vector3(float(pa[0]), float(pa[1]), float(pa[2]))
	var fl: Variant = d.get("flags", {})
	flags = (fl as Dictionary).duplicate() if fl is Dictionary else {}
	var iv: Variant = d.get("inv", {})
	inv = {}
	if iv is Dictionary:
		for k in (iv as Dictionary).keys():
			var cnt: int = int((iv as Dictionary)[k])
			if cnt > 0:
				inv[str(k)] = cnt
	var tk: Variant = d.get("talk", {})
	talk_counts = {}
	if tk is Dictionary:
		for k in (tk as Dictionary).keys():
			talk_counts[str(k)] = int((tk as Dictionary)[k])
	var sn: Variant = d.get("seen", {"vila": true})
	seen_places = (sn as Dictionary).duplicate() if sn is Dictionary else {"vila": true}
	var eg: Variant = d.get("eggs", {})
	eggs = (eg as Dictionary).duplicate() if eg is Dictionary else {}
	play_time = float(d.get("time", 0.0))
	_save_dirty = false
	_save_timer = 0.0
	inventory_changed.emit()
	return true


func reset_chapter() -> void:
	chapter = 1
	place = "vila"
	entry_key = "start"
	player_pos = Vector3(7.6, 0.0, 5.3)
	flags.clear()
	inv.clear()
	talk_counts.clear()
	seen_places = {"vila": true}
	eggs.clear()
	play_time = 0.0
	_save_dirty = false
	_save_timer = 0.0
	if persistence_enabled:
		for p in [SAVE_PATH, SAVE_PATH + ".tmp", "user://marina_cap1_v1.save"]:
			if FileAccess.file_exists(p):
				var err: int = DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
				if err != OK:
					push_warning("GameState: failed to remove %s (%d)" % [p, err])
	inventory_changed.emit()
