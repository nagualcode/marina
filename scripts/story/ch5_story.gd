class_name Ch5Story
extends Node
## Chapter 5, "O dia dos cochichos". It is a very special day for Marina, and nobody says a word about it: they whisper.
## Morning: Tereza cries, and papai and Marina go out for tea; the pharmacist is in the square, waiting for the last note
## of a trio that lost the reed of the saxophone. Then a castle of blocks, a baby who loves castles, a room to tidy up.
## Afternoon: an empty street, a dark school... and somebody turns on the light. The ten secrets are ten whispers.
##
## flags: intro5, berco5 (the baby is in the cot), movel5 (the mobile was played), lista5 (papai comes along), verde5 (the
##        green man), farm5 (she read the note on the door), basilio5, lola5, milho5, jam5 (the trio found its last note),
##        volta5 (the pharmacist is back), ervas5, cha5, torre5 (the castle is up), caiu5 (and down), arruma5 (tidying up),
##        t_<toy> (that toy is home), arteira5 (Tereza took the ball out again), uniforme5 (time for school), rua5v
##        (the empty street was seen), surpresa5, estatuas5, velas5, presente5, cap5

## the toys on the floor of the room: where they lie, how they turn, where each one lives and what it is called
const TOYS: Dictionary = {
	"urso": {"at": Vector3(5.2, 0.0, 6.6), "turn": 0.5, "home": "berco", "where": "Onde dorme o ursinho?", "done": "Shhh... O urso já fechou os olhos. Os olhos dele são botões, mas fechou."},
	"bola": {"at": Vector3(8.7, 0.0, 6.9), "turn": 0.0, "home": "caixa", "where": "Onde mora a bola?", "done": "Lá dentro ela não rola. Só sonha que rola."},
	"livro": {"at": Vector3(4.6, 0.0, 4.6), "turn": 0.7, "home": "livros", "where": "Onde mora o livro?", "done": "Ele parou na página do dragão. O dragão vai ter que esperar."},
	"boneca": {"at": Vector3(8.4, 0.0, 4.3), "turn": -0.6, "home": "casinha", "where": "Onde mora a boneca?", "done": "Chegou em casa bem na hora do café."},
	"dino": {"at": Vector3(9.6, 0.0, 8.0), "turn": 2.4, "home": "caixa", "where": "Onde mora o dinossauro?", "done": "Ele reclamou um pouquinho. Dinossauro é assim: não gosta de sumir."},
	"meia": {"at": Vector3(5.9, 0.0, 8.8), "turn": 1.1, "home": "cesto", "where": "Onde mora a meia?", "done": "A outra já estava lá. Que reencontro!"},
	"carro": {"at": Vector3(3.2, 0.0, 5.9), "turn": 0.2, "home": "caixa", "where": "Onde estaciona o carrinho?", "done": "Vaga de garagem! Em cima da bola, mas é vaga."},
	"pandeiro": {"at": Vector3(9.3, 0.0, 5.0), "turn": 0.4, "home": "caixa", "where": "Onde mora o pandeiro?", "done": "Tchic! Ele gosta de se despedir com música."},
}
const HOMES: Dictionary = {
	"berco": "No berço ela ia cair na cabeça da Tereza. Melhor não.", "caixa": "Na caixa? Não... Ela ia ficar perdida lá no fundo.",
	"livros": "Na estante? Os livros iam reclamar do barulho.", "casinha": "Na casinha de boneca não cabe. Nem apertando.",
	"cesto": "No cesto de meias? Eu também não ia gostar.",
}

var hud: GameHUD
var minigames: MinigameOverlay
var marina: VinylCharacter
var npcs: Dictionary = {}
var props: PlaceProps
var terrain: DioramaTerrain
var camera: DioramaCamera
var cast: PlaceCast
var world: Node                            ## WorldScene: another moment of the same place, more things to touch
var place_key: String = "casa"
var travel_cb: Callable = Callable()
var busy: bool = false

var _holding: String = ""                  ## the toy in her arms, on its way home
var _statues: StatueDance


func setup_scene_refs(p_key: String, p_npcs: Dictionary) -> void:
	place_key = p_key
	npcs = p_npcs
	_holding = ""
	_dress()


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


## one more whisper that was not for her ears
func _whisper(id: String, msg: String) -> void:
	if GameState.add_egg(id):
		hud.show_egg(GameState.egg_count())
		hud.show_toast("★ " + I18n.t(msg))
		SynthAudio.play_sfx("egg")


func _body(who: String) -> VinylCharacter:
	return marina if who == "marina" else npcs.get(who, null) as VinylCharacter


func _say(who: String, text: String, pose: String = "") -> void:
	var n: VinylCharacter = _body(who)
	var before: String = n.mode if is_instance_valid(n) else "idle"
	if is_instance_valid(n) and pose != "":
		n.mode = pose
	await hud.say(who, text)
	if is_instance_valid(n) and pose != "" and n.mode == pose:
		n.mode = before if who != "marina" else "idle"


func _talk(lines: Array) -> void:
	for i in range(0, lines.size() - 1, 2):
		await _say(str(lines[i]), str(lines[i + 1]))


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


## the same place, a moment later: whoever left is gone, whoever was away has come
func _moment() -> void:
	if world != null:
		await world.call("next_moment")


func _pose(who: String, mode: String) -> void:
	var n: VinylCharacter = _body(who)
	if is_instance_valid(n):
		n.mode = mode


## is papai walking with her?
static func with_papai(f: Dictionary) -> bool:
	return bool(f.get("lista5", false)) and not bool(f.get("cha5", false)) or bool(f.get("uniforme5", false)) and not bool(f.get("surpresa5", false))


## the hour when everybody has gone somewhere and nobody says where
static func all_gone(f: Dictionary) -> bool:
	return bool(f.get("uniforme5", false)) and not bool(f.get("cap5", false))


# ---------- the beginning ----------
func play_opening() -> void:
	if _f("intro5"):
		return
	busy = true
	await _cards([
		{"art": 0, "title": "O dia dos cochichos", "text": "Marina acordou antes do sol. Era o dia mais esperado do ano inteiro! Foi até a sala na ponta dos pés, abriu os braços, esperou... e ninguém falou nada. Só cochicharam."},
		{"art": 1, "title": "BUÁÁÁ!", "text": "Aí a Tereza, que ainda não sabe cochichar, resolveu falar por todo mundo."},
	])
	_set_flag("intro5")
	await _talk([
		"lise", "Bom dia, filha! Que foi? Por que esse sorriso tão grande?",
		"marina", "Nada, mamãe... É que hoje é...",
		"dade", "Quinta-feira! Isso mesmo! Quinta-feira. Um dia sem nada de especial. Nadinha.",
		"marina", "...Quinta-feira.",
		"lise", "A Tereza não para de chorar. Já tentei colo, dança e careta do papai.",
		"dade", "A careta era ótima. O público é que é difícil.",
		"lise", "Vou levá-la para o berço. Você vem tocar o móbile para ela, Marina?",
	])
	_set_flag("berco5")
	await _moment()
	busy = false
	hud.show_toast("O quarto das meninas é ali, na porta do fundo.")


