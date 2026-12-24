class_name Ch3Story
extends Node
## Complete async coroutine story engine for Chapter 3 ("O colar do tempo" — Paris, 22 de outubro de 1906).

var hud: GameHUD
var minigames: MinigameOverlay
var marina: VinylCharacter
var npcs: Dictionary = {}
var props: PlaceProps
var terrain: DioramaTerrain
var camera: DioramaCamera
var cast: PlaceCast
var place_key: String = "sotao"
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
	if GameState.has_flag("intro3"):
		return
	busy = true
	await _cards([
		{"art": 0, "title": "O colar do tempo", "text": "Tarde de chuva na casa da Vovó Maria, mãe do papai. No sótão cheirando a cedro, um baú antigo guarda quarenta anos de histórias."},
		{"art": 1, "title": "Férias e chuva", "text": "Marina subiu as escadas de madeira, com a Safira nos calcanhares, para espiar o que a vovó guardava lá em cima."},
	])
	GameState.set_flag("intro3", true)
	await _say("celeste", "Pode mexer no baú antigo, querida — só toma cuidado com o estojo azul lá no fundo!")
	await _say("marina", "Vamos abrir o baú, Safira!")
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
			"dauphine":
				busy = true
				await _say("marina", "Onde... onde eu vim parar?! Carruagens, cafés, folhas de outono...")
				await _say("gaspard", "Bonjour, mademoiselle! Bem-vinda à Place Dauphine — 22 de outubro de 1906!")
				await _say("marina", "1906?! O colar da vovó me trouxe pra Paris antiga! E falta a pedra azul pra eu voltar!")
				busy = false
			"marte":
				busy = true
				await _say("marina", "A Torre Eiffel! E ela é... amarela?!")
				await _say("felix", "Amarelo-ocre, mademoiselle! A cor mais moderna de 1906!")
				busy = false
			"montmartre":
				busy = true
				await _say("marina", "Olha o céu de Montmartre... a hora azul!")
				busy = false
			"bagatelle":
				busy = true
				await _say("marina", "Um hangar e um avião de seda branca! É o 14-bis!")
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
		"celeste":
			if GameState.has_flag("cap3"):
				await _say("celeste", "A menina de fita verde na foto era eu mesma... obrigada por trazer minha pedra azul de volta, querida.")
			elif GameState.has_flag("bau_aberto"):
				await _say("celeste", "Experimenta o colar perto da janela redonda, Marina!")
			else:
				await _say("celeste", "O baú está bem ali no meio do sótão, querida.")

		"gaspard":
			if not GameState.has_flag("pista1"):
				GameState.set_flag("pista1", true)
				await _say("gaspard", "Extra, extra! O inventor brasileiro perdeu o chapéu panamá perto do rio! Dizem que vai voar em Bagatelle!")
			else:
				await _say("gaspard", "Se procura histórias de voo e relógios, desce até o Cais do Relógio!")

		"margot":
			if not GameState.has_item("croissant") and not GameState.has_flag("cuigno_ok"):
				await _say("margot", "Bonjour, pequenina! Um croissant quentinho do Café Margot para a caminhada!")
				await _give("croissant", 1)
			else:
				await _say("margot", "Paris no outono tem cheiro de manteiga e castanha assada!")
				_egg("cafe_margot", "Croissant fresquinho no Café Margot!")

		"anatole", "aristides":
			await _say("anatole", "Quer jogar uma partida de bochas conosco na areia da praça?")
			var ok: bool = await minigames.play_bochas()
			if ok:
				await _say("aristides", "Magnifique! Uma tacada digna de campeã!")
				_egg("bochas_paris", "Campeã de bochas na Place Dauphine!")

		"odette":
			if not GameState.has_flag("pista2"):
				GameState.set_flag("pista2", true)
				await _say("odette", "Um livro sobre máquinas voadoras! O senhor Santos Dumont sempre passa por aqui antes de ir para Bagatelle.")
			else:
				await _say("odette", "Os livros à beira do Sena guardam todos os segredos de Paris.")
				_egg("livros_sena", "Descoberta nos bouquinistes do Sena!")

		"maurice":
			if not GameState.has_flag("pista3"):
				GameState.set_flag("pista3", true)
				await _say("maurice", "Ah! Fiz um relógio de pulso especial para o senhor Santos Dumont — assim ele vê as horas sem tirar as mãos do manche!")
				await _say("maurice", "Você pode entregar essa encomenda a ele em Bagatelle?")
				await _give("encomenda", 1)
			else:
				await _say("maurice", "Com o relógio no pulso, voar vai ficar muito mais fácil!")

		"loire":
			if not GameState.has_item("sardinha") and not GameState.has_flag("chapeu_ok"):
				await _say("loire", "Pescando no Sena desde cedo! Olha essa sardinha prateada. Leva, que aquela gaivota não tira o olho dela!")
				await _give("sardinha", 1)
			else:
				await _say("loire", "Aquele chapéu preso na estátua do Rei, só quem tem asas alcança. E uma gaivota faz qualquer coisa por uma sardinha!")

		"jeanne":
			if GameState.has_flag("chapeu_ok") or GameState.has_flag("pista3"):
				var dest: String = "marte" if place_key == "cais" else "cais"
				await _say("jeanne", I18n.t("Subam a bordo do vapor Andorinha! Próxima parada: %s!") % I18n.t("Champ de Mars" if dest == "marte" else "Cais do Relógio"))
				if travel_cb.is_valid():
					travel_cb.call(dest, "cais" if dest == "marte" else "marte")
			else:
				await _say("jeanne", "O vapor Andorinha já vai sair pro Champ de Mars! Fala com o relojoeiro Maurice antes de embarcar.")

		"anselmo":
			await _say("anselmo", "Quer subir até a Galeria das Quimeras ouvir os sinos de Notre-Dame? Vamos lá!")
			if travel_cb.is_valid():
				travel_cb.call("torres", "notredame")

		"violeta":
			await _say("violeta", "Violetas de outono! Dizem que uma pega sapeca anda roubando pedras brilhantes pela cidade...")
			_egg("flores_notredame", "Buquê de violetas em Notre-Dame!")

		"filomena":
			if GameState.has_flag("ninho"):
				await _say("filomena", "Lá na ponta da agulha da catedral! Só quem sabe voar chega no ninho da pega!")
			else:
				await _say("filomena", "*estátua imóvel de pedra... talvez o som dos cinco sinos acorde a quimera!*")

		"felix":
			if not GameState.has_item("foto"):
				await _say("felix", "Sorriam! *FLASH!* Olha que curioso: revelei essa foto antiga ontem — uma menina de fita verde com um colar azul igual ao seu!")
				await _give("foto", 1)
				_egg("foto_torre", "Retrato de 1906 aos pés da Torre Eiffel!")
			else:
				await _say("felix", "Guarda bem essa fotografia, mademoiselle!")

		"hipolito":
			if not GameState.has_flag("carrossel_ok"):
				await _say("hipolito", "Bem-vinda ao Carrossel do Champ de Mars! Se acertar as argolas, ganha uma lâmpada brilhante e um bilhete do Metrô para Montmartre!")
				var ok: bool = await minigames.play_rings()
				if ok:
					GameState.set_flag("carrossel_ok", true)
					await _say("hipolito", "Bravo! Toma a lâmpada cintilante e o bilhete do Metrô! A pintora Berta em Montmartre sabe tudo sobre pedras azuis.")
					await _give("lampada", 1)
					await _give("bilhete", 1)
			else:
				await _say("hipolito", "O Metrô fica logo ali ao norte — direto para Montmartre!")

		"berta":
			if not GameState.has_flag("pega_info"):
				await _say("berta", "Estou tentando misturar o azul exato da hora azul... me ajuda com as tintas?")
				var ok: bool = await minigames.play_paints()
				if ok:
					GameState.set_flag("pega_info", true)
					await _say("berta", "Perfeito! E sabe o que vi ontem? Uma pega carregando uma pedra azul brilhante rumo às torres de Notre-Dame!")
					await _say("berta", "E leva também esse verniz especial — o senhor Santos Dumont sempre usa nas asas do avião!")
					await _give("verniz", 1)
			elif not GameState.has_item("verniz") and not GameState.has_flag("envernizado"):
				await _say("berta", "Aqui está o verniz de aviação para o 14-bis!")
				await _give("verniz", 1)
			else:
				await _say("berta", "A hora azul em Montmartre dura só dez minutos — e fica na memória para sempre.")
				_egg("hora_azul", "Pintura da Hora Azul em Montmartre!")

		"claude":
			if not GameState.has_item("corda") and not GameState.has_flag("envernizado"):
				await _say("claude", "Estou compondo uma música sobre o mar e o vento... toma essa corda de piano resistente — serve até para leme de avião!")
				await _give("corda", 1)
				_egg("melodia_claude", "Dueto de piano em Montmartre!")
			else:
				await _say("claude", "Escute o vento nas asas — é a música mais bonita de 1906.")

		"mimi":
			if not GameState.has_item("seda") and not GameState.has_flag("envernizado"):
				await _say("mimi", "Que tranças lindas, mademoiselle! Rode uma vez... Isso! Quem gira assim merece este rolo de seda japonesa, leve como nuvem!")
				await _give("seda", 1)
				_egg("mingau_modelo", "Marina dançou no cabaré O Gato de Fraque!")
			else:
				await _say("mimi", "Com seda japonesa, até o vento aplaude!")

		"santos":
			await _talk_santos()

		"chapin":
			await _say("chapin", "O patrão não dorme pensando no 14-bis! Quando tudo estiver pronto, Paris inteira vai olhar pra cima.")

		"cuigno":
			if GameState.has_flag("cuigno_ok"):
				await _say("cuigno", "Hi-óóó! *mastiga feliz*")
			elif GameState.has_item("croissant"):
				GameState.take_item("croissant", 1)
				GameState.set_flag("cuigno_ok", true)
				await _say("cuigno", "Hi-óóó! *devorou o croissant do Café Margot e abanou as orelhas!*")
				_egg("burrinho_croissant", "Cuigno adorou o croissant parisiense!")
			else:
				await _say("cuigno", "Hi-ó! *olha esperançoso para sua cesta*")

		"mingau":
			await _say("mingau", "Prrr... *guarda o tapete com muita responsabilidade*")


