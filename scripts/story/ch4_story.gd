class_name Ch4Story
extends Node
## Chapter 4, "O mar da Bahia". Marina goes to Salvador with Uncle Otto and Aunt Dani for a swimming championship.
## Day one: six flavours of popsicle, each one kept by a friend of Seu Nonô, from the lighthouse to the Pelourinho.
## Day two: the race in the sea, and at night the drums of the Olodum. Day three: the map gets wet, a verse shows the way
## to the airport, and three knots come undone. Everything they say is invented; the city, its fruit and its drums are not.
##
## flags: nono1, s_<flavour>, mico1, mico_ok, dia_prova (the morning of the race), maio (she wears it), prova_ok, medalha,
##        festa (the night of the drums), tambores_ok, manha (the last morning), verso, enc (which crossroads), cap4

const FLAVOURS: Array[String] = ["coco", "manga", "caja", "umbu", "mangaba", "cacau"]
## what each one tastes like, said with the mouth full
const TASTE: Dictionary = {
	"coco": "Hmmm... Tem gosto de praia com sombra!",
	"manga": "Escorreu até o cotovelo! É assim que se sabe que é bom.",
	"caja": "Ui! Azedinho... depois doce... depois azedinho! Ele não decide!",
	"umbu": "Tem gosto de chuva num lugar onde quase não chove.",
	"mangaba": "É tão cremoso... Parece um segredo de fruta.",
	"cacau": "Então era isto que o chocolate era quando criança!",
}
## the crossroads of the dunes: which road is the right one, and what stands beside each of the three
const CROSSINGS: Dictionary = {
	1: {"way": "exit_leste", "marks": {"exit_leste": "torto", "exit_norte": "reto", "exit_sul": "reto"}},
	2: {"way": "exit_norte", "marks": {"exit_norte": "fitas3", "exit_leste": "fitas1", "exit_sul": "fitas1"}},
	3: {"way": "exit_sul", "marks": {"exit_sul": "canta", "exit_norte": "quieto", "exit_leste": "quieto"}},
}
const BESIDE: Dictionary = {"exit_leste": Vector3(18.3, 0.0, 9.1), "exit_norte": Vector3(14.0, 0.0, 4.9), "exit_sul": Vector3(14.1, 0.0, 16.6)}

var hud: GameHUD
var minigames: MinigameOverlay
var marina: VinylCharacter
var npcs: Dictionary = {}
var props: PlaceProps
var terrain: DioramaTerrain
var camera: DioramaCamera
var cast: PlaceCast
var place_key: String = "barra"
var travel_cb: Callable = Callable()
var race: SwimRace
var busy: bool = false


func setup_scene_refs(p_key: String, p_npcs: Dictionary) -> void:
	place_key = p_key
	npcs = p_npcs


# ---------- small tools ----------
func _f(k: String) -> bool:
	return GameState.has_flag(k)


func _set_flag(k: String, v: Variant = true) -> void:
	GameState.set_flag(k, v)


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


func _body(who: String) -> VinylCharacter:
	return marina if who == "marina" else npcs.get(who, null) as VinylCharacter


## one line; whoever says it may take a pose while the words last, and then goes back to what they were doing
func _say(who: String, text: String, pose: String = "") -> void:
	var n: VinylCharacter = _body(who)
	var before: String = n.mode if is_instance_valid(n) else "idle"
	if is_instance_valid(n) and pose != "":
		n.mode = pose
	await hud.say(who, text)
	if is_instance_valid(n) and pose != "" and n.mode == pose:
		n.mode = before if who != "marina" else "idle"


## a conversation: who, what, who, what...
func _talk(lines: Array) -> void:
	for i in range(0, lines.size() - 1, 2):
		await _say(str(lines[i]), str(lines[i + 1]))


## a question with two answers: true for the first
func _ask(who: String, text: String, yes: String, no: String) -> bool:
	var o: Array[String] = [yes, no]
	return await hud.ask(who, text, o) == 0


func _cards(list: Array[Dictionary]) -> void:
	await hud.show_story_cards(list)


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout


func _travel(place: String, entry: String) -> void:
	if travel_cb.is_valid():
		travel_cb.call(place, entry)


## a flavour for the card: she lifts it, tastes it, and gets the stamp
func _stamp(k: String) -> void:
	await _give("pic_" + k)
	await _say("marina", TASTE[k])
	GameState.take_item("pic_" + k)
	_set_flag("s_" + k)
	SynthAudio.play_sfx("ok")
	var n: int = GameState.ch4_stamps()
	hud.show_toast(I18n.t("Carimbo %d de 6 na cartela!") % n)
	if n == 6:
		await _say("marina", "Seis carimbos! A cartela está cheinha. A Tia Dani precisa ver isto!")


# ---------- the beginning ----------
func play_opening() -> void:
	if _f("intro4"):
		return
	busy = true
	await _cards([
		{"art": 0, "title": "Um convite com cheiro de mar", "text": "Chegou uma carta de papel azul: \"Marina está convidada para o Campeonato de Natação da Bahia. Trazer touca, óculos e coração.\" O Mingau já estava dentro da mala."},
		{"art": 1, "title": "Salvador!", "text": "Um avião, duas pontes e nenhum enjoo depois, lá estavam eles: Marina, o Mingau, o Tio Otto e a Tia Dani, aos pés do farol listrado."},
	])
	_set_flag("intro4")
	await _talk([
		"dani", "Programação! Hoje: passeio. Amanhã: prova. Eu trouxe um mapa, um roteiro e um roteiro reserva.",
		"otto", "E eu trouxe a câmera! Todo mundo junto... Olha o xis!",
		"marina", "Tio, a tampa está na lente.",
		"otto", "De novo não! Eu estava mesmo achando a Bahia meio escura...",
		"dani", "Para nadar no mar é preciso energia, Marina. Vá passear e prove todos os picolés que encontrar. Ordem médica. Minha.",
		"marina", "É a melhor ordem médica do mundo!",
	])
	busy = false
	if cast != null and is_instance_valid(marina):
		SynthAudio.play_sfx("bell")
		hud.show_toast("Blim, blim! Tem um carrinho de picolé perto do farol.")