func on_arrive(key: String) -> void:
	place_key = key
	var first: bool = not _f("viu_" + key)
	GameState.mark_place_seen(key)
	_set_flag("verde5", false)
	_dress()
	var sub: String = Ch1Places.SUBTITLES.get(key, "")
	if not sub.is_empty() and not _f("uniforme5"):
		hud.show_toast(str(Ch1Places.get_place(key).get("name", key)) + " — " + sub)          # each half is said in its own words
	busy = true
	if key == "rua" and _f("uniforme5") and not _f("rua5v"):
		_set_flag("rua5v")
		await _cards([
			{"art": 4, "title": "Volto já", "text": "A padaria, fechada. A banca, fechada. Até o pombo de colete tinha ido embora. Em cada porta, o mesmo bilhete: \"Volto já\". Marina chutou uma flor de ipê. A flor não reclamou."},
		])
		await _talk([
			"dade", "Está tão quietinha, filha.",
			"marina", "Papai... Às vezes as pessoas esquecem as coisas?",
			"dade", "As chaves, sempre. As pessoas, nunca.",
		])
	elif key == "escola" and not _f("surpresa5"):
		await _surprise()
	elif key == "casa" and _f("ervas5") and not _f("cha5") and GameState.has_item("cha"):
		await _say("marina", "Mamãe! Chegou a camomila!")
	elif first:
		match key:
			"rua":
				await _talk([
					"dade", "Mão dada, filha. A farmácia do Seu Basílio é aquela da cruz verde, do outro lado da rua.",
					"marina", "Eu sei atravessar! Aperta o botão, espera o bonequinho verde, olha para os dois lados.",
					"dade", "E o papai só atravessa se você deixar.",
				])
			"quarto":
				if _f("berco5") and not _f("movel5"):
					await _say("lise", "Aqui, filha. O móbile fica em cima do berço.")
			"praca":
				await _say("marina", "Os ipês deixaram cair um tapete! Dá até pena de pisar... Só um pouquinho.")
			"farmacia":
				await _say("marina", "Que cheiro bom! Hortelã, sabonete e gaveta antiga.")
	_set_flag("viu_" + key)
	busy = false


## what is not baked in the place: the castle, the toys on the floor, the notes on the doors, the cake
func _dress() -> void:
	if cast == null or world == null or GameState.chapter != 5:
		return
	match place_key:
		"quarto":
			if _f("torre5") and not _f("caiu5"):
				cast.put_toy("castelo", "castelo5", Vector3(6.7, 0.0, 5.7), 0.5, 1.0, 0.75)
			elif _f("caiu5") and not _f("t_castelo"):
				cast.put_toy("castelo", "tombado5", Vector3(6.7, 0.0, 5.7), 0.0, 1.0, 0.0)
			if _f("arruma5") and not _f("uniforme5"):
				for k: String in TOYS:
					if not _f("t_" + k):
						_drop_toy(k)
		"rua":
			if all_gone(GameState.flags):
				for p: Vector3 in [Vector3(4.2, 0.0, 3.2), Vector3(7.6, 0.0, 3.4), Vector3(16.9, 0.0, 3.4), Vector3(22.0, 0.0, 14.7)]:
					cast.put_toy("volto%d" % int(p.x), "volto5", p, PI * 0.25, 1.0, 0.25)
		"praca":
			cast.put_toy("bateria", "bateria5", Vector3(8.35, 0.17, 7.35), 0.9, 0.92, 0.0)
			if all_gone(GameState.flags):
				for p: Vector3 in [Vector3(18.0, 0.0, 7.9), Vector3(10.6, 0.17, 9.3)]:
					cast.put_toy("volto%d" % int(p.x), "volto5", p, PI * 0.25, 1.0, 0.25)
		"escola":
			if _f("surpresa5"):
				cast.put_toy("bolo", "bolo5b" if _f("velas5") else "bolo5a", Vector3(8.6, 0.35, 6.5), 0.0, 1.0, 0.0)
	terrain.rebuild_nav()


func _drop_toy(k: String) -> void:
	var t: Dictionary = TOYS[k]
	cast.put_toy(k, "item_br_" + k, t["at"], float(t["turn"]), 1.0, 0.0)
	world.call("put_spot", "br_" + k, t["at"] + Vector3(0.0, 0.2, 0.0), 30.0)


# ---------- the roads ----------
## which way out she takes. True when the story takes care of it
func leave_by(ex: Dictionary) -> bool:
	var to: String = str(ex["to"])
	if to == "rua" and place_key == "casa" and not _f("lista5"):
		_line("marina", "Sozinha, não. Na rua eu vou com o papai.")
		return true
	if to == "rua" and place_key == "casa" and _f("cha5") and not _f("uniforme5"):
		_line("marina", "Depois eu saio. Agora a casa está mais divertida.")
		return true
	if to == "quarto" and not _f("berco5"):
		_line("marina", "A mamãe e a Tereza estão aqui na sala.")
		return true
	if to == "casa" and place_key == "rua" and _f("uniforme5") and not _f("surpresa5"):
		_line("dade", "Para casa, agora? Não! Quer dizer... olha a hora, filha! A aula!")
		return true
	if to == "farmacia" and not _f("volta5"):
		_closed_door()
		return true
	if to == "farmacia" and all_gone(GameState.flags):
		_line("marina", "\"Volto já.\" Até o Seu Basílio...")
		return true
	if to == "escola" and not _f("uniforme5"):
		_line("marina", "A aula é só de tarde. A porta está fechada... e tem um balão espiando pela fresta?")
		return true
	return false


## the map takes nobody where the doors would not let her go. True when the story takes care of it
func stay_here(to: String) -> bool:
	var indoors: bool = place_key in ["casa", "quarto"]
	if indoors and not (to in ["casa", "quarto"]):
		if _f("cha5") and not _f("uniforme5"):
			return leave_by({"to": "rua"}) if place_key == "casa" else _stay_line("marina", "Depois eu saio. Agora a casa está mais divertida.")
	elif not indoors and to in ["casa", "quarto"] and _f("uniforme5") and not _f("surpresa5"):
		return _stay_line("dade", "Para casa, agora? Não! Quer dizer... olha a hora, filha! A aula!")
	return leave_by({"to": to}) if to in ["farmacia", "escola"] else false


func _stay_line(who: String, text: String) -> bool:
	_line(who, text)
	return true


func _line(who: String, text: String) -> void:
	busy = true
	await _say(who, text)
	busy = false


func _closed_door() -> void:
	busy = true
	if not _f("farm5"):
		_set_flag("farm5")
		await _talk([
			"marina", "Está fechada! Tem um bilhete na porta: \"Volto já. Estou na praça, ouvindo o trio. Se for urgente, traga um banquinho.\"",
			"dade", "Um farmacêutico que receita jazz. Vamos atrás dele: a praça fica no fim da rua, depois do café.",
		])
	else:
		await _say("marina", "Fechada ainda. O Seu Basílio está na praça, no fim da rua.")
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
	if place_key == "escola" and _f("surpresa5"):
		await _party_talk(id)
		return
	var n: int = GameState.inc_talk(id)
	match id:
		"lise":
			await _talk_lise(n)
		"dade":
			await _talk_dade(n)
		"tereza":
			await _talk_tereza(n)
		"mingau":
			SynthAudio.play_sfx("meow")
			await _say("mingau", "Miau! *olha para o armário, olha para a Marina, e disfarça lambendo a pata*" if not _f("cap5") else "Prrr... *cheiro de bolo no bigode*")
		"basilio":
			await _talk_basilio(n)
		"lola", "dodo", "nico":
			await _talk_trio(id, n)
		"milton":
			await _talk_milton(n)
		"pombo5":
			await _talk_pigeon()
		"cida":
			await _talk_cida(n)
		"nestor":
			await _talk_nestor(n)
		"mochibu":
			await _talk_mochibu(n)
		"bel", "alice":
			await _talk_girls(id, n)
		"luisa":
			if _f("cap5"):
				await _say("luisa", "Amanhã a matéria é: como varrer confete. Vale nota.")
			else:
				await _say("luisa", "Marina! Hoje a aula é de tarde, e é... de geografia! A geografia de uma mesa. Quer dizer, de um mapa!" if n % 2 == 1 else "Não olhe pela janela, por favor. Estamos lavando a... geografia.")
		"vovo":
			await _say("vovo", "Está ouvindo? É o silêncio depois da festa. Também é uma música.")
		"celeste":
			await _say("celeste", "O seu pai tocou esta canção no dia em que você nasceu. Errou duas notas. Foi lindo.")


