extends Node
## Persistent multi-chapter progress (Chapters 1 to 5), inventory, quest flags, 10 secrets/chapter, and contextual hints.

signal inventory_changed()
signal flag_changed(key: String, value: Variant)
signal item_received(item_id: String, amount: int)
signal egg_found(egg_id: String, total: int)

const SAVE_PATH: String = "user://marina_cap1_v2.save"
const TOTAL_EGGS: int = 10
const CHAPTERS: int = 5

const ITEM_ORDER: Array[String] = [
	# Chapter 1
	"laranja", "machadinha", "toras", "broinha", "bolinho",
	"pena", "lanterna", "lanternaacesa", "concha", "penaazul", "carta",
	# Chapter 2
	"manivela", "mola", "cilindro", "estrela", "frutabolha", "disco", "paoestrela",
	# Chapter 3
	"colar", "relogio", "pedra", "croissant", "sardinha", "chapeu",
	"encomenda", "foto", "lampada", "bilhete", "verniz", "corda", "seda",
	# Chapter 4
	"cartela", "agua", "banana", "dende", "acaraje", "lente", "fita", "oculos",
	"medalha", "baquetas", "verso", "passagem",
	"pic_coco", "pic_manga", "pic_caja", "pic_umbu", "pic_mangaba", "pic_cacau",
	# Chapter 5
	"listinha", "pipoca", "palheta", "chocalho", "cha", "mochila", "coroa", "aviaozinho",
]

