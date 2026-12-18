class_name LojaDeEstacao
extends LojaDeNpc
# ============================================================================
#  JANELA DA BANCADA E DA FORNALHA (16/12/2026): uma LISTA de receitas (`ReceitasDeOficio`); cada linha mostra o resultado, o que precisa e o que
#  falta, e o botão "Fabricar" só liga quando há tudo. Reaproveita a `JanelaDeLoja` (mesmo desenho, mesmo teclado/mouse das lojas).
#  Decisão de interface (minha, o dono só pediu a bancada como objeto): lista em vez de grade 3×3 — cada receita é uma linha, sem formato a decorar.
#  GATILHO: grade 3×3 se o dono pedir receitas por formato.
# ============================================================================
var estacao := "bancada"


func _init(est := "bancada") -> void:
	estacao = est


func fala() -> String:
	return "Bancada: madeira, pedra e ferro viram o que o mundo precisa." if estacao == "bancada" else "Fornalha: minério de ferro bruto + uma tora de lenha viram lingote."


func linhas(prog: ProgressaoDoPersonagem, _bib: BibliotecaDeModelos) -> Array[Dictionary]:
	var saida: Array[Dictionary] = []
	for r in ReceitasDeOficio.da_estacao(estacao):
		var precisa: Array[String] = []
		for ing: String in r["entradas"]:
			precisa.append("%d× %s" % [int(r["entradas"][ing]), ReceitasDeOficio.nome_do(ing)])
		var falta := ReceitasDeOficio.falta(prog.inventario, r)
		var detalhe := "precisa: " + ", ".join(precisa)
		if not falta.is_empty():
			var f: Array[String] = []
			for ing: String in falta:
				f.append("%d× %s" % [int(falta[ing]), ReceitasDeOficio.nome_do(ing)])
			detalhe += "  ·  falta: " + ", ".join(f)
		var item := linha(str(r["id"]), str(r["nome"]), detalhe, [botao("Fabricar", "fabricar", falta.is_empty())])
		item["textura"] = RegrasDeItens.icone(str(r["saida"]))
		saida.append(item)
	return saida


func executar(prog: ProgressaoDoPersonagem, _bib: BibliotecaDeModelos, acao: String, id: String) -> String:
	var r := ReceitasDeOficio.por_id(id)
	if acao != "fabricar" or r.is_empty():
		return ""
	if ReceitasDeOficio.fabricar(prog.inventario, r):
		prog.mudou.emit()
		return "%s fabricado(a)" % ReceitasDeOficio.nome_do(str(r["saida"]))
	return "Faltam ingredientes ou a mochila está cheia"
