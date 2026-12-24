class_name Ch2Story
extends Node
## Complete async coroutine story engine for Chapter 2 ("O sonho das estrelas") across all 5 space worlds.

var hud: GameHUD
var minigames: MinigameOverlay
var marina: VinylCharacter
var npcs: Dictionary = {}
var props: PlaceProps
var terrain: DioramaTerrain
var camera: DioramaCamera
var place_key: String = "cratera"
var travel_cb: Callable = Callable()
var busy: bool = false


func setup_scene_refs(p_key: String, p_npcs: Dictionary) -> void:
	place_key = p_key
	npcs = p_npcs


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
	await get_tree().create_timer(1.5).timeout
	if not is_inside_tree():
		return
	if is_instance_valid(marina):
		marina.hide_lift_item()
		marina.mode = "idle"


func _egg(id: String, msg: String) -> void:
	if GameState.add_egg(id):
		hud.show_egg(GameState.egg_count())
		hud.show_toast("★ " + I18n.t(msg))
		SynthAudio.play_sfx("egg")


func _say(who: String, text: String, emote: String = "talk") -> void:
	var n: VinylCharacter = npcs.get(who, null) as VinylCharacter
	if who == "marina":
		n = marina
	if is_instance_valid(n):
		n.mode = emote
	await hud.say(who, text)
	if is_instance_valid(n):
		n.mode = "idle"


func _cards(list: Array[Dictionary]) -> void:
	await hud.show_story_cards(list)


func play_opening() -> void:
	if GameState.has_flag("intro2"):
		return
	busy = true
	await _cards([
		{"art": 0, "title": "O sonho das estrelas", "text": "Naquela noite, Marina encostou o queixo na janela com a caixinha de música no colo."},
		{"art": 1, "title": "Céu de veludo", "text": "A melodia cresceu, a caixinha virou uma nave de madeira... e eles caíram numa cratera roxa!"},
	])
	GameState.set_flag("intro2", true)
	await _say("mingau", "Ei! Eu... eu consigo falar! No sonho eu falo!")
	await _say("marina", "Safira?! Você falou mesmo! E olha a nossa caixinha — virou nave!")
	await _say("mingau", "E soltou quatro peças no pouso! Vamos olhar a nave de perto.")
	busy = false


func on_arrive(key: String) -> void:
	place_key = key
	var first: bool = not bool(GameState.seen_places.get(key, false))
	GameState.mark_place_seen(key)
	var sub: String = Ch1Places.SUBTITLES.get(key, "")
	if not sub.is_empty():
		hud.show_toast(Ch1Places.get_place(key).get("name", key) + " — " + sub)
	if first:
		match key:
			"feira":
				busy = true
				await _say("marina", "Uau! Domos de neon, cheiro de pão de estrela e um palco gigante!")
				await _say("mingau", "Só que o baixo tá mudo... vamos falar com a banda!")
				busy = false
			"jardim":
				busy = true
				await _say("marina", "Flores maiores que casas! E tem um gigante dormindo lá no meio.")
				busy = false
			"deserto":
				busy = true
				await _say("mingau", "Areia cor-de-rosa que canta quando o vento passa! Que sonho bom.")
				busy = false
			"piramide":
				busy = true
				await _say("marina", "Uma pirâmide de discoteca! Só falta ligar a pista de dança!")
				busy = false


func interact(kind: String, id: String, _obj: Variant = null) -> void:
	if busy:
		return
	busy = true
	match kind:
		"npc":
			await _talk_npc(id)
		"prop":
			await _touch_prop(id)
	busy = false