func on_arrive(key: String) -> void:
	place_key = key
	var first: bool = not _f("viu_" + key)
	GameState.mark_place_seen(key)
	_set_marks()
	if key == "raia":
		busy = true
		await _swim()
		busy = false
		return
	var sub: String = Ch1Places.SUBTITLES.get(key, "")
	if not sub.is_empty() and not _f("festa"):
		hud.show_toast(I18n.t(str(Ch1Places.get_place(key).get("name", key))) + " — " + I18n.t(sub))
	busy = true
	if key == "porto" and _f("dia_prova") and not _f("prova_ok") and not _f("viu_prova"):
		_set_flag("viu_prova")
		await _talk([
			"otto", "MARINAAA! Aqui! Olha a câmera!",
			"dani", "Sem a tampa desta vez. Eu conferi três vezes.",
			"nara", "Atletas, para a água! Quatro raias e um mar inteiro de respeito.",
		])
	elif key == "porto" and _f("podio"):
		_set_flag("podio", false)
		await _after_race()
	elif key == "pelourinho" and _f("festa") and not _f("viu_festa"):
		_set_flag("viu_festa")
		await _talk([
			"marina", "A ladeira está cheia de luzinhas! E está todo mundo aqui!",
			"tiao", "Chegou quem faltava! Tem um tambor do seu tamanho esperando, menina. Vem cá!",
		])
	elif key == "pelourinho" and _f("manha") and not _f("verso"):
		await _wet_map()
	elif key == "dunas" and not _f("cap4"):
		await _at_crossing(first)
	elif key == "aeroporto" and not _f("cap4") and first:
		await _talk([
			"marina", "O bambu fez um túnel pra gente passar! Igualzinho ao verso!",
			"dani", "Chegamos! Eu sempre soube o caminho.",
			"otto", "Ela não sabia.",
			"marina", "Olha! Veio todo mundo se despedir!",
			"dani", "As passagens, Marina. Entregue à comandante quando vocês estiverem prontos.",
		])
		await _give("passagem")
	elif first:
		match key:
			"mercado":
				await _talk([
					"marina", "Que cheiro bom! Fruta, corda molhada e mar!",
					"mingau", "Miau.",
					"marina", "Ele disse que faltou peixe na lista.",
				])
			"pelourinho":
				await _talk([
					"marina", "As casas se vestiram para uma festa... todo dia!",
					"marina", "E tem um som... tum, tum-tum. Parece que a rua tem um coração.",
				])
			"porto":
				await _say("marina", "Que mar mansinho... Parece que está guardando lugar pra mim.")
	_set_flag("viu_" + key)
	busy = false


# ---------- who is who ----------
func interact(kind: String, id: String, _obj: Variant = null) -> void:
	if busy:
		return
	busy = true
	match kind:
		"npc":
			await _talk_npc(id)
		"prop":
			await _touch(id)
	busy = false


func _talk_npc(id: String) -> void:
	var n: int = GameState.inc_talk(id)
	match id:
		"dani":
			await _talk_dani(n)
		"otto":
			await _talk_otto(n)
		"nono":
			await _talk_nono(n)
		"mico":
			await _talk_mico()
		"zefa":
			await _talk_zefa(n)
		"bento":
			await _talk_bento(n)
		"juca":
			await _talk_juca()
		"valdir":
			if place_key == "pelourinho":
				await _say("valdir", "Hoje o elevador subiu sozinho. Também queria ouvir o tambor.")
			elif n % 2 == 1:
				await _say("valdir", "Elevador Lacerda! Setenta e dois metros em meio minuto. Dá tempo de um suspiro e meio.")
			else:
				await _say("valdir", "Eu passo o dia subindo e descendo e nunca saí do lugar. É uma profissão muito viajada.")
		"jacira":
			await _talk_jacira(n)
		"andorinha":
			await _talk_andorinha(n)
		"grilo":
			await _say("grilo", "Me chamam de Grilo porque eu pulo. E a Pitanga, porque é pequena e ninguém consegue esquecer." if n % 2 == 1 else "Quer aprender a dar um aú? É só abraçar o mundo com os pés!")
		"pitanga":
			await _say("pitanga", "Quer um segredo? A ginga é um passo que nunca fica pronto." if n % 2 == 1 else "Na roda, quem cai rindo já levantou.")
		"tiao":
			await _talk_tiao(n)
		"nina", "dudu", "caco":
			await _talk_band(id, n)
		"nara":
			await _talk_nara()
		"iara":
			await _talk_iara(n)
		"kaue":
			await _talk_kaue(n)
		"rosa4":
			await _talk_rosa()
		"caramelo":
			SynthAudio.play_sfx("bark")
			if n >= 3:
				await _say("marina", "Ele deitou no meu pé! Acho que agora eu moro aqui.")
				_egg("caramelo", "O cachorro caramelo escolheu você!")
			else:
				await _say("caramelo", "*abana o rabo com o corpo inteiro*")
		"pingo":
			await _say("pingo", "Piu! *bate as nadadeiras*")
		"mingau":
			await _talk_mingau(n)


func _talk_dani(n: int) -> void:
	if _f("cap4"):
		await _say("dani", "Voltar é fácil: eu nunca me perco. É o caminho que às vezes se perde de mim.")
	elif place_key == "aeroporto":
		await _say("dani", "Malas, tio, gato, medalha... Conferido. Falta só coragem de ir embora.")
	elif place_key == "dunas":
		await _say("dani", "Eu nunca me perco. O caminho é que se perde de mim." if n % 2 == 0 else "O roteiro reserva também molhou. Mas o verso, Marina, o verso ninguém molha.")
	elif _f("manha"):
		await _say("dani", "Todo mundo na Kombi! Marina, você canta e a gente segue.")
	elif _f("tambores_ok"):
		await _talk([
			"dani", "*bocejo* Amanhã tem avião, Marina. Mas que noite!",
			"marina", "Só mais uma música, tia?",
			"dani", "Uma. E meia. E depois, cama!",
		])
		await _next_morning()
	elif _f("festa"):
		await _say("dani", "Eu coloquei \"dançar\" no roteiro. Entre as oito e as oito e meia. Já são onze.")
	elif _f("prova_ok"):
		await _say("dani", "Uma medalha dividida! Vou precisar de uma moldura com dois lados.")
	elif _f("dia_prova"):
		await _say("dani", "Respire de três em três, olhe para a frente e lembre: o mar gosta de você.")
	elif GameState.ch4_stamps() >= 6:
		await _talk([
			"marina", "Tia Dani, olha! Seis carimbos!",
			"dani", "Um, dois, três, quatro, cinco... seis! Isso é energia para atravessar o oceano!",
			"dani", "Então agora, cama. Amanhã bem cedo, na praia do Porto da Barra.",
		])
		if not GameState.has_item("oculos"):
			await _say("dani", "Ah, o seu tio guardou isto para você:")
			await _give("oculos")
		await _eve()
	elif n % 3 == 1:
		await _say("dani", "Mais alguém perdido? Não? Que pena, eu tinha um mapa ótimo.")
	elif n % 3 == 2:
		await _say("dani", "A prova é amanhã, na praia do Porto da Barra. Hoje a sua tarefa é ficar feliz e bem alimentada.")
	else:
		await _say("dani", "Está vendo este mapa? Eu nunca me perco. Quem se perde é ele, dentro da bolsa.")


