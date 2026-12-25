class_name LojaDoBau
extends LojaDeNpc
# ============================================================================
#  JANELA DO BAÚ (16/12/2026): duas listas na `JanelaDeLoja` — o que está NO BAÚ (botão "Pegar", uma pilha por vez) e o que está na MOCHILA
#  (botão "Guardar", uma pilha por vez). Limite: `ObjetoColocado.LADOS_DO_BAU` tipos de item diferentes no baú.
#  GATILHO: grade de 27 espaços arrastável se o dono achar a lista lenta para mudar muitas coisas.
# ============================================================================
var bau: ObjetoColocado


func _init(b: ObjetoColocado = null) -> void:
	bau = b


func fala() -> String:
	return "Baú: o que você guardar fica aqui, no lugar onde ele estiver."


func linhas(prog: ProgressaoDoPersonagem, _bib: BibliotecaDeModelos) -> Array[Dictionary]:
	var saida: Array[Dictionary] = []
	if bau == null:
		return saida
	for id: String in bau.conteudo:
		var item := linha("p|" + id, "%s  ×%d" % [RegrasDeItens.nome(id), int(bau.conteudo[id])], "no baú", [botao("Pegar", "pegar", true)])
		item["textura"] = RegrasDeItens.icone(id)
		saida.append(item)
	var mochila := {}
	for i in range(InventarioMinecraft.MOCHILA_INI, InventarioMinecraft.HOTBAR_FIM):
		var s: McItem.Pilha = prog.inventario.slots[i]
		if not s.isEmpty():
			var id := InventarioMinecraft.id_de(s)
			mochila[id] = int(mochila.get(id, 0)) + s.quantidade
	for id: String in mochila:
		var cabe := bau.conteudo.has(id) or bau.conteudo.size() < ObjetoColocado.LADOS_DO_BAU
		var item := linha("g|" + id, "%s  ×%d" % [RegrasDeItens.nome(id), int(mochila[id])], "na mochila" + ("" if cabe else "  ·  baú cheio"),
			[botao("Guardar", "guardar", cabe)])
		item["textura"] = RegrasDeItens.icone(id)
		saida.append(item)
	return saida


func executar(prog: ProgressaoDoPersonagem, _bib: BibliotecaDeModelos, acao: String, id: String) -> String:
	if bau == null:
		return ""
	var item := id.get_slice("|", 1)
	if acao == "pegar":
		var n := mini(int(bau.conteudo.get(item, 0)), RegrasDeItens.limite(item))
		var tirou := bau.tirar(item, n)
		var resto := prog.inventario.inserir(InventarioMinecraft.nova(item, tirou))
		if not resto.isEmpty():
			bau.guardar(item, resto.quantidade)                    # não coube: volta para o baú, nada some
			return "Mochila cheia"
		prog.mudou.emit()
		return ""
	if acao == "guardar":
		var n := mini(prog.inventario.contar(item), RegrasDeItens.limite(item))
		if n > 0 and prog.inventario.remover(item, n):
			bau.guardar(item, n)
			prog.mudou.emit()
		return ""
	return ""