const ITEMS: Dictionary = {
	# ---- Chapter 1 ----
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
	"carta": {"name": "Carta da mamãe", "desc": "\"A sua irmãzinha Tereza aprendeu a rir. Traga muitas histórias, que ela já está esperando.\" Eu já sei de cor.", "color": "#ff8f9c"},
	# ---- Chapter 2: O sonho das estrelas ----
	"frutabolha": {"name": "Frutas-bolha", "desc": "Uma fruta que flutua. Se eu soltar, ela sobe! O Seu Parafuso quer três, a Pernalta quer uma.", "color": "#8ef0ff"},
	"disco": {"name": "Disquinho do Groove", "desc": "O groove da banda do Tum-Tum, gravado num disquinho. Onde toca, abre porta e acende luz.", "color": "#ff7ff0"},
	"paoestrela": {"name": "Pão-estrela", "desc": "Quentinho e brilhante. Tem gosto de domingo.", "color": "#ffd25a"},
	"manivela": {"name": "Manivela", "desc": "A manivela da caixinha. Gira pra frente, nunca na direção do bigode.", "color": "#f4c24f"},
	"mola": {"name": "Mola de ouro", "desc": "A mola que guarda a corda da caixinha. Ficou bem calminha depois da meditação.", "color": "#ffe066"},
	"cilindro": {"name": "Cilindro de música", "desc": "O cilindro com os pininhos que tocam a canção da mamãe.", "color": "#e8b44c"},
	"estrela": {"name": "Estrela da tampa", "desc": "A estrelinha que fica em cima da caixinha. Ela brilha no escuro.", "color": "#fff29a"},
	# ---- Chapter 3: O colar do tempo (Paris 1906) ----
	"colar": {"name": "Colar da vovó", "desc": "Um colar antigo com um relojinho gravado atrás. Ainda falta a pedrinha azul.", "color": "#e8b44a"},
	"croissant": {"name": "Croissant", "desc": "Quentinho e folhado, direto do Café Margot.", "color": "#e6a44e"},
	"sardinha": {"name": "Sardinha", "desc": "Fresquinha do Sena. Tem uma gaivota me seguindo, com cara de quem negocia.", "color": "#7fb0d6"},
	"chapeu": {"name": "Chapéu amassado", "desc": "Um chapéu panamá amassado com charme. É do inventor que voa!", "color": "#f2e2be"},
	"encomenda": {"name": "Encomenda", "desc": "Um pacotinho amarrado com barbante do relojoeiro Maurice.", "color": "#d4a674"},
	"foto": {"name": "Foto antiga", "desc": "Uma foto da Exposição de 1900: uma menina de fita verde com o colar brilhando.", "color": "#e8d8be"},
	"lampada": {"name": "Lâmpada elétrica", "desc": "A novidade do século! Brilha firme mesmo no vento.", "color": "#ffe88a"},
	"bilhete": {"name": "Bilhete de metrô", "desc": "Um bilhete para o trem subterrâneo até Montmartre.", "color": "#7fc4a2"},
	"verniz": {"name": "Verniz da Berta", "desc": "Deixa tudo mais firme, mais liso e com cheiro de quadro novo.", "color": "#58a6e8"},
	"corda": {"name": "Corda de piano", "desc": "Fina e fortíssima. Foi um fá sustenido.", "color": "#d6dce6"},
	"seda": {"name": "Seda da Mimi", "desc": "Leve como um segredo. Sobrou de uma saia de dançar.", "color": "#ff9ec2"},
	"pedra": {"name": "Pedra da hora azul", "desc": "Tem a cor do céu quando o dia já foi e a noite ainda não chegou.", "color": "#5894f0"},
	"relogio": {"name": "Relógio mágico", "desc": "Um relógio de pulso que sabe a hora de voltar para casa.", "color": "#ffd23f"},
	# ---- Chapter 4: O mar da Bahia ----
	"cartela": {"name": "Cartela dos sabores", "desc": "Seis sabores da Bahia, seis carimbos. Quem completa, nada feito golfinho.", "color": "#38b8c9"},
	"pic_coco": {"name": "Picolé de coco", "desc": "Tem gosto de praia com sombra.", "color": "#fffaf0"},
	"pic_manga": {"name": "Picolé de manga", "desc": "Escorre até o cotovelo. É assim que se sabe que é bom.", "color": "#ffa83a"},
	"pic_caja": {"name": "Picolé de cajá", "desc": "Azedinho, depois doce, depois azedinho. Ele não decide.", "color": "#ffd23f"},
	"pic_umbu": {"name": "Picolé de umbu", "desc": "Tem gosto de chuva num lugar onde quase não chove.", "color": "#b8d86a"},
	"pic_mangaba": {"name": "Picolé de mangaba", "desc": "Cremoso feito um segredo de fruta.", "color": "#f7b08a"},
	"pic_cacau": {"name": "Picolé de cacau", "desc": "Era isto que o chocolate era quando criança.", "color": "#8a5034"},
	"agua": {"name": "Água de coco", "desc": "Geladinha, com canudo e guarda-sol. Mata a sede até de quem mora no mar.", "color": "#8ab84a"},
	"banana": {"name": "Penca de bananas", "desc": "\"Criança e macaco nunca recusam\", disse a Dona Zefa.", "color": "#ffd84a"},
	"dende": {"name": "Azeite de dendê", "desc": "Cor de pôr do sol. É para a Dona Jacira, lá no Pelourinho.", "color": "#ee7a2a"},
	"acaraje": {"name": "Acarajé", "desc": "Frio, que aqui quer dizer sem pimenta. O Tio Otto acha que é valente.", "color": "#c9762c"},
	"lente": {"name": "Tampa da câmera", "desc": "Com marquinhas de dentes bem pequenininhos.", "color": "#4a525c"},
	"fita": {"name": "Fita do Bonfim", "desc": "Três nós, três pedidos. Quando ela cair sozinha, acontece.", "color": "#ff5f7e"},
	"oculos": {"name": "Óculos de natação", "desc": "Para ver o fundo do mar sem ele entrar nos olhos.", "color": "#ffc93a"},
	"medalha": {"name": "Medalha", "desc": "Metade minha, metade da Iara. Brilha igual dos dois lados.", "color": "#ffc93a"},
	"baquetas": {"name": "Baquetas", "desc": "\"Quando a saudade bater, bata de volta\", disse o Mestre Tião.", "color": "#e0b878"},
	"verso": {"name": "Verso do caminho", "desc": "Se o coqueiro se curva, eu me curvo também; se há três fitas na estaca, é ali que convém; se o bem-te-vi canta, eu vou com o cantar; e o bambu faz um túnel pra gente passar.", "color": "#fff0cc"},
	"passagem": {"name": "Passagens", "desc": "Três assentos, um deles na janela. O meu!", "color": "#4fc3e8"},
	# ---- Chapter 5: O dia dos cochichos ----
	"listinha": {"name": "Listinha da mamãe", "desc": "Camomila, bem fraquinha, como a pediatra ensinou. E embaixo, riscado três vezes: \"não contar para a Mar...\"", "color": "#fff0cc"},
	"pipoca": {"name": "Pipoca confusa", "desc": "Metade doce, metade salgada. Os pombos aprovam.", "color": "#fff2c8"},
	"palheta": {"name": "Palheta do sax", "desc": "Uma lasquinha de madeira que guarda uma voz inteira. Um pouquinho mordida.", "color": "#e8c48a"},
	"chocalho": {"name": "Chocalho", "desc": "De arroz e de ritmo. O Nico mandou para a baterista mais nova do bairro.", "color": "#4fc3e8"},
	"cha": {"name": "Chá de camomila", "desc": "Três florzinhas numa xícara grande. Cheira a colo.", "color": "#ffe27a"},
	"mochila": {"name": "Mochila", "desc": "Caderno, estojo, lanche. E um bilhete da mamãe: \"Boa... quinta-feira!\"", "color": "#ff7a5a"},
	"coroa": {"name": "Coroa de papel", "desc": "De papel de pão e de verdade. A Cecília fez torta para o lado certo.", "color": "#ffd23f"},
	"aviaozinho": {"name": "Aviãozinho de bambu", "desc": "\"Para a menina que sabia o caminho de casa. Parabéns, com um pouco de atraso. S. D.\"", "color": "#e8d8be"},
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


static func save_path_for(ch: int) -> String:
	match ch:
		2:
			return "user://marina_cap2_v1.save"
		3:
			return "user://marina_cap3_v1.save"
		4:
			return "user://marina_cap4_v1.save"
		5:
			return "user://marina_cap5_v1.save"
		_:
			return SAVE_PATH


static func start_place_for(ch: int) -> String:
	match ch:
		2:
			return "cratera"
		3:
			return "sotao"
		4:
			return "barra"
		5:
			return "casa"
		_:
			return "vila"


static func start_pos_for(ch: int) -> Vector3:
	match ch:
		2:
			return Vector3(11.0, 0.0, 10.6)
		3:
			return Vector3(6.6, 0.0, 6.6)
		4:
			return Vector3(13.2, 0.0, 12.0)
		5:
			return Vector3(8.2, 0.0, 4.6)
		_:
			return Vector3(7.6, 0.0, 5.3)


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


## the hour when everybody has gone somewhere and nobody says where (chapter 5)
static func all_gone(f: Dictionary) -> bool:
	return bool(f.get("uniforme5", false)) and not bool(f.get("cap5", false))


## the song of each place, which changes with what has already happened there
func get_music_for_place(place_key: String) -> String:
	match place_key:
		"vila":
			return "festa" if has_flag("final") else "vila"
		"colina":
			return "title" if has_flag("final_pico") else "colina"
		"cratera":
			return "voo" if has_flag("cap2") else "cratera"
		"feira":
			return "feira" if has_flag("groove") else "feira0"
		"piramide":
			return "piramide" if has_flag("festa") else "piramide0"
		"bagatelle":
			return "aurora" if has_flag("envernizado") and not has_flag("cap3") else "bagatelle"
		"pelourinho":
			return "olodum" if has_flag("festa") else "pelourinho"
		"raia":
			return "prova"
		"rua", "praca":
			if all_gone(flags):
				return "balada"
			if place_key == "praca":
				return "praca" if has_flag("jam5") else "praca0"
		"escola":
			return "surpresa" if has_flag("surpresa5") else ""        # the lights are off, and everybody holds their breath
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


func ch2_installed_count() -> int:
	var c: int = 0
	for k in ["manivela", "mola", "cilindro", "estrela"]:
		if has_flag("inst_" + k):
			c += 1
	return c


func ch3_parts_count() -> int:
	var c: int = 0
	for k in ["verniz", "corda", "seda"]:
		if has_item(k) or has_flag("p_" + k):
			c += 1
	return c


## how many of the six flavours of Bahia are already stamped on the card
func ch4_stamps() -> int:
	var c: int = 0
	for k in ["coco", "manga", "caja", "umbu", "mangaba", "cacau"]:
		if has_flag("s_" + k):
			c += 1
	return c


func get_hint() -> String:
	if chapter == 5:
		return _get_hint_ch5()
	if chapter == 4:
		return _get_hint_ch4()
	if chapter == 2:
		return _get_hint_ch2()
	if chapter == 3:
		return _get_hint_ch3()
	return _get_hint_ch1()


func _get_hint_ch5() -> String:
	if has_flag("cap5"):
		return "Que dia! Ainda tem gente para abraçar e cochicho para descobrir."
	if has_flag("presente5"):
		return "O Tio Otto está com a câmera na mão. Acho que é a hora da foto!"
	if has_flag("velas5"):
		return "Os presentes estão ao lado do palco. Tem um com um selo muito antigo..."
	if has_flag("estatuas5"):
		return "As velas estão acesas! O bolo está no meio do salão."
	if has_flag("surpresa5"):
		return "O Nico, lá no palco, vai puxar a dança das estátuas!"
	if has_flag("uniforme5"):
		return "A escola fica do outro lado da praça. Será que ninguém lembrou mesmo?"
	if has_flag("arruma5"):
		return "Cada brinquedo tem a sua casa: o berço, a estante, a caixa, o cesto, a casinha..." if place == "quarto" else "O quarto está esperando a arrumação!"
	if has_flag("cha5"):
		return "O Castelo Impossível está esperando no tapete do quarto!"
	if has_item("cha"):
		return "A mamãe está esperando o chá em casa. A Tereza também!"
	if has_flag("volta5"):
		return "O Seu Basílio voltou para a farmácia. É aquela da cruz verde!"
	if has_flag("lola5"):
		if has_item("palheta"):
			return "A palheta! A Lola, do sax, vai adorar... mesmo mordida."
		if has_item("pipoca"):
			return "Pipoca confusa para um pombo de colete. Ele está perto da fonte."
		return "O pombo de colete está com a palheta. Do que será que um pombo gosta? O Seu Milton deve saber."
	if has_flag("farm5"):
		return "O Seu Basílio está na praça, no fim da rua, ouvindo o trio."
	if has_flag("lista5"):
		return "A farmácia é a da cruz verde. Para atravessar, é só apertar o botão do semáforo."
	if has_flag("berco5"):
		return "A Tereza está no berço, no quarto. A mamãe quer que eu toque o móbile."
	return "A mamãe está com a Tereza no colo. O que será que ela tem?"


func _get_hint_ch1() -> String:
	var n_orange: int = item_count("laranja")
	if has_flag("final"):
		return "Será que a mamãe já sabe que a Safira voltou? Vou guardar esta história para a Tereza."
	if place == "colina" or place == "tunel":
		if place == "tunel":
			return "Os trilhos agora vão pra saída do morro. Vamos de trolinho!" if has_flag("desvio") else "O trolinho anda nos trilhos... mas pra que lado fica a saída do morro?"
		if not has_flag("zeca1"):
			return "Aquele menino com as cabras deve saber da Safira!"
		if not has_flag("pico"):
			return "A Safira está no Pico do Vento, do outro lado da ponte de cordas."
		if not has_flag("caixinha"):
			return "A canção dos sinos... é a canção da caixinha de música da mamãe! Preciso ouvi-la de novo, lá em casa, na janela."
		return "A música da caixinha: amarelo, verde, azul, verde, amarelo, laranja!"
	if not has_flag("vovo1"):
		return "O Vovô está no banco lá fora. Ele sempre sabe por onde começar."
	if not has_flag("kids1") and not has_flag("ponte_vista"):
		return "Alguém na vila deve ter visto a Safira... O Tito e a Lia vivem soltando pipa lá no alto do moinho!"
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
		return "A ponte está pronta! Na praia, alguém deve ter visto a Safira."
	if has_item("lanternaacesa"):
		return "Com a lanterna acesa, o túnel da mina não me assusta mais. Quase."
	if not has_flag("tunel_escuro"):
		return "O Seu Anzol disse que a Safira entrou no Túnel da Velha Mina, nas pedras da praia."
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


func _get_hint_ch2() -> String:
	if has_flag("cap2"):
		return "A caixinha voltou a tocar! Que tal passear pelo planeta dos sonhos?"
	if ch2_installed_count() >= 4:
		return "Todas as peças estão na caixinha-nave! Hora de dar corda na Cratera do Pouso!"
	if has_item("manivela") or has_item("mola") or has_item("cilindro") or has_item("estrela"):
		return "Temos uma peça da caixinha! Vamos encaixar na nave lá na Cratera do Pouso."
	if not has_flag("nave_vista"):
		return "Vamos olhar a caixinha-nave ali na cratera para ver o que se soltou."
	if not has_flag("groove"):
		return "A banda da Feira Funk perdeu o compasso! Fale com o Tum-Tum perto do palco."
	if not has_flag("mola_ok"):
		return "O bolhônibus leva ao Jardim dos Gigantes! Lá existe um gigante calmo que guarda uma peça."
	if not has_flag("manivela_ok"):
		if item_count("frutabolha") >= 3:
			return "Já temos 3 frutas-bolha! O Seu Parafuso na Feira Funk troca pela manivela."
		return "A árvore-bolha no Jardim dos Gigantes dá frutas-bolha! Precisamos de 3 para o Seu Parafuso e 1 para a Pernalta."
	if not has_flag("deserto_ride"):
		return "Dê uma fruta-bolha para a Pernalta no Jardim dos Gigantes para cruzar até o Deserto Rosa."
	if not has_flag("rosto_ok"):
		return "No Deserto Rosa, as dunas cantam! Fale com a Vó Duna para acordar o Rosto de Pedra."
	if not has_flag("portao_ok"):
		return "A Porta do Ritmo na Pirâmide quer o disquinho de groove do Tum-Tum!"
	return "Acenda a pista de dança na Pirâmide do Ritmo para recuperar a estrela da tampa!"


func _get_hint_ch3() -> String:
	if place == "sotao":
		if not has_flag("bau_aberto"):
			return "Esse baú está me chamando. Abre, abre, abre!"
		if has_item("colar"):
			return "Põe o colar, Marina. O que pode dar errado?"
		return "Falta olhar alguma coisa dentro do baú."
	if has_flag("cap3"):
		return "Paris inteira, e nenhuma pressa. Isto sim é férias."
	if has_item("relogio"):
		return "O relógio está pronto. É só dar corda e pensar em casa."
	if has_item("pedra"):
		return "A pedra está com a gente! O Santos já deve estar com a chave de fenda na mão."
	if has_flag("envernizado"):
		return "O avião está pronto. O Santos Dumont espera a gente em Bagatelle."
	if has_flag("santos1") and has_item("bilhete"):
		if ch3_parts_count() >= 3:
			return "Verniz, corda e seda: temos tudo! De volta a Bagatelle."
		if not (has_item("verniz") or has_flag("p_verniz")):
			return "O verniz é com a Dona Berta, a pintora de Montmartre."
		if not (has_item("corda") or has_flag("p_corda")):
			return "Corda de piano... Tem um pianista triste em Montmartre."
		return "Seda bem leve? Em Montmartre tem uma moça que dança."
	if has_flag("ninho"):
		return "O ninho fica na ponta da flecha. \"Só voando\", ela disse. Conheço alguém em Bagatelle..."
	if bool(seen_places.get("torres", false)):
		return "A estátua dorme. A música do colar deve acordar até pedra: tenta nos sinos."
	if has_flag("pega_info"):
		return "A pega voou para Notre-Dame. O sineiro deve saber subir lá em cima."
	if bool(seen_places.get("montmartre", false)):
		return "A pintora precisa de um azul. Eu ajudo olhando."
	if has_item("bilhete"):
		return "Uma pintora de Montmartre ficou com a pedra. O metrô sai lá do lado do carrossel."
	if has_item("foto"):
		return "O homem do carrossel conheceu a menina da fita verde. Ele adora quem pega argola."
	if has_flag("santos1"):
		return "O fotógrafo perto da Torre amarela fotografou a Exposição de 1900!"
	if has_flag("chapeu_ok"):
		return "Com o chapéu do inventor, o barco da Jeanne leva até o Champ de Mars e Bagatelle!"
	return "Procure pistas sobre o inventor que voa pela Place Dauphine e pelo Cais do Relógio!"


func _get_hint_ch4() -> String:
	if has_flag("cap4"):
		return "Salvador inteira, e o mar bem quentinho. Isto sim é férias."
	if place == "aeroporto":
		return "O avião está logo ali. Mas primeiro, um abraço em cada um."
	if place == "dunas":
		match int(flags.get("enc", 1)):
			2:
				return "O verso diz: três fitas na estaca. Três, e não uma."
			3:
				return "Agora é com o ouvido: o bem-te-vi que canta mostra o caminho."
		return "O verso começa pelo coqueiro que se curva. Qual deles está fazendo reverência?"
	if has_flag("manha"):
		return "A Kombi do Tio Otto está pronta. Com o verso, a gente chega no aeroporto." if has_item("verso") else "O Tio Otto está perto da Kombi, procurando alguma coisa..."
	if has_flag("tambores_ok"):
		return "Que festa! A Tia Dani já está bocejando. Acho que é hora de dormir."
	if has_flag("festa"):
		return "O Mestre Tião prometeu: hoje eu vou aprender a tocar tambor!"
	if has_flag("dia_prova"):
		return "É hoje! A Nara, de boné branco, está chamando os nadadores na praia."
	if not has_flag("nono1"):
		return "Que sino é esse? Tem um carrinho de picolé perto do farol!"
	if ch4_stamps() >= 6:
		return "Seis carimbos! A Tia Dani vai querer ver isso, lá no Farol da Barra."
	if not has_flag("s_coco"):
		return "Os cocos ao lado do quiosque... O mais cheio canta mais grosso."
	if not has_flag("s_caja"):
		return "Mais sabores... A Dona Zefa, da banca de frutas do Mercado, guarda um deles."
	if has_item("banana") and not has_flag("mico_ok"):
		return "Bananas! Aquele miquinho da mangueira, no Farol, vai querer negociar."
	if has_flag("mico_ok") and not has_flag("s_manga"):
		return "Choveu manga! O Seu Nonô sabe o que fazer com elas."
	if has_item("agua") and not has_flag("s_umbu"):
		return "O Mestre Bento, do saveiro, está morrendo de sede. Eu tenho água de coco!"
	if not has_flag("s_umbu"):
		return "O umbu vem de saveiro. O Mestre Bento fica na beira do cais do Mercado."
	if has_item("dende"):
		return "O dendê é da Dona Jacira. É só subir o Elevador até o Pelourinho!"
	if not has_flag("s_mangaba"):
		return "Lá no Pelourinho tem uma baiana que faz acarajé. Ela é amiga do Seu Nonô."
	if not has_flag("s_cacau"):
		return "O cacau é de quem entra na roda de capoeira, no Pelourinho."
	return "Ainda falta um carimbo. O miquinho da mangueira está de olho em bananas."


func has_save(ch: int = -1) -> bool:
	var target: int = chapter if ch < 0 else ch
	var p: String = save_path_for(target)
	if target == 1:
		return FileAccess.file_exists(p) or FileAccess.file_exists("user://marina_cap1_v1.save")
	return FileAccess.file_exists(p)


## a look at what is saved of a chapter, without opening it: {} when it was never played
static func peek(ch: int) -> Dictionary:
	var path: String = save_path_for(ch)
	if not FileAccess.file_exists(path):
		return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not (d is Dictionary):
		return {}
	var f: Variant = (d as Dictionary).get("flags", {})
	var e: Variant = (d as Dictionary).get("eggs", {})
	return {
		"eggs": (e as Dictionary).size() if e is Dictionary else 0,
		"done": f is Dictionary and bool((f as Dictionary).get("cap%d" % ch, false)),
		"place": str((d as Dictionary).get("place", start_place_for(ch))),
	}


func save_game() -> void:
	if not persistence_enabled:
		return
	_save_dirty = false
	_save_timer = 0.0
	var path: String = save_path_for(chapter)
	var data: Dictionary = {
		"v": 3,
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
	var tmp_path: String = path + ".tmp"
	var f: FileAccess = FileAccess.open(tmp_path, FileAccess.WRITE)
	if f == null:
		push_warning("GameState: failed to open temp save file")
		return
	f.store_string(JSON.stringify(data))
	f.close()
	var err: int = DirAccess.rename_absolute(
		ProjectSettings.globalize_path(tmp_path),
		ProjectSettings.globalize_path(path)
	)
	if err != OK:
		var f2: FileAccess = FileAccess.open(path, FileAccess.WRITE)
		if f2 != null:
			f2.store_string(JSON.stringify(data))
			f2.close()


func load_game(ch: int = -1) -> bool:
	var target: int = chapter if ch < 0 else clampi(ch, 1, CHAPTERS)
	var path: String = save_path_for(target)
	if target == 1 and not FileAccess.file_exists(path) and FileAccess.file_exists("user://marina_cap1_v1.save"):
		path = "user://marina_cap1_v1.save"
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
	chapter = clampi(int(d.get("ch", target)), 1, CHAPTERS)
	var def_place: String = start_place_for(chapter)
	place = str(d.get("place", def_place))
	entry_key = str(d.get("entry", "start"))
	player_pos = start_pos_for(chapter)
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
	var sn: Variant = d.get("seen", {def_place: true})
	seen_places = (sn as Dictionary).duplicate() if sn is Dictionary else {def_place: true}
	var eg: Variant = d.get("eggs", {})
	eggs = (eg as Dictionary).duplicate() if eg is Dictionary else {}
	play_time = float(d.get("time", 0.0))
	_save_dirty = false
	_save_timer = 0.0
	inventory_changed.emit()
	return true


func reset_chapter(ch: int = -1) -> void:
	chapter = clampi(chapter if ch < 0 else ch, 1, CHAPTERS)
	place = start_place_for(chapter)
	entry_key = "start"
	player_pos = start_pos_for(chapter)
	flags.clear()
	inv.clear()
	talk_counts.clear()
	seen_places = {place: true}
	eggs.clear()
	play_time = 0.0
	_save_dirty = false
	_save_timer = 0.0
	if persistence_enabled:
		var p: String = save_path_for(chapter)
		var to_rm: Array[String] = [p, p + ".tmp"]
		if chapter == 1:
			to_rm.append("user://marina_cap1_v1.save")
		for fp in to_rm:
			if FileAccess.file_exists(fp):
				var err: int = DirAccess.remove_absolute(ProjectSettings.globalize_path(fp))
				if err != OK:
					push_warning("GameState: failed to remove %s (%d)" % [fp, err])
	inventory_changed.emit()
