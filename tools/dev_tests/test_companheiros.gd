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
	ok(sistema.caidos.has(alvo), "aos 46 s ainda está caído (cronômetro de 60 s)")
	sistema._process(15.0)
	ok(not sistema.caidos.has(alvo) and is_equal_approx(float(corpo.health), float(C.dados(prog, alvo).vida_max)) \
		and corpo.global_position.distance_to(jogador.global_position) < 4.0 and bool(C.dados(prog, alvo).segue), "aos 60 s ressuscita ao lado do jogador, vida cheia, ainda no grupo")
	sistema.registrar_morte(alvo)
	corpo.queue_free()
	for i in 3: await process_frame
	var P2 = load("res://src/historia/tripulantes/provisoes.gd")
	ok(bool(P2.estado(prog).membros[alvo].morto), "morte registrada")
	sistema._process(61.0)
	prog.mudou.emit()
	for i in 5: await process_frame
	ok(not bool(P2.estado(prog).membros[alvo].morto) and sistema.corpos.has(alvo), "1 min depois da morte volta a nascer no grupo")
	# nível à mostra (23/12/2026)
	var Barras: GDScript = load("res://src/ui/barras_de_criaturas.gd")
	for id in sistema.corpos.keys():
		if sistema.caidos.has(id): sistema.levantar(id)
	var danos: Array[float] = []
	for n: int in [7, 42]:
		prog.nivel = n
		prog.mudou.emit()
		await process_frame
		var certos := 0
		var vivos := 0
		for id in sistema.corpos:
			var c = sistema.corpos[id]
			if not is_instance_valid(c): continue
			vivos += 1
			var et := c.get_node_or_null("Etiqueta") as Label3D
			if Barras.nivel_de(c) == n and et != null and et.text.begins_with("N%d · " % n): certos += 1
		ok(vivos > 0 and certos == vivos, "jogador no nível %d: %d de %d aliados mostram N%d" % [n, certos, vivos, n])
		danos.append(C.fator_de_dano(prog, C.seguindo(prog)[0]))
	ok(danos[1] > danos[0], "e o dano sobe junto (%.2f → %.2f)" % [danos[0], danos[1]])
	print("COMPANHEIROS ok=%d falhas=%d" % [ok_n, falhas])
	quit(1 if falhas else 0)