func _talk_otto(n: int) -> void:
	if GameState.has_item("lente"):
		GameState.take_item("lente")
		await _talk([
			"marina", "Tio, achei a tampa da câmera! Estava com um miquinho.",
			"otto", "A minha tampa! Agora posso esquecer de tirar de novo. Obrigado, Marina!",
			"otto", "Eu ia guardar para amanhã, mas não aguento: abra!",
		])
		await _give("oculos")
		await _say("marina", "Óculos de natação! Dá pra ver o tio inteiro amarelinho!", "dance")
	elif GameState.has_item("acaraje"):
		GameState.take_item("acaraje")
		await _talk([
			"marina", "Trouxe um acarajé, tio. É frio, quer dizer, sem pimenta.",
			"otto", "Sem pimenta? Um viajante de verdade põe... assim... um pouquinho... pronto.",
		])
		var o: VinylCharacter = _body("otto")
		if is_instance_valid(o):
			o.mode = "scared"
		SynthAudio.play_sfx("steam")
		await _wait(0.9)
		await _say("otto", "...! ...!! Água. Coco. Mar. QUALQUER UM!", "scared")
		await _say("dani", "Anotado no roteiro: comprar leite.")
	elif _f("cap4"):
		await _say("otto", "Revelei as fotos! Nesta aparece o meu dedo. Nesta também. E nesta, o meu dedo e o farol!")
	elif place_key == "aeroporto":
		await _say("otto", "Foto da despedida! Todo mundo chorando bonito... Xis!")
	elif place_key == "dunas":
		await _say("otto", "Olha, um coqueiro igualzinho ao outro! ...É o mesmo coqueiro." if n % 2 == 0 else "Perdidos, nós? Estamos passeando sem pressa de chegar.")
	elif _f("manha"):
		await _say("otto", "A Kombi está pronta! Ela só anda para a frente, então escolha bem.")
	elif _f("festa"):
		await _say("otto", "Eu estou dançando ou estou caindo? Não me conte.")
	elif _f("dia_prova"):
		await _say("otto", "Vou fotografar cada braçada! Se eu gritar, é a emoção. Se eu gritar muito, é um siri.")
	elif not _f("mico_ok") and n > 1:
		_set_flag("tampa")
		await _talk([
			"otto", "Marina, a tampa da minha câmera sumiu! Deixei aqui um segundinho e...",
			"otto", "Eu só vi um rabo listrado correndo para a mangueira!",
		])
	else:
		await _say("otto", "Vou tirar uma foto do farol. E outra do farol. E mais uma, por segurança.")


func _talk_nono(_n: int) -> void:
	if place_key == "aeroporto":
		await _say("nono", "Cartela cheia dá direito a picolé para a vida toda. É só voltar, freguesinha!")
		return
	if _f("cap4"):
		await _say("nono", "Hoje tem sabor saudade: é de coco, com um pinguinho de mar.")
		return
	if _f("festa"):
		await _say("nono", "De noite eu vendo o sabor lua cheia. É de coco também, mas não conta pra ninguém.")
		return
	if not _f("nono1"):
		_set_flag("nono1")
		await _talk([
			"nono", "Olha o picolé! É de fruta, é de fruta boa! Bom dia, freguesinha. Vai nadar amanhã?",
			"marina", "Vou! A minha tia disse que eu preciso de energia.",
			"nono", "Então é caso de cartela! Seis sabores da Bahia, seis carimbos. Quem completa, nada feito golfinho.",
			"marina", "E quem não completa?",
			"nono", "Nada feito gente. Que também é bonito.",
		])
		await _give("cartela")
		await _talk([
			"nono", "Meus picolés moram com meus amigos: cada sabor com quem entende dele. O primeiro é meu, o de coco!",
			"nono", "Só preciso de um coco bem cheio, e a minha orelha já não ajuda. Escuta aqueles cocos ali para mim?",
		])
		return
	if not _f("s_coco"):
		await _say("nono", "Os cocos estão ali do lado do quiosque. O cheio canta grosso, o vazio canta fino.")
		return
	if _f("mico_ok") and not _f("s_manga"):
		await _talk([
			"nono", "Manga do pé da Barra! Essa nem precisa de açúcar, precisa é de babador.",
			"nono", "Dez minutinhos no gelo, um palito... e pronto!",
		])
		await _stamp("manga")
		return
	if _f("prova_ok"):
		await _say("nono", "Toquei tanto o sininho que ele ficou rouco! Primeiro lugar, freguesinha! Hoje o picolé é por conta do mar.")
		return
	var n: int = GameState.ch4_stamps()
	if n >= 6:
		await _say("nono", "Cartela cheia! Agora é com você e o mar, freguesinha. Eu vou estar na areia, tocando o sininho.")
	else:
		var where: Array[String] = []
		for q: Array in [["s_caja", "o de cajá está com a Dona Zefa, na banca do Mercado"], ["s_umbu", "o de umbu, com o Mestre Bento, no saveiro"], ["s_mangaba", "o de mangaba, com a Dona Jacira, no Pelourinho"], ["s_cacau", "o de cacau, com a Mestra Andorinha, na roda de capoeira"], ["s_manga", "e o de manga depende daquele macaquinho ali"]]:
			if not _f(q[0]) and where.size() < 2:
				where.append(I18n.t(q[1]))
		await _say("nono", I18n.t("Faltam %d carimbos: %s!") % [6 - n, ("; ").join(where)])