func _talk_lise(n: int) -> void:
	if _f("cap5"):
		await _say("lise", "Hoje eu não cochicho mais nada, filha: eu te amo, bem alto." if n % 2 == 1 else "Sobrou bolo para uma semana. Vamos fingir que sobrou para um dia.")
	elif _f("uniforme5"):
		if n % 2 == 1:
			await _talk([
				"marina", "Mamãe... A senhora não está esquecendo de nada?",
				"lise", "O lanche! Que cabeça a minha. Boa aula, filha! Um beijo de quinta-feira.",
			])
		else:
			await _say("lise", "Vai, que o papai está esperando! *cochicha para a Tereza: \"quase!\"*")
	elif _f("arruma5"):
		await _say("lise", "Cada brinquedo na sua casa, filha. Eles também gostam de voltar.")
	elif _f("cha5"):
		await _say("lise", "Ela está ótima! Agora a sua manhã é sua. Aquele castelo de blocos está esperando no quarto.")
	elif GameState.has_item("cha"):
		await _tea()
	elif _f("lista5"):
		await _say("lise", "Camomila, bem fraquinha, como a pediatra ensinou. Vão com calma: eu fico com o concerto.")
	elif place_key == "quarto":
		await _mobile()
	else:
		await _say("lise", "Só um minutinho, filha. BUÁ para você também, Tereza.")


func _talk_dade(n: int) -> void:
	if _f("cap5"):
		await _say("dade", "Guardar segredo dá muita fome. Tem mais bolo?" if n % 2 == 1 else "Eu quase contei umas quarenta vezes. A sua mãe contou quantas.")
	elif _f("uniforme5"):
		await _say("dade", "Já, já a gente chega. É só atravessar a praça. Tudo muito normal." if n % 2 == 1 else "Eu? Rindo? Não, é... alergia de ipê.")
	elif _f("cha5"):
		await _talk([
			"dade", "Vou tocar uma coisa bem tranquila... *toca o comecinho de uma música e para, assustado*",
			"marina", "Essa eu conheço! É a de quando faz...",
			"dade", "Errei! Era outra! Era uma de... quinta-feira.",
		])
	elif _f("lista5"):
		match place_key:
			"praca":
				await _say("dade", "Esse sax sem palheta está com mais cólica que a Tereza." if not _f("jam5") else "Um, dois, três, quatro... Filha, você respondeu ao sax no tempo certinho!")
			"farmacia":
				await _say("dade", "Quando eu era pequeno, achava que em cada gaveta morava um cheiro.")
			_:
				await _say("dade", "Farmácia, chá, casa. E nada de olhar para a sacola azul." if n % 2 == 1 else "Que sacola? Eu falei sacola?")
	elif _f("berco5"):
		await _say("dade", "Estou tocando baixinho para acalmar a Tereza. Por enquanto, acalmou a Safira.")
	else:
		await _say("dade", "Bom dia, filha! Que linda quinta-feira.")


func _talk_tereza(n: int) -> void:
	if _f("cap5"):
		await _say("tereza", "Dá! *oferece um pedacinho de bolo já mastigado*")
		await _say("marina", "Obrigada, Tereza. Pode ficar com a parte mais gostosa.")
	elif _f("arruma5"):
		await _say("tereza", "Qué! *aponta para tudo*")
	elif _f("cha5"):
		SynthAudio.play_sfx("shake")
		await _say("tereza", "Tchic, tchic! *sacode o chocalho e ri*" if n % 2 == 1 else "Mamamá! *acena com o pé*")
	elif place_key == "quarto" and not _f("movel5"):
		await _mobile()
	else:
		await _say("tereza", "BUÁÁÁ!")


## the mobile over the cot: the song of the music box, as mamãe used to sing it
func _mobile() -> void:
	if _f("movel5"):
		return
	await _talk([
		"lise", "O móbile toca a canção que eu cantava para você. Mas é velhinho: esqueceu a ordem das notas.",
		"marina", "Eu não esqueci!",
	])
	if not await minigames.play_movel5():
		await _say("lise", "Sem pressa, filha. Ela também não está com pressa de parar.")
		return
	_set_flag("movel5")
	_pose("tereza", "laugh")
	await _say("lise", "Shhh... Funcionou! Ela está rindo...", "chiu")
	await _wait(0.5)
	_pose("tereza", "cry")
	camera.shake(0.1, 0.5)
	await _talk([
		"tereza", "...BUÁÁÁÁÁÁ!",
		"lise", "Então não é sono. É a barriguinha. A Dona Cólica veio fazer visita.",
		"marina", "Manda ela embora, mamãe!",
		"lise", "Com chá de camomila, bem fraquinho. A pediatra disse que pode. Você vai com o papai buscar, na farmácia do Seu Basílio?",
	])
	await _give("listinha")
	_set_flag("lista5")
	await _moment()
	await _talk([
		"dade", "Chaves, carteira, chapéu... Vamos, filha! E nada de olhar para a sacola azul do corredor.",
		"marina", "Que sacola azul?",
		"dade", "Que sacola?",
	])


## one small spoon, two, three... and then the whole building hears it
func _tea() -> void:
	GameState.take_item("cha")
	GameState.take_item("listinha")
	await _say("lise", "Camomila! E bem cheirosa. Água morna, colherinha, sopra... Agora é com você, Tereza.")
	await _cards([
		{"art": 2, "title": "O maior arroto do mundo", "text": "Uma colherinha. Duas. Três. Silêncio. A Tereza arregalou os olhos, abriu a boca e... BRRROOOP! O lustre balançou. O Vovô João, do outro lado da cidade, perguntou quem era. E a Tereza caiu na risada."},
	])
	_set_flag("cha5")
	await _moment()
	SynthAudio.play_sfx("shake")
	if GameState.has_item("chocalho"):
		GameState.take_item("chocalho")
		await _talk([
			"marina", "Toma, Tereza! É de arroz e de ritmo. Foi o baterista que mandou.",
			"tereza", "Tchic! Tchic-tchic! TCHIC!",
			"dade", "Pronto. Agora o trio tem uma filial.",
		])
	await _say("lise", "Obrigada, filha. A sua manhã agora é sua! Aquele castelo de blocos está esperando no quarto.")


# ---------- the street ----------
func _talk_cida(n: int) -> void:
	if _f("cap5"):
		await _say("cida", "Sete camadas! Eu sonho com aquele bolo. No sonho ele tem nove.")
	elif n == 1:
		await _talk([
			"cida", "*ao telefone* ...isso, sete camadas, e bem escondido da men... MARINA! Bom dia! Eu falava de... sete pães!",
			"marina", "Pães têm camadas?",
			"cida", "Os meus têm! Os meus têm muitas camadas! Tchau!",
		])
		_whisper("c_padaria", "Cochicho: um pão de sete camadas!")
	else:
		await _say("cida", "O pão de hoje? Está escond... está escolhendo a hora de sair do forno.")


func _talk_nestor(n: int) -> void:
	if _f("cap5"):
		await _say("nestor", "Notícia do dia: menina assopra vela e irmã assopra a menina. Vendi tudo!")
	elif n % 2 == 1:
		await _talk([
			"nestor", "Jornal, revista, figurinha! Quer ouvir o seu horóscopo?",
			"nestor", "\"Hoje, alguém vai fingir muito mal que esqueceu uma coisa.\"",
			"marina", "Que coisa?",
			"nestor", "Aqui a folha está... rasgada. *rasga a folha*",
		])
		_whisper("c_jornal", "Cochicho: o horóscopo foi rasgado bem na sua vez!")
	else:
		await _say("nestor", "Balão? Que balão? Isto aqui é um... jornal redondo.")


func _talk_mochibu(n: int) -> void:
	SynthAudio.play_sfx("oink")
	if place_key != "rua" or _f("cap5"):
		await _say("mochibu", "Oinc! Uma carta de 1906 pesa pouco e demora muito.")
	elif n == 1:
		await _talk([
			"mochibu", "Oinc! Hoje eu entreguei trinta convites! Todos iguais! Todos para...",
			"mochibu", "...para a lavanderia. A lavanderia vai dar uma festa. Tchau! Oinc!",
		])
		_whisper("c_correio", "Cochicho: trinta convites, e nenhum para você?")
	else:
		await _say("mochibu", "Segredo de correio não se conta. Nem se ele estiver fazendo cócegas.")


