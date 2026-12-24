class_name Moods
## The face that goes with each line of the story (as in the web version); for the others the words themselves tell.

const LINES: Dictionary = {
	"A lanterna acendeu! Obrigada, luminhos!": "happy",
	"Com a machadinha do Seu Prego! Pra frente, nunca na direção do dedo!": "happy",
	"Com os luminhos comigo, o escuro fica pequenininho. Safira, estou indo!": "happy",
	"Desculpa! Eu sou a Marina. Preciso chegar na ilha do lago.": "happy",
	"Ele virou de barriga pra cima! Quer carinho na barriga!": "happy",
	"Eu acredito! Obrigada, vocês dois!": "happy",
	"Eu que fiz! Quase sozinha!": "happy",
	"Ha! Mochila, sanduíche e meia de dormir. O resto, a coragem leva.": "happy",
	"Luz! A saída do morro!": "happy",
	"Safira! Minha Safirinha!": "happy",
	"Obrigada, Mestre Cepilho! Agora sim: praia!": "happy",
	"Os sapos estão ensaiando um coral! Cada um só sabe uma nota...": "happy",
	"Ovo, açúcar, leite, farinha e canela... Ficou melhor que o meu! Leve os seus pra viagem.": "happy",
	"Segura firme, Safira!": "happy",
	"Toras! Agora é levar pro Mestre Cepilho.": "happy",
	"Tudo bem. Castelo de areia é feito pra isso mesmo.": "happy",
	"Uma pena branquinha! Fofinha que só.": "happy",
	"Uma roda de cogumelos! O Vovô diz que é aqui que as fadas dançam quando ninguém está olhando.": "happy",
	"Vovô... pra caber tanta história, acho que eu vou precisar de uma mochila maior.": "happy",
	"...e levou o castelo inteirinho.": "sad",
	"A canção que a mamãe canta pra gente dormir. Amarelo, verde, azul, verde, amarelo, laranja...": "think",
	"As galinhas fogem toda vez que eu chego perto!": "sad",
	"Calma, Safira! Eu vou dar um jeito!": "sad",
	"Dona Maré... a Safira entrou no túnel da mina. Eu tentei ir atrás, mas é escuro demais. Eu não consegui.": "sad",
	"Ela nunca some assim. Nem pra caçar borboleta.": "sad",
	"Mas eu não lembro direito como era. Preciso ouvir de novo, lá em casa, na janela.": "sad",
	"Mas não dá pra cortar com as mãos... Preciso de uma ferramenta.": "sad",
	"Safira? Safirinha...?": "sad",
	"Não... Eu não consigo. Preciso de luz. Muita luz.": "sad",
	"Vovô, a Safira sumiu! A caminha dela está vazia e a janela ficou aberta a noite inteira.": "sad",
	"...Tem morcegos.": "scared",
	"Beco sem saída! E os morcegos não gostaram nada da visita!": "scared",
	"Miaaau!": "scared",
	"Miau! Miaaau!": "scared",
	"Os luminhos iluminam só um pouquinho em volta de mim... Fica pertinho, lanterna.": "scared",
	"Tá tão escuro lá dentro... E se tiver morcegos?": "scared",
	"Ora, ora... uma menina no bosque. Procurando algo branquinho, miador, de coleira azul, talvez?": "sly",
	"A ponte! A ventania de ontem levou metade das tábuas!": "surprised",
	"A árvore mais velha do mundo... e esses pontinhos de luz com carinha!": "surprised",
	"Ai! Desculpa, árvore! Você está bem viva. Eu vou cortar só o tronco *seco*.": "surprised",
	"Isso não é uma pedra... é uma tartaruga gigante! Com uma árvore nas costas!": "surprised",
	"SAFIRA!": "surprised",
	"A Tereza aprendeu a rir!": "happy2",
	"O céu está debaixo dos meus pés! A Colina dos Ventos fica acima das nuvens!": "surprised",
	"O poço respondeu!": "surprised",
	"Você ficou enorme! Você vai... levar a gente pra casa?!": "surprised",
	"Você viu a Safira?!": "surprised",
	"A mamãe...": "think",
	"Cinco sinos, cinco cores... A canção que a mamãe canta é a da caixinha de música!": "think",
	"Então, pra sair, os trilhos precisam ir... pra baixo. Pela alavanca!": "think",
	"O trolinho precisa ir pro outro lado do desvio...": "think",
	"Os sinos de vento... a canção que acalma até tempestade...": "think",
	"Se eu esquecer a canção, é só tocar no botão da notinha: eu lembro a melodia.": "think",
	"Será que eu consigo reger?": "think",
}


static func of(line: String) -> String:
	if LINES.has(line):
		return LINES[line]
	if line.contains("?!") or line.begins_with("Uau") or line.begins_with("Olha"):
		return "surprised"
	if line.contains("Obrigad") or line.contains("Viva") or line.contains("lindo") or line.contains("Oba") or line.contains("Bravo") or line.contains("Parabéns") or line.count("!") >= 2:
		return "happy"
	if line.contains("Hmm") or line.begins_with("Será"):
		return "think"
	return "normal"
