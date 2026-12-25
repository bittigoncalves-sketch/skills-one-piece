extends SceneTree
# Trio do cais no MAPA REAL (16/12/2026): sobe o Modo História, carrega cada ilha, leva o jogador até a fileira e MEDE: o NPC achou chão (assentar_no_chao), o corpo cabe (cápsula sem
# colisão com construção) e a fileira está em terra (não em água). Rodar:
#   godot --headless --path . --fixed-fps 60 --script res://tools/dev_tests/test_npcs_do_cais_no_mapa.gd
var _f := 0
func ok(m: String, c: bool) -> void:
	print(("  ok  " if c else "  FALHA  ") + m)
	if not c: _f += 1
func frames(n: int) -> void:
	for i in n: await physics_frame

func _init() -> void: _rodar.call_deferred()

func _rodar() -> void:
	await process_frame
	print("\n===== TRIO DO CAIS NO MAPA =====")
	var caminho := "user://teste_cais.json"
	var prog := ProgressaoDoPersonagem.new()
	prog.nivel = 5
	prog.salvar(caminho)
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", caminho)
	root.get_node("GameFlow").start_story()
	var p: Node3D = null
	for i in 3000:
		await physics_frame
		p = get_first_node_in_group("player")
		if p != null and current_scene != null and current_scene.get("_streaming") != null and current_scene.get("_npcs") != null:
			break
	ok("o modo história subiu", p != null)
	if p == null:
		quit(1); return
	await frames(60)
	p.set_meta("damage_immune", true)
	var cena = current_scene
	var st = cena._streaming
	var Ilhas = load("res://src/historia/ilhas/ilhas.gd")
	var ids: Array = Ilhas.TABELA.keys()
	var total := 0
	for id in ids:
		await st.garantir(id)
		var copias: Array = cena._npcs.npcs.filter(func(n): return is_instance_valid(n) and str(n.name).begins_with("Cais_"))
		print("-- %s: %d cópias carregadas no total" % [Ilhas.nome(id), copias.size()])
	var todas: Array = cena._npcs.npcs.filter(func(n): return is_instance_valid(n) and str(n.name).begins_with("Cais_"))
	total = todas.size()
	ok("há cópias do trio no mundo (%d)" % total, total >= 21 * 3 - 4)
	var por_tipo := {}
	for n in todas:
		por_tipo[n.tipo] = int(por_tipo.get(n.tipo, 0)) + 1
	print("   por tipo: ", por_tipo)
	var sem_chao := 0
	var batendo := 0
	var espaco: PhysicsDirectSpaceState3D
	for n in todas:
		p.global_position = n.global_position + Vector3(0, 1.2, 4.0)
		p.velocity = Vector3.ZERO
		await frames(45)
		var y0: float = n.global_position.y
		var corr: float = n.assentar_no_chao()
		espaco = n.get_world_3d().direct_space_state
		var pe: Vector3 = n.global_position
		var raio := PhysicsRayQueryParameters3D.create(pe + Vector3.UP * 1.0, pe + Vector3.DOWN * 3.0)
		var h := espaco.intersect_ray(raio)
		var tem_chao: bool = not h.is_empty() and absf(float(h["position"].y) - pe.y) < 0.35
		if not tem_chao: sem_chao += 1
		var cap := CapsuleShape3D.new(); cap.radius = 0.4; cap.height = 1.7
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = cap
		q.transform = Transform3D(Basis(), pe + Vector3.UP * 1.4)      # sobe a cápsula acima do degrau de meio-bloco (0,44 m): encostar nele não é "dentro da parede"
		q.collision_mask = 1
		var cs: Array = espaco.intersect_shape(q, 8)
		var lixo: Array = cs.filter(func(c): return c["collider"] != n and not (c["collider"] is NpcDaIlha) and not (c["collider"] as Node).is_in_group("player"))
		if not lixo.is_empty(): batendo += 1
		print("   %-46s y0=%6.2f corr=%5.2f chao=%s batendo=%s" % [n.name, y0, corr, str(tem_chao), str(lixo.map(func(c): return (c["collider"] as Node).name))])
	ok("todo o trio tem chão sob os pés (%d sem)" % sem_chao, sem_chao == 0)
	ok("ninguém nasce dentro de colisão (%d batendo)" % batendo, batendo == 0)
	print("\n===== %s =====" % ("TUDO OK" if _f == 0 else "%d FALHA(S)" % _f))
	quit(1 if _f > 0 else 0)