# ---------- the square ----------
func _talk_basilio(n: int) -> void:
	if place_key == "praca" and not _f("volta5"):
		if not _f("basilio5"):
			_set_flag("basilio5")
			await _talk([
				"basilio", "Bom dia, Dade! Bom dia, freguesinha! Perdoem a porta fechada: eu só consigo trabalhar depois da última nota.",
				"marina", "E quando é a última nota?",
				"basilio", "Aí é que está. Eles começam, começam... e não terminam! O sax perdeu a voz no meio da frase.",
				"marina", "Então eu vou achar a voz dele!",
			])
		else:
			await _say("basilio", "Sem a última nota eu confundo camomila com capim. É uma questão de saúde." if n % 2 == 0 else "Pergunte à Lola, a moça do sax. Ela sabe onde dói.")
		return
	if _f("cap5"):
		await _say("basilio", "Receita do dia: uma risada antes de dormir. Repetir se necessário.")
	elif _f("ervas5"):
		await _say("basilio", "Água morna, três flores e paciência. A paciência eu não vendo: todo mundo pede e ninguém tem para entregar.")
	else:
		await _talk([
			"marina", "Seu Basílio, a mamãe pediu camomila! É para a barriguinha da Tereza.",
			"basilio", "Está numa destas gavetas. Ontem eu tirei as etiquetas para tirar o pó... e tirei o pó das etiquetas, e as etiquetas voaram.",
			"basilio", "Mas o nariz não esquece! Vá abrindo na ordem que eu disser. Cada gaveta tem o seu cheiro e a sua nota.",
		])
		if not await minigames.play_ervas():
			await _say("basilio", "Atchim! Era pimenta. Acontece com os melhores narizes. Tentamos de novo quando quiser.")
			return
		_set_flag("ervas5")
		await _say("basilio", "Camomila da boa! Três florzinhas numa xícara grande, água morna. Bem fraquinho, como a doutora disse.")
		await _give("cha")
		await _talk([
			"dade", "Quanto é, Seu Basílio?",
			"basilio", "Uma última nota. Já está paga! E feliz an... feliz andança! Feliz andança até em casa!",
			"marina", "Feliz andança?",
			"dade", "É uma expressão de farmacêutico. Vamos, filha!",
		])


func _talk_trio(id: String, n: int) -> void:
	if _f("cap5"):
		match id:
			"lola":
				await _say("lola", "Quando quiser conversar, traga a escaleta. A gente responde.")
			"dodo":
				await _say("dodo", "O contrabaixo fala pouco e ouve muito. Por isso todo mundo conta segredo para ele.")
			_:
				await _say("nico", "Ba-dum... tss! Esse foi de graça.")
		return
	if id == "lola" and GameState.has_item("palheta"):
		await _jam()
		return
	if _f("jam5"):
		match id:
			"lola":
				await _say("lola", "Agora ele não para mais. Acho que o pombo ensinou umas notas.")
			"dodo":
				await _say("dodo", "Dum, dum, dum... Hoje eu ando com os pés de fora e as notas de dentro.")
			_:
				await _say("nico", "A vassourinha varre o tempo. É a única faxina de que eu gosto.")
		return
	if not _f("lola5"):
		_set_flag("lola5")
		await _talk([
			"lola", "*para o Dodô* É ela! ...Quer dizer: oi, menina que eu nunca vi!",
			"dodo", "Disfarça melhor, Lola.",
			"lola", "O meu sax perdeu a palheta! É uma lasquinha de madeira deste tamanhinho. Sem ela, ele só tosse. Quer ouvir? *ffffft*",
			"nico", "A última vez que a gente viu, estava no bico de um pombo de colete.",
			"marina", "Um pombo de colete?",
			"nico", "Ba-dum... tss! Não, é sério. Ele está perto da fonte.",
		])
		return
	match id:
		"lola":
			await _say("lola", "*ffffft* Está vendo? Parece um pneu com saudade.")
		"dodo":
			await _say("dodo", "Contrabaixo sozinho é passeio sem amigo. Bonito, mas ninguém para dizer \"olha ali\".")
		_:
			await _say("nico", "O pombo é aquele, perto da fonte. Ele se veste melhor do que eu.")


func _talk_milton(n: int) -> void:
	if _f("cap5"):
		await _say("milton", "Sobrou milho da festa. Estou ensinando o pombo de colete a esperar a vez.")
		return
	if _f("lola5") and not _f("milho5"):
		_set_flag("milho5")
		await _talk([
			"milton", "Pipoca! Doce, salgada e confusa, que é meio a meio!",
			"marina", "Qual delas um pombo prefere?",
			"milton", "Para pombo? A confusa. Eles mesmos já são.",
		])
		await _give("pipoca")
		await _talk([
			"marina", "Quanto é, Seu Milton?",
			"milton", "Hoje é de graça para quem faz an... para quem faz... perguntas! Hoje é dia de quem faz perguntas!",
		])
		_whisper("c_pipoca", "Cochicho: hoje é dia de quem faz... perguntas?")
		return
	await _say("milton", "Estoura, estoura e nunca reclama. O milho é o vegetal mais animado que existe." if n % 2 == 1 else "Tenho uma encomenda enorme para hoje de tarde. É para uma... reunião de pombos.")


func _talk_pigeon() -> void:
	SynthAudio.play_sfx("cluck")
	if _f("jam5") or GameState.has_item("palheta"):
		await _say("pombo5", "Pru! *ajeita o colete*")
		return
	if not _f("lola5"):
		await _say("pombo5", "Pru. *tem uma lasquinha de madeira no bico e não quer conversa*")
		return
	if not GameState.has_item("pipoca"):
		await _talk([
			"marina", "Ele está com a palheta no bico! Me dá, por favor?",
			"pombo5", "Pru. *que quer dizer não*",
			"marina", "Hmm. Esse aí só negocia em pipoca.",
		])
		return
	GameState.take_item("pipoca")
	_pose("pombo5", "dance")
	await _say("pombo5", "PRUUU! *larga tudo e dança em volta da pipoca*")
	_pose("pombo5", "livre")
	await _give("palheta")
	await _say("marina", "A palheta! Está um pouquinho mordida... mas o sax também deve gostar de pipoca.")


func _jam() -> void:
	GameState.take_item("palheta")
	await _talk([
		"lola", "A minha palheta! *fu-fuuu* Olha, ficou até com sotaque de pombo!",
		"lola", "Sabe o que é o jazz, Marina? É uma conversa: um fala, o outro responde, e ninguém interrompe a risada.",
		"lola", "A gente toca e você responde na ordem. Vamos?",
	])
	if not await minigames.play_jam():
		await _say("lola", "No jazz não existe erro: existe outra música. Quer tentar de novo?")
		GameState.give_item("palheta")
		return
	_set_flag("jam5")
	SynthAudio.play_song("praca")
	for who: String in ["lola", "dodo", "nico"]:
		_pose(who, {"lola": "solo", "dodo": "baixo", "nico": "drum"}[who])
	_pose("basilio", "wave")
	await _talk([
		"basilio", "BRAVO! Bravíssimo! A última nota! Ela existe!",
		"dodo", "Dade, então está combinado: às cinco, na esc... *leva uma cotovelada do contrabaixo*",
		"dade", "Na ESCADA! Ele vai me ajudar com a escada!",
		"nico", "E isto é para a baterista mais nova do bairro. É de arroz e de ritmo.",
	])
	await _give("chocalho")
	await _say("basilio", "Agora sim! Vou abrir a farmácia. Espero vocês lá, entre a hortelã e o relógio.")
	_set_flag("volta5")
	await _moment()


