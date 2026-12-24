class_name Ch1Story
extends Node
## Complete async coroutine story engine for Chapter 1 ("A gatinha e o vento") across all 5 locations.

var hud: GameHUD
var minigames: MinigameOverlay
var marina: VinylCharacter
var npcs: Dictionary = {}
var hens: Array[VinylCharacter] = []
var frogs: Array[VinylCharacter] = []
var luminhos: Array[VinylCharacter] = []
var bats: Array[VinylCharacter] = []
var goats: Array[VinylCharacter] = []
var props: PlaceProps
var terrain: DioramaTerrain
var camera: DioramaCamera
var place_key: String = "vila"
var travel_cb: Callable = Callable()
var busy: bool = false

var _goat_seen: Dictionary = {}
var _bat_scatter_t: float = 0.0
var _bat_bases: Array[Vector3] = []
var _riding_active: bool = false


func is_bats_scattering() -> bool:
	return _bat_scatter_t > 0.0


func setup_scene_refs(p_key: String, p_npcs: Dictionary, p_hens: Array[VinylCharacter], p_frogs: Array[VinylCharacter], p_lums: Array[VinylCharacter], p_bats: Array[VinylCharacter], p_goats: Array[VinylCharacter]) -> void:
	place_key = p_key
	npcs = p_npcs
	hens = p_hens
	frogs = p_frogs
	luminhos = p_lums
	bats = p_bats
	goats = p_goats
	_bat_scatter_t = 0.0
	_bat_bases.clear()
	for b in bats:
		_bat_bases.append(b.position)


func _process(delta: float) -> void:
	if _bat_scatter_t > 0.0:
		_bat_scatter_t += delta
		for i in bats.size():
			var b: VinylCharacter = bats[i]
			if not is_instance_valid(b):
				continue
			var base: Vector3 = _bat_bases[i] if i < _bat_bases.size() else b.position
			var ang: float = float(i) * 1.1 + _bat_scatter_t * 2.4
			b.position = base + Vector3(-_bat_scatter_t * 2.2 + cos(ang) * 0.8, sin(_bat_scatter_t * 5.0 + float(i)) * 0.45 + _bat_scatter_t * 0.55, sin(ang) * 1.1)
			b.visible = _bat_scatter_t < 3.4
		if _bat_scatter_t >= 3.4:
			_bat_scatter_t = 0.0


func _give(item_id: String, amount: int = 1) -> void:
	GameState.give_item(item_id, amount)
	var info: Dictionary = GameState.get_item_info(item_id)
	hud.show_got(item_id, amount)
	if is_instance_valid(marina):
		marina.mode = "lift"
		marina.show_lift_item(str(info.get("color", "#ffd23f")), item_id)
	SynthAudio.play_sfx("item")
	if not is_inside_tree():
		return
	await get_tree().create_timer(1.65).timeout
	if not is_inside_tree():
		return
	if is_instance_valid(marina):
		marina.hide_lift_item()
		marina.mode = "idle"


func _egg(egg_id: String) -> void:
	if GameState.add_egg(egg_id):
		hud.show_egg(GameState.egg_count())
		if is_inside_tree():
			await get_tree().create_timer(0.8).timeout


func _walk_char(ch: VinylCharacter, dest: Vector3, spd: float = 2.6) -> void:
	if not is_instance_valid(ch) or not is_inside_tree():
		return
	var start: Vector3 = ch.position
	var d: float = Vector2(dest.x - start.x, dest.z - start.z).length()
	if d < 0.05:
		return
	var dur: float = d / maxf(0.4, spd)
	ch.target_yaw = atan2(dest.x - start.x, dest.z - start.z)
	ch.is_moving = true
	var t: float = 0.0
	while t < dur:
		if not is_inside_tree() or not is_instance_valid(ch):
			return
		await get_tree().process_frame
		if not is_inside_tree() or not is_instance_valid(ch):
			return
		t += get_process_delta_time()
		var u: float = clampf(t / dur, 0.0, 1.0)
		ch.position = start.lerp(dest, u)
	ch.is_moving = false


func _follow_polyline(node: Node3D, pts: Array, spd: float, face_dir: bool = true) -> void:
	if not is_instance_valid(node) or not is_inside_tree():
		return
	for i in range(1, pts.size()):
		var a: Vector3 = pts[i - 1] as Vector3
		var b: Vector3 = pts[i] as Vector3
		var d: float = a.distance_to(b)
		if d < 0.02:
			continue
		var dur: float = d / maxf(0.3, spd)
		if face_dir and is_instance_valid(node):
			var yaw: float = atan2(b.x - a.x, b.z - a.z)
			if node is VinylCharacter:
				(node as VinylCharacter).target_yaw = yaw
			else:
				node.rotation.y = yaw
		var t: float = 0.0
		while t < dur:
			if not is_inside_tree() or not is_instance_valid(node):
				return
			await get_tree().process_frame
			if not is_inside_tree() or not is_instance_valid(node):
				return
			t += get_process_delta_time()
			var u: float = clampf(t / dur, 0.0, 1.0)
			node.position = a.lerp(b, u)


func run_opening_if_needed() -> void:
	if GameState.has_flag("intro_seen") or GameState.has_flag("vovo1"):
		return
	busy = true
	await hud.show_story_page(
		"Vila Ventania",
		"Na Vila Ventania, onde o vento sopra até dentro dos bolsos, a Marina está passando as férias com o Vovô João, pai da mamãe. E na mala, é claro, veio a sua melhor amiga: uma gatinha branca chamada Safira.",
		"Continuar",
		"hill"
	)
	await hud.show_story_page(
		"Cap. 1 — A gatinha e o vento",
		"Mas hoje de manhã... a caminha da Safira estava vazia. Só ficou uma trilha de patinhas na janela e um redemoinho de vento que girava, girava, como quem dá risadinha.",
		"Procurar a Safira",
		"window"
	)
	GameState.set_flag("intro_seen", true)
	hud.show_toast("Vila Ventania", 3.2)
	await get_tree().create_timer(0.4).timeout
	await hud.say("marina", "Safira? Safirinha...?")
	await hud.say("marina", "Ela nunca some assim. Nem pra caçar borboleta.")
	await hud.say("narr", "Toque no chão para a Marina andar. Toque nas pessoas e nas coisas para interagir.")
	if not (Pilot.by_keys and Pilot.device == "remote"):
		await hud.say("narr", "Para ver mais de perto ou mais de longe, abra ou feche *dois dedos* na tela.")
	busy = false


func on_arrive(p_key: String, first_visit: bool) -> void:
	place_key = p_key
	var pdata: Dictionary = Ch1Places.get_place(p_key)
	var p_name: String = str(pdata.get("name", p_key))
	var prev_busy: bool = busy
	if p_key == "vila" and GameState.has_flag("final") and not GameState.has_flag("cap1"):
		busy = true
		await _homecoming()
		busy = prev_busy
		return
	if first_visit:
		busy = true
		hud.show_toast(p_name, 3.2)
		await get_tree().create_timer(0.35).timeout
		match p_key:
			"bosque":
				await hud.say("marina", "O Bosque dos Sussurros... As folhas parecem conversar baixinho.")
			"praia":
				await hud.say("marina", "A praia! Foi aqui que a mamãe aprendeu a nadar, quando era do meu tamanho.")
			"tunel":
				await hud.say("marina", "Os luminhos iluminam só um pouquinho em volta de mim... Fica pertinho, lanterna.")
				await hud.say("marina", "Trilhos... e um trolinho de mina!")
			"colina":
				await hud.say("marina", "O céu está debaixo dos meus pés! A Colina dos Ventos fica acima das nuvens!")
		busy = prev_busy
	else:
		hud.show_toast(p_name, 2.4)


