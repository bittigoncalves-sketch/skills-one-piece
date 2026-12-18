extends SceneTree
## Companheiros (17/12/2026): classes distintas, limite de 6, lealdade, fatia do ouro, compras, equipar, cair/reanimar e vida do navio.
var ok_n := 0
var falhas := 0

func ok(c: bool, m: String) -> void:
	if c: ok_n += 1
	else:
		falhas += 1
		print("  ❌ " + m)

func _init() -> void:
	rodar.call_deferred()

func rodar() -> void:
	var C: GDScript = load("res://src/historia/tripulantes/companheiros.gd")
	var P: GDScript = load("res://src/historia/tripulantes/provisoes.gd")
	var prog := ProgressaoDoPersonagem.new()
	var ids: Array[String] = []
	for i in 9:
		prog.sistema_gravar("recrutas", {}) if false else null
	var recrutas := {}
	for i in 9:
		recrutas["recruta_%d" % i] = {"modelo": "pi_pirate_m_ref", "nome": "R%d" % i, "vida": 100.0}
	prog.sistemas["recrutas"] = recrutas
	for i in 9:
		var id := "humano_recruta_%d" % i
		ok(P.adicionar(prog, id), "entra " + id)
		C.dados(prog, id)
		ids.append(id)
	var classes := {}
	for i in 8: classes[C.dados(prog, ids[i]).classe] = true
	ok(classes.size() == 8, "8 primeiros com classes diferentes (%d)" % classes.size())
	ok(C.seguindo(prog).size() == 6, "no máximo 6 seguem (%d)" % C.seguindo(prog).size())
	var fora := ids.filter(func(i): return not bool(C.dados(prog, i).segue))
	ok(not C.definir_segue(prog, fora[0], true).is_empty(), "o sétimo é recusado")
	var um: String = C.seguindo(prog)[0]
	var m: Dictionary = C.dados(prog, um)
	C.repartir(prog, 100)
	ok(m.dinheiro + m.comida * 3 >= 10, "seguidor recebe a fatia e compra comida (%d moedas, %d)" % [m.dinheiro, m.comida])
	ok(C.dados(prog, fora[0]).dinheiro == 0, "quem está no navio não recebe")
	C.repartir(prog, 2000)
	ok(m.armadura.has("1"), "com dinheiro compra armadura")
	ok(C.fator_de_dano_recebido(m) < 1.0, "armadura reduz o dano")
	m.lealdade = 10.0
	C.definir_segue(prog, um, false)
	ok(not C.definir_segue(prog, um, true).is_empty(), "lealdade baixa se recusa a seguir")
	prog.inventario.inserir(InventarioMinecraft.nova("minecraft:iron_helmet", 1))
	ok(C.equipar(prog, um, "minecraft:iron_helmet") and prog.inventario.contar("minecraft:iron_helmet") == 0, "equipa o capacete do jogador")
	C.recolher_itens(prog, um)
	ok(prog.inventario.contar("minecraft:iron_helmet") == 1, "e devolve")
	for classe in C.CLASSES:
		ok((C.CLASSES[classe].golpes as Array).size() <= 3, classe + ": até 3 golpes")

	# cair e reanimar, no sistema real
	var sistema: Node = load("res://src/historia/tripulantes/sobrevivencia.gd").new()
	sistema.progressao = prog
	var jogador := Node3D.new()
	root.add_child(jogador)
	sistema.jogador_de = func(): return jogador
	sistema.biblioteca = BibliotecaDeModelos.padrao()
	var mundo := Node3D.new()
	root.add_child(mundo)
	mundo.add_child(sistema)
	for i in 5: await process_frame
	ok(sistema.corpos.size() == C.seguindo(prog).size() and sistema.corpos.size() > 0, "nasce um corpo por seguidor (%d)" % sistema.corpos.size())
	var alvo: String = sistema.corpos.keys()[0]
	var corpo: Node3D = sistema.corpos[alvo]
	C.dados(prog, alvo).comida = 0
	jogador.global_position = corpo.global_position + Vector3(40, 0, 0)
	corpo.take_damage(9999.0)
	ok(sistema.caidos.has(alvo) and float(corpo.health) > 0, "golpe fatal derruba em vez de matar")
	corpo.take_damage(9999.0)
	ok(is_instance_valid(corpo), "caído não apanha")
	jogador.global_position = corpo.global_position + Vector3(1, 0, 0)
	sistema._process(3.1)
	ok(not sistema.caidos.has(alvo) and float(corpo.health) > 1.0, "perto por 3 s levanta")
	corpo.take_damage(9999.0)
	jogador.global_position = corpo.global_position + Vector3(40, 0, 0)
	corpo.global_position += Vector3(200, 0, 0)          # longe do médico e do jogador
	sistema._process(46.0)
	ok(not sistema.corpos.has(alvo) and not bool(C.dados(prog, alvo).segue), "sem socorro volta ao navio")
	print("COMPANHEIROS ok=%d falhas=%d" % [ok_n, falhas])
	quit(1 if falhas else 0)