func _talk_girls(id: String, n: int) -> void:
	if _f("cap5"):
		await _say(id, "A Dora ainda está gritando \"surpresa\". Já faz duas horas." if id == "bel" else "Guardar segredo é igual a guardar sorvete. Tem hora para acabar.")
		return
	if id == "bel":
		await _talk([
			"bel", "Marina! A gente não está fazendo nada! NADA!",
			"alice", "E nem cochichando.",
			"marina", "O que é que vocês não estão cochichando?",
			"bel", "Se a gente contar, aí a gente está.",
		] if n % 2 == 1 else ["bel", "Vai, vai, que a sua irmã está esperando! *empurra a Alice no balanço, muito rápido*"])
	else:
		await _say("alice", "Eu não posso abrir a boca hoje. Ordem da Bel. Hmmm-hmmm!" if n % 2 == 1 else "Hmmm! *aponta para a boca, para a Marina, e balança mais alto*")


# ---------- the room ----------
func _castle() -> void:
	if _f("cap5") or _f("t_castelo"):
		await _say("marina", "Aqui já existiu o castelo mais alto do mundo. Durou um minuto. Foi um minuto ótimo.")
		return
	if _f("caiu5"):
		if _f("arruma5"):
			if _holding != "":
				await _say("marina", "Uma coisa de cada vez. Primeiro o que está nas mãos.")
				return
			cast.drop_toy("castelo")
			SynthAudio.play_sfx("shake")
			_set_flag("t_castelo")
			fx_at(Vector3(6.7, 0.4, 5.7))
			await _say("marina", "Peça com peça, tudo na caixa. Castelo desmontado cabe em qualquer lugar.")
			await _count_home()
		return
	if not _f("cha5"):
		await _say("marina", "Quero montar o Castelo Impossível! Mas com esse choro as peças tremem.")
		return
	await _say("marina", "\"Castelo Impossível. De nove a noventa e nove andares.\" Vamos ver quem é impossível!")
	if not await minigames.play_blocos():
		await _say("marina", "Os blocos não têm pressa. Eu volto já.")
		return
	_set_flag("torre5")
	await _moment()
	await _cards([
		{"art": 3, "title": "O castelo mais alto do mundo", "text": "Nove andares, quatro torres e uma bandeira. Marina prendeu a respiração. O castelo também. Foi nessa hora que alguém de fralda virou a esquina do tapete, a toda velocidade."},
	])
	await _crash()


## a baby on the move, a castle, and what had to happen
func _crash() -> void:
	var t: VinylCharacter = _body("tereza")
	if is_instance_valid(t):
		t.mode = "idle"
		var way: Array[Vector3] = [Vector3(4.4, 0.0, 7.6), Vector3(5.6, 0.0, 6.7), Vector3(6.15, 0.0, 6.2)]
		for p in way:
			await _crawl(t, p, 2.1)
	cast.drop_toy("castelo")
	cast.put_toy("castelo", "tombado5", Vector3(6.7, 0.0, 5.7), 0.0, 1.0, 0.0)
	_set_flag("caiu5")
	camera.shake(0.24, 0.5)
	SynthAudio.play_sfx("bonk")
	SynthAudio.play_sfx("shake")
	fx_at(Vector3(6.7, 0.5, 5.7), true)
	_pose("tereza", "laugh")
	marina.mode = "scared"
	marina.mood = "surprised"
	await _wait(1.1)
	marina.mode = "idle"
	marina.mood = "sad"
	await _talk([
		"marina", "O meu castelo...",
		"tereza", "ÊÊÊÊ! *bate palmas*",
		"marina", "Ela... ela está batendo palmas.",
	])
	marina.mood = "normal"
	await _talk([
		"tereza", "Dá! *entrega uma pecinha para a Marina*",
		"marina", "Acho que isso quer dizer: \"faz de novo\".",
		"marina", "Foi o tombo mais bonito que eu já vi. Você tem talento, Tereza.",
	])
	_set_flag("arruma5")
	await _moment()
	await _talk([
		"lise", "Meninas! Passou um furacão por aqui?",
		"marina", "Passou. Ele tem dois dentes.",
		"lise", "Então vamos arrumar antes da aula: cada brinquedo na sua casa. A Tereza ajuda. Do jeito dela.",
	])
	hud.show_toast("Pegue um brinquedo e leve para a casa dele.")


func _crawl(v: VinylCharacter, to: Vector3, speed: float) -> void:
	if not is_instance_valid(v):
		return
	var d: float = Vector2(to.x - v.position.x, to.z - v.position.z).length()
	v.face_toward(to)
	v.is_moving = true
	var tw: Tween = v.create_tween()
	tw.tween_property(v, "position", Vector3(to.x, terrain.get_ground_y(to.x, to.z), to.z), maxf(0.05, d / speed))
	await tw.finished
	if is_instance_valid(v):
		v.is_moving = false


func fx_at(p: Vector3, big: bool = false) -> void:
	if props == null or props.fx == null:
		return
	props.fx.puff(p, 16 if big else 8, Color("#fff6e6"), 1.0 if big else 0.6, 0.7, 4.8 if big else 3.6)
	props.fx.burst(p, 16 if big else 8, [Color("#ff5f7e"), Color("#ffd23f"), Color("#4fc3e8"), Color("#7fd05a")], 1.4 if big else 0.9)


func _homes_done() -> int:
	var n: int = 1 if _f("t_castelo") else 0
	for k: String in TOYS:
		if _f("t_" + k):
			n += 1
	return n


func _pick(k: String) -> void:
	if _holding != "":
		await _say("marina", "Uma coisa de cada vez. Primeiro o que está nas mãos.")
		return
	_holding = k
	cast.drop_toy(k)
	world.call("drop_spot", "br_" + k)
	marina.show_lift_item("#ffd23f", "br_" + k)
	marina.mode = "idle"
	SynthAudio.play_sfx("pop")
	hud.show_toast(str(TOYS[k]["where"]))
	for h: String in HOMES:
		_glint(h)


func _glint(spot: String) -> void:
	for q: Dictionary in Ch1Places.get_place("quarto")["spots"]:
		if str(q["id"]) == spot and props.fx != null:
			props.fx.glint(q["pos"] + Vector3(0.0, 0.35, 0.0), Color("#fff6d0"), true)


## the toy in her arms goes in there, if that is where it lives
func _put_away(home: String) -> void:
	var k: String = _holding
	if str(TOYS[k]["home"]) != home:
		SynthAudio.play_sfx("bad")
		await _say("marina", str(HOMES[home]))
		hud.show_toast(str(TOYS[k]["where"]))
		return
	_holding = ""
	marina.hide_lift_item()
	_set_flag("t_" + k)
	SynthAudio.play_sfx("ok")
	SynthAudio.play_note("bell", SynthAudio.degree([1, 2, 3, 5, 6, 1, 2, 3, 5][clampi(_homes_done() - 1, 0, 8)], 1 if _homes_done() < 6 else 2), 0.5)
	_glint(home)
	await _say("marina", str(TOYS[k]["done"]))
	await _count_home()


func _count_home() -> void:
	var n: int = _homes_done()
	var all: int = TOYS.size() + 1
	if n == 4 and not _f("arteira5"):
		# somebody very small thinks that a box is for taking things out
		_set_flag("arteira5")
		if _f("t_bola"):
			_set_flag("t_bola", false)
			_drop_toy("bola")
			fx_at(TOYS["bola"]["at"] + Vector3(0.0, 0.3, 0.0))
			SynthAudio.play_sfx("hop")
			_pose("tereza", "laugh")
			await _talk([
				"tereza", "Dá! *tira a bola da caixa e joga longe*",
				"marina", "Tereza! Era para PÔR na caixa!",
				"tereza", "ÊÊÊ!",
			])
			_pose("tereza", "idle")
			n -= 1
	if n < all:
		hud.show_toast(I18n.t("%d de %d no lugar!") % [n, all])
		return
	var t: VinylCharacter = _body("tereza")
	if is_instance_valid(t):
		t.visible = false
	await _talk([
		"marina", "Pronto! Tudo no lugar!",
		"marina", "...Falta alguém. Cadê a Tereza?",
	])
	hud.show_toast("Alguém está rindo dentro de alguma coisa...")
	props.shake("cesto", 0.07, 1.2)