func _talk_npc(id: String) -> void:
	match id:
		"bolinha":
			if GameState.has_flag("cap2"):
				await _say("bolinha", "Volta sempre, Marina! A cratera fica mais bonita com música!")
			elif not GameState.has_flag("bolinha_talk"):
				GameState.set_flag("bolinha_talk", true)
				await _say("bolinha", "Bip-bop! Que pouso estiloso! Caiu um montão de peças brilhantes por aí.")
				await _say("marina", "Você viu pra onde foram?")
				await _say("bolinha", "Lá na Feira Funk o Parafuso conserta tudo! Segue pela trilha a leste.")
			else:
				await _say("bolinha", "A Feira Funk fica logo ali à direita! Leva a Safira, eles adoram gatos falantes.")
				_egg("bolinha_amigo", "Bolinha virou fã número 1 da Safira!")

		"tumtum":
			if not GameState.has_flag("groove"):
				await _say("tumtum", "Ai, ai... perdemos o compasso do baixo! Sem groove, o ônibus-bolha nem sai do lugar.")
				await _say("marina", "Deixa comigo! Eu bato o ritmo junto com vocês!")
				var ok: bool = await minigames.play_rhythm()
				if ok:
					GameState.set_flag("groove", true)
					SynthAudio.play_song("feira")
					await _say("tumtum", "ISSO! O groove voltou! Toma esse disco brilhante — abre até a Pirâmide do Ritmo!")
					await _give("disco", 1)
					await _say("grave", "E o ponto do ônibus-bolha pro Jardim dos Gigantes já tá funcionando!")
				else:
					await _say("tumtum", "Quase! Tenta de novo quando quiser, o palco é seu.")
			else:
				await _say("tumtum", "O som tá redondo! Obrigado por devolver o funk pra Feira!")
				_egg("encore_feira", "Bis espacial na Feira Funk!")

		"grave":
			if GameState.has_flag("groove"):
				await _say("grave", "Bum-tá-bum! Agora sim a praça inteira balança!")
			else:
				await _say("grave", "Fala com o Tum-Tum ali no palco, ele perdeu a marcação do baixo.")

		"parafuso":
			if GameState.has_flag("manivela_ok"):
				await _say("parafuso", "Essa manivela dourada gira mais macio que manteiga de estrela!")
			elif GameState.item_count("frutabolha") >= 3:
				await _say("parafuso", "Três frutinhas-bolha fresquinhas! Troca fechada — aqui está a manivela da sua nave!")
				GameState.take_item("frutabolha", 3)
				GameState.set_flag("manivela_ok", true)
				await _give("manivela", 1)
			else:
				var have: int = GameState.item_count("frutabolha")
				await _say("parafuso", I18n.t("Achei uma manivela dourada que caiu do céu! Troco por 3 frutinhas-bolha do Jardim dos Gigantes. Você tem %d.") % have)

		"quitute":
			if not GameState.has_item("paoestrela") and not GameState.has_flag("bebe_ok"):
				await _say("quitute", "Quentinho do forno! Pão de estrela com açúcar de cometa — leva um de presente!")
				await _give("paoestrela", 1)
			else:
				await _say("quitute", "O segredo do pão de estrela é assar ouvindo funk!")
				_egg("padaria_espacial", "Receita secreta da Padaria Espacial!")

		"vodisco":
			await _say("vodisco", "Quer aprender o passinho das estrelas com a vovó, querida?")
			var ok: bool = await minigames.play_dance()
			if ok:
				await _say("vodisco", "Arrasou, netinha espacial! Que gingado!")
				_egg("danca_vo", "Passinho aprovado pela Vó Disco!")

		"tuti":
			await _say("tuti", "Eu coleciono ecos de músicas de outros planetas. A sua gata tem voz de jazz!")
			_egg("tuti_jazz", "Safira recebeu elogio musical de Tuti!")

		"calmo":
			if GameState.has_flag("mola_ok"):
				await _say("calmo", "Inspira estrelas... solta brisa azul... tudo no seu tempo.")
			else:
				await _say("calmo", "Mmm... encontrei uma mola prateada no meio das pétalas. Respira comigo um pouquinho?")
				var ok: bool = await minigames.play_breathe()
				if ok:
					GameState.set_flag("mola_ok", true)
					await _say("calmo", "Que paz boa... toma a mola da sua nave, pequena viajante.")
					await _give("mola", 1)

		"bebe":
			if GameState.has_flag("bebe_ok"):
				await _say("bebe", "Nham-nham! Estrela doce!")
			elif GameState.has_item("paoestrela"):
				GameState.take_item("paoestrela", 1)
				GameState.set_flag("bebe_ok", true)
				await _say("bebe", "PÃO DE ESTRELA! *nhac* Obrigado, Marina! *risada gigante*")
				_egg("bebe_feliz", "Bebê Gigante alimentado com pão de estrela!")
			else:
				await _say("bebe", "Gugu... pãozinho brilhante...")

		"pernalta":
			if GameState.has_flag("deserto_ride"):
				await _say("pernalta", "Sobe no meu ombro! Vamos dar um salto até o Deserto Rosa?")
				if travel_cb.is_valid():
					travel_cb.call("deserto", "jardim")
			elif GameState.item_count("frutabolha") >= 1:
				GameState.take_item("frutabolha", 1)
				GameState.set_flag("deserto_ride", true)
				await _say("pernalta", "Oba, frutinha-bolha! Agora tenho energia pra te levar até o Deserto Rosa!")
				if travel_cb.is_valid():
					travel_cb.call("deserto", "jardim")
			else:
				await _say("pernalta", "Eu dou carona pro Deserto Rosa, mas tô com fome... se tiver 1 frutinha-bolha da árvore ali atrás, eu te levo!")

		"duna":
			if GameState.has_flag("rosto_ok"):
				await _say("duna", "O Rosto de Pedra sorriu! O deserto inteiro ficou mais leve.")
			else:
				await _say("duna", "O Rosto de Pedra guarda um cilindro musical dentro do sonho. Só acorda se as 5 dunas cantarem juntas!")
				var ok: bool = await minigames.play_dunes()
				if ok:
					GameState.set_flag("rosto_ok", true)
					await _say("duna", "Olha! Os olhos de pedra abriram! E caiu um cilindro musical dourado!")
					await _give("cilindro", 1)

		"lux", "volt":
			if not GameState.has_flag("portao_ok"):
				await _say("lux", "A gente queria abrir a pista, mas o portão só reconhece o Disco de Ouro da Feira Funk!")
			elif not GameState.has_flag("festa"):
				await _say("volt", "Portão aberto! Agora ajuda a gente a acender a pista da Pirâmide!")
				var ok: bool = await minigames.play_floor()
				if ok:
					GameState.set_flag("festa", true)
					GameState.set_flag("tele_ok", true)
					SynthAudio.play_song("piramide")
					await _say("lux", "FESTA LIGADA! Toma a Estrela-Guia — era a última peça que caiu aqui!")
					await _give("estrela", 1)
					await _say("volt", "E o teletransporte ali no canto já te leva direto pra Cratera do Pouso!")
			else:
				await _say("lux", "Melhor festa da galáxia! Volta sempre pra dançar com a gente!")
				_egg("festa_galaxia", "DJ Marina na Pirâmide do Ritmo!")

		"mingau":
			await _say("mingau", "Miau! Quer dizer... falar no sonho é divertido, mas não conta pra ninguém quando a gente acordar!")
			_egg("mingau_falante", "Segredo entre Marina e Safira!")