func _talk_mico() -> void:
	SynthAudio.play_sfx("pop")
	if _f("mico_ok"):
		await _say("mico", "Qui-qui! *mastiga com as duas mãos*")
		return
	if not GameState.has_item("banana"):
		_set_flag("mico1")
		await _talk([
			"mico", "Quiii? *gira na ponta do dedo a tampa da câmera do Tio Otto*",
			"marina", "Ei! Isso aí é do meu tio!",
			"mingau", "Miau.",
			"marina", "O Mingau disse que ele só negocia em banana.",
		])
		return
	GameState.take_item("banana")
	await _say("mico", "QUIII! *guarda uma, duas, três bananas... e a quarta na boca*")
	_set_flag("mico_ok")
	if is_instance_valid(props):
		props.shake("mangueira", 0.07, 0.9)
	SynthAudio.play_sfx("chop")
	await _wait(0.7)
	await _say("marina", "Choveu manga! E olha: a tampa da câmera!", "dance")
	await _give("lente")
	await _say("marina", "O Seu Nonô vai saber o que fazer com tanta manga.")
	npcs_sign("mico", false)


func npcs_sign(id: String, on: bool) -> void:
	var v: VinylCharacter = npcs.get(id, null) as VinylCharacter
	if is_instance_valid(v):
		v.set_indicator_visible(on)


func _talk_zefa(n: int) -> void:
	if _f("festa"):
		await _say("zefa", "Dança, minha flor! Quem carrega melancia o dia todo não cansa com samba!")
		return
	if _f("s_caja"):
		await _say("zefa", "Fruta boa a gente escolhe com o nariz. Gente boa também." if n % 2 == 0 else "Volte sempre, minha flor! A banca é sua. Menos o abacaxi do canto, que é meu almoço.")
		return
	if not _f("zefa1"):
		_set_flag("zefa1")
		await _talk([
			"zefa", "Chegue mais, minha flor! Aqui a gente chama fruta pelo nome.",
			"marina", "A senhora é amiga do Seu Nonô?",
			"zefa", "De criança! O picolé de cajá mora no meu isopor. Mas hoje a freguesia pede tudo de uma vez só, e a minha cabeça virou vitamina!",
		])
	await _say("zefa", "Me ajuda a separar os pedidos, na ordem certinha?")
	if not await minigames.play_frutas():
		await _say("zefa", "Tem problema não. A freguesia espera, a fruta amadurece.")
		return
	await _say("zefa", "Que memória, menina! Nem de caderno eu preciso mais. Toma, que este é seu:", "dance")
	await _stamp("caja")
	await _say("zefa", "E leva esta penca, que criança e macaco nunca recusam. E este dendê é da Jacira, lá do Pelourinho. Ela está me esperando faz três dias!")
	await _give("banana")
	await _give("dende")


func _talk_bento(n: int) -> void:
	if _f("festa"):
		await _say("bento", "O mar tem maré, o tambor também. É só saber a hora de entrar.")
		return
	if _f("s_umbu"):
		await _say("bento", "Este saveiro tem mais anos do que eu. E reclama menos." if n % 2 == 0 else "O mar da baía é santo e é manso. Mas respeite mesmo assim, que ele gosta de educação.")
		return
	if not _f("bento1"):
		_set_flag("bento1")
		await _talk([
			"bento", "Boa maré, menina. Este saveiro já trouxe de um tudo para esta feira: farinha, barro, melancia... E umbu, que vem lá do sertão.",
			"marina", "Então é o senhor que tem o picolé de umbu!",
			"bento", "Tenho, no porão, do lado do gelo. Mas a garganta está tão seca que eu nem consigo descer a escada...",
		])
	if not GameState.has_item("agua"):
		await _say("bento", "Ah, se aparecesse uma água de coco, dessas do Farol da Barra...")
		return
	GameState.take_item("agua")
	await _talk([
		"marina", "Serve esta? Está geladinha!",
		"bento", "*glub, glub, glub* Aaaah! Agora sim: voltei a ser metade água, como todo marinheiro.",
	])
	await _stamp("umbu")


func _talk_juca() -> void:
	if place_key == "aeroporto":
		await _say("juca", "A fitinha ainda está aí? Então o pedido está a caminho!")
		return
	if _f("fita"):
		await _say("juca", "Não pode contar o pedido, hein! Nem pro gato.")
		return
	_set_flag("fita")
	await _talk([
		"juca", "Fitinha do Bonfim, moça! Três nós, três pedidos. Quando ela cair sozinha, acontece.",
		"marina", "E se eu cortar?",
		"juca", "Aí quem cai é o pedido.",
	])
	await _give("fita")
	await _say("narr", "Marina deu três nós. Um para a prova. Um para os tios nunca se perderem de verdade. E um que ela não contou nem para o Mingau.")


func _talk_jacira(n: int) -> void:
	if place_key == "aeroporto":
		await _say("jacira", "Trouxe acarajé para a comandante. Frio, que ela ainda precisa enxergar o caminho.")
		return
	if _f("festa"):
		await _say("jacira", "Come, dança, come de novo! É assim que a noite rende.")
		return
	if _f("s_mangaba"):
		await _say("jacira", "Acarajé é segredo: feijão, cebola, dendê e alguém para dividir." if n % 2 == 0 else "Volte com fome, viu? Volte com saudade, que é parecido.")
		return
	if not _f("jacira1"):
		_set_flag("jacira1")
		await _talk([
			"jacira", "Chegou quem faltava! Está com fome?",
			"marina", "Estou com cartela!",
			"jacira", "Ah, a menina do Nonô! O picolé de mangaba está no meu gelo. Mas o meu tabuleiro parou: acabou o dendê, e acarajé sem dendê é só um bolinho triste.",
		])
	if not GameState.has_item("dende"):
		await _say("jacira", "A Zefa, lá do Mercado, ficou de me mandar um dendê novinho.")
		return
	GameState.take_item("dende")
	SynthAudio.play_sfx("steam")
	await _talk([
		"marina", "Dona Jacira! A Dona Zefa mandou isto!",
		"jacira", "Dendê! *o azeite cai na panela, e a ladeira inteira levanta o nariz*",
		"jacira", "Toma o seu picolé. E um acarajé, que ninguém sai daqui só com sobremesa. Quente ou frio?",
		"marina", "Quente!",
		"jacira", "Quente, aqui, quer dizer com pimenta.",
		"marina", "...Frio. Bem frio, por favor.",
	])
	await _stamp("mangaba")
	await _give("acaraje")