func _peekaboo() -> void:
	SynthAudio.play_sfx("pop")
	props.shake("cesto", 0.09, 0.8)
	var t: VinylCharacter = _body("tereza")
	if is_instance_valid(t):
		t.position = Vector3(4.1, 0.24, 8.3)
		t.visible = true
		t.mode = "laugh"
		t.face_toward(marina.position)
	fx_at(Vector3(4.1, 0.7, 8.3))
	await _talk([
		"tereza", "ACHÔ! *com uma meia na cabeça*",
		"marina", "Você estava com as meias! Nem todo mundo tem casa certa... A sua é aqui, com a gente.",
	])
	_set_flag("quarto5")
	_set_flag("uniforme5")
	await _moment()
	await _say("lise", "Que quarto lindo! Dá até pena de usar.")
	await _say("lise", "E você já está de uniforme! Hoje a aula é... é uma aula normal. Normalíssima. *pisca para ninguém*")
	await _give("mochila")
	await _say("marina", "Ela ainda não falou nada... Será que todo mundo esqueceu?")
	hud.show_toast("O papai está esperando na sala para ir à escola.")


# ---------- things ----------
func _touch(id: String) -> void:
	if id.begins_with("br_"):
		await _pick(id.substr(3))
		return
	if _holding != "" and HOMES.has(id):
		await _put_away(id)
		return
	var n: int = GameState.inc_talk("p_" + id)
	match id:
		# at home
		"piano":
			for q: Array in [[0.0, 67], [0.16, 71], [0.32, 74], [0.5, 78]]:
				get_tree().create_timer(maxf(0.01, q[0])).timeout.connect(SynthAudio.play_note.bind("pno", q[1], 0.6))
			await _say("marina", "O piano do papai. Se a gente aperta quatro notas de uma vez, ele fica pensativo." if n % 2 == 1 else "As teclas pretas são as notas que pensam antes de falar.")
		"estante":
			await _say("marina", "Os discos da casa! Neste aqui tem um homem com as bochechas do tamanho de dois balões." if n % 2 == 1 else "Uma foto minha voando num avião de bambu... Ninguém acredita, mas está aqui.")
		"chaleira":
			await _say("marina", "A chaleira só assobia quando está feliz. Ou quando a água ferve." if not _f("cha5") else "A chaleira merece uma medalha.")
		"geladeira":
			if _f("cap5"):
				await _say("marina", "Na geladeira: bolo, bolo, um pé de alface e bolo.")
			else:
				await _say("marina", "Tem um bilhete: \"NÃO ABRIR A CAIXA AZUL. Assinado: mamãe.\" E embaixo: \"NEM VOCÊ, DADE.\"")
				_whisper("c_geladeira", "Cochicho: há uma caixa azul na geladeira!")
		"cafe":
			await _say("marina", "Pão, geleia e uma cadeirinha alta toda suja de banana. A banana foi feliz.")
		"telefone":
			if _f("cap5"):
				await _say("marina", "Alô? Vovô João? Não, já pode falar normal!")
			elif n == 1:
				await _talk([
					"marina", "Trriiim! Alô?",
					"vovo", "Alô, Lise? A que horas é para a gente se escond... Marina?! Eu... é engano! Aqui é da... padaria!",
					"marina", "Vovô João?",
					"vovo", "Não! Quer dizer, padeiro João! Tchau!",
				])
				_whisper("c_telefone", "Cochicho: o padeiro João tem a voz do vovô!")
			else:
				await _say("marina", "Tu, tu, tu... O padeiro João não atende mais.")
		"sofa":
			await _say("marina", "Embaixo da almofada tem dois lápis, uma uva-passa e o mês de março." if n % 2 == 1 else "A Safira diz que este sofá é dela. Tem até assinatura, com as unhas.")
		# the room
		"berco":
			if _f("berco5") and not _f("movel5"):
				await _mobile()
			else:
				await _say("marina", "O móbile gira sozinho quando ninguém está olhando. Eu já vi, de olho fechado.")
		"casinha":
			await _say("marina", "Na casinha de boneca mora uma família inteira. Todos muito quietos, muito bem penteados.")
		"roupeiro":
			if _f("cap5"):
				await _say("marina", "Agora só tem roupa. E um restinho de papel brilhante.")
			else:
				await _say("marina", "\"NÃO ABRIR, MARINA.\" ...Com o meu nome e tudo! Que bilhete mais educado e mais suspeito.")
				_whisper("c_roupeiro", "Cochicho: o armário também sabe de alguma coisa!")
		"cama":
			await _say("marina", "A minha cama já foi navio, nave e carro alegórico. Hoje ela é cama. Está de folga.")
		"livros":
			await _say("marina", "\"A menina que seguiu o vento\". Parece que eu já li este... por dentro.")
		"mesinha":
			await _say("marina", "Lápis de todas as cores e um desenho da família. A Tereza é a que tem mais boca.")
		"caixa":
			await _say("marina", "A caixa dos brinquedos. No fundo dela mora um botão que ninguém sabe de onde veio.")
		"cesto":
			if _homes_done() >= TOYS.size() + 1 and not _f("quarto5"):
				await _peekaboo()
			else:
				await _say("marina", "O cesto das meias. Aqui elas entram em dupla e saem sozinhas.")
		"castelo5":
			await _castle()
		# the street
		"semaforo", "semaforo2":
			await _crossing()
		"vit_pao":
			if npcs.has("cida"):
				await _talk_npc("cida")
			else:
				await _say("marina", "Hmmm... Nem fechada a padaria para de cheirar a festa." if _f("uniforme5") else "Pão quentinho!")
		"vit_livros":
			await _say("marina", "Na vitrine tem um livro sobre o vento, um sobre Paris e um sobre o mar. Já estive em todos.")
		"vit_discos":
			await _say("marina", "Discos! O papai diz que o risquinho do disco é o disco limpando a garganta." if n % 2 == 1 else "Esse disco tem dois robôs na capa... Eles me lembram alguém de um sonho.")
		"vit_brinquedos":
			await _say("marina", "Uma nave, uma pipa e um porquinho de corda! O porquinho piscou. Eu vi.")
		"orelhao":
			if n == 1 and not _f("cap5"):
				await _talk([
					"marina", "Trriiim! Um orelhão tocando? Alô?",
					"dani", "Otto, eu me perdi, mas é de propósito: assim ninguém desconfia. Que horas é a s... Alô? Quem fala?",
					"marina", "Tia Dani?!",
					"dani", "Tu, tu, tu! *disse a Tia Dani, com a boca*",
				])
				_whisper("c_orelhao", "Cochicho: a Tia Dani imita telefone muito mal!")
			else:
				await _say("marina", "Um telefone que mora na rua. Deve ouvir cada história...")
		"correio":
			if npcs.has("mochibu"):
				await _talk_npc("mochibu")
			else:
				await _say("marina", "A caixa amarela do correio. Está vazia: tudo o que tinha para chegar, chegou.")
		"jornais":
			if npcs.has("nestor"):
				await _talk_npc("nestor")
			else:
				await _say("marina", "\"Volto já.\" Até as notícias foram embora.")
		"ponto":
			await _say("marina", "Aqui passa o ônibus 7, que vai até o fim da cidade e volta para contar." if n % 2 == 1 else "O banco do ponto é o melhor lugar para ver a cidade passar.")
		# the pharmacy
		"gavetas":
			if _f("ervas5"):
				await _say("marina", "Camomila, melissa, hortelã... Agora eu sei onde mora cada cheiro.")
			else:
				await _talk_npc("basilio")
		"potes":
			await _say("marina", "Potes com nomes compridos. Este aqui diz \"Coragem em pó\". Está quase no fim!" if n % 2 == 1 else "\"Saudade, em gotas\". \"Riso, a granel\". O Seu Basílio pensa em tudo.")
		"balancona":
			if _f("cap5"):
				await _say("marina", "A balança mostra o meu peso e mais um pedaço de bolo.")
			else:
				await _talk([
					"marina", "Esta balança dá um papelzinho com a sorte! \"Trinta chapéus, uma coroa, muitas velas.\" Isso não é sorte, é uma lista!",
					"basilio", "Me dê isso aqui! Digo... que sorte mais desorganizada!",
				])
				_whisper("c_balanca", "Cochicho: a sua sorte veio com lista de compras!")
		# the square
		"fonte5":
			if npcs.has("pombo5") and _f("lola5") and not _f("jam5") and not GameState.has_item("palheta"):
				await _talk_pigeon()
			else:
				await _say("marina", "A fonte conta sempre a mesma história, mas nunca com as mesmas gotas.")
		"balanco":
			if npcs.has("bel"):
				await _talk_npc("bel")
			else:
				SynthAudio.play_sfx("wind")
				await _say("marina", "Balanço vazio balança mais devagar." if _f("uniforme5") else "Mais alto! Daqui dá para ver o ano que vem!")
		"escorrega":
			await _say("marina", "Subir leva dez degraus. Descer leva um \"iupi\".")
		"gira":
			await _say("marina", "Depois do gira-gira, quem continua girando é a praça.")
		"bandeira":
			if _f("cap5"):
				await _say("marina", "A bandeira ainda tem um pouquinho de confete.")
			else:
				await _say("marina", "Um balão escapou pela janela da escola! E uma voz disse: \"Pega! Pega, que ela vem de tarde!\"")
				_whisper("c_balao", "Cochicho: alguém está perdendo balões na escola!")
		# the school
		"escaninhos":
			await _say("marina", "O meu armarinho é o que tem um adesivo de gatinha. Dentro tem um chapéu de festa... Que nem era meu!")
		"lousa":
			await _say("marina", "Cada letra tem uma cor. A letra torta é da Dora: eu conheço.")
		"bolo5":
			await _candles()
		"presentes":
			await _open_present()
		"doces":
			await _say("marina", "Brigadeiro! Um para mim, um para a Tereza... um para mim, da parte da Tereza.")


