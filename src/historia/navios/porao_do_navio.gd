extends Node
## PORÃO (17/12/2026, pedido do dono: o navio é a base). Perto do SEU barco, E abre o porão: guardar e pegar itens, deixar companheiros a bordo e
## chamá-los de volta. Usa a `JanelaDeLoja` como qualquer NPC (este nó é o "NPC" e a "loja"). O que está no porão afunda junto com o navio.
const C := preload("res://src/historia/tripulantes/companheiros.gd")
const Tripulacao := preload("res://src/historia/navios/tripulacao.gd")
const SISTEMA := "porao"
const VAGAS := 54
const PERTO := 6.0                    # m além do casco

class Loja extends LojaDeNpc:
	var porao: Node

	func fala() -> String:
		var id: String = porao.navio_perto()
		return "Porão · %d de %d vagas. O que fica aqui afunda junto se o navio for a pique." % [porao.itens(id).size(), porao.VAGAS]

	func vende() -> bool:
		return false

	func linhas(prog: ProgressaoDoPersonagem, bib: BibliotecaDeModelos) -> Array[Dictionary]:
		var saida: Array[Dictionary] = []
		var id: String = porao.navio_perto()
		var guardados: Array = porao.itens(id)
		for i in guardados.size():
			var e: Dictionary = guardados[i]
			saida.append(LojaDeNpc.linha("p%d" % i, "%s x%d" % [RegrasDeItens.nome(str(e.id)).get_slice(" · ", 0), int(e.n)], "no porão", [LojaDeNpc.botao("Pegar", "pegar")]))
		for i in range(InventarioMinecraft.MOCHILA_INI, InventarioMinecraft.HOTBAR_FIM):
			var p := prog.inventario.pilha(i)
			if porao.pode_guardar(p):
				saida.append(LojaDeNpc.linha("m%d" % i, "%s x%d" % [RegrasDeItens.nome(InventarioMinecraft.id_de(p)).get_slice(" · ", 0), p.quantidade], "na mochila", [LojaDeNpc.botao("Guardar", "guardar")]))
		for membro in prog.sistemas.get("sobrevivencia", {}).get("membros", {}):
			var dados := C.dados(prog, membro)
			var segue := bool(dados.segue)
			saida.append(LojaDeNpc.linha(str(membro), str(Tripulacao.aliado(prog, bib, membro).get("nome", membro)), "%s · %s" % [str(C.CLASSES.get(dados.classe, C.CLASSES.pet).nome), "com você" if segue else "a bordo"],
				[LojaDeNpc.botao("Deixar a bordo" if segue else "Chamar", "deixar" if segue else "chamar")]))
		return saida

	func executar(prog: ProgressaoDoPersonagem, _bib: BibliotecaDeModelos, acao: String, id: String) -> String:
		match acao:
			"guardar": return porao.guardar(int(id.substr(1)))
			"pegar": return porao.pegar(int(id.substr(1)))
			"deixar", "chamar":
				return C.definir_segue(prog, id, acao == "chamar")
		return ""


var progressao: ProgressaoDoPersonagem
var jogador_de: Callable
var navegacao: Node
var hud: CanvasLayer
var _loja := Loja.new()


func _ready() -> void:
	add_to_group("porao_do_navio")
	_loja.porao = self


func nome() -> String:
	return "Porão do navio"


func loja() -> LojaDeNpc:
	return _loja


## id do barco da frota em que (ou ao lado de que) o jogador está; "" se nenhum.
func navio_perto() -> String:
	var j: Node3D = jogador_de.call() if jogador_de.is_valid() else null
	if j == null or navegacao == null or navegacao.ativo():
		return ""
	for b in navegacao.barcos:
		if not is_instance_valid(b) or not b.has_meta("frota") or not b.is_inside_tree():
			continue
		var local: Vector3 = b.to_local(j.global_position)
		var casco: Vector3 = b.tamanho_casco
		if absf(local.x) <= casco.x * 0.5 + PERTO and absf(local.z) <= casco.z * 0.5 + PERTO and local.y > -6.0 and local.y < casco.y + 12.0:
			return str(b.get_meta("frota"))
	return ""


