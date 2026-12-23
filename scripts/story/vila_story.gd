class_name VilaStory
extends Node
## Async coroutine story interactions for Chapter 1 — Vila Ventania.

var hud: GameHUD
var minigames: MinigameOverlay
var marina: VinylCharacter
var npcs: Dictionary = {}
var props: VilaProps
var terrain: DioramaTerrain
var camera: DioramaCamera
var busy: bool = false


func give_with_celebration(item_id: String, amount: int = 1) -> void:
	GameState.give_item(item_id, amount)
	var info: Dictionary = GameState.get_item_info(item_id)
	hud.show_got(item_id, amount)
	marina.show_lift_item(str(info.get("color", "#ffd23f")))
	SynthAudio.play_sfx("item")
	await get_tree().create_timer(1.85).timeout
	marina.hide_lift_item()


func run_intro_if_needed() -> void:
	if GameState.has_flag("intro_seen"):
		return
	busy = true
	GameState.set_flag("intro_seen", true)
	hud.show_toast("Cap. 1 — Vila Ventania", 3.6)
	await get_tree().create_timer(0.6).timeout
	await hud.say("marina", "Bom dia, passarinho! Acordou com o vento, foi?")
	busy = false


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


func interact_npc(npc_id: String) -> void:
	if busy or hud.is_modal_open() or minigames.is_open():
		return
	busy = true
	var n: VinylCharacter = npcs.get(npc_id, null) as VinylCharacter
	if n != null:
		n.face_toward(marina.global_position)
		camera.focus_on(n.global_position + Vector3(0, 0.8, 0), 14.5)
	marina.face_toward(n.global_position if n != null else marina.global_position)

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

	camera.resume_follow()
	busy = false


func interact_hotspot(spot_id: String) -> void:
	if busy or hud.is_modal_open() or minigames.is_open():
		return
	busy = true
	match spot_id:
		"musicbox":
			await _talk_musicbox()
		"coop":
			await _talk_coop()
		"bridge":
			await _talk_bridge()
		"orange_tree":
			await _talk_orange_tree()
		"exit_bosque":
			await hud.say("narr", "Em breve no próximo passo!")
		"exit_praia":
			if GameState.has_flag("ponte_ok"):
				await hud.say("narr", "Em breve no próximo passo!")
			else:
				await _talk_bridge()
	busy = false


func _talk_vovo() -> void:
	if not GameState.has_flag("vovo1"):
		GameState.set_flag("vovo1", true)
		await hud.say("vovo", "Bom dia, passarinho! Acordou com o vento, foi?")
		await hud.say("marina", "Vovô, o Mingau sumiu! A caminha dele está vazia e a janela ficou aberta a noite inteira.")
		await hud.say("vovo", "Hmm. Ontem à noite o vento soprou diferente... assobiava feito criança chamando pra brincar.")
		await hud.say("vovo", "Então pergunte por aí. Nesta vila ninguém espirra sem que alguém diga *saúde*.")
		await hud.say("vovo", "Ah, e dá uma olhada na *caixinha de música* da sua mãe, ali na janela. O Mingau dormia sempre do lado dela.")
		await hud.say("narr", "Toque na *Marina* sempre que precisar de uma ideia.")
		return
	if GameState.has_flag("ponte_vista") and not GameState.has_flag("ponte_ok") and not GameState.has_flag("cepilho_pediu"):
		await hud.say("vovo", "Ponte quebrada? O Mestre Cepilho conserta até coração partido. Desde que tenha madeira.")
		return
	await hud.say("vovo", "Cenoura conversa, sabia? Mas só fala de terra.")


func _talk_musicbox() -> void:
	camera.focus_on(Vector3(4.5, 1.2, 4.9), 13.5)
	var choice: int = await hud.ask("marina", "A caixinha de música da mamãe! Quer tocar?", ["Tocar", "Sair"])
	if choice == 0:
		var won: bool = await minigames.play_musicbox()
		if won:
			GameState.set_flag("caixinha", true)
			await hud.say("marina", "A música tocou inteirinha!")
	camera.resume_follow()


func _talk_kids() -> void:
	if not GameState.has_flag("kids1"):
		GameState.set_flag("kids1", true)
		await hud.say("tito", "Marina! Você perdeu o melhor da noite!")
		await hud.say("lia", "Deixa que eu conto! Tinha uma *nuvenzinha* descendo do céu! Pequenininha! Com olhinhos!")
		await hud.say("tito", "E o Mingau correu atrás dela! Pulou o muro, atravessou a ponte e foi direto pra *praia*!")
		await hud.say("lia", "A nuvem dava risadinha. Assim: fufufu.")
		await hud.say("marina", "Eu acredito! Obrigada, vocês dois!")
		return
	await hud.say("tito", "O Mingau foi pra praia! Pela ponte! A gente viu com esses olhos aqui.")