func on_item_tapped(item_id: String) -> void:
	if busy or hud.is_modal_open() or minigames.is_open():
		return
	busy = true
	var info: Dictionary = GameState.get_item_info(item_id)
	await hud.say("marina", str(info.get("desc", "")))
	busy = false


func interact_marina() -> void:
	if busy:
		return
	busy = true
	await hud.say("marina", GameState.get_hint())
	busy = false


func interact_exit(ex: Dictionary) -> void:
	if busy or _riding_active or hud.is_modal_open() or minigames.is_open():
		return
	var to_key: String = str(ex.get("to", "vila"))
	var entry: String = str(ex.get("entry", "start"))
	if place_key == "praia" and to_key == "tunel":
		busy = true
		await _enter_mine()
		busy = false
		return
	if place_key == "vila" and to_key == "praia" and not GameState.has_flag("ponte_ok"):
		busy = true
		await _talk_bridge()
		busy = false
		return
	if travel_cb.is_valid():
		busy = true
		await travel_cb.call(to_key, entry)
		busy = false


func interact_npc(npc_id: String) -> void:
	if busy or _riding_active or hud.is_modal_open() or minigames.is_open():
		return
	busy = true
	var n: VinylCharacter = npcs.get(npc_id, null) as VinylCharacter
	if n != null and npc_id != "tartaruga":
		n.face_toward(marina.global_position)
		camera.focus_on(n.global_position + Vector3(0, 0.85, 0), 14.5)
	if n != null:
		marina.face_toward(n.global_position)

	if GameState.has_flag("final") and place_key == "vila" and npc_id in ["vovo", "tito", "lia", "broa", "prego", "cepilho", "flor", "mochibu"]:
		await _talk_end_vila(npc_id)
	else:
		match npc_id:
			"vovo":
				await _talk_vovo()
			"tito", "lia":
				await _talk_kids()
			"broa":
				await _talk_broa()
			"prego":
				await _talk_prego()
			"cepilho":
				await _talk_cepilho()
			"flor":
				await _talk_flor()
			"mochibu":
				await _talk_mochibu()
			"biscoito":
				await _talk_dog(n)
			"raposo":
				await _talk_raposa(n)
			"tartaruga":
				await _talk_tartaruga(n)
			"anzol":
				await _talk_anzol()
			"mare":
				await _talk_mare()
			"zeca":
				await _talk_zeca()
			"mingau":
				await _talk_mingau()
			"sopro":
				await _talk_sopro()
			_:
				if npc_id.begins_with("hen"):
					await _talk_hen()
				elif npc_id.begins_with("frog"):
					await _talk_frogs()
				elif npc_id.begins_with("goat"):
					await _talk_goat(npc_id)

	camera.resume_follow()
	busy = false


func interact_hotspot(spot_id: String) -> void:
	if busy or _riding_active or hud.is_modal_open() or minigames.is_open():
		return
	busy = true
	match spot_id:
		# Vila
		"musicbox":
			await _talk_musicbox()
		"porta":
			await hud.say("marina", "Casa! E a Safira já está procurando a caminha dela." if GameState.has_flag("final") else "Lá dentro só tem a caminha vazia da Safira. Ela não está em casa.")
		"coop":
			await _talk_hen()
		"bridge":
			await _talk_bridge()
		"orange_tree":
			await _talk_orange_tree()
		"fonte":
			await hud.say("marina", "Desejo que a Safira esteja bem. Pronto. A fonte guarda segredo.")
		"poco":
			await _talk_poco()
		"moinho":
			await _talk_moinho()
		"varal":
			await hud.say("marina", "As roupas do Vovô dançando no vento. Aquela meia amarela ali é minha!")
		"horta":
			await hud.say("marina", "As cenouras do Vovô. Ele conversa com elas toda manhã. Elas nunca respondem, mas ficam gordinhas.")
		"correio":
			await hud.say("marina", "O correio da vila. Toda carta da mamãe passa por aquela porta.")
		"loja":
			await _talk_prego()
		"padaria":
			await _talk_broa()
		"orange":
			await hud.say("marina", "Uma laranjeira novinha. Ainda tem mais flor do que laranja.")
		# Bosque
		"tronco":
			await _talk_tronco()
		"carvalho":
			await _talk_oak()
		"altar":
			await _talk_shrine()
		"ancia":
			await _talk_elder()
		"roda":
			await _talk_fairy_ring()
		"sapos":
			await _talk_frogs()
		# Praia
		"castelo":
			await _talk_castle()
		"concha":
			await _talk_shell()
		"farol":
			await hud.say("marina", "O farol da Dona Maré. À noite ele pisca devagarinho, como quem conta história pros barcos.")
		"barcos":
			await hud.say("marina", "\"Esperança\" e \"Teimosa\". Os barcos têm o mesmo nome das pipas do Tito e da Lia.")
		"redes":
			await hud.say("marina", "Redes secando no vento. Cheiram a mar e a sopa de peixe.")
		"mina":
			await _enter_mine()
		# Túnel
		"trolinho":
			await _talk_trolinho()
		"alavanca":
			await _talk_lever()
		"placa":
			await _talk_mine_sign()
		"cristal", "cristal2", "cristal3":
			await _talk_crystal()
		"entulho":
			await hud.say("marina", "Desmoronou faz muito tempo. Por aqui só passa morcego.")
		# Colina
		"sinos":
			await _talk_chimes()
		"cabana":
			await hud.say("marina", "A cabana do Zeca. Tem mais cabra do que gente morando aí.")
		"moinhoc":
			await hud.say("marina", "Aqui em cima os moinhos giram sem parar. O vento mora pertinho.")
	busy = false


func trigger_arrive_pico() -> void:
	if busy or GameState.has_flag("pico") or GameState.has_flag("final_pico"):
		return
	busy = true
	await _arrive_pico()
	busy = false


# ---------- VILA ----------

func _talk_vovo() -> void:
	if not GameState.has_flag("vovo1"):
		GameState.set_flag("vovo1", true)
		await hud.say("vovo", "Bom dia, passarinho! Acordou com o vento, foi?")
		await hud.say("marina", "Vovô, a Safira sumiu! A caminha dela está vazia e a janela ficou aberta a noite inteira.")
		await hud.say("vovo", "Hmm. Ontem à noite o vento soprou diferente... assobiava feito criança chamando pra brincar.")
		await hud.say("vovo", "Então pergunte por aí. Nesta vila ninguém espirra sem que alguém diga *saúde*.")
		await hud.say("vovo", "Ah, e dá uma olhada na *caixinha de música* da sua mãe, ali na janela. A Safira dormia sempre do ladinho dela.")
		await hud.say("narr", "Toque na *Marina* sempre que precisar de uma ideia.")
		return
	if GameState.has_flag("ponte_vista") and not GameState.has_flag("ponte_ok") and not GameState.has_flag("cepilho_pediu"):
		await hud.say("vovo", "Ponte quebrada? O Mestre Cepilho conserta até coração partido. Desde que tenha madeira.")
		return
	if GameState.has_flag("tunel_escuro") and not GameState.has_item("lanternaacesa"):
		await hud.say("vovo", "Medo do escuro? Eu tenho até hoje. Por isso durmo de meia: o pé fica corajoso.")
		return
	if GameState.has_item("lanterna"):
		await hud.say("vovo", "A lanterna da Maré! Ela te deu? Hmm... então a coisa é séria. Vá, passarinho. Mas volte pro jantar.")
		return
	await hud.say("vovo", "Cenoura conversa, sabia? Mas só fala de terra.")