func _touch_prop(id: String) -> void:
	match id:
		"nave":
			GameState.set_flag("nave_vista", true)
			if GameState.has_flag("cap2"):
				await _say("marina", "A nave-caixinha tá brilhando inteirinha! Só falta passear mais um pouco pelo sonho.")
				return
			var parts: Array[String] = ["manivela", "mola", "cilindro", "estrela"]
			var installed_now: bool = false
			for p in parts:
				if GameState.has_item(p) and not GameState.has_flag("inst_" + p):
					GameState.take_item(p, 1)
					GameState.set_flag("inst_" + p, true)
					SynthAudio.play_sfx("item")
					installed_now = true
			var total: int = GameState.ch2_installed_count()
			if installed_now and total < 4:
				await _say("marina", I18n.t("Encaixou certinho! Já temos %d de 4 peças na nave!") % total)
				if is_instance_valid(props):
					props.build_place(place_key, terrain, GameState.flags)
				return
			if total < 4:
				await _say("marina", I18n.t("Faltam peças pra nave voar (%d/4 instaladas): manivela, mola, cilindro e estrela.") % total)
			else:
				await _say("marina", "Todas as quatro peças estão no lugar! Vamos dar corda na nave, Safira!")
				var ok: bool = await minigames.play_crank()
				if ok:
					GameState.set_flag("cap2", true)
					await _play_ch2_ending()

		"garrafa":
			await _say("marina", "Uma garrafinha flutuando na poça cósmica... tem um bilhete: 'Sonhos são ilhas que a gente visita dormindo.'")
			_egg("garrafa_cosmica", "Bilhete na garrafa cósmica!")

		"ponto":
			if GameState.has_flag("groove"):
				await _say("marina", "Ônibus-bolha pronto! Vamos pro Jardim dos Gigantes!")
				if travel_cb.is_valid():
					travel_cb.call("jardim", "feira")
			else:
				await _say("marina", "O ônibus-bolha só parte quando a banda da Feira recuperar o groove!")

		"ponto2":
			await _say("marina", "Voltando de ônibus-bolha pra Feira Funk!")
			if travel_cb.is_valid():
				travel_cb.call("feira", "jardim")

		"arvorebolha":
			var have: int = GameState.item_count("frutabolha")
			if have < 4:
				await _say("marina", "*chacoalha a árvore* Caiu uma frutinha-bolha brilhante!")
				await _give("frutabolha", 1)
			else:
				await _say("marina", "Já tenho frutinhas-bolha de sobra na mochila!")
				_egg("colheita_bolha", "Colheita completa no Jardim dos Gigantes!")

		"portao":
			if GameState.has_flag("portao_ok"):
				await _say("marina", "O portão já está aberto — a pista espera!")
			elif GameState.has_item("disco"):
				GameState.set_flag("portao_ok", true)
				SynthAudio.play_sfx("item")
				await _say("marina", "O Disco de Ouro encaixou no leitor! O portão da Pirâmide abriu!")
				if is_instance_valid(props):
					props.build_place(place_key, terrain, GameState.flags)
			else:
				await _say("marina", "O portão pede um Disco de Ouro. Talvez a banda da Feira Funk tenha um!")

		"tele":
			if not GameState.has_flag("tele_ok"):
				await _say("marina", "O teletransporte ainda está apagado. Deve ligar lá da Pirâmide do Ritmo.")
			else:
				var dest: String = "cratera" if place_key == "piramide" else "piramide"
				await _say("marina", "Ziuuum! Teletransporte ativado!")
				if travel_cb.is_valid():
					travel_cb.call(dest, "tele")

		"pista":
			await _talk_npc("lux")


func _play_ch2_ending() -> void:
	SynthAudio.play_song("voo")
	await _cards([
		{"art": 2, "title": "Decolagem de madeira", "text": "A caixinha de música girou, tocou sua melodia inteira e subiu em espiral por entre as estrelas."},
		{"art": 3, "title": "De volta à janela", "text": "Marina acordou com o sol da manhã no rosto, a Safira ronronando no colo... e um grãozinho de areia rosa sobre a caixinha."},
	])
	var mins: int = maxi(1, int(GameState.play_time / 60.0))
	var choice: int = await hud.show_end_card(
		mins,
		GameState.egg_count(),
		GameState.TOTAL_EGGS,
		"Fim do Capítulo 2",
		"A nave-caixinha voou de volta para casa e um grão de areia rosa ficou brilhando na tampa.",
		"Passear pelo sonho"
	)
	if choice == 1:
		hud.title_requested.emit()
