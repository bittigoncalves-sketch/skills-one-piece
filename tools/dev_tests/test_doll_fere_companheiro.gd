extends SceneTree
## A Doll (e os demais inimigos) escolhem e ferem um companheiro da tripulação.
var falhas := 0

class SistemaFalso extends Node:
	signal aviso(texto: String)
	var progressao
	var jogador_de: Callable
	func proteger(_q: Node, _d: float) -> bool:
		return false
	func registrar_morte(_id: String) -> void:
		pass

func _init() -> void:
	_rodar.call_deferred()

func ok(c: bool, m: String) -> void:
	print(("  ok " if c else "  FALHA ") + m)
	falhas += 0 if c else 1

func quadros(n: int) -> void:
	for i in n:
		await physics_frame

func _rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://test_doll_companheiro.json")
	root.get_node("GameFlow").start_story()
	await quadros(150)
	var j: Node3D = get_first_node_in_group("player")
	var sistema := SistemaFalso.new()
	sistema.progressao = current_scene.get("progressao")
	var longe: Vector3 = j.global_position + Vector3(30, 0, 0)
	sistema.jogador_de = func() -> Node3D: return j
	root.add_child(sistema)
	var aliado = load("res://src/historia/tripulantes/aliado_da_tripulacao.gd").new()
	load("res://src/historia/tripulantes/provisoes.gd").estado(sistema.progressao).membros["teste"] = {"vida": 500.0}
	load("res://src/historia/tripulantes/provisoes.gd").estado(sistema.progressao).membros["teste"] = {"vida": 500.0}
	aliado.sistema = sistema
	aliado.id = "teste"
	current_scene.add_child(aliado)
	aliado.global_position = longe
	aliado.montar("teste", load("res://src/world/biblioteca_modelos.gd").padrao())
	aliado.set_meta("membro_tripulacao", "teste")
	aliado.set_physics_process(false)
	aliado.health = 500.0
	var dados = load("res://src/historia/east_blue/dados_east_blue.gd")
	var doll = load("res://src/historia/east_blue/personagem_mine_piece.gd").new()
	var ficha: Dictionary = dados.ficha("doll")
	doll.montar(ficha, str(ficha.get("modelo", "")))
	doll.renasce = false
	doll.position = longe + Vector3(1.6, 0, 0)
	doll.ponto_de_origem = doll.position
	current_scene.add_child(doll)
	doll.global_position = longe + Vector3(1.6, 0, 0)
	await quadros(400)
	# item entregue: aparece na mão e muda o jeito de lutar
	var C = load("res://src/historia/tripulantes/companheiros.gd")
	for arma in ["arsenal:mosquete", "minecraft:iron_sword", "jogo:machado"]:
		aliado.visual.mostrar_arma(arma)
		ok(aliado.visual.tem_arma_na_mao(), "segura " + arma)
	ok(C.alcance_de_briga("guerreiro", "arsenal:mosquete") >= 18.0, "com mosquete briga de longe")
	ok(str(C.escolher_golpe("guerreiro", 12.0, {}, "arsenal:mosquete")[0]) == "Tiro de mosquete", "com mosquete atira a 12 m")
	aliado.visual.mostrar_arma("")
	ok(not aliado.visual.tem_arma_na_mao(), "devolvida, a mão fica livre")
	print("  vida do companheiro=", aliado.health, " alvo da Doll=", doll.cerebro.alvo)
	ok(doll.cerebro.alvo == aliado, "a Doll mira o companheiro")
	ok(500.0 - aliado.health >= 30.0, "a Doll fere o companheiro várias vezes (%.0f em 7 s)" % (500.0 - aliado.health))
	print("=== doll x companheiro: %d falhas ===" % falhas)
	quit(1 if falhas else 0)