func _talk_musicbox() -> void:
	if GameState.has_flag("final"):
		await hud.say("marina", "A caixinha de música da mamãe. Hoje ela vai tocar até eu dormir.")
		return
	camera.focus_on(Vector3(4.5, 1.2, 4.9), 13.5)
	var choice: int = await hud.ask("marina", "A caixinha de música da mamãe...", ["Tocar", "Sair"])
	if choice == 0:
		var won: bool = await minigames.play_musicbox()
		if won:
			var first: bool = not GameState.has_flag("caixinha")
			GameState.set_flag("caixinha", true)
			if first:
				await hud.say("marina", "A canção que a mamãe canta pra gente dormir. Amarelo, verde, azul, verde, amarelo, laranja...")
				await hud.say("marina", "A Safira adorava essa música. Ela ronronava no compasso.")
			else:
				await hud.say("marina", "A música tocou inteirinha!")
	camera.resume_follow()


func _talk_kids() -> void:
	if not GameState.has_flag("kids1"):
		GameState.set_flag("kids1", true)
		await hud.say("tito", "Marina! Você perdeu o melhor da noite!")
		await hud.say("lia", "Deixa que eu conto! Tinha uma *nuvenzinha* descendo do céu! Pequenininha! Com olhinhos!")
		await hud.say("tito", "E a Safira correu atrás dela! Pulou o muro, atravessou a ponte e foi direto pra *praia*!")
		await hud.say("lia", "A nuvem dava risadinha. Assim: fufufu.")
		await hud.say("marina", "Eu acredito! Obrigada, vocês dois!")
		return
	if GameState.has_flag("ponte_ok"):
		await hud.say("lia", "A ponte nova balança quando a gente pula! Não conta pro Mestre Cepilho.")
		return
	await hud.say("tito", "A Safira foi pra praia! Pela ponte! A gente viu com esses olhos aqui.")


func _talk_broa() -> void:
	if not GameState.has_flag("broa1"):
		GameState.set_flag("broa1", true)
		await hud.say("broa", "Marina, meu bem! Bom dia! Prova esse pão de queijo... ah, não, esse é o meu. Mas tem outro!")
		await hud.say("marina", "Dona Broa, a senhora viu a Safira?")
		await hud.say("broa", "A Safira? Passou aqui ontem à noite, com o narizinho rosa grudado na vitrine. Depois saiu correndo atrás de... um *sopro*?")
	if not GameState.has_flag("receita") and not GameState.has_flag("galinhas"):
		var go: int = await hud.ask("broa", "Me ajuda, meu bem? Receita é que nem música: se troca a ordem, desanda. Olhe, escute e faça igual!", ["Vamos cozinhar!", "Agora não"])
		if go == 0:
			var won: bool = await minigames.play_cook()
			if won:
				GameState.set_flag("receita", true)
				await hud.say("broa", "Ovo, açúcar, leite, farinha e canela... Ficou melhor que o meu! Leve os seus pra viagem.")
				await _give("bolinho", 1)
				await hud.say("marina", "Eu que fiz! Quase sozinha!")
			else:
				await hud.say("broa", "Sem pressa, meu bem. Bolinho bom espera a cozinheira.")
		return
	if GameState.has_item("bolinho") and not GameState.has_flag("galinhas"):
		await hud.say("broa", "Se for jogar migalha pras galinhas, joga longe da minha porta. Elas me cobram juros.")
		return
	await hud.say("broa", "O segredo da massa é paciência. E manteiga. Mais manteiga que paciência.")


func _talk_hen() -> void:
	SynthAudio.play_sfx("cluck")
	if GameState.has_item("pena") or GameState.has_flag("galinhas"):
		await hud.say("marina", "As galinhas me olham como quem pergunta se sobrou bolinho.")
		return
	var crumb: String = "bolinho" if GameState.has_item("bolinho") else ("broinha" if GameState.has_item("broinha") else "")
	if crumb.is_empty():
		await hud.say("marina", "As galinhas fogem toda vez que eu chego perto!")
		return
	GameState.set_flag("galinhas", true)
	GameState.take_item(crumb, 1)
	await hud.say("marina", "Piu, piu, piu! Migalhas de bolinho de chuva pra vocês!")
	for h in hens:
		h.target_yaw = atan2(marina.position.x - h.position.x, marina.position.z - h.position.z)
	await get_tree().create_timer(0.8).timeout
	SynthAudio.play_sfx("cluck")
	await _give("pena", 1)
	await hud.say("marina", "Uma pena branquinha! Fofinha que só.")


func _talk_bridge() -> void:
	if not GameState.has_flag("ponte_vista"):
		GameState.set_flag("ponte_vista", true)
		await hud.say("marina", "A ponte! A ventania de ontem levou metade das tábuas!")
	await hud.say("marina", "Não dá pra pular... Quem conserta coisas de madeira aqui na vila?")


func _talk_cepilho() -> void:
	if GameState.has_item("toras"):
		await hud.say("cepilho", "Toras! E das boas! Sequinhas, cheirosas... Você cortou isso sozinha?")
		await hud.say("marina", "Com a machadinha do Seu Prego! Pra frente, nunca na direção do dedo!")
		GameState.take_item("toras", 1)
		await hud.say("cepilho", "Então segura o chapéu que agora é comigo!")
		await _fix_bridge()
		return
	if GameState.has_flag("ponte_ok"):
		await hud.say("cepilho", "A ponte ficou tão bonita que dá vontade de atravessar duas vezes.")
		return
	if GameState.has_flag("ponte_vista") and not GameState.has_flag("cepilho_pediu"):
		GameState.set_flag("cepilho_pediu", true)
		await hud.say("cepilho", "A ponte? Eu vi! A ventania arrancou as tábuas e levou tudo rio abaixo.")
		await hud.say("cepilho", "Lá no *Bosque* tem um *tronco seco* caído perto da trilha. Me traz umas toras e eu conserto num piscar de serrote!")
		return
	if GameState.has_flag("cepilho_pediu"):
		await hud.say("cepilho", "Tronco seco, lá no Bosque, perto da trilha. Seco! Árvore viva a gente não corta, não.")
		return
	await hud.say("cepilho", "Opa, Marina! Precisando de uma prateleira? Um banquinho? Um barco? Faço tudo de madeira. Menos piada: essas saem tortas.")


func _fix_bridge() -> void:
	var c: VinylCharacter = npcs.get("cepilho", null) as VinylCharacter
	if c != null:
		await _walk_char(c, Vector3(14.25, 0.0, 15.5), 2.8)
		c.face_toward(Vector3(14.25, 0.0, 18.0))
		c.mode = "work"
	camera.focus_on(Vector3(14.25, 0.2, 17.4), 16.5)
	for k in 6:
		SynthAudio.play_sfx("hammer" if k % 2 == 0 else "chop")
		camera.shake(0.14, 0.16)
		await get_tree().create_timer(0.28).timeout
	GameState.set_flag("ponte_ok", true)
	props.set_bridge_repaired(true)
	terrain.set_bridge_open(true)
	SynthAudio.play_sfx("build")
	if c != null:
		c.mode = "idle"
	await get_tree().create_timer(0.35).timeout
	await hud.say("cepilho", "Pronto! Pode pular, pisar, dançar. Só não pode reclamar.")
	await hud.say("marina", "Obrigada, Mestre Cepilho! Agora sim: praia!")
	camera.resume_follow()
	if c != null:
		await _walk_char(c, Vector3(12.6, 0.0, 15.1), 2.5)
		c.mode = "work"


