extends LojaDeNpc
# ============================================================================
#  LOJA DO VENDEDOR DE FRUTAS (03/10/2026) — as Akuma no Mi da arena (singleplayer)
#  no Modo História, com preços definidos em PerfilDeFrutas.
#
#  Decisões do dono: o kit da arena na escala da história (`PerfilDeFrutas.da_arena`)
#  e a compra vai para o INVENTÁRIO (N › FRUTAS) — come-se quando quiser, trocando
#  a fruta atual. A Rocket não está aqui: ela é a fruta do mapa da história.
# ============================================================================


func fala() -> String:
	return "Frutas do diabo · as novas primeiro. Só dá para ter uma no corpo."


func linhas(prog: ProgressaoDoPersonagem, _bib: BibliotecaDeModelos) -> Array[Dictionary]:
	var saida: Array[Dictionary] = []
	var ids := PerfilDeFrutas.frutas_a_venda()
	ids.sort_custom(PerfilDeFrutas.antes_na_loja)
	for id in ids:
		var preco := PerfilDeFrutas.preco_na_loja(id)
		var partes: Array[String] = []
		var guardadas := prog.quantas_akuma(id)
		if guardadas > 0:
			partes.append("%d no inventário" % guardadas)
		var tag := ItensDeFruta.tag_akuma(id)
		var flecha := ItensDeFruta.e_flecha(tag)
		if prog.fruta == id:
			partes.append("o Stand já está com você" if flecha else "é a que você comeu")
		elif flecha:
			partes.append("crave no peito para despertar o %s" % ItensDeFruta.STANDS[id])
		var item := linha(id, ItensDeFruta.nome(tag) if flecha else PerfilDeFrutas.nome_da_fruta(id), "  ·  ".join(partes),
			[botao("Comprar", "comprar", prog.ouro >= preco)])
		item["preco"] = preco
		item["imagem"] = ItensDeFruta.icone_da_flecha(id) if flecha else PerfilDeFrutas.imagem_na_loja(id)
		saida.append(item)
	return saida


func executar(prog: ProgressaoDoPersonagem, _bib: BibliotecaDeModelos, acao: String, id: String) -> String:
	if acao != "comprar":
		return ""
	var preco := PerfilDeFrutas.preco_na_loja(id)
	if prog.ouro < preco:
		return "Sem moedas  ·  venda peixes ao pescador"
	if prog.comprar_fruta(id, preco):
		if ItensDeFruta.e_flecha(ItensDeFruta.tag_akuma(id)):
			return "%s comprada  ·  ponha na barra e use o botão direito" % ItensDeFruta.nome(ItensDeFruta.tag_akuma(id))
		return "%s comprada  ·  N › FRUTAS para comer" % PerfilDeFrutas.nome_da_fruta(id)
	return ""