func _talk_andorinha(n: int) -> void:
	if _f("festa"):
		await _say("andorinha", "O tambor e o berimbau são primos. Um chama o corpo, o outro ensina o corpo a responder.")
		return
	if _f("s_cacau") and n % 2 == 0:
		await _say("andorinha", "A roda não acaba: ela só muda de lugar. Leve um pedacinho com você.")
		return
	if not _f("andorinha1"):
		_set_flag("andorinha1")
		await _talk([
			"andorinha", "Na roda ninguém briga: a gente conversa com o corpo. O Grilo pergunta, a Pitanga responde.",
			"marina", "Que conversa bonita! Eu vim por causa do picolé de cacau...",
			"andorinha", "O cacau é de quem entra na conversa. Olhe o Grilo e responda igualzinho.",
		])
	else:
		await _say("andorinha", "Vamos jogar? Olhe o Grilo e responda igualzinho.")
	if not await minigames.play_capoeira():
		await _say("andorinha", "Cair também é um passo. Quando quiser, a roda está aberta.")
		return
	await _say("andorinha", "Jogo bonito! Caiu e levantou rindo: é isso.", "wave")
	if not _f("s_cacau"):
		await _stamp("cacau")


func _talk_tiao(n: int) -> void:
	if place_key == "aeroporto":
		await _say("tiao", "Leve as baquetas com carinho. E quando a saudade bater, menina, bata de volta!")
		return
	if _f("festa"):
		if _f("tambores_ok") and n % 2 == 0:
			await _say("tiao", "Está ouvindo? Já não dá para saber onde acaba o tambor e onde começa a rua.")
			return
		if not _f("tambores_ok"):
			await _talk([
				"tiao", "Primeiro você escuta. O surdo é o chão. O repique é a faísca. O timbal conversa, e a caixa faz cócegas.",
				"marina", "E se eu errar?",
				"tiao", "Aí vira ritmo novo. Vamos!",
			])
		if not await minigames.play_tambores():
			await _say("tiao", "O tambor espera. Ele é bom nisso: vive de pausa.")
			return
		if _f("tambores_ok"):
			await _say("tiao", "Cada vez melhor! Vou ter que comprar mais tambor.")
			return
		_set_flag("tambores_ok")
		SynthAudio.play_song("olodum")
		await _cards([
			{"art": 4, "title": "A noite inteira num tambor", "text": "Primeiro o surdo, que é o chão. Depois o repique, que é a faísca. E quando a Marina entrou, a ladeira inteira virou um coração só: tum, tum-tum."},
		])
		_everybody("dance")
		await _say("tiao", "Agora você é do Olodum também! Estas baquetas já conhecem a sua mão. São suas.", "drum")
		await _give("baquetas")
		await _say("marina", "Eu ainda estou tremendo de feliz! Parece que o tambor continua aqui dentro!", "dance")
		return
	if _f("tambores_ok"):
		if await _ask("tiao", "Voltou! Eu sabia: quem aprende o caminho pelo ouvido não se perde. Vamos tocar?" if _f("cap4") else "Bom dia, menina do tambor! Vamos tocar mais uma antes do avião?", "Vamos!", "Agora não"):
			await _say("tiao", "Cada vez melhor! Vou ter que comprar mais tambor." if await minigames.play_tambores() else "O tambor espera. Ele é bom nisso: vive de pausa.")
		return
	if not _f("tiao1"):
		_set_flag("tiao1")
		await _talk([
			"marina", "Que som é esse? A rua inteira está batendo no mesmo coração!",
			"tiao", "Este é o Olodum, menina! Samba-reggae. Nasceu nesta ladeira, e hoje o mundo inteiro balança.",
			"marina", "Eu posso tocar?",
			"tiao", "Tambor se toca de corpo descansado e alma cheia. Nade primeiro. Depois volte, com medalha ou sem: tambor não pergunta em que lugar você chegou.",
		])
	else:
		await _say("tiao", "Nade primeiro, menina. O tambor não foge: ele é pesado.")


func _talk_band(id: String, n: int) -> void:
	if _f("festa"):
		match id:
			"nina":
				await _say("nina", "Se você errar, erre com força! Aí todo mundo acha que é de propósito.")
			"dudu":
				await _say("dudu", "Eu toco desde os três anos. Antes disso eu só batia nas panelas da minha avó.")
			_:
				await _say("caco", "Eu carrego o surdo e o surdo me carrega. A gente reveza.")
		return
	match id:
		"nina":
			await _say("nina", "Tacatá-tacatá-tum! Isso é o meu nome, em tambor." if n % 2 == 1 else "O segredo do repique é rir com a mão direita.")
		"dudu":
			await _say("dudu", "Verde da mata, amarelo do ouro, vermelho do coração e preto da nossa gente. O tambor já nasce contando história.")
		_:
			await _say("caco", "O surdo só tem uma palavra. Mas que palavra!")


func _talk_nara() -> void:
	if _f("cap4") or _f("prova_ok"):
		var best: int = int(GameState.flags.get("melhor", 0))
		var line: String = I18n.t("Seu melhor tempo é de %d segundos. Quer nadar de novo?") % best if best > 0 else I18n.t("O mar está uma delícia. Quer nadar de novo?")
		if await _ask("nara", line, "Quero!", "Agora não"):
			_set_flag("maio")
			_travel("raia", "start")
		return
	if not _f("dia_prova"):
		await _talk([
			"nara", "Oi! Eu sou a Nara, a juíza. O campeonato é amanhã. Hoje a gente só arruma o mar.",
			"marina", "O mar dá trabalho?",
			"nara", "Dá. Ele nunca fica onde a gente põe.",
		])
		return
	if not _f("nara1"):
		_set_flag("nara1")
		await _talk([
			"nara", "Marina, certo? Raia dois. Nade no compasso do coração: quando o anel se fechar em volta de você, é a hora da braçada.",
			"nara", "Suba e desça na raia para pegar as estrelas do mar, que dão fôlego. E desvie dos troncos e das águas-vivas!",
		])
	if await _ask("nara", "Pronta para nadar?", "Pronta!", "Só mais um minutinho"):
		await _say("marina", "Mingau, segura a minha toalha!")
		_travel("raia", "start")
	else:
		await _say("nara", "O mar não tem pressa. Eu tenho um pouquinho.")