func _talk_prego() -> void:
	if not GameState.has_flag("prego1"):
		GameState.set_flag("prego1", true)
		await hud.say("prego", "Bem-vinda à Ferramentas Prego! Se não tem aqui, é porque ainda não inventaram.")
		if not GameState.has_flag("tronco_visto"):
			return
	if GameState.has_item("machadinha") or GameState.has_flag("tronco_cortado"):
		await hud.say("prego", "E a machadinha? Cortou bem? Corta pra frente, nunca na direção do dedo!")
		return
	if GameState.has_flag("tronco_visto") and not GameState.has_flag("prego_pediu"):
		GameState.set_flag("prego_pediu", true)
		await hud.say("marina", "Seu Prego, eu preciso de uma ferramenta pra cortar um tronco seco. É pra consertar a ponte!")
		await hud.say("prego", "Dinheiro? Não, não, não. Eu só aceito *laranjas*. Três laranjas e a machadinha é sua.")
		if GameState.item_count("laranja") < 3:
			return
	if GameState.has_flag("prego_pediu") and GameState.item_count("laranja") >= 3:
		GameState.take_item("laranja", 3)
		await hud.say("prego", "Ah, que perfume! Negócio fechado.")
		await _give("machadinha", 1)
		await hud.say("prego", "Corta pra frente, nunca na direção do dedo. Repete comigo!")
		return
	if GameState.has_flag("prego_pediu"):
		await hud.say("prego", "Três laranjas, Marina. Nem duas e meia, nem quatro menos uma.")
		return
	await hud.say("prego", "Esta semana: promoção de parafusos. Leve dez, pague dez.")


func _talk_flor() -> void:
	if not GameState.has_flag("flor1"):
		GameState.set_flag("flor1", true)
		await hud.say("flor", "Bom dia, Marina querida! Veio ver minhas meninas? Esta grandona aqui é a *Dona Laranjona*, a mais antiga do pomar.")
	if GameState.has_flag("prego_pediu") and GameState.item_count("laranja") < 3 and not GameState.has_flag("flor_ok"):
		GameState.set_flag("flor_ok", true)
		await hud.say("flor", "Que corrente de favores mais bonita! Pode, sim.")
		await hud.say("flor", "As maduras estão lá no alto da Dona Laranjona. É só dar um *chacoalhão* no tronco que elas descem sozinhas.")
		return
	await hud.say("flor", "Rega pouco, conversa muito. Esse é o segredo.")


func _talk_orange_tree() -> void:
	if GameState.has_flag("final"):
		await hud.say("marina", "A Dona Laranjona dormindo debaixo das estrelas.")
		return
	if not GameState.has_flag("flor_ok"):
		await hud.say("marina", "Laranjas... O pomar da Dona Flor fica perto do rio. Melhor pedir antes de pegar.")
		return
	if GameState.item_count("laranja") >= 3 or GameState.has_item("machadinha") or GameState.has_flag("tronco_cortado"):
		props.shake_orange_tree()
		SynthAudio.play_sfx("shake")
		camera.shake(0.12, 0.22)
		await hud.say("marina", "Ela já me deu laranjas suficientes. Obrigada, Dona Laranjona!")
		return
	props.shake_orange_tree()
	SynthAudio.play_sfx("shake")
	camera.shake(0.18, 0.34)
	await get_tree().create_timer(0.45).timeout
	var need: int = 3 - GameState.item_count("laranja")
	await _give("laranja", maxi(1, need))
	props.hide_collected_oranges()
	await hud.say("marina", "Três laranjas fresquinhas!")


func _talk_mochibu() -> void:
	SynthAudio.play_sfx("oink")
	var n: int = GameState.inc_talk("mochibu")
	if n == 1:
		await hud.say("mochibu", "Oinc! Bom dia! Correio da Vila Ventania, entregando sorrisos desde... desde ontem. Eu sou novo aqui.")
		await hud.say("mochibu", "Já atravessei oito ilhas pra entregar uma carta, sabia? Trem, barco, balão... Uma ponte quebrada não me assusta.")
		await hud.say("marina", "Tem carta pra mim?")
		await hud.say("mochibu", "Hmm... (procura na bolsa) Ainda não. Mas o vento anda trazendo novidades. Sinto no focinho.")
		return
	if n == 3:
		await hud.say("mochibu", "Psiu... Sabia que eu já fui personagem principal? Era só andar pra frente e confiar nos outros. Bons tempos.")
		await _egg("mochibu")
		return
	await hud.say("mochibu", "Oinc! Esse vento de hoje tem cheiro de mar e de saudade.")


func _talk_dog(d: VinylCharacter) -> void:
	SynthAudio.play_sfx("woof")
	var n: int = GameState.inc_talk("biscoito")
	if n < 3:
		await hud.say("marina", "O Biscoito ronca alto até pra um cachorro.")
		return
	if d != null:
		d.mode = "roll"
	await hud.say("marina", "Ele virou de barriga pra cima! Quer carinho na barriga!")
	if n == 3:
		await _egg("biscoito")
	await get_tree().create_timer(0.8).timeout
	if d != null:
		d.mode = "idle"


func _talk_poco() -> void:
	await hud.say("marina", "Safira? Safiiira?")
	await hud.say("narr", "...gaaau... gau... au...")
	await hud.say("marina", "O poço respondeu!")
	await _egg("poco")


func _talk_moinho() -> void:
	var n: int = GameState.inc_talk("moinho")
	SynthAudio.play_sfx("wind")
	props.hurry("moinho", 3.0, 0.9)
	if n < 4:
		await hud.say("marina", "O moinho gira com o vento. Quando ele para, o Vovô diz que o vento foi tomar café.")
		return
	await hud.say("narr", "Marina sopra com toda a força... e o moinho dispara a girar!")
	await props.hurry("moinho", 24.0, 2.2)
	await _egg("moinho")


# ---------- BOSQUE ----------

func _talk_raposa(r: VinylCharacter) -> void:
	var n: int = GameState.inc_talk("raposo")
	if n == 1:
		await hud.say("raposo", "Ora, ora... uma menina no bosque. Procurando algo branquinho, miador, de coleira azul, talvez?")
		await hud.say("marina", "Você viu a Safira?!")
		await hud.say("raposo", "Raposas veem tudo e contam a metade. A metade que eu conto é esta: a sua gata seguiu um *ventinho filhote* até onde o vento mora.")
		return
	if GameState.has_item("lanterna"):
		await hud.say("raposo", "Essa lanterna está com fome de luz. E os luminhos da ilha adoram uma lanterna vazia... Se você conseguir chegar até eles.")
		return
	if n == 2:
		await hud.say("raposo", "Uma dica de graça, porque hoje acordei generosa: *para atravessar o escuro, leve a luz de quem nunca dorme*.")
		return
	if n == 5:
		if r != null:
			r.mode = "dance"
		await hud.say("narr", "A raposa olha para os lados, sobe na pedra e dá três rodopios com o rabo levantado.")
		await hud.say("raposo", "Raposas também dançam. Só não na frente de ninguém. Você não viu nada.")
		if r != null:
			r.mode = "idle"
		await _egg("raposa")
		return
	if GameState.has_flag("tartaruga_vista") and not GameState.has_flag("tartaruga_acordada"):
		await hud.say("raposo", "A velha tartaruga? Dorme desde a primavera. Dizem que só acorda espirrando.")
		return
	await hud.say("raposo", "O vento conta segredos pras folhas. As folhas contam pra mim. Eu conto pra quem merece.")


