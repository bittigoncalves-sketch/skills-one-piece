extends SceneTree
## SONDA DE ITENS NO CHÃO NO CO-OP — LADO CONVIDADO (16/12/2026). Suba DEPOIS do host (net_item_chao_host.gd).
var falhas := 0
func ok(c: bool, t: String) -> void:
	print(("PASS " if c else "FALHA ") + t)
	if not c: falhas += 1
func _init() -> void:
	rodar.call_deferred()
func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://coop_cliente_item.json")
	ok(root.get_node("GameFlow").join_room("127.0.0.1", 24565), "CONVIDADO: join_room aceitou")
	for i in 1800:
		await physics_frame
		if current_scene != null and current_scene.is_in_group("modo_historia_convidado") and current_scene.pronto: break
	var cena = current_scene
	var itens: ItensNoChao = cena.itens_no_chao
	ok(itens != null, "CONVIDADO: a cena tem o gerenciador de itens no chão")
	var recebido := []
	itens.capacidade = func(_id: String) -> int: return 64
	itens.receptor = func(id: String, n: int, dano: int, extra: Dictionary) -> void: recebido.append([id, n])
	for i in 3600:                                               # A (largado antes de entrar) chega pelo pedir_tudo; B (ao vivo) pela criação
		await physics_frame
		if itens.itens.size() >= 2: break
	ok(itens.itens.size() == 2, "CONVIDADO: vê os dois itens do host (%d)" % itens.itens.size())
	var a: ItemNoChao = null
	var b: ItemNoChao = null
	for it in itens.itens.values():
		if it.id == "minecraft:stone": a = it
		else: b = it
	ok(a != null and a.quantidade == 3 and b != null and b.quantidade == 2, "CONVIDADO: A = 3 × pedra e B = 2 × carvão")
	for i in 240:
		await physics_frame
		if a != null and a.pousou: break
	ok(a != null and a.pousou, "CONVIDADO: o item A pousou na tela dele")
	var eu: Node3D = cena.jogador_local()
	var pos_a: Vector3 = a.global_position
	ok(eu != null, "CONVIDADO: tem jogador local")
	for i in 900:                                               # vai até onde os dois caíram (parado em cima, o servidor precisa ver o jogador perto)
		await physics_frame
		eu.global_position = pos_a + Vector3(0, 0.9, 0)
		if recebido.size() >= 2: break
	var por_id := {}
	for r in recebido: por_id[r[0]] = int(por_id.get(r[0], 0)) + int(r[1])
	ok(por_id.get("minecraft:stone", 0) == 3 and por_id.get("minecraft:coal", 0) == 2, "CONVIDADO: o servidor entregou 3 × pedra e 2 × carvão (%s)" % str(por_id))
	for i in 60: await physics_frame
	ok(itens.itens.is_empty(), "CONVIDADO: o chão dele ficou vazio (%d)" % itens.itens.size())
	print("ITEM_CHAO_CONVIDADO falhas=%d" % falhas)
	quit(1 if falhas > 0 else 0)