func _talk_iara(n: int) -> void:
	if place_key == "aeroporto":
		await _talk([
			"iara", "Ano que vem, mesmo mar?",
			"marina", "Mesmo mar! Empate de novo?",
			"iara", "Nem pensar.",
		])
	elif _f("festa"):
		await _say("iara", "Na água eu ganho de você. Aqui, dança comigo!")
	elif _f("prova_ok"):
		await _say("iara", "A medalha fica com você nos dias pares e comigo nos ímpares. Combinado?")
	elif _f("dia_prova"):
		await _say("iara", "Boa prova, Marina. De verdade. Mas eu vou nadar com toda a força.")
	elif n % 2 == 1:
		await _talk([
			"iara", "Você é a menina de fora? Eu sou a Iara. Nado aqui desde antes de andar.",
			"marina", "Eu nado desde antes de saber.",
			"iara", "...Gostei de você. Amanhã eu ganho mesmo assim.",
		])
	else:
		await _say("iara", "Está vendo aquelas boias? Eu conheço todas pelo nome.")


func _talk_kaue(n: int) -> void:
	if _f("festa"):
		await _say("kaue", "Aqui não tem peixe. Que lugar maravilhoso!")
	elif _f("prova_ok"):
		await _say("kaue", "Terceiro lugar! E nenhum peixe encostou em mim. Melhor dia da minha vida!")
	else:
		await _say("kaue", "Eu nado muito rápido. É que eu tenho medo de peixe." if n % 2 == 1 else "Será que o peixe também tem medo de mim? A gente podia combinar alguma coisa.")


func _talk_mingau(n: int) -> void:
	SynthAudio.play_sfx("meow")
	match place_key:
		"mercado":
			await _say("mingau", "Miau. *olha para o mar, olha para você, olha para o mar*")
		"dunas":
			await _talk(["mingau", "Miau.", "marina", "Ele disse que já cheirou esta pedra."])
		"porto":
			await _say("mingau", "Miau! *confere se a toalha está quentinha*")
		_:
			await _say("mingau", "Miau! *o focinho dele está geladinho de picolé*" if n % 2 == 1 else "Prrr... *férias, na opinião dele, deviam ser o ano inteiro*")


# ---------- things ----------
func _touch(id: String) -> void:
	var n: int = GameState.inc_talk("p_" + id)
	match id:
		# the lighthouse
		"cocos":
			if not _f("nono1"):
				await _say("marina", "Uma pirâmide de cocos! Quem empilhou isto tem muita paciência.")
				return
			if _f("s_coco") and n % 2 == 0:
				await _say("marina", "Toc, toc... Eles ainda estão afinados.")
				return
			if not await minigames.play_cocos():
				return
			if _f("s_coco"):
				await _say("marina", "Uma orquestra de cocos!")
				return
			await _talk([
				"marina", "Este aqui! Ele canta mais grosso que o Vovô de manhã.",
				"nono", "Cheinho até a tampa! Dá um picolé e ainda sobra água para a viagem. Que ouvido, freguesinha!",
			])
			await _stamp("coco")
			await _give("agua")
			await _say("nono", "Os outros sabores estão com meus amigos do Mercado Modelo e do Pelourinho. Siga o calçadão das ondas!")
		"quiosque":
			await _say("marina", "Água de coco direto do coco! O copo já vem pronto e ainda é redondo.")
		"farol":
			if n >= 2:
				await _say("marina", "Um, dois... e uma pausa. Um, dois... Ele está dizendo \"oi\"! Oi, farol!", "wave")
				_egg("farol", "O farol respondeu ao seu aceno!")
			else:
				await _say("marina", "Que farol comprido! Listrado que nem camisa de marinheiro. Será que ele responde se eu acenar?")
		"mangueira":
			if _f("mico_ok"):
				await _say("marina", "Obrigada, mangueira! Prometo plantar um caroço.")
			else:
				await _talk_mico()
		"castelinho":
			if n >= 2:
				await _say("marina", "Tem um siri morando na torre mais alta! Bom dia, seu rei.")
				_egg("siri_rei", "O rei do castelo tem duas pinças!")
			else:
				await _say("marina", "Um castelo com vista para o mar. Será que tem gente em casa?")
		"pedras":
			await _say("marina", "Nas pocinhas moram peixes do tamanho de uma vírgula." if n % 2 == 1 else "Um ouriço! Ele também acordou com o cabelo em pé.")
		# the market
		"banca":
			await _talk_npc("zefa")
		"fitas":
			if _f("fita"):
				await _say("marina", "Quantos pedidos amarrados juntos... O vento deve ler um por um.")
			else:
				await _talk_npc("juca")
		"modelo":
			if n >= 2:
				await _say("marina", "Aquela carranca de madeira fez uma careta... e eu fiz outra. Empate!", "dance")
				_egg("carranca", "A carranca do Mercado achou graça!")
			else:
				await _say("marina", "Renda, rede, berimbau, pimenta... O Mercado inteiro cheira a presente de viagem.")
		"saveiro":
			await _talk_npc("bento")
		"canoinha":
			if n >= 2:
				await _talk(["mingau", "Miau! *uma patinha na água, um peixinho muito surpreso*", "marina", "Mingau pescou! ...E devolveu. Era só para dizer oi."])
				_egg("mingau_pescador", "O Mingau pescou e devolveu!")
			else:
				await _say("marina", "Uma canoa amarela, balançando que nem berço.")
		# the Pelourinho
		"igreja":
			await _say("marina", "Azul do céu com janelas verdes. Acho que ela foi pintada de dentro de um sonho." if n % 2 == 1 else "Os sinos estão quietos. Devem estar ouvindo os tambores também.")
		"berims":
			SynthAudio.play_note("kal", 45, 0.8)
			await _wait(0.22)
			SynthAudio.play_note("kal", 45, 0.6)
			await _wait(0.22)
			SynthAudio.play_note("kal", 47, 0.8)
			if n >= 2:
				await _say("marina", "Dim, dim, dom! Um arco, um arame e uma cabaça: e cabe uma música inteira.", "dance")
				_egg("berimbau", "Você tocou o berimbau!")
			else:
				await _say("marina", "Berimbaus! Será que eu consigo tirar um som?")
		"quadros":
			if n >= 2:
				await _say("marina", "Este quadro tem uma menina de vermelho e um gato branco... Mas a gente acabou de chegar!")
				_egg("quadro", "Alguém pintou vocês antes da viagem!")
			else:
				await _say("marina", "Casinhas, coqueiros, sol. Cada quadro é uma janela que dá para dentro.")
		"tambores":
			if _f("festa"):
				await _talk_npc("tiao")
			elif n % 2 == 1:
				SynthAudio.play_note("tom", 45, 0.7)
				await _say("marina", "Tum! Senti no pé antes de ouvir.")
			else:
				await _say("marina", "Verde, amarelo, vermelho e preto. Até parados eles parecem tocar.")
		"cruzeiro":
			await _say("marina", "Um lugar bom para sentar e contar janelas. Quarenta e sete... Quarenta e oito...")
		"kombi":
			await _kombi()
		# the beach
		"largada":
			if _f("dia_prova") or _f("prova_ok"):
				await _talk_npc("nara")
			else:
				await _say("marina", "Amanhã eu vou pular daqui. Hoje eu só aviso os peixes.")
		"podio":
			await _say("marina", "Este degrau é grande... Cabem duas pessoas, se ficarem amigas." if n % 2 == 1 else "Eu subi só para ver como é o vento lá de cima.")
		"garrafa":
			if n >= 2:
				_egg("correio_do_mar", "Correio do Mar, assinado: Mochibu!")
				await _say("marina", "A letra é do Mochibu! \"Entrega especial: um abraço da Vila Ventania. Favor devolver a garrafa.\"")
			else:
				await _say("marina", "Uma garrafa com um papelzinho dentro! A rolha está dura... Puxa...")
		"fortim":
			await _say("marina", "Um forte pequenininho. Deve ter protegido a praia de piratas pequenininhos.")
		"salva":
			await _say("marina", "Lá de cima dá para cuidar de todo mundo. Que emprego bonito." if n % 2 == 1 else "A boia está dormindo. Bom sinal.")
		"arquib":
			await _say("marina", "Quanta gente! E todo mundo de chapéu novo." if _f("dia_prova") else "Eles já guardaram lugar para amanhã. Isso é que é torcida!")
		# the dunes
		"lagoa":
			if n >= 2:
				await _say("marina", "A areia branca cai na água escura e não suja. Dizem que a lagoa guarda todas as canções das lavadeiras.")
				_egg("abaete", "A lagoa do Abaeté cantou baixinho!")
			else:
				await _say("marina", "A lagoa do Abaeté! A água é escura feito café e limpinha feito manhã.")
		"placa":
			await _say("marina", "A placa gira com o vento. Hoje o aeroporto fica para todos os lados.")
		# the airport
		"bambu":
			if n >= 2:
				await _say("marina", "Shhh... Os bambus estão contando a viagem de cada um que já passou por aqui.")
				_egg("bambuzal", "Você ouviu a conversa dos bambus!")
			else:
				await _say("marina", "Os bambus dos dois lados deram as mãos lá em cima.")
		"terminal":
			await _say("marina", "Um telhado em forma de onda. Até o aeroporto daqui queria ser mar.")
		"malas":
			await _say("marina", "Uma destas malas ronrona. Ah, não, é o Mingau atrás dela.")
		"aviao":
			await _talk_rosa()


