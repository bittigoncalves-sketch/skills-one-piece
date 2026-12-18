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
const OFERTAS := [
	{"id": "pirata", "ficha": "pirate", "nome": "Pirata", "preco": PRECO_DO_RECRUTA},
	{"id": "marinheiro", "ficha": "marine", "nome": "Marinheiro", "preco": PRECO_DO_RECRUTA},
]
## Vida do companheiro comprado (a do aliado padrão, `aliado_da_tripulacao.gd`).
const VIDA := 100.0


func fala() -> String:
	return "Procurando braços para o seu bando? Tenho piratas e marinheiros sem rumo. Pagou, embarcou."


static func oferta(id: String) -> Dictionary:
	for o: Dictionary in OFERTAS:
		if o["id"] == id:
			return o
	return {}


func linhas(prog: ProgressaoDoPersonagem, _bib: BibliotecaDeModelos) -> Array[Dictionary]:
	var saida: Array[Dictionary] = []
	var membros: int = P.estado(prog).membros.size()
	var cabe := membros < P.MAX_MEMBROS
	for o: Dictionary in OFERTAS:
		var detalhe := "tripulação %d/%d" % [membros, P.MAX_MEMBROS]
		if not cabe:
			detalhe += "  ·  cheia"
		var item := linha(str(o["id"]), str(o["nome"]), detalhe, [botao("Recrutar", "comprar", cabe and prog.ouro >= int(o["preco"]))])
		item["preco"] = int(o["preco"])
		saida.append(item)
	return saida


func executar(prog: ProgressaoDoPersonagem, _bib: BibliotecaDeModelos, acao: String, id: String) -> String:
	var o := oferta(id)
	if acao != "comprar" or o.is_empty():
		return ""
	var preco := int(o["preco"])
	if prog.ouro < preco:
		return "Sem moedas · venda peixes ao pescador"
	if P.estado(prog).membros.size() >= P.MAX_MEMBROS:
		return "Sua tripulação está cheia (%d)" % P.MAX_MEMBROS
	var ficha_id := str(o["ficha"])
	var ficha := DadosEastBlue.ficha(ficha_id)
	var semente := int(prog.dados_de("recrutas").get("sequencia", 0)) + 1
	var modelo := VariantesDeHumanoide.escolher(ficha_id, str(ficha.get("modelo", "")), semente)
	var novo := Recrutamento.gravar_humano(prog, modelo, str(o["nome"]), VIDA)
	if not Recrutamento.entrar_na_tripulacao(prog, novo):
		return "Sua tripulação está cheia (%d)" % P.MAX_MEMBROS
	prog.ouro -= preco
	return "%s recrutado! Chame-o na aba de aliados." % str(o["nome"])