func _talk_broa() -> void:
	if not GameState.has_flag("broa1"):
		GameState.set_flag("broa1", true)
		await hud.say("broa", "Marina, meu bem! Bom dia! Prova esse pão de queijo... ah, não, esse é o meu. Mas tem outro!")
		await hud.say("marina", "Dona Broa, a senhora viu o Mingau?")
		await hud.say("broa", "O Mingau? Passou aqui ontem à noite, com o narizinho rosa grudado na vitrine. Depois saiu correndo atrás de... um *sopro*?")
	if not GameState.has_flag("receita"):
		var go: int = await hud.ask("broa", "Me ajuda, meu bem? Receita é que nem música: se acertar a ordem, fica uma delícia!", ["Vamos!", "Hoje não"])
		if go == 0:
			var won: bool = await minigames.play_cook()
			if won:
				GameState.set_flag("receita", true)
				await hud.say("narr", "Bolinhos de chuva prontos!")
				await give_with_celebration("bolinho", 1)
				await hud.say("broa", "Ficou melhor que o meu! Leve os seus pra viagem.")
			else:
				await hud.say("broa", "Sem pressa, meu bem. Bolinho bom espera a cozinheira.")
		return
	await hud.say("broa", "O segredo da massa é paciência. E manteiga. Mais manteiga que paciência.")


func _talk_coop() -> void:
	SynthAudio.play_sfx("cluck")
	if GameState.has_flag("galinhas"):
		await hud.say("narr", "As galinhas adoraram as migalhas!")
		return
	if GameState.has_item("bolinho"):
		GameState.set_flag("galinhas", true)
		GameState.take_item("bolinho", 1)
		await hud.say("narr", "As galinhas adoraram as migalhas!")
		await give_with_celebration("pena", 1)
		return
	await hud.say("marina", "As galinhas fogem de mim... talvez com migalhas de bolinho da Dona Broa!")


func _talk_bridge() -> void:
	GameState.set_flag("ponte_vista", true)
	await hud.say("marina", "Ponte quebrada!")
	await hud.say("marina", "Você precisa falar com o Mestre Cepilho sobre a ponte.")


func _talk_cepilho() -> void:
	if not GameState.has_flag("cepilho_pediu"):
		GameState.set_flag("cepilho_pediu", true)
		GameState.set_flag("ponte_vista", true)
		await hud.say("cepilho", "Ponte quebrada? O Mestre Cepilho conserta até coração partido. Desde que tenha madeira.")
		await hud.say("marina", "Preciso de uma ferramenta pra cortar o tronco. A loja do Seu Prego tem de tudo!")
		return
	await hud.say("cepilho", "Com a machadinha, dá pra cortar o tronco seco lá no Bosque.")


func _talk_prego() -> void:
	if not GameState.has_flag("prego1"):
		GameState.set_flag("prego1", true)
		await hud.say("prego", "Bem-vinda à Ferramentas Prego! Se não tem aqui, é porque ainda não inventaram.")
	if GameState.has_item("machadinha"):
		await hud.say("prego", "E a machadinha? Corta pra frente, nunca na direção do dedo!")
		return
	if not GameState.has_flag("prego_pediu"):
		GameState.set_flag("prego_pediu", true)
		await hud.say("prego", "Dinheiro? Não, não, não. Eu só aceito *laranjas*. Três laranjas, Marina!")
		return
	if GameState.item_count("laranja") >= 3:
		GameState.take_item("laranja", 3)
		await hud.say("prego", "Ah, que perfume! Negócio fechado.")
		await give_with_celebration("machadinha", 1)
		await hud.say("narr", "O Seu Prego trocou pela machadinha!")
		return
	await hud.say("prego", "Três laranjas, Marina. Nem duas e meia, nem quatro menos uma.")


func _talk_flor() -> void:
	if not GameState.has_flag("flor_ok"):
		GameState.set_flag("flor_ok", true)
		await hud.say("flor", "A Dona Flor deixou: é só chacoalhar a Dona Laranjona, a laranjeira grande!")
		return
	await hud.say("flor", "A Dona Laranjona adora uma balançadinha de vez em quando!")


func _talk_orange_tree() -> void:
	if not GameState.has_flag("flor_ok"):
		await hud.say("marina", "Laranjas... O pomar da Dona Flor fica perto do rio. Melhor pedir antes de pegar.")
		return
	if GameState.item_count("laranja") >= 3 or GameState.has_item("machadinha"):
		props.shake_orange_tree()
		SynthAudio.play_sfx("shake")
		camera.shake(0.12, 0.25)
		await hud.say("marina", "Três laranjas fresquinhas!")
		return
	props.shake_orange_tree()
	SynthAudio.play_sfx("shake")
	camera.shake(0.18, 0.35)
	await get_tree().create_timer(0.5).timeout
	var need: int = 3 - GameState.item_count("laranja")
	await give_with_celebration("laranja", maxi(1, need))
	props.hide_collected_oranges()
	await hud.say("marina", "Três laranjas fresquinhas!")