func _talk_tronco() -> void:
	if GameState.has_flag("tronco_cortado"):
		await hud.say("marina", "Só sobrou o toco. Daqui a pouco um cogumelo vai morar aí.")
		return
	if not GameState.has_item("machadinha"):
		if GameState.has_flag("cepilho_pediu"):
			GameState.set_flag("tronco_visto", true)
			await hud.say("marina", "Um tronco seco caído, bem como o Mestre Cepilho falou!")
			await hud.say("marina", "Mas não dá pra cortar com as mãos... Preciso de uma ferramenta.")
		else:
			await hud.say("marina", "Um tronco velho caído. Os besouros fizeram um castelo aqui dentro.")
		return
	camera.focus_on(Vector3(6.5, 0.4, 15.6), 14.5)
	await hud.say("marina", "Corta pra frente, nunca na direção do dedo...")
	marina.mode = "chop"
	for k in 4:
		await get_tree().create_timer(0.28).timeout
		SynthAudio.play_sfx("chop")
		camera.shake(0.16, 0.14)
	GameState.set_flag("tronco_cortado", true)
	props.set_trunk_cut(true)
	marina.mode = "idle"
	SynthAudio.play_sfx("build")
	await get_tree().create_timer(0.35).timeout
	await _give("toras", 1)
	camera.resume_follow()
	await hud.say("marina", "Toras! Agora é levar pro Mestre Cepilho.")


func _talk_oak() -> void:
	if GameState.has_item("machadinha") and not GameState.has_flag("tronco_cortado"):
		await hud.say("narr", "Marina levanta a machadinha... e um pontinho de luz espia de dentro do buraco do tronco, assustado.")
		await hud.say("marina", "Ai! Desculpa, árvore! Você está bem viva. Eu vou cortar só o tronco *seco*.")
		return
	await hud.say("marina", "Esse carvalho deve ter mil anos. O buraco no tronco parece um rosto dormindo.")


func _talk_shrine() -> void:
	var n: int = GameState.inc_talk("shrine")
	if n == 1:
		await hud.say("narr", "Marina junta as mãos diante do altarzinho de pedra.")
		await hud.say("marina", "Que a Safira esteja bem, quentinha e de barriga cheia.")
		return
	await hud.say("marina", "Alguém deixou uma flor fresca aqui. O bosque cuida de quem cuida dele.")


func _talk_fairy_ring() -> void:
	SynthAudio.play_sfx("crystal")
	await hud.say("marina", "Uma roda de cogumelos! O Vovô diz que é aqui que as fadas dançam quando ninguém está olhando.")
	var msg: String = "Um sussurro passa pelas folhas: \"Siga o vento, Marina... siga o vento...\""
	if GameState.has_flag("final"):
		msg = "Um sussurro passa pelas folhas: \"Obrigado... a canção voltou para o vento...\""
	elif GameState.has_flag("colina"):
		msg = "Um sussurro passa pelas folhas: \"Mais alto, Marina... onde os sinos cantam...\""
	await hud.say("narr", msg)


func _talk_frogs() -> void:
	SynthAudio.play_sfx("croak")
	var n: int = GameState.inc_talk("sapos")
	if n == 1:
		await hud.say("marina", "Os sapos estão ensaiando um coral! Cada um só sabe uma nota...")
	var go: int = await hud.ask("marina", "Será que eu consigo reger?", ["Reger o coral", "Só escutar"])
	if go != 0:
		return
	var won: bool = await minigames.play_frogs()
	if won:
		await hud.say("narr", "Os sapos coaxam juntos, afinadinhos: um acorde inteiro!")
		await _egg("sapos")


func _talk_tartaruga(t: VinylCharacter) -> void:
	if t == null:
		return
	if not GameState.has_flag("tartaruga_acordada"):
		GameState.set_flag("tartaruga_vista", true)
		if not GameState.has_item("pena"):
			await hud.say("marina", "Isso não é uma pedra... é uma tartaruga gigante! Com uma árvore nas costas!")
			await hud.say("marina", "Dona Tartaruga? ... Ela dorme tão fundo que nem a arvorezinha dela acorda.")
			return
		await hud.say("marina", "Desculpa, Dona Tartaruga... só umas cocegazinhas.")
		camera.focus_on(t.position + Vector3(0.8, 0.8, 0.0), 14.0)
		marina.mode = "lift"
		for k in 3:
			SynthAudio.play_sfx("tick")
			await get_tree().create_timer(0.32).timeout
		SynthAudio.play_sfx("sneeze")
		camera.shake(0.26, 0.45)
		marina.mode = "idle"
		t.mode = "idle"
		GameState.set_flag("tartaruga_acordada", true)
		GameState.take_item("pena", 1)
		await get_tree().create_timer(0.5).timeout
		await hud.say("tartaruga", "Hmmmm... quem... ousa... fazer... cocegazinhas... numa senhora... de trezentos... anos?")
		await hud.say("marina", "Desculpa! Eu sou a Marina. Preciso chegar na ilha do lago.")
		await hud.say("tartaruga", "A ilha... dos Luminhos... Sobe. Mas segura... firme. Eu vou... depressa.")
		await hud.say("narr", "(Ela não foi depressa.)")
		await _ride_turtle(t, true)
		return
	await _ride_turtle(t, not GameState.has_flag("tart_ilha"))


func _ride_turtle(t: VinylCharacter, to_island: bool) -> void:
	_riding_active = true
	var mount: Node3D = t.get_rider_mount()
	var old_parent: Node = marina.get_parent()
	SynthAudio.play_sfx("hop")
	marina.reparent(mount, false)
	marina.position = Vector3.ZERO
	marina.rotation = Vector3.ZERO
	marina.mode = "sit"
	t.mode = "swim"
	camera.follow_target = t
	var route: Array = []
	if to_island:
		route = [t.position, Vector3(12.4, -0.1, 13.4), Vector3(13.8, -0.1, 13.2), Vector3(15.3, -0.1, 13.4)]
	else:
		route = [t.position, Vector3(13.8, -0.1, 13.2), Vector3(12.4, -0.1, 13.4), Vector3(11.1, -0.1, 13.3)]
	await _follow_polyline(t, route, 1.35, true)
	t.mode = "swim" if to_island else "idle"
	marina.reparent(old_parent, true)
	marina.position = Vector3(16.6, 0.0, 12.9) if to_island else Vector3(10.2, 0.0, 14.0)
	marina.mode = "idle"
	GameState.player_pos = marina.position
	GameState.set_flag("tart_ilha", to_island)
	GameState.set_flag("ilha_vista", true)
	camera.follow_target = marina
	camera.resume_follow()
	SynthAudio.play_sfx("hop")
	await hud.say("tartaruga", "Chegamos... Eu espero aqui... Tenho... tempo." if to_island else "Quando quiser... é só chamar... Devagar.")
	_riding_active = false


func _talk_elder() -> void:
	GameState.set_flag("ilha_vista", true)
	if GameState.has_item("lanternaacesa"):
		await hud.say("marina", "Os luminhos dançam em volta da árvore anciã... e dentro da minha lanterna também.")
		return
	if not GameState.has_item("lanterna"):
		await hud.say("marina", "A árvore mais velha do mundo... e esses pontinhos de luz com carinha!")
		await hud.say("marina", "São os *luminhos*. Parecem vaga-lumes, mas sorriem. Como eu levaria um pouquinho dessa luz comigo?")
		return
	await hud.say("marina", "Luminhos, vocês me emprestam um pouquinho de luz? É pra atravessar o escuro e achar a Safira.")
	var won: bool = await minigames.play_luminhos()
	if won:
		GameState.take_item("lanterna", 1)
		GameState.set_flag("luminhos", true)
		for lum in luminhos:
			lum.scale = Vector3(1.15, 1.15, 1.15)
		await _give("lanternaacesa", 1)
		await hud.say("marina", "A lanterna acendeu! Obrigada, luminhos!")
		await hud.say("narr", "As folhas da árvore anciã farfalham como quem diz: *vá com coragem*.")


