extends LojaDeNpc
# ============================================================================
#  RECRUTADOR DE COMPANHEIROS (05/12/2026, anotação dos jogadores de teste: "adicionar recrutador de companheiros que permite comprar
#  companheiros por dinheiro/moedas"). Fica na vila da Ilha dos Macacos, ao lado do vendedor de cartas.
#  Vende SÓ os aliados que a regra permite (pirata e marinheiro básicos, `regras_de_aliados.gd`): o mesmo recruta que a carta de captura
#  daria — corpo de uma variante própria (`pi_*`), combate básico do tipo, entra na tripulação numa vaga livre.
#  Preço (16/12/2026, decisão do dono): 100 moedas por recruta, pirata ou marinheiro (eram 400 e 600). Ele também fica em TODO cais de TODA ilha (`NpcsDoCais`).
#  18/12/2026: de 100 para 40 moedas (pedido do dono), e o Barba Negra passou a recrutar também (`loja_do_barba_negra.gd`).
#  GATILHO: se a economia mudar (preços por poder), o preço fica aqui, num lugar só.
# ============================================================================
const Recrutamento := preload("res://src/historia/tripulantes/recrutamento.gd")
const P := preload("res://src/historia/tripulantes/provisoes.gd")

const PRECO_DO_RECRUTA := 40
## 19/12/2026 (pedido do dono): um pirata de cada porte, e cada personagem só se compra UMA vez (vale aqui e no Barba Negra).
const OFERTAS := [
	{"id": "pirata_magro", "ficha": "pirate", "porte": "magro", "nome": "Pirata magro", "preco": PRECO_DO_RECRUTA},
	{"id": "pirata_gordo", "ficha": "pirate", "porte": "gordo", "nome": "Pirata gordo", "preco": PRECO_DO_RECRUTA},
	{"id": "pirata_normal", "ficha": "pirate", "porte": "normal", "nome": "Pirata", "preco": PRECO_DO_RECRUTA},
	{"id": "marinheiro", "ficha": "marine", "nome": "Marinheiro", "preco": PRECO_DO_RECRUTA},
]
## Vida do companheiro comprado (a do aliado padrão, `aliado_da_tripulacao.gd`).
const VIDA := 100.0


func fala() -> String:
	return "Procurando braços para o seu bando? Tenho piratas e marinheiros sem rumo. Pagou, embarcou."


## QUEM JÁ DERROTEI (18/12/2026, pedido e escolha do dono): todo NPC inimigo ou chefe derrotado entra aqui e pode ser recrutado, com a
## aparência dele — mas em nível baixo, com a vida e o combate de um pirata comum.
const SISTEMA := "recrutaveis"
const PREFIXO := "derrotado:"


static func registrar_derrotado(prog: ProgressaoDoPersonagem, nome: String, modelo: String) -> void:
	if prog == null or nome.is_empty() or modelo.is_empty():
		return
	var dados := prog.dados_de(SISTEMA)
	if dados.has(nome):
		return
	dados[nome] = modelo
	prog.gravar_dados(SISTEMA, dados)


static func ofertas(prog: ProgressaoDoPersonagem) -> Array:
	var saida: Array = OFERTAS.duplicate()
	if prog != null:
		var dados := prog.dados_de(SISTEMA)
		for nome in dados:
			saida.append({"id": PREFIXO + str(nome), "ficha": "pirate", "nome": str(nome), "preco": PRECO_DO_RECRUTA,
				"modelo": str(dados[nome])})
	return saida


static func oferta(id: String, prog: ProgressaoDoPersonagem = null) -> Dictionary:
	for o: Dictionary in ofertas(prog):
		if o["id"] == id:
			return o
	return {}


static func ja_comprado(prog: ProgressaoDoPersonagem, id: String) -> bool:
	for r: Variant in prog.dados_de("recrutas").values():
		if r is Dictionary and str(r.get("oferta", "")) == id:
			return true
	return false


func linhas(prog: ProgressaoDoPersonagem, _bib: BibliotecaDeModelos) -> Array[Dictionary]:
	var saida: Array[Dictionary] = []
	var membros: int = P.estado(prog).membros.size()
	var cabe := membros < P.MAX_MEMBROS
	for o: Dictionary in ofertas(prog):
		var detalhe := "tripulação %d/%d" % [membros, P.MAX_MEMBROS]
		if not cabe:
			detalhe += "  ·  cheia"
		var seu := ja_comprado(prog, str(o["id"]))
		if seu:
			detalhe = "já é do seu bando"
		var item := linha(str(o["id"]), str(o["nome"]), detalhe, [botao("Recrutado" if seu else "Recrutar", "comprar", not seu and cabe and prog.ouro >= int(o["preco"]))])
		item["preco"] = int(o["preco"])
		saida.append(item)
	return saida


func executar(prog: ProgressaoDoPersonagem, _bib: BibliotecaDeModelos, acao: String, id: String) -> String:
	var o := oferta(id, prog)
	if acao != "comprar" or o.is_empty():
		return ""
	var preco := int(o["preco"])
	if ja_comprado(prog, id):
		return "%s já é do seu bando" % str(o["nome"])
	if prog.ouro < preco:
		return "Sem moedas · venda peixes ao pescador"
	if P.estado(prog).membros.size() >= P.MAX_MEMBROS:
		return "Sua tripulação está cheia (%d)" % P.MAX_MEMBROS
	var ficha_id := str(o["ficha"])
	var ficha := DadosEastBlue.ficha(ficha_id)
	var semente := int(prog.dados_de("recrutas").get("sequencia", 0)) + 1
	var modelo := str(o["modelo"]) if o.has("modelo") else VariantesDeHumanoide.escolher(ficha_id, str(ficha.get("modelo", "")), semente)
	if o.has("porte"):
		var corpos := VariantesDeHumanoide._tripulacao(ficha_id, str(o["porte"]))
		if not corpos.is_empty():
			modelo = corpos[randi() % corpos.size()]
	var novo := Recrutamento.gravar_humano(prog, modelo, str(o["nome"]), VIDA)
	if o.has("modelo"):          # o corpo é o do derrotado; o combate é o de um pirata comum
		var recrutas := prog.dados_de("recrutas")
		recrutas[preload("res://src/historia/navios/tripulacao.gd").tripulante_de(novo)]["perfil"] = ficha_id
		prog.sistemas["recrutas"] = recrutas
	if not Recrutamento.entrar_na_tripulacao(prog, novo):
		return "Sua tripulação está cheia (%d)" % P.MAX_MEMBROS
	var todos := prog.dados_de("recrutas")
	todos[preload("res://src/historia/navios/tripulacao.gd").tripulante_de(novo)]["oferta"] = id
	prog.sistemas["recrutas"] = todos
	prog.ouro -= preco
	return "%s recrutado! Chame-o na aba de aliados." % str(o["nome"])
