class_name LojaDoMestreFerreiro
extends LojaDeNpc
# ============================================================================
#  LOJA DO MESTRE FERREIRO (16/12/2026, pedido do dono: "npc que vende picareta, martelo, machado e espada de ferro na vila").
#  As ÚNICAS ferramentas e espadas do jogo de blocos são de ferro: não existem de madeira nem de pedra (decisão do dono, 16/12/2026).
#  Preços iniciais por poder (ajustar no playtest; mosquete do armeiro = 80): picareta 60, machado 60, martelo 90, espada 100.
#  Cada ferramenta é única (limite 1): quem já a carrega não compra de novo. Vende também o que a fornalha faria devagar? NÃO: lingote
#  é do jogador (minério → fornalha → bancada).
#  17/12/2026 (pedido do dono): vende também ARMADURA — a de ferro nas 4 peças e as peças da personalização com cara de armadura (elmos,
#  kabutos, capacetes e peitorais). A bancada continua mais barata; a loja é o atalho pago.
# ============================================================================
const OFERTAS := [
	# 19/12/2026: a bancada não tinha como ser obtida. 1 moeda para teste (GATILHO: preço de verdade antes de publicar).
	{"id": "oficio:bancada", "nome": "Mesa de trabalho", "preco": 1, "detalhe": "coloque no chão e use com o botão direito"},
	{"id": "minecraft:iron_pickaxe", "nome": "Picareta de ferro", "preco": 60, "detalhe": "quebra pedra e minério mais depressa"},
	{"id": "minecraft:iron_axe", "nome": "Machado de ferro", "preco": 60, "detalhe": "corta árvore e madeira mais depressa"},
	{"id": "oficio:martelo_de_ferro", "nome": "Martelo de ferro", "preco": 90, "detalhe": "quebra blocos de construção mais depressa"},
	{"id": "minecraft:iron_sword", "nome": "Espada de ferro", "preco": 100, "detalhe": "corta mais forte que a mão"},
	{"id": "minecraft:iron_shovel", "nome": "Pá de ferro", "preco": 60, "detalhe": "cava terra, areia e neve mais depressa"},
	{"id": "minecraft:iron_helmet", "nome": "Capacete de ferro", "preco": 120, "detalhe": "armadura +2"},
	{"id": "minecraft:iron_chestplate", "nome": "Peitoral de ferro", "preco": 220, "detalhe": "armadura +6"},
	{"id": "minecraft:iron_leggings", "nome": "Calças de ferro", "preco": 180, "detalhe": "armadura +5"},
	{"id": "minecraft:iron_boots", "nome": "Botas de ferro", "preco": 100, "detalhe": "armadura +2"},
]
## Peças VISUAIS (mudam o corpo ao entrar no slot da mochila; protegem como couro, `Vestes`).
const ELMOS := ["elmo_cavaleiro_plumas", "elmo_viking_barba", "kabuto_samurai", "kabuto_espectral", "capacete_bombeiro", "capacete_resgate",
	"capacete_piloto", "capacete_aviador", "capacete_ciclista", "capacete_esferico", "capacete_mecanico", "capacete_astronauta"]
const PEITORAIS := ["armadura", "samurai", "samurai_espectral"]
const PRECO_DO_ELMO := 80
const PRECO_DO_PEITORAL := 160


static func ofertas() -> Array:
	var todas: Array = OFERTAS.duplicate()
	for grupo: Array in [["acc_cabeca", ELMOS, PRECO_DO_ELMO, "cabeça · armadura +1"], ["roupa", PEITORAIS, PRECO_DO_PEITORAL, "peito · armadura +3"]]:
		for opcao: String in grupo[1]:
			var id := Vestes.id_do_item(grupo[0], opcao)
			todas.append({"id": id, "nome": Vestes.nome(id).trim_suffix(" (couro)"), "preco": grupo[2], "detalhe": "visual · " + str(grupo[3])})
	return todas


func fala() -> String:
	return "Ferramenta, espada e armadura, tudo forjado aqui. Madeira e pedra não aguentam o serviço: quem quer trabalhar, trabalha com ferro."


static func oferta(id: String) -> Dictionary:
	for o: Dictionary in ofertas():
		if o["id"] == id:
			return o
	return {}


func linhas(prog: ProgressaoDoPersonagem, _bib: BibliotecaDeModelos) -> Array[Dictionary]:
	var saida: Array[Dictionary] = []
	for o: Dictionary in ofertas():
		var id := str(o["id"])
		var tem := prog.inventario.contar(id) > 0
		var detalhe := str(o["detalhe"]) + ("  ·  você já tem" if tem else "")
		var item := linha(id, str(o["nome"]), detalhe, [botao("Comprar", "comprar", prog.ouro >= int(o["preco"]) and not tem)])
		item["preco"] = int(o["preco"])
		saida.append(item)
	# Espadas nomeadas (17/12/2026): compra uma vez, depois só troca. Mesmos golpes da espada da história.
	for id: String in ItensDoRemaster.ESPADAS:
		var e: Dictionary = ItensDoRemaster.ESPADAS[id]
		var tem := prog.espadas_compradas.has(id)
		if e.get("teste", false) and not tem:
			continue                       # espada de teste não se compra
		var em_uso := tem and prog.espada_modelo == id and prog.espada_equipada
		var botoes := [botao("Usar", "usar", not em_uso)] if tem else [botao("Comprar", "comprar", prog.ouro >= ItensDoRemaster.preco(int(e["preco"])))]
		var item := linha(id, str(e["nome"]), str(e["detalhe"]) + ("  ·  na mão" if em_uso else ("  ·  é sua" if tem else "")), botoes)
		item["preco"] = 0 if tem else ItensDoRemaster.preco(int(e["preco"]))
		saida.append(item)
	return saida


func executar(prog: ProgressaoDoPersonagem, _bib: BibliotecaDeModelos, acao: String, id: String) -> String:
	if ItensDoRemaster.ESPADAS.has(id):
		return _espada(prog, acao, id)
	var o := oferta(id)
	if acao != "comprar" or o.is_empty():
		return ""
	if prog.inventario.contar(id) > 0:
		return "Você já tem esta"
	if prog.ouro < int(o["preco"]):
		return "Sem moedas · venda peixes ao pescador"
	var antes := prog.inventario.contar(id)
	var resto := prog.inventario.inserir(InventarioMinecraft.nova(id, 1))
	if not resto.isEmpty():
		return "Mochila cheia"
	prog.ouro -= int(o["preco"])
	prog.mudou.emit()
	return "%s comprado(a)  ·  na mochila (N)" % str(o["nome"])


static func _espada(prog: ProgressaoDoPersonagem, acao: String, id: String) -> String:
	var e: Dictionary = ItensDoRemaster.ESPADAS[id]
	if acao == "comprar":
		if e.get("teste", false):
			return ""
		if prog.espadas_compradas.has(id):
			return "Você já tem esta"
		if prog.ouro < ItensDoRemaster.preco(int(e["preco"])):
			return "Sem moedas · venda peixes ao pescador"
		prog.ouro -= ItensDoRemaster.preco(int(e["preco"]))
		prog.espadas_compradas.append(id)
	elif acao != "usar" or not prog.espadas_compradas.has(id):
		return ""
	prog.equipamentos["espada"] = true
	prog.espada_modelo = id
	prog.equipar_espada(true)
	return "%s na mão  ·  na barra de itens" % str(e["nome"])