## the button, the wait, the green man
func _crossing() -> void:
	if _f("verde5"):
		await _say("marina", "Bonequinho verde! Olho para um lado, olho para o outro... e vou!")
		return
	SynthAudio.play_sfx("tick")
	if GameState.talked("p_semaforo") + GameState.talked("p_semaforo2") <= 1:
		await _say("marina", "Apertei! Agora é esperar. Esperar é a parte mais comprida da rua.")
	await cast.stop_traffic()
	_set_flag("verde5")
	props.refresh()
	SynthAudio.play_sfx("ok")
	hud.show_toast("Bonequinho verde: pode atravessar!")


## she went away from the crossing: the cars may go on
func crossing_over() -> void:
	if _f("verde5"):
		_set_flag("verde5", false)
		props.refresh()
		cast.free_traffic()


# ---------- the surprise ----------
func _surprise() -> void:
	await _wait(0.5)
	await _say("marina", "Oi? Professora Luísa? Está tão escuro... Será que é feriado?")
	await _say("alice", "Hmmm-hmmm!")
	await _say("bel", "Shhhhh!")
	await _say("marina", "Quem fez \"shh\"?")
	await _say("tereza", "Dá!")
	await _say("lise", "Tereza, ainda nã... Ah, AGORA! JÁ!")
	_set_flag("surpresa5")
	marina.mode = "scared"
	marina.mood = "surprised"
	await _moment()
	marina.mode = "scared"
	SynthAudio.play_sfx("egg")
	# the whole room at once: the camera steps back, everybody waves and it rains paper
	_cheer(true)
	camera.focus_on(Vector3(8.6, 0.0, 6.6), 36.0)
	_confetti()
	await hud.say("dora", "SURPREEESA!")
	await _wait(0.6)
	await _cards([
		{"art": 5, "title": "SURPRESA!", "text": "Acendeu a luz, e estava todo mundo ali. TODO MUNDO! Quem tinha cochichado, quem tinha disfarçado, quem tinha jurado que era só quinta-feira. Ninguém tinha esquecido. Só estava difícil de guardar."},
	])
	camera.resume_follow()
	_cheer(false)
	marina.mode = "idle"
	marina.mood = "happy2"
	await _talk([
		"marina", "Vocês... Vocês LEMBRARAM!",
		"bel", "Lembrar foi fácil. Difícil foi fingir!",
		"cecilia", "Toma! Eu fiz a coroa com papel de pão. Tem cheiro de festa.",
	])
	await _give("coroa")
	GameState.take_item("coroa")
	_set_flag("coroa5")
	marina.wear(VinylCharacter.marina_look())
	SynthAudio.play_sfx("lift")
	await _say("luisa", "Hoje a matéria é aniversário. E vale nota! Quem puxa a dança das estátuas?")
	hud.show_toast("Fale com o Nico, o baterista, para começar a dança!")


## everybody turns to her with their arms up, and then each one goes back to what they were doing
func _cheer(on: bool) -> void:
	for id: String in npcs:
		var v: VinylCharacter = npcs[id] as VinylCharacter
		if not is_instance_valid(v) or id in ["lola", "dodo", "nico", "tereza", "mingau", "safira"]:
			continue
		if on:
			v.set_meta("was", [v.mode, v.target_yaw])
			v.mode = "dance" if id in ["bel", "alice", "cecilia", "yumi", "dora"] else "wave"
			v.target_yaw = atan2(marina.position.x - v.position.x, marina.position.z - v.position.z)
		elif v.has_meta("was"):
			v.mode = v.get_meta("was")[0]
			v.target_yaw = v.get_meta("was")[1]
			v.remove_meta("was")


func _confetti() -> void:
	for k in 9:
		if not is_inside_tree() or place_key != "escola":
			return
		fx_at(Vector3(3.6 + fmod(float(k) * 3.7, 10.4), 1.3 + 0.12 * float(k % 4), 3.6 + fmod(float(k) * 2.6, 6.8)), true)
		await _wait(0.16)