## Sem navio na frota não há base: o grupo pode ser chamado de qualquer lugar. Com navio, só a bordo ou ao lado dele.
func pode_chamar() -> bool:
	return progressao == null or progressao.barcos.is_empty() or not navio_perto().is_empty()


func itens(id: String) -> Array:
	return (progressao.dados_de(SISTEMA).get(id, []) as Array)


func pode_guardar(p: McItem.Pilha) -> bool:
	# Item com NBT (encantado, com nome) perderia os dados no porão; os fixos da barra (`jogo:`) não saem da mochila.
	return p != null and not p.isEmpty() and not p.hasTag() and not InventarioMinecraft.PERMANENTES.has(InventarioMinecraft.id_de(p))


func guardar(vaga: int) -> String:
	var id := navio_perto()
	var p := progressao.inventario.pilha(vaga)
	if id.is_empty() or not pode_guardar(p):
		return ""
	var lista := itens(id)
	if lista.size() >= VAGAS:
		return "O porão está cheio"
	lista.append({"id": InventarioMinecraft.id_de(p), "n": p.quantidade, "d": p.dano})
	progressao.inventario.slots[vaga] = InventarioMinecraft.vazia()
	_gravar(id, lista)
	return "Guardado no porão"


func pegar(indice: int) -> String:
	var id := navio_perto()
	var lista := itens(id) if not id.is_empty() else []
	if indice < 0 or indice >= lista.size():
		return ""
	var e: Dictionary = lista[indice]
	var p := InventarioMinecraft.nova(str(e.id), int(e.n))
	p.dano = int(e.get("d", 0))
	var resto := progressao.inventario.inserir(p)
	if resto.isEmpty():
		lista.remove_at(indice)
	elif resto.quantidade == int(e.n):
		return "A mochila está cheia"
	else:
		e["n"] = resto.quantidade
	_gravar(id, lista)
	return "Pegou do porão"


## Guarda a pilha presa ao mouse (grade do navio). "" = guardou; senão, o motivo.
func guardar_do_cursor() -> String:
	var id := navio_perto()
	var p := progressao.inventario.cursor
	if id.is_empty() or p.isEmpty():
		return "Chegue perto do seu navio"
	if not pode_guardar(p):
		return "Este item não vai para o porão"
	var lista := itens(id)
	if lista.size() >= VAGAS:
		return "O porão está cheio"
	lista.append({"id": InventarioMinecraft.id_de(p), "n": p.quantidade, "d": p.dano})
	progressao.inventario.cursor = InventarioMinecraft.vazia()
	_gravar(id, lista)
	return ""


func pegar_no_cursor(indice: int) -> String:
	var id := navio_perto()
	var lista := itens(id) if not id.is_empty() else []
	if indice < 0 or indice >= lista.size() or not progressao.inventario.cursor.isEmpty():
		return ""
	var e: Dictionary = lista[indice]
	var p := InventarioMinecraft.nova(str(e.id), int(e.n))
	p.dano = int(e.get("d", 0))
	progressao.inventario.cursor = p
	lista.remove_at(indice)
	_gravar(id, lista)
	return ""


func _gravar(id: String, lista: Array) -> void:
	var todos := progressao.dados_de(SISTEMA)
	todos[id] = lista
	progressao.inventario._avisar()
	progressao.gravar_dados(SISTEMA, todos)


# ---- contrato de interagível da HUD (tecla E)
func interagir() -> bool:
	if navio_perto().is_empty() or hud == null:
		return false
	hud.abrir_mochila()          # a mochila com a grade do navio ao lado (18/12/2026); quem fica a bordo se escolhe na aba COMPANHEIROS
	return true


func dica() -> String:
	return "[E] Inventário do navio" if not navio_perto().is_empty() else ""