func _talk_santos() -> void:
	if GameState.has_flag("cap3"):
		await _say("santos", "Voamos juntos sobre Paris, Marina! Nunca deixe de olhar para o céu!")
		return
	if not GameState.has_flag("santos1"):
		if GameState.has_item("chapeu") or GameState.has_item("encomenda"):
			if GameState.has_item("chapeu"):
				GameState.take_item("chapeu", 1)
			if GameState.has_item("encomenda"):
				GameState.take_item("encomenda", 1)
			GameState.set_flag("santos1", true)
			await _say("santos", "Meu chapéu panamá e o relógio de pulso do Maurice! Muito obrigado, Marina!")
			await _cards([
				{"art": 4, "title": "A hora impossível", "text": "Marina contou tudo: o baú, o redemoinho, a pedra que faltava. Santos Dumont ouviu até o fim, sem rir. \"Um relógio que leva alguém de volta para casa... Impossível\", disse ele. \"Vamos começar!\""},
			])
			await _say("santos", "Se precisar alcançar um lugar bem alto em Paris, podemos voar no 14-bis — mas ainda preciso de verniz, corda e seda de Montmartre!")
		else:
			await _say("santos", "Olá, jovem! Sou Alberto Santos Dumont. Perdi meu chapéu no Cais do Relógio e espero uma encomenda do relojoeiro Maurice.")
		return
	if not GameState.has_flag("envernizado"):
		var parts: int = GameState.ch3_parts_count()
		if parts < 3:
			await _say("santos", I18n.t("Para o 14-bis decolar até a agulha de Notre-Dame, precisamos de verniz, corda e seda de Montmartre (%d/3).") % parts)
			return
		await _say("santos", "Verniz, corda e seda! Tudo aqui! Me ajuda a envernizar as asas do 14-bis?")
		var ok: bool = await minigames.play_varnish()
		if ok:
			GameState.take_item("verniz", 1)
			GameState.take_item("corda", 1)
			GameState.take_item("seda", 1)
			GameState.set_flag("envernizado", true)
			SynthAudio.play_song("aurora")
			if is_instance_valid(props):
				props.build_place(place_key, terrain, GameState.flags)
			await _say("santos", "Asas brilhando! Agora só falta acertar o relógio de pulso e decolar para buscar sua pedra azul!")
		return
	await _say("santos", "Pronta para voar sobre Paris e trocar a lâmpada com a pega na agulha de Notre-Dame? Acerta o relógio de pulso!")
	var ok_w: bool = await minigames.play_watch()
	if ok_w:
		await _give("relogio", 1)
		SynthAudio.play_song("voo3")
		await _cards([
			{"art": 2, "title": "O voo do 14-bis", "text": "Na alvorada dourada de 23 de outubro de 1906, o 14-bis correu pela grama de Bagatelle... e voou sobre Paris!"},
			{"art": 3, "title": "A pega na agulha", "text": "Marina trocou a lâmpada cintilante pela pedra azul no ninho da pega! O colar brilhou inteiro e o tempo girou de volta."},
		])
		await _give("pedra", 1)
		GameState.set_flag("cap3", true)
		SynthAudio.play_song("sotao")
		await _cards([
			{"art": 5, "title": "De volta ao sótão", "text": "A chuva ainda batia na janela redonda. A Vovó Maria viu a foto da menina de fita verde, sorriu e abraçou a neta bem forte: \"Era eu, querida.\""},
		])
		var mins: int = maxi(1, int(GameState.play_time / 60.0))
		var choice: int = await hud.show_end_card(
			mins,
			GameState.egg_count(),
			GameState.TOTAL_EGGS,
			"Fim do Capítulo 3",
			"Marina devolveu a pedra azul à Vovó Maria e voou nos céus de Paris de 1906 no 14-bis!",
			"Passear por Paris"
		)
		if choice == 1:
			hud.title_requested.emit()
		else:
			SynthAudio.play_song(GameState.get_music_for_place(place_key))


