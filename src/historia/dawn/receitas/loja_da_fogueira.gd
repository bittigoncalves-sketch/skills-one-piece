extends LojaDeNpc
## A FOGUEIRA como "loja" (04/12/2026): a janela de loja lista as receitas (`ReceitasDaIlha`); o botão cozinha com o estoque do B.
const Provisoes := preload("res://src/historia/tripulantes/provisoes.gd")


func fala() -> String:
	return "A fogueira está acesa. O que vai cozinhar com o que colheu?"


func linhas(prog: ProgressaoDoPersonagem, _bib: BibliotecaDeModelos) -> Array[Dictionary]:
	var r: Array[Dictionary] = []
	for prato: String in ReceitasDaIlha.RECEITAS:
		var f: Dictionary = Provisoes.ITENS[prato]
		var efeito := "+%d fome" % f.fome if float(f.fome) > 0 else "+%d sede" % f.sede
		if float(f.get("cura", 0.0)) > 0.0:
			efeito += " · cura %d%%" % roundi(float(f.cura) * 100.0)
		var n := ReceitasDaIlha.quantas(prog, prato)
		r.append(linha(prato, str(f.nome), "%s  ←  %s · dá para %d" % [efeito, ReceitasDaIlha.texto_dos_ingredientes(prato), n],
			[botao("Cozinhar", "cozinhar", n > 0)]))
	return r


func executar(prog: ProgressaoDoPersonagem, _bib: BibliotecaDeModelos, acao: String, id: String) -> String:
	if acao != "cozinhar" or not ReceitasDaIlha.RECEITAS.has(id):
		return ""
	if ReceitasDaIlha.cozinhar(prog, id):
		return "%s pronto — guardado no B." % Provisoes.ITENS[id].nome
	var faltas := ReceitasDaIlha.falta(prog, id)
	var partes: PackedStringArray = []
	for item: String in faltas:
		partes.append("%d %s" % [faltas[item], Provisoes.ITENS[item].nome])
	return "Falta: " + ", ".join(partes)
