class_name TropaDoCapitao
extends RefCounted
## MINI-CHEFE (17/12/2026, pedido do dono: "quando ele spawna ele spawna com uma tropa de marinheiros ao seu redor"). Um em cada dez piratas
## ou marinheiros do mundo nasce CAPITÃO, com cinco comandados da mesma ficha em roda. Nunca na Ilha Inicial (o jogador começa no nível 1).
const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")
const CHANCE := 10          # um em cada N
const TAMANHO := 5
const RAIO := 3.2
const VIDA := 3.0
const DANO := 1.5


static func sorteado(ficha_id: String, ilha: String, sorteio: int) -> bool:
	return ficha_id in ["pirate", "marine"] and ilha != Ilhas.INICIAL and posmod(sorteio, CHANCE) == 0


## Os comandados em roda, já com posição e origem (quem chama põe na árvore).
static func comandados(ficha: Dictionary, capitao: PersonagemMinePiece) -> Array[PersonagemMinePiece]:
	var saida: Array[PersonagemMinePiece] = []
	for i in TAMANHO:
		var p := PersonagemMinePiece.new()
		p.set_meta("semente_da_variante", absi(("%s_%d" % [capitao.name, i]).hash()))
		p.montar(ficha, str(ficha.get("modelo", "")))
		p.renasce = capitao.renasce
		p.name = "%s_tropa%d" % [capitao.name, i]
		p.position = capitao.position + Vector3(cos(TAU * i / TAMANHO), 0.0, sin(TAU * i / TAMANHO)) * RAIO + Vector3.UP * 0.4
		p.rotation.y = capitao.rotation.y
		p.ponto_de_origem = p.position
		p.yaw_de_origem = p.rotation.y
		saida.append(p)
	return saida
