extends LojaDeNpc
# ============================================================================
#  VENDEDOR DE BARCOS (10/10/2026) — vende os barcos dirigíveis, 1 moeda cada.
#
#  Pedido do dono: "adicionar um npc que vende barcos, 1 moeda cada barco e retirar os
#  barcos que estão no mapa atualmente". Decisões dele: o barco comprado FICA SEU (salvo
#  no progresso), nasce na água do porto ao lado do vendedor e volta ao cais ao abrir o
#  jogo; um de cada tipo.
#
#  A lista sai da loja do editor: todo modelo da categoria "navios" com ficha de navio
#  que navega (os barcos-casa são cenário — `perfil_barco.gd`). Barco novo na loja do
#  editor = barco novo à venda. Quem põe na água é a `Navegacao` (`comando.gd`).
#  "Trazer ao cais": o barco já é seu e ficou longe (ou encalhou) — volta para a vaga.
# ============================================================================

const Barco := preload("res://src/historia/navios/barco.gd")
const Perfil := preload("res://src/historia/navios/perfil_barco.gd")
## Preço de TODO navio (22/11/2026, pedido do dono: "preço de todos os navios em 100 mil moedas"). Constante PRÓPRIA (não dá para sombrear `LojaDeNpc.PRECO`, que as outras lojas usam).
## GATILHO: se mais navios ganharem preço próprio (hoje 1), passar para uma coluna `preco` na ficha de navio.
const PRECO_DO_NAVIO := 60000      # navio novo ≈ 300 milhões de berries (1 moeda = 5.000)
## Exceções ao preço único (04/12/2026, pedido do dono: "reduz o barco pirata pequeno para mil moedas").
const PRECOS_PROPRIOS := {"mpe_ship_pirate_mini_1": 3000, "navio_base": 20000}


const DO_REMASTER := ["navio_base", "galeao_naval", "galeao_pirata", "navio_creme"]


static func preco_de(id: String) -> int:
	if id in DO_REMASTER:
		return ItensDoRemaster.preco(int(PRECOS_PROPRIOS.get(id, PRECO_DO_NAVIO)))
	return int(PRECOS_PROPRIOS.get(id, PRECO_DO_NAVIO))


## 5ª missão (22/11/2026): a missão da Alvida toma a conversa do vendedor quando é a vez dela (`MissaoDaAlvida.ao_conversar`). Devolve true = a loja NÃO abre agora.
var ao_conversar: Callable = Callable()


func intercepta() -> bool:
	return ao_conversar.is_valid() and bool(ao_conversar.call())


func fala() -> String:
	return "Quer um barco? O pirata pequeno sai por %s; os outros, %s. Fica atracado aqui no cais." % [moedas(preco_de("mpe_ship_pirate_mini_1")), moedas(PRECO_DO_NAVIO)]


## [{id, nome, ficha}] dos barcos à venda, do menor para o maior.
## Fora da vitrine (18/12/2026): o Merry é o presente da Kaya, e o Merry antigo do mod saiu para não haver dois. Quem já tem continua vendo o seu.
const SO_DE_QUEM_TEM := ["navio_going_merry", "mpe_ship_going_merry"]


static func barcos_a_venda(bib: BibliotecaDeModelos) -> Array[Dictionary]:
	var saida: Array[Dictionary] = []
	if bib == null:
		return saida
	for id in bib.ids():
		# Os 3 barcos antigos saíram da venda (18/10/2026); quem já tem um continua com ele.
		if not bib.categorias_do_modelo(id).has("navios") or not Perfil.e_navegavel(id) or id in Perfil.LEGADO or id in Perfil.RETIRADOS:
			continue
		var f := bib.ficha_de_navio(id)
		if f.is_empty():
			continue
		saida.append({"id": id, "nome": Barco.nome_do_navio(id, f, str(bib.info(id)["nome"])), "ficha": f})
	saida.sort_custom(func(a: Dictionary, b: Dictionary): return float(a["ficha"].get("comprimento", 0)) < float(b["ficha"].get("comprimento", 0)))
	return saida


func linhas(prog: ProgressaoDoPersonagem, bib: BibliotecaDeModelos) -> Array[Dictionary]:
	var saida: Array[Dictionary] = []
	for b in barcos_a_venda(bib):
		if b["id"] in SO_DE_QUEM_TEM and not prog.barcos.has(b["id"]):
			continue
		var f: Dictionary = b["ficha"]
		var detalhe := "%d m  ·  %.1f m/s  ·  tripulação %d" % [roundi(float(f.get("comprimento", 0))),
			float(f.get("velocidade", 0)), int(f.get("tripulacao", 0))]
		var botoes: Array
		if prog.barcos.has(b["id"]):
			detalhe += "  ·  é seu"
			botoes = [botao("Trazer ao cais", "trazer")]
		else:
			detalhe += "  ·  " + moedas(preco_de(b["id"]))
			botoes = [botao("Comprar", "comprar", prog.ouro >= preco_de(b["id"]))]
		saida.append(linha(b["id"], b["nome"], detalhe, botoes))
	return saida


func executar(prog: ProgressaoDoPersonagem, bib: BibliotecaDeModelos, acao: String, id: String) -> String:
	var nome := ""
	for b in barcos_a_venda(bib):
		if b["id"] == id:
			nome = b["nome"]
	if nome.is_empty():
		return ""
	var nav := _navegacao()
	if acao == "comprar":
		if prog.barcos.has(id):
			return "%s já é seu." % nome
		if id in SO_DE_QUEM_TEM:
			return ""
		if prog.ouro < preco_de(id):
			return "Sem moedas  ·  venda peixes ao pescador"
		if not prog.comprar_barco(id, preco_de(id)):
			return ""
		var motivo: String = nav.lancar(id) if nav != null else "O porto não está pronto."
		if not motivo.is_empty():
			return "Comprado: %s  ·  %s Atraca aqui ao abrir o jogo." % [nome, motivo]
		return "Comprado: %s  ·  no cais, ao lado do vendedor  ·  Y no leme para pilotar" % nome
	if acao == "trazer" and prog.barcos.has(id):
		var motivo: String = nav.lancar(id) if nav != null else "O porto não está pronto."
		return "%s de volta ao cais." % nome if motivo.is_empty() else motivo
	return ""


static func _navegacao() -> Node:
	var arvore := Engine.get_main_loop() as SceneTree
	return arvore.get_first_node_in_group("navegacao_historia") if arvore != null else null