# ---------- PRAIA ----------

func _talk_anzol() -> void:
	var n: int = GameState.inc_talk("anzol")
	if not GameState.has_flag("anzol1"):
		GameState.set_flag("anzol1", true)
		await hud.say("anzol", "Ahoy, Marina! Pescando desde a madrugada. Até agora: uma bota, um guarda-chuva e uma ideia.")
		await hud.say("marina", "Seu Anzol, o senhor viu a Safira?")
		await hud.say("anzol", "Os dois entraram no *Túnel da Velha Mina*, ali nas pedras. Ninguém entra lá há anos. É escuro feito barriga de baleia.")
		await hud.say("anzol", "Do outro lado do morro fica a *Colina dos Ventos*. Dizem que é lá que o vento faz ninho.")
		return
	if n == 4:
		await hud.say("narr", "A vara verga! Seu Anzol puxa com toda a força...")
		SynthAudio.play_sfx("splash")
		await hud.say("anzol", "Fisguei! ... É a mesma bota de hoje cedo. Acho que ela gosta de mim.")
		await _egg("bota")
		return
	await hud.say("anzol", "Peixe é que nem gato: some quando você chama e aparece quando você desiste.")


func _talk_mare() -> void:
	if GameState.has_flag("tunel_escuro") and not GameState.has_flag("mare1"):
		GameState.set_flag("mare1", true)
		await hud.say("marina", "Dona Maré... a Safira entrou no túnel da mina. Eu tentei ir atrás, mas é escuro demais. Eu não consegui.")
		await hud.say("mare", "Coragem não é não ter medo, Marina. Coragem é levar uma luzinha junto.")
		await hud.say("mare", "Tome. Era a lanterna do meu avô, que trabalhou na mina a vida inteira.")
		await _give("lanterna", 1)
		await hud.say("mare", "Ela não usa vela, nem óleo. Só acende com *luminhos*, os espíritos de luz do Bosque.")
		await hud.say("mare", "Eles vivem na *ilha do lago*, em volta da árvore mais velha do mundo. Peça com jeitinho.")
		await hud.say("capitao", "Luminhos! Luminhos! Craaac!")
		return
	if not GameState.has_flag("mare1"):
		if not GameState.has_flag("mare0"):
			GameState.set_flag("mare0", true)
			await hud.say("mare", "Olá, pequena. O vento me contou que você viria.")
			await hud.say("mare", "Sua gatinha passou correndo pela praia de madrugada. Tão branquinha que parecia espuma.")
		else:
			await hud.say("capitao", "Terra à vista! Craaac!")
		return
	if GameState.has_item("lanternaacesa"):
		await hud.say("mare", "Que luz bonita. Igualzinha à da sua mãe, quando ela era menina e ria nesta praia.")
		return
	await hud.say("mare", "A lanterna ainda está com fome de luz? Os luminhos vivem na ilha do lago, no Bosque.")


func _talk_castle() -> void:
	var n: int = GameState.inc_talk("castelo")
	if n < 3:
		GameState.set_flag("castelo_lvl", n)
		props.set_castle_level(n)
		SynthAudio.play_sfx("build")
		await hud.say("marina", "Mais uma torre! Um castelo pra quando a Safira voltar." if n == 1 else "E uma bandeirinha no topo! Ficou lindo.")
		return
	if n == 3:
		await hud.say("narr", "Uma onda caprichosa sobe a areia...")
		SynthAudio.play_sfx("splash")
		props.set_castle_level(-1)
		await get_tree().create_timer(0.45).timeout
		await hud.say("marina", "...e levou o castelo inteirinho.")
		await hud.say("marina", "Tudo bem. Castelo de areia é feito pra isso mesmo.")
		await _egg("castelo")
		GameState.set_flag("castelo_lvl", 0)
		props.set_castle_level(0)
		return
	await hud.say("marina", "Castelo de areia é feito pra isso mesmo.")


func _talk_shell() -> void:
	if GameState.has_item("concha"):
		await hud.say("marina", "Já tenho a concha mais bonita da praia.")
		return
	await hud.say("marina", "Uma concha com espiral cor-de-rosa! Se eu encosto no ouvido...")
	SynthAudio.play_sfx("crystal")
	await hud.say("narr", "...ouve-se o mar. E, bem longe, alguém cantarolando uma canção conhecida.")
	GameState.set_flag("has_concha", true)
	props.hide_shell()
	await _give("concha", 1)


func _enter_mine() -> void:
	if not GameState.has_item("lanternaacesa"):
		GameState.set_flag("tunel_escuro", true)
		marina.mode = "scared"
		SynthAudio.play_sfx("bats")
		await hud.say("marina", "Tá tão escuro lá dentro... E se tiver morcegos?")
		await get_tree().create_timer(0.35).timeout
		SynthAudio.play_sfx("bats")
		await hud.say("marina", "...Tem morcegos.")
		await hud.say("marina", "Não... Eu não consigo. Preciso de luz. Muita luz.")
		marina.mode = "idle"
		return
	if not GameState.has_flag("tunel1"):
		GameState.set_flag("tunel1", true)
		await hud.say("marina", "Com os luminhos comigo, o escuro fica pequenininho. Safira, estou indo!")
	if travel_cb.is_valid():
		await travel_cb.call("tunel", "praia")


# ---------- TÚNEL ----------

func _talk_lever() -> void:
	var nxt: bool = not GameState.has_flag("desvio")
	GameState.set_flag("desvio", nxt)
	props.set_lever_state(nxt)
	SynthAudio.play_sfx("clank")
	camera.shake(0.14, 0.18)
	await get_tree().create_timer(0.25).timeout
	await hud.say("marina", "Clanc! Agora os trilhos descem pra direita." if nxt else "Clanc! Os trilhos voltaram a subir pra esquerda.")


func _talk_mine_sign() -> void:
	await hud.say("marina", "A placa diz: \"Veio velho, pra cima. Saída do morro, pra baixo.\"")
	await hud.say("marina", "Então, pra sair, os trilhos precisam ir... pra baixo. Pela alavanca!")


func _talk_crystal() -> void:
	SynthAudio.play_sfx("crystal")
	var n: int = GameState.inc_talk("cristal")
	if n == 4:
		await hud.say("narr", "Os cristais respondem uns aos outros, tlim, tlom, tlim... como um sino de vento debaixo da terra.")
		await _egg("cristais")


