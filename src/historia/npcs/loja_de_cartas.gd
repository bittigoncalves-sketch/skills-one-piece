extends LojaDeNpc
# ============================================================================
#  LOJA DE CARTAS (04/12/2026, pedido do dono: "criar um npc na vila que vende bolas de captura").
#  Fica na feira da Vila Inicial, ao lado da banca do armeiro. Desde 04/12 as cartas NÃO recarregam sozinhas: esta loja é o único jeito
#  de repor. Só regras de venda; o estoque mora em `CapturaDeInimigos` (`quantidade_em` / `dar_em`, no save em `sistemas["pokebolas"]`).
#  Preços (pedido do dono, 06/12/2026): 4 moedas por carta; o maço de 5 sai 20 (sem desconto, 4 cada). Antes: 40 e 180.
#  GATILHO: se outras ilhas ganharem vendedor de cartas, os preços continuam aqui (um só lugar).
# ============================================================================
const OFERTAS := [
	{"id": "carta_1", "nome": "Bola de captura", "qtd": 1, "preco": 10},
	{"id": "carta_5", "nome": "Maço de 5 cartas", "qtd": 5, "preco": 45},
]
const ICONE := "res://assets/ui/barra/bola_de_captura.svg"


func fala() -> String:
	return "Bolas de captura! Arremesse em quem estiver fraco e ele entra na sua tripulação. Errou, gastou: compre de reserva."


static func oferta(id: String) -> Dictionary:
	for o: Dictionary in OFERTAS:
		if o["id"] == id:
			return o
	return {}


func linhas(prog: ProgressaoDoPersonagem, _bib: BibliotecaDeModelos) -> Array[Dictionary]:
	var saida: Array[Dictionary] = []
	var tem := CapturaDeInimigos.quantidade_em(prog)
	for o: Dictionary in OFERTAS:
		var cabe := tem + int(o["qtd"]) <= CapturaDeInimigos.MAXIMO_DE_BOLAS
		var detalhe := "você tem %d" % tem          # o preço vai na etiqueta (`preco`), não repete aqui
		if not cabe:
			detalhe += "  ·  limite de %d" % CapturaDeInimigos.MAXIMO_DE_BOLAS
		var item := linha(str(o["id"]), str(o["nome"]), detalhe, [botao("Comprar", "comprar", cabe and prog.ouro >= int(o["preco"]))])
		item["preco"] = int(o["preco"])
		item["imagem"] = ICONE
		saida.append(item)
	return saida


func executar(prog: ProgressaoDoPersonagem, _bib: BibliotecaDeModelos, acao: String, id: String) -> String:
	var o := oferta(id)
	if acao != "comprar" or o.is_empty():
		return ""
	var preco := int(o["preco"])
	if prog.ouro < preco:
		return "Sem moedas · venda peixes ao pescador"
	if CapturaDeInimigos.quantidade_em(prog) + int(o["qtd"]) > CapturaDeInimigos.MAXIMO_DE_BOLAS:
		return "Você já carrega o máximo de cartas (%d)" % CapturaDeInimigos.MAXIMO_DE_BOLAS
	prog.ouro -= preco
	CapturaDeInimigos.dar_em(prog, int(o["qtd"]))
	return "+%d carta%s de captura  ·  agora %d" % [int(o["qtd"]), "" if int(o["qtd"]) == 1 else "s", CapturaDeInimigos.quantidade_em(prog)]