func _party_talk(id: String) -> void:
	var n: int = GameState.inc_talk("f_" + id)
	match id:
		"nico", "lola", "dodo":
			await _statue_dance(id)
		"dade":
			await _say("dade", "Eu sou um ator, filha! \"Quinta-feira!\" Viu que naturalidade?" if n % 2 == 1 else "A sacola azul? Era a língua de sogra. Quarenta línguas de sogra.")
		"lise":
			if _f("estatuas5") and not _f("velas5"):
				await _say("lise", "Vem, filha! As velas não sabem esperar.")
			else:
				await _say("lise", "Quando você perguntou se eu estava esquecendo alguma coisa... quase chorei no lanche.")
		"tereza":
			await _say("tereza", "ÊÊÊ! *tem confete na bochecha, no pé e na fralda*")
		"mingau", "safira":
			SynthAudio.play_sfx("meow")
			await _say("mingau", "Miau. *o laço foi ideia dos outros*")
		"vovo":
			await _say("vovo", "Eu fui um ótimo padeiro, não fui? Passei a vida inteira me preparando para esse telefonema." if n % 2 == 1 else "Trouxe um pouquinho de vento da vila, no bolso. É para ajudar nas velas.")
		"celeste":
			await _say("celeste", "O colar está aqui, quietinho. Hoje ninguém precisa viajar no tempo: o melhor dia é este." if n % 2 == 1 else "Eu guardo segredos desde 1900 e pouco. Este foi o mais difícil.")
		"otto":
			if _f("presente5"):
				await _photo()
			else:
				await _say("otto", "Surpresa! ...Já foi? Eu estava com a tampa na lente! Tudo bem: a foto grande é no final.")
		"dani":
			await _say("dani", "Eu cheguei cedo! Me perdi para o lado certo." if n % 2 == 1 else "A festa tem roteiro: dança, vela, presente, foto. E um roteiro reserva: dança de novo.")
		"basilio":
			await _say("basilio", "Pendurei na porta: \"Felicidade, uma dose, volto já\". Que tal o brigadeiro? É o único remédio que eu tomo sem fazer careta.")
		"cida":
			await _say("cida", "Sete camadas de PÃO, eu disse! E você me olhando com essa carinha... Quase caí dentro da massa.")
		"nestor":
			await _say("nestor", "Extra! Extra! \"Menina entra em sala escura e sai com uma coroa!\" Já deixei a página pronta.")
		"milton":
			await _say("milton", "A reunião dos pombos era isto aqui! Pipoca confusa para todos!")
		"mochibu":
			SynthAudio.play_sfx("oink")
			await _say("mochibu", "Oinc! Tem um pacote para você na pilha dos presentes. Foi a entrega mais demorada da minha carreira.")
		"luisa":
			await _say("luisa", "Nota dez em cochicho para a turma toda. Nota onze para você, em paciência." if n % 2 == 1 else "Eu falei \"a geografia de uma mesa\". Ninguém percebeu?")
		"bel":
			await _say("bel", "A gente treinou a palavra a semana inteira! A Dora ensaiou até dormindo.")
		"alice":
			await _say("alice", "Eu quase contei no recreio! Comi dois lanches para ficar de boca cheia.")
		"cecilia":
			await _say("cecilia", "A coroa ficou torta para o lado certo. Rainha de verdade usa torto.")
		"yumi":
			await _say("yumi", "Eu dobrei cem passarinhos de papel. Noventa e nove estão no teto. Um saiu para passear.")
		"dora":
			SynthAudio.play_sfx("pop")
			await _say("dora", "SURPRESAAA! ...Desculpa. Não consigo mais parar.")


## stop when the music stops
func _statue_dance(id: String) -> void:
	if _f("estatuas5"):
		match id:
			"nico":
				if not await _ask("nico", "Mais uma dança das estátuas?", "Vamos!", "Agora não"):
					return
			"lola":
				await _say("lola", "Essa última nota foi sua. A gente só segurou o microfone.")
				return
			_:
				await _say("dodo", "Às cinco, na ESCADA. Eu nunca vou esquecer essa.")
				return
	else:
		await _talk([
			"nico", "Dança das estátuas! Enquanto a música toca, todo mundo dança. Quando ela para...",
			"dora", "SURPRESA!",
			"nico", "...ninguém se mexe. Nem um fio de cabelo.",
		])
	if _statues == null:
		_statues = StatueDance.new()
		_statues.hud = hud
		add_child(_statues)
	_statues.marina = marina
	_statues.fx = props.fx
	_statues.guests = []
	for k: String in ["bel", "alice", "cecilia", "yumi", "dora", "dade", "otto", "vovo", "celeste", "dani"]:
		if is_instance_valid(npcs.get(k, null)):
			_statues.guests.append(npcs[k])
	await _statues.run()
	if _f("estatuas5"):
		return
	_set_flag("estatuas5")
	await _talk([
		"otto", "Eu sou... uma estátua... com cãibra...",
		"bel", "A Marina ganhou! A Marina virou pedra!",
		"lise", "Gente, as velas! Vem, filha, para a mesa do bolo!",
	])
	hud.show_toast("O bolo está esperando por você!")


func _candles() -> void:
	if _f("velas5"):
		await _say("marina", "Só mais uma fatia. A fatia do lado da fatia.")
		return
	if not _f("estatuas5"):
		await _say("marina", "Sete camadas de pão... Então era você! O bolo é depois da dança: a Dora já está na pista.")
		return
	SynthAudio.play_song("ninar")
	await _talk([
		"lise", "Faz um pedido, filha.",
		"marina", "Este ano eu já fui atrás do vento, já viajei no sonho, no tempo e no mar...",
		"marina", "Então eu peço que... Não! Pedido não se conta. Nem cochichando.",
	])
	marina.face_toward(Vector3(8.6, 0.0, 6.5))
	marina.mode = "sopra"
	SynthAudio.play_sfx("wind")
	await _wait(0.9)
	_set_flag("velas5")
	cast.drop_toy("bolo")
	cast.put_toy("bolo", "bolo5b", Vector3(8.6, 0.35, 6.5), 0.0, 1.0, 0.0)
	fx_at(Vector3(8.6, 1.3, 6.5))
	await _wait(0.5)
	marina.mode = "idle"
	await _cards([
		{"art": 6, "title": "Um sopro de duas irmãs", "text": "Marina soprou. A Tereza soprou junto, com mais cuspe do que vento. As velas se apagaram todas de uma vez e, por um segundo, ficou tão quietinho que quase deu para ouvir o pedido."},
	])
	SynthAudio.play_song("surpresa")
	for k: String in npcs:
		if is_instance_valid(npcs[k]) and not k in ["lola", "dodo", "nico", "tereza"]:
			(npcs[k] as VinylCharacter).mode = "wave"
	SynthAudio.play_sfx("egg")
	await _say("dora", "Agora os presentes! ...Isso não era surpresa, né?")
	hud.show_toast("Os presentes estão ao lado do palco.")


func _open_present() -> void:
	if _f("presente5"):
		await _say("marina", "Papel, fita, papel, fita... A Safira já escolheu o presente dela: a caixa.")
		return
	if not _f("velas5"):
		await _say("marina", "Quantos pacotes! Tem um embrulhado em papel bem antigo, com um selo esquisito... Depois das velas!")
		return
	await _say("marina", "Este não tem nome. Só um selo de 1906 e um barbante de relojoeiro...")
	await _give("aviaozinho")
	_set_flag("presente5")
	await _talk([
		"marina", "\"Para a menina que sabia o caminho de casa. Parabéns, com um pouco de atraso. S. D.\"",
		"celeste", "Ora, vejam. Ele sempre foi pontual. O correio é que não.",
		"marina", "Obrigada, Seu Alberto... Ele voa de verdade!",
		"otto", "FOTO! Todo mundo junto, antes que o bolo acabe!",
	])
	hud.show_toast("Fale com o Tio Otto para tirar a foto!")


func _photo() -> void:
	if _f("cap5"):
		await _say("otto", "Revelei a foto. Saiu todo mundo! Até o meu dedo, que faz parte da família.")
		return
	if not await _ask("otto", "Todos prontos para a foto?", "Xis!", "Só mais um brigadeiro"):
		return
	await _talk([
		"dani", "Otto. A tampa.",
		"otto", "Ahá! Desta vez eu conferi ANTES! ...Ela estava. Obrigado.",
	])
	for k: String in npcs:
		if is_instance_valid(npcs[k]):
			(npcs[k] as VinylCharacter).face_toward(Vector3(20.0, 0.0, 20.0))
	SynthAudio.play_sfx("clank")
	SynthAudio.play_song("ninar")
	await _cards([
		{"art": 7, "title": "Todo mundo na foto", "text": "Saiu todo mundo, até o dedo do Tio Otto. De noite, em casa, a Tereza dormiu agarrada ao chocalho. Marina chegou bem pertinho e cochichou uma coisa que só irmã pode ouvir. E a Safira, na janela, fingiu que não escutou."},
	])
	_set_flag("cap5")
	var mins: int = maxi(1, int(GameState.play_time / 60.0))
	var choice: int = await hud.show_end_card(
		mins,
		GameState.egg_count(),
		GameState.TOTAL_EGGS,
		"Fim do Capítulo 5",
		"Marina curou uma barriguinha, conversou em jazz, viu um castelo cair rindo e descobriu que quem cochicha, às vezes, só está guardando um presente.",
		"Passear pelo bairro"
	)
	if choice == 1:
		hud.title_requested.emit()
	else:
		busy = false
		_travel("casa", "start")