func _talk_trolinho() -> void:
	if not GameState.has_flag("trol0"):
		GameState.set_flag("trol0", true)
		await hud.say("marina", "Um trolinho de mina! Igual ao do livro do Vovô. É só bombear a alavanca que ele anda.")
	if props.trolinho_node == null:
		return
	_riding_active = true
	var cart: Node3D = props.trolinho_node
	var old_parent: Node = marina.get_parent()
	SynthAudio.play_sfx("hop")
	marina.reparent(props.trolinho_rider, false)
	marina.position = Vector3.ZERO
	marina.rotation = Vector3.ZERO
	marina.mode = "sit"
	camera.follow_target = cart
	await get_tree().create_timer(0.25).timeout

	var ra: Array = [Vector3(1.4, 0, 7.0), Vector3(9.0, 0, 7.0)]
	var rb: Array = [Vector3(9.0, 0, 7.0), Vector3(12.4, 0, 4.8), Vector3(16.8, 0, 3.0)]
	var rc: Array = [Vector3(9.0, 0, 7.0), Vector3(12.0, 0, 8.8), Vector3(14.4, 0, 9.5), Vector3(17.0, 0, 10.0), Vector3(20.4, 0, 10.3)]
	var from_end: bool = GameState.has_flag("trol_fim")
	if from_end:
		var back: Array = [cart.position, Vector3(17.0, 0, 10.0), Vector3(14.4, 0, 9.5), Vector3(12.0, 0, 8.8), Vector3(9.0, 0, 7.0), Vector3(2.6, 0, 7.0)]
		await _follow_polyline(cart, back, 3.8, true)
		GameState.set_flag("trol_fim", false)
		marina.reparent(old_parent, true)
		marina.position = Vector3(2.8, 0.0, 7.7)
		marina.mode = "idle"
		camera.follow_target = marina
		camera.resume_follow()
		SynthAudio.play_sfx("hop")
		_riding_active = false
		return

	var desvio: bool = GameState.has_flag("desvio")
	var go_route: Array = [cart.position]
	go_route.append(ra[1])
	var branch: Array = rc if desvio else rb
	for i in range(1, branch.size()):
		go_route.append(branch[i])
	await _follow_polyline(cart, go_route, 4.0, true)

	if not desvio:
		SynthAudio.play_sfx("bonk")
		camera.shake(0.32, 0.45)
		SynthAudio.play_sfx("bats")
		_bat_scatter_t = 0.01
		await get_tree().create_timer(0.55).timeout
		await hud.say("marina", "Beco sem saída! E os morcegos não gostaram nada da visita!")
		await hud.say("marina", "O trolinho precisa ir pro outro lado do desvio...")
		var rev: Array = [cart.position, Vector3(12.4, 0, 4.8), Vector3(9.0, 0, 7.0), Vector3(2.6, 0, 7.0)]
		await _follow_polyline(cart, rev, 3.6, true)
		marina.reparent(old_parent, true)
		marina.position = Vector3(2.8, 0.0, 7.7)
		marina.mode = "idle"
		camera.follow_target = marina
		camera.resume_follow()
		_riding_active = false
		return

	await hud.say("marina", "Luz! A saída do morro!")
	GameState.set_flag("trol_fim", true)
	GameState.set_flag("colina", true)
	marina.reparent(old_parent, true)
	marina.mode = "idle"
	camera.follow_target = marina
	_riding_active = false
	if travel_cb.is_valid():
		await travel_cb.call("colina", "tunel")


# ---------- COLINA ----------

func _talk_zeca() -> void:
	if not GameState.has_flag("zeca1"):
		GameState.set_flag("zeca1", true)
		await hud.say("zeca", "Ei! Quem é você? Veio pelo túnel da mina? Corajosa!")
		await hud.say("zeca", "Eu sou o Zeca. Eu cuido das cabras e as cabras cuidam de mim.")
		await hud.say("marina", "Eu sou a Marina. Estou procurando a minha gatinha, a Safira.")
		await hud.say("zeca", "Uma gatinha branca de coleira azul? Passou aqui correndo atrás do *Sopro*!")
		await hud.say("zeca", "É um ventinho filhote. Brincalhão, mas não faz por mal. Ele mora no *Pico do Vento*, do outro lado da ponte de cordas.")
		await hud.say("zeca", "Cuidado na ponte: quando vier a rajada, segure firme e espere passar.")
		return
	if not GameState.has_flag("zeca2"):
		GameState.set_flag("zeca2", true)
		await hud.say("zeca", "Lá no Pico tem os *sinos de vento*. Diz a lenda que quem toca a canção certa acalma até tempestade.")
		await hud.say("zeca", "O meu avô conta que uma menina vinha tocar os sinos, faz tempo. De vestido vermelho, que nem o seu. Cantava sempre a mesma canção...")
		await hud.say("marina", "A mamãe...")
		return
	if GameState.has_flag("final_pico"):
		await hud.say("zeca", "O Sopro agora vem brincar com as minhas cabras toda tarde. Elas adoram ventinho no pelo.")
		return
	await hud.say("zeca", "Quando o vento está calmo, dá pra ouvir os sinos lá do Pico. Tlim... tlom...")


func _talk_goat(gid: String) -> void:
	SynthAudio.play_sfx("baa")
	_goat_seen[gid] = true
	if _goat_seen.size() >= goats.size() and goats.size() > 0:
		await hud.say("narr", "As quatro cabras berram juntas, cada uma numa nota. Um coral de cabras!")
		await _egg("cabras")
		return
	await hud.say("marina", "Béé!")


func _talk_mingau() -> void:
	if GameState.has_flag("final_pico") or not GameState.has_flag("pico"):
		return
	SynthAudio.play_sfx("meow")
	await hud.say("mingau", "Miau! Miaaau!")
	await hud.say("marina", "Calma, Safira! Eu vou dar um jeito!")


func _talk_sopro() -> void:
	if not GameState.has_flag("pico"):
		return
	SynthAudio.play_sfx("wind")
	await hud.say("sopro", "Fufufu!")
	await hud.say("marina", "Sopro, por favor, para de rodopiar! A Safira está com medo!")


func _arrive_pico() -> void:
	GameState.set_flag("pico", true)
	var m: VinylCharacter = npcs.get("mingau", null) as VinylCharacter
	camera.focus_on(Vector3(22.2, 2.2, 6.8), 16.0)
	SynthAudio.play_sfx("meow")
	await hud.say("marina", "SAFIRA!")
	await hud.say("mingau", "Miaaau!")
	await hud.say("marina", "Ela está lá no alto da pedra, toda arrepiada com o vento!")
	SynthAudio.play_sfx("wind")
	await hud.say("sopro", "Fufufu!")
	await hud.say("marina", "Você é o Sopro! Foi você que trouxe a Safira até aqui?")
	await hud.say("narr", "Quanto mais o Sopro se agita, mais o vento sopra. E mais a Safira se encolhe lá em cima.")
	await hud.say("marina", "Os sinos de vento... a canção que acalma até tempestade...")
	if m != null:
		m.mode = "scared"
	camera.resume_follow()


func _talk_chimes() -> void:
	if GameState.has_flag("final_pico"):
		await hud.say("marina", "Os sinos agora tocam sozinhos, bem baixinho, com o vento calmo.")
		return
	if not GameState.has_flag("caixinha"):
		await hud.say("marina", "Cinco sinos, cinco cores... A canção que a mamãe canta é a da caixinha de música!")
		await hud.say("marina", "Mas eu não lembro direito como era. Preciso ouvir de novo, lá em casa, na janela.")
		return
	await hud.say("marina", "A canção da caixinha... Amarelo... depois verde... Vou tentar!")
	var won: bool = await minigames.play_chimes()
	if won:
		await _finale()
	else:
		await hud.say("marina", "Se eu esquecer a canção, é só tocar no botão da notinha: eu lembro a melodia.")