func _touch_prop(id: String) -> void:
	match id:
		"bau":
			if GameState.has_flag("bau_aberto"):
				await _say("marina", "Vou colocar o colar de novo para voltar a Paris de 1906!")
				if travel_cb.is_valid():
					travel_cb.call("dauphine", "start")
			else:
				var ok: bool = await minigames.play_trunk()
				if ok:
					GameState.set_flag("bau_aberto", true)
					await _say("marina", "Um colar dourado com espaço para uma pedra azul! Quando eu encosto nele... tudo gira!")
					await _give("colar", 1)
					await _cards([
						{"art": 3, "title": "Redemoinho de folhas", "text": "O sótão se encheu de folhas douradas de outono e sinos distantes... A Safira, que é esperta, ficou no tapete, guardando o lugar da Marina."},
					])
					if travel_cb.is_valid():
						travel_cb.call("dauphine", "start")

		"estatua":
			if GameState.has_flag("chapeu_ok"):
				await _say("marina", "O Rei de bronze voltou a ficar sem chapéu panamá!")
			elif GameState.has_item("sardinha"):
				GameState.take_item("sardinha", 1)
				GameState.set_flag("chapeu_ok", true)
				if cast != null:
					SynthAudio.play_sfx("wind")
					await cast.gull_dive(Vector3(3.2, 2.35, 8.9))
					SynthAudio.play_sfx("pop")
				await _say("marina", "Lá vem a gaivota... Mergulhou na sardinha e derrubou o chapéu do Santos Dumont!")
				await _give("chapeu", 1)
			else:
				await _say("marina", "Tem um chapéu panamá preso na espada da estátua! Uma gaivota alcançaria... se tivesse um bom motivo.")

		"sinos":
			if GameState.has_flag("ninho"):
				await _say("marina", "Os cinco sinos ecoam sobre o Sena inteiro!")
			else:
				var ok: bool = await minigames.play_bell_chimes()
				if ok:
					GameState.set_flag("ninho", true)
					await _say("filomena", "*bocejo de pedra* Ah! Que badalada bonita! Se procura a pega da pedra azul, o ninho dela fica bem na ponta da agulha — só voando pra chegar lá!")
					_egg("sinos_notredame", "Quimera Filomena acordada pelos sinos!")

		"metro":
			if place_key == "marte":
				if GameState.has_item("bilhete") or GameState.has_flag("carrossel_ok"):
					await _say("marina", "Metrô de Paris! Próxima estação: Montmartre!")
					if travel_cb.is_valid():
						travel_cb.call("montmartre", "marte")
				else:
					await _say("marina", "Preciso de um bilhete de metrô. O senhor Hipólito do Carrossel tem um!")
			else:
				await _say("marina", "Pegando o Metrô de volta para o Champ de Mars!")
				if travel_cb.is_valid():
					travel_cb.call("marte", "montmartre")

		"barco":
			await _talk_npc("jeanne")

		"aero":
			await _talk_santos()

		"catedral":
			await _talk_npc("anselmo")
