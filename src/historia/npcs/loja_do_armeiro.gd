extends LojaDeNpc
# ============================================================================
#  LOJA DO ARMEIRO (26/11/2026) — vende MOSQUETE, PÓLVORA e BALAS (pedido do dono). Fica na feira da vila da Ilha Inicial.
#  Só regras: preço, pacote e inventário moram em `ItensDePolvora`; a janela (`JanelaDeLoja`) desenha as linhas.
# ============================================================================
const DETALHES := {
	"mosquete": "arma de cano longo  ·  cada tiro gasta 1 pólvora e 1 bala",
	"polvora": "pacote de %d cargas",
	"bala": "pacote de %d balas de chumbo",
}


func fala() -> String:
	return "Mosquete, pólvora e bala de chumbo, tudo seco e conferido. Sem pólvora e sem bala o mosquete é só um pau comprido."


func linhas(prog: ProgressaoDoPersonagem, _bib: BibliotecaDeModelos) -> Array[Dictionary]:
	var saida: Array[Dictionary] = []
	for id: String in ItensDePolvora.IDS:
		var preco := int(ItensDePolvora.PRECOS[id])
		var detalhe := str(DETALHES[id])
		if detalhe.contains("%d"):
			detalhe = detalhe % int(ItensDePolvora.PACOTE[id])
		var tem := prog.inventario.contar(ItensDePolvora.tag(id))
		if tem > 0:
			detalhe += "  ·  %d na mochila" % tem
		var item := linha(id, ItensDePolvora.nome(id), detalhe, [botao("Comprar", "comprar", prog.ouro >= preco)])
		item["preco"] = preco
		item["imagem"] = ItensDePolvora.caminho_do_icone(id)
		saida.append(item)
	saida.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["preco"]) < int(b["preco"]))
	return saida


func executar(prog: ProgressaoDoPersonagem, _bib: BibliotecaDeModelos, acao: String, id: String) -> String:
	if acao != "comprar":
		return ""
	var erro := ItensDePolvora.comprar(prog, id)
	if not erro.is_empty():
		return erro + (" · venda peixes ao pescador" if erro == "Sem moedas" else "")
	return "%s comprado(a)  ·  na mochila (N)" % ItensDePolvora.nome(id)