func _finale() -> void:
	GameState.set_flag("final_pico", true)
	SynthAudio.play_song("title")
	var m: VinylCharacter = npcs.get("mingau", null) as VinylCharacter
	var s: VinylCharacter = npcs.get("sopro", null) as VinylCharacter
	await hud.say("narr", "Os sinos cantam a canção da caixinha. O vento vai se aquietando, devagarinho, como quem escuta.")
	await hud.say("narr", "O Sopro para de rodopiar. Fecha os olhos. E sorri.")
	if s != null:
		var tw_s: Tween = create_tween()
		tw_s.tween_property(s, "position", Vector3(22.6, 3.6, 6.6), 1.0)
		await tw_s.finished
	if m != null:
		m.mode = "idle"
		SynthAudio.play_sfx("meow")
		var tw_m: Tween = create_tween()
		tw_m.tween_property(m, "position", marina.position + Vector3(0.45, 0.0, -0.2), 1.2)
		await tw_m.finished
	marina.mode = "hug"
	SynthAudio.play_sfx("item")
	await hud.say("marina", "Safira! Minha Safirinha!")
	await hud.say("mingau", "Miau... (prrrrr)")
	marina.mode = "idle"
	if s != null:
		s.position.y = 1.6
	await hud.say("sopro", "Fu... fufu? (bem baixinho)")
	await hud.say("marina", "Tudo bem, Sopro. Você só queria um amigo pra brincar, né?")
	await hud.say("narr", "Então ele sopra de levinho na mão da Marina. E ali fica uma pena azul, leve como um assobio.")
	await _give("penaazul", 1)
	await hud.say("sopro", "FUUUUU!")
	SynthAudio.play_sfx("wind")
	if is_instance_valid(s):
		# he grows over the open sky, beside her, where no rock hides him
		var over: Vector3 = marina.position + Vector3(0.5, 0.45, 3.3)
		camera.focus_on(marina.position.lerp(over, 0.5) + Vector3(0.0, 0.9, 0.0), 21.0)
		s.target_yaw = PI * 0.25
		var tw_grow: Tween = create_tween().set_parallel(true)
		tw_grow.tween_property(s, "position", over, 0.7).set_trans(Tween.TRANS_SINE)
		tw_grow.tween_method(func(val: float) -> void:
			if is_instance_valid(s):
				s.set_cloud_scale(val)
		, 1.0, 4.2, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		await tw_grow.finished
	await hud.say("marina", "Você ficou enorme! Você vai... levar a gente pra casa?!")
	if is_instance_valid(s) and is_instance_valid(marina):
		var old_mp: Node = marina.get_parent()
		var mount: Node3D = s.get_rider_mount()
		SynthAudio.play_sfx("hop")
		marina.reparent(mount, false)
		marina.position = Vector3(-0.22, 0.0, 0.0)
		marina.rotation = Vector3.ZERO
		marina.target_yaw = 0.0
		marina.scale = Vector3.ONE
		marina.mode = "sit"
		if is_instance_valid(m):
			m.reparent(mount, false)
			m.position = Vector3(0.32, 0.0, 0.06)
			m.rotation = Vector3.ZERO
			m.target_yaw = 0.0
			m.scale = Vector3.ONE
		camera.focus_on(s.position + Vector3(0.0, 1.5, 0.0), 19.0)
		await hud.say("marina", "Segura firme, Safira!")
		SynthAudio.play_sfx("wind")
		var from: Vector3 = s.position
		var tw_fly: Tween = create_tween()
		tw_fly.tween_method(func(u: float) -> void:
			if is_instance_valid(s):
				s.position = from + Vector3(0.8, 9.5, 0.0) * u
				# the picture runs a little ahead of them, or they would leave it at the top
				camera.focus_on(s.position + Vector3(0.0, 1.5 + 3.4 * sin(u * PI), 0.0), 19.0 + 6.0 * u)
		, 0.0, 1.0, 2.4).set_trans(Tween.TRANS_SINE)
		await tw_fly.finished
		if is_instance_valid(marina) and is_instance_valid(old_mp):
			marina.reparent(old_mp, true)
			marina.scale = Vector3.ONE
		if is_instance_valid(m) and is_instance_valid(old_mp):
			m.reparent(old_mp, true)
			m.scale = Vector3.ONE
	GameState.set_flag("final", true)
	if travel_cb.is_valid():
		await travel_cb.call("vila", "nuvem")


func _talk_end_vila(nid: String) -> void:
	match nid:
		"vovo":
			await hud.say("vovo", "Eu disse: gato que segue o vento sempre volta. Só não disse que voltava de nuvem!")
		"tito":
			await hud.say("tito", "A NUVENZINHA! Eu disse! Eu disse que ela tinha olhinho!")
		"lia":
			await hud.say("lia", "Será que o Sopro quer ser a nossa pipa?")
		"broa":
			await hud.say("broa", "Pão doce pra todo mundo! Até pra nuvem, se nuvem comer.")
		"prego":
			await hud.say("prego", "Uma nuvem que carrega gente! Preciso inventar uma dessas.")
		"cepilho":
			await hud.say("cepilho", "Vou fazer um banquinho pra Safira. Com almofada!")
		"flor":
			await hud.say("flor", "A Laranjona mandou dizer que está orgulhosa de você.")
		"mochibu":
			await hud.say("mochibu", "Oinc! Entreguei a carta mais importante do dia!")


func _homecoming() -> void:
	var mb: VinylCharacter = npcs.get("mochibu", null) as VinylCharacter
	var s: VinylCharacter = npcs.get("sopro", null) as VinylCharacter
	if s != null:
		s.position = Vector3(14.6, 5.2, 12.4)
		s.set_cloud_scale(3.6)
		var tw: Tween = create_tween()
		tw.tween_property(s, "position:y", 1.5, 1.3).set_trans(Tween.TRANS_SINE)
		await tw.finished
		SynthAudio.play_sfx("land")
		var tw2: Tween = create_tween()
		tw2.tween_method(func(val: float) -> void: s.set_cloud_scale(val), 3.6, 1.0, 0.7)
		await tw2.finished
	camera.focus_on(Vector3(14.2, 0.6, 11.6), 16.0)
	await hud.say("vovo", "Eu disse: gato que segue o vento sempre volta. Só não disse que voltava de nuvem!")
	await hud.say("lia", "A NUVENZINHA! Eu disse! Eu disse que ela tinha olhinho!")
	await hud.say("broa", "Pão doce pra todo mundo! Até pra nuvem, se nuvem comer!")
	if mb != null:
		SynthAudio.play_sfx("oink")
		await _walk_char(mb, Vector3(13.95, 0.0, 13.45), 2.5)
	await hud.say("mochibu", "Oinc! Correio! Carta pra Marina! Chegou com o vento, agorinha mesmo!")
	await _give("carta", 1)
	await hud.say("narr", "\"Minha Marina, o vento daqui me contou que você ficou corajosa. Sinto saudade do seu riso e do ronronar da Safira.\"")
	await hud.say("narr", "\"E tenho uma novidade: a sua irmãzinha *Tereza* aprendeu a rir. Traga muitas histórias, que ela já está esperando. — Mamãe Lise\"")
	await hud.say("marina", "A Tereza aprendeu a rir!")
	await hud.say("sopro", "Fufu!")
	await hud.say("marina", "Vovô... pra caber tanta história, acho que eu vou precisar de uma mochila maior.")
	await hud.say("vovo", "Ha! Mochila, sanduíche e meia de dormir. O resto, a coragem leva.")
	GameState.set_flag("cap1", true)
	camera.resume_follow()
	var mins: int = maxi(1, int(roundf(GameState.play_time / 60.0)))
	var choice: int = await hud.show_end_card(mins, GameState.egg_count(), GameState.TOTAL_EGGS)
	if choice == 1:
		get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