func _kombi() -> void:
	if place_key == "dunas":
		await _say("marina", "A Kombi espera, com o pisca-pisca ligado e o Tio Otto cantando." if not _f("cap4") else "Vamos voltar, Kombi!")
		if _f("cap4"):
			_travel("pelourinho", "dunas")
		return
	if _f("cap4"):
		if await _ask("marina", "Para onde vamos de Kombi?", "Dunas de Itapuã", "Ficar por aqui"):
			_travel("dunas", "start")
		return
	if _f("manha") and _f("verso"):
		await _say("otto", "Todos a bordo! Marina na janela, Mingau no colo, tia no mapa. Quer dizer... tia no banco.")
		_set_flag("enc", 1)
		_travel("dunas", "start")
		return
	await _say("marina", "A Kombi do Tio Otto! Tem uma prancha, duas malas e uma boia em forma de rosquinha em cima." if not _f("festa") else "A Kombi está dormindo de farol apagado.")


# ---------- from one day to the next ----------
func _eve() -> void:
	_set_flag("dia_prova")
	_set_flag("maio")
	SynthAudio.play_song("noite")
	await _cards([
		{"art": 2, "title": "Na véspera", "text": "Dormiram na casa de uma amiga da tia, de rede na varanda. A lua fez uma raia prateada no mar, e Marina nadou nela a noite inteira, de olhos fechados."},
	])
	_travel("porto", "mapa")


## the race itself: SwimRace does the swimming, here is what is said before and after
func _swim() -> void:
	if race == null:
		return
	var res: Dictionary = await race.run(not _f("prova_ok"))
	if not is_inside_tree():
		return
	var sec: int = int(roundf(float(res.get("time", 60.0))))
	var best: int = int(GameState.flags.get("melhor", 0))
	if best == 0 or sec < best:
		_set_flag("melhor", sec)
	var again: bool = _f("prova_ok")
	_set_flag("maio", false)
	if again:
		_set_flag("medalha")
		hud.show_toast(I18n.t("%d estrelas em %d segundos!") % [int(res.get("stars", 0)), sec])
		busy = false
		_travel("porto", "podio")
		return
	_set_flag("prova_ok")
	SynthAudio.play_song("porto")
	await _cards([
		{"art": 3, "title": "Duas no primeiro lugar", "text": "A Nara olhou o relógio, olhou de novo e riu: \"Chegaram juntas!\" No degrau mais alto cabiam as duas. A tartaruguinha ficou com o segundo lugar."},
	])
	_set_flag("medalha")
	_set_flag("podio")
	busy = false
	_travel("porto", "podio")


func _after_race() -> void:
	await _give("medalha")
	await _talk([
		"iara", "Eu vi você parar por causa da tartaruguinha. Aí não tinha graça ganhar sozinha.",
		"marina", "A gente divide?",
		"iara", "A medalha, sim. O picolé, cada uma com o seu!",
		"otto", "Saiu na foto! As duas! E só um pedacinho do meu dedo!",
	])
	await _talk([
		"tiao", "Eu ouvi os gritos lá do Pelourinho! Menina que divide o primeiro lugar já sabe tocar em grupo.",
		"tiao", "Hoje à noite o tambor é de vocês. Vamos subir a ladeira!",
	])
	_set_flag("festa")
	busy = false
	_travel("pelourinho", "festa")


func _everybody(mode: String) -> void:
	for id: String in npcs:
		var v: VinylCharacter = npcs[id] as VinylCharacter
		if is_instance_valid(v) and id not in ["mingau", "caramelo", "tiao", "nina", "dudu", "caco"]:
			v.mode = mode


func _next_morning() -> void:
	_set_flag("festa", false)
	_set_flag("manha")
	SynthAudio.play_song("pelourinho")
	_travel("pelourinho", "dunas")


func _wet_map() -> void:
	await _talk([
		"otto", "Bom dia! Já botei as malas na Kombi, já botei o Mingau na Kombi e já botei o mapa... Onde foi que eu botei o mapa?",
		"dani", "Otto. O mapa está dentro da sua água de coco.",
	])
	await _cards([
		{"art": 5, "title": "O mapa que virou sopa", "text": "Do mapa sobrou o mar, que já era molhado mesmo, e a palavra AEROPORTO, boiando de costas."},
	])
	await _talk([
		"marina", "E agora? O avião sai hoje!",
		"jacira", "Mapa molhado não faz falta, minha filha. Caminho bom a gente aprende cantando. Escute:",
		"jacira", "Se o coqueiro se curva, eu me curvo também; se há três fitas na estaca, é ali que convém...",
		"jacira", "...se o bem-te-vi canta, eu vou com o cantar; e o bambu faz um túnel pra gente passar.",
	])
	await _give("verso")
	_set_flag("verso")
	await _say("marina", "Coqueiro curvo, três fitas, bem-te-vi, bambu. Decorei! Vamos de Kombi!", "dance")


# ---------- the crossroads ----------
func _at_crossing(first: bool) -> void:
	var step: int = clampi(int(GameState.flags.get("enc", 1)), 1, 3)
	if first:
		await _talk([
			"marina", "Quanta areia branca! E quatro estradas iguaizinhas...",
			"dani", "Pelos meus cálculos, é por ali. Ou por ali. Ou pelos outros dois.",
			"marina", "\"Se o coqueiro se curva, eu me curvo também...\" Tio, vou na frente procurar um coqueiro educado!",
		])
	elif _f("errou"):
		_set_flag("errou", false)
		var jokes: Array = [
			["otto", "Olha, um cruzamento igualzinho ao outro! ...É o mesmo cruzamento."],
			["dani", "Eu nunca me perco. O caminho é que se perde de mim."],
			["mingau", "Miau. *esta pedra ele já cheirou*"],
			["otto", "Não estamos perdidos. Estamos conhecendo melhor."],
		]
		var j: Array = jokes[GameState.inc_talk("voltas") % jokes.size()]
		await _say(j[0], j[1])
	elif step == 2:
		await _say("marina", "Era este! E agora: \"se há três fitas na estaca, é ali que convém...\"")
	elif step == 3:
		await _say("marina", "Certo de novo! \"Se o bem-te-vi canta, eu vou com o cantar...\" Todo mundo quietinho!")


## at each crossing the three roads have something beside them, and only one is what the verse says
func _set_marks() -> void:
	if place_key != "dunas" or cast == null or _f("cap4"):
		return
	var step: int = clampi(int(GameState.flags.get("enc", 1)), 1, 3)
	var marks: Dictionary = CROSSINGS[step]["marks"]
	for road: String in marks:
		cast.put_mark(str(marks[road]), BESIDE[road])


## which road she takes. True when the story takes care of it
func leave_by(ex: Dictionary) -> bool:
	if place_key != "dunas":
		return false
	if _f("cap4"):
		return false
	var id: String = str(ex["id"])
	if id == "exit_volta":
		_set_flag("errou")
		_travel("dunas", "start")
		return true
	var step: int = clampi(int(GameState.flags.get("enc", 1)), 1, 3)
	if id == str(CROSSINGS[step]["way"]):
		SynthAudio.play_sfx("ok")
		if step >= 3:
			_travel("aeroporto", "dunas")
		else:
			_set_flag("enc", step + 1)
			_travel("dunas", "start")
	else:
		SynthAudio.play_sfx("bad")
		_set_flag("errou")
		_travel("dunas", "start")
	return true


# ---------- the way home ----------
func _talk_rosa() -> void:
	if _f("cap4"):
		await _say("rosa4", "Quando quiser voar de novo, é só chamar. O céu fica aberto a noite inteira.")
		return
	if not _f("rosa1"):
		_set_flag("rosa1")
		await _talk([
			"rosa4", "Boa tarde! Comandante Rosa. Hoje temos vento a favor, céu limpo e um gato a bordo.",
			"mingau", "Miau.",
			"marina", "Ele prefere a janela.",
		])
	if not await _ask("rosa4", "Já se despediu de todo mundo? Podemos embarcar?", "Vamos para casa", "Falta um abraço"):
		return
	GameState.take_item("passagem")
	await _talk([
		"dani", "Tchau, Bahia! Obrigada por se perder com a gente!",
		"marina", "Tchau, pessoal! Eu volto! Guardem o meu mar!",
	])
	_everybody("wave")
	SynthAudio.play_sfx("wind")
	SynthAudio.play_song("voo4")
	var wish: String = "Quando as rodas deixaram o chão, a fitinha se soltou do braço, sozinha: três nós, três pedidos. No bolso da poltrona havia um bilhete sem assinatura: \"Eu vi tudo, lá de cima. Você nadou feito quem voa.\" Marina conhecia aquela letra." if _f("fita") \
		else "Quando as rodas deixaram o chão, Marina encostou o nariz na janela. No bolso da poltrona havia um bilhete sem assinatura: \"Eu vi tudo, lá de cima. Você nadou feito quem voa.\" Marina conhecia aquela letra."
	await _cards([
		{"art": 6, "title": "O terceiro pedido", "text": wish},
		{"art": 7, "title": "Para casa", "text": "Lá embaixo, o farol piscou. Ela piscou de volta. O Mingau já sonhava com peixe, e o mar da Bahia foi junto, guardado em seis palitos de picolé."},
	])
	GameState.take_item("fita")
	_set_flag("manha", false)
	_set_flag("cap4")
	var mins: int = maxi(1, int(GameState.play_time / 60.0))
	var choice: int = await hud.show_end_card(
		mins,
		GameState.egg_count(),
		GameState.TOTAL_EGGS,
		"Fim do Capítulo 4",
		"Marina provou seis sabores, dividiu o primeiro lugar, tocou com o Olodum e descobriu que se perder também é um jeito de chegar.",
		"Passear por Salvador"
	)
	if choice == 1:
		hud.title_requested.emit()
	else:
		busy = false
		_travel("barra", "start")
