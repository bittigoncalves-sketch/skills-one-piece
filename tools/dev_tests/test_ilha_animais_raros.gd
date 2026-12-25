extends SceneTree
## ILHA DOS ANIMAIS RAROS no MAPA REAL (23/12/2026). Rodar: TETO_S=590 tools/dev_tests/testar.sh test_ilha_animais_raros
## Prova: ilha secundária (a bússola não aponta), monta, chegada em terra, cais com chão, estrada até o covil e o morro caminhável, chefe nasce no covil, não sai dele,
## ninguém mais hostil nasce, e quanto a ilha custa (peças, ms, MB).
## Outra ilha de fera = um teste que estende este e troca `dados()` (molde: test_ilha_ninho.gd).
var falhas := 0


## chefes: [[espécie, covil]] · chao: [[nome, ponto]] · estrada: pontos do `caminhos` do gerador; tudo em metros a partir do centro da ilha.
func dados() -> Dictionary:
	return {"id": "ilha_animais_raros",
		"chefes": [["fera_urso_tigre", Vector3(0, 0, -92)], ["fera_tigre_elefante", Vector3(98, 0, 4)], ["fera_tartaruga_vaca", Vector3(-98, 0, 10)]],
		"chao": [["chegada (borda oeste)", Vector3(-134, 0, 0)], ["cais", Vector3(0, 0, 122)], ["meio da estrada", Vector3(-58, 0, 14)], ["covil", Vector3(0, 0, -80)],
			["topo do morro", Vector3(0, 0, 3)], ["clareira leste", Vector3(98, 0, 4)], ["brejo oeste", Vector3(-98, 0, 10)]],
		"estrada": [Vector2(0, 122), Vector2(0, 80), Vector2(-34, 56), Vector2(-58, 14), Vector2(-46, -32), Vector2(-8, -48), Vector2(28, -30), Vector2(30, 2), Vector2(10, 6)]}


func _init() -> void:
	rodar.call_deferred()


func ok(cond: bool, texto: String) -> void:
	print(("  ✅ " if cond else "  ❌ FALHA ") + texto)
	if not cond:
		falhas += 1


func quadros(n: int) -> void:
	for i in n:
		await physics_frame


## O RELEVO sob o ponto: atravessa jogador, bicho, NPC, árvore (sem isto o raio batia na cabeça do próprio jogador e o teste passava em mar aberto).
func chao(p: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(Vector3(p.x, 120, p.z), Vector3(p.x, -20, p.z), 1)
	var fora: Array[RID] = []
	for i in 24:
		q.exclude = fora
		var h: Dictionary = current_scene.get_world_3d().direct_space_state.intersect_ray(q)
		if h.is_empty() or RelevoEmBlocos.e_relevo(h.collider):
			return h
		fora.append(h.rid)
	return {}


func rodar() -> void:
	var D := dados()
	var ID: String = D.id
	var Ilhas = load("res://src/historia/ilhas/ilhas.gd")
	ok(Ilhas.existe(ID) and not Ilhas.JORNADA.has(ID), "existe e está fora da jornada")
	ok(Ilhas.JORNADA.all(func(i: String) -> bool: return Ilhas.proxima(i) != ID), "nenhuma bússola leva a ela")
	var caminho := "user://teste_%s.json" % ID
	DirAccess.remove_absolute(ProjectSettings.globalize_path(caminho))
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", caminho)
	root.get_node("GameFlow").start_story()
	var p: CharacterBody3D = null
	for i in 3000:
		await physics_frame
		p = get_first_node_in_group("player")
		if p != null and current_scene != null and current_scene.get("_streaming") != null and current_scene.get("_npcs") != null and current_scene.get("_animais") != null:
			break
	ok(p != null, "o modo história subiu")
	if p == null:
		quit(1)
		return
	await quadros(60)
	p.set_meta("damage_immune", true)
	var cena = current_scene
	var caixa: Rect2 = cena._streaming.caixas[ID]
	var c := Vector3(caixa.get_center().x, 0, caixa.get_center().y)
	if cena._streaming.esta_carregada(ID):                 # headless abre com tudo montado: descarrega para medir e provar a volta
		cena._streaming.descarregar(ID)
		await quadros(60)
		ok(cena._animais.animais.filter(func(a) -> bool: return is_instance_valid(a) and str(a.especie).begins_with("fera_") and caixa.has_point(Vector2(a.global_position.x, a.global_position.z))).is_empty(), "descarregar a ilha leva os chefes junto")
	var mem0 := OS.get_static_memory_usage() / 1048576.0
	var nos0 := Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	var t0 := Time.get_ticks_msec()
	await cena._streaming.garantir(ID)
	print("CUSTO montar=%d ms  memória +%.1f MB  nós +%d" % [Time.get_ticks_msec() - t0, OS.get_static_memory_usage() / 1048576.0 - mem0, Performance.get_monitor(Performance.OBJECT_NODE_COUNT) - nos0])
	for par in D.chefes:
		await um_chefe(cena, p, Ilhas.niveis(ID), str(par[0]), c + (par[1] as Vector3))
	await extra(cena, p, c)
	print("CUSTO com o jogador na ilha: memória +%.1f MB" % (OS.get_static_memory_usage() / 1048576.0 - mem0))
	# chegada e caminhos
	for par in D.chao:
		p.global_position = c + (par[1] as Vector3) + Vector3(0, 30, 0)
		p.velocity = Vector3.ZERO
		await quadros(50)
		var g := chao(c + (par[1] as Vector3))
		ok(not g.is_empty() and float(g.position.y) > 0.0, "%s em terra firme (y %.2f)" % [par[0], g.position.y if not g.is_empty() else NAN])
	# subir a pé a espiral: nenhum degrau da estrada maior que o passo
	var gerador = load("res://tools/mapa_ilha/gerador_de_ilha.gd")
	var curva: PackedVector2Array = gerador.curva_da_estrada(D.estrada)
	var antes := NAN
	var pior := 0.0
	var bloqueios := 0
	for q in curva:
		p.global_position = c + Vector3(q.x, 25, q.y)
		p.velocity = Vector3.ZERO
		await quadros(2)
		var g := chao(c + Vector3(q.x, 0, q.y))
		if g.is_empty():
			bloqueios += 1
			continue
		if not is_nan(antes):
			pior = maxf(pior, absf(float(g.position.y) - antes))
		antes = float(g.position.y)
	ok(bloqueios == 0 and pior <= 1.3, "a estrada é caminhável até o fim (maior degrau em 2 m: %.2f; sem chão: %d)" % [pior, bloqueios])
	var cais: Array = cena._npcs.npcs.filter(func(n) -> bool: return is_instance_valid(n) and str(n.name).begins_with("Cais_") and caixa.grow(40).has_point(Vector2(n.global_position.x, n.global_position.z)))
	ok(cais.size() >= 3, "o pessoal do cais está lá (%d)" % cais.size())
	for n in cais:
		p.global_position = n.global_position + Vector3(0, 1.2, 4)
		await quadros(45)
		n.assentar_no_chao()
		var g := chao(n.global_position + Vector3(0.9, 0, 0))
		ok(not g.is_empty() and absf(float(g.position.y) - n.global_position.y) < 1.2, "%s pisa no chão" % n.tipo)
	var hostis: Array = get_nodes_in_group("enemy").filter(func(n) -> bool: return n is Node3D and caixa.has_point(Vector2(n.global_position.x, n.global_position.z)) and not (n is AnimalDaIlha) and not str(n.name).begins_with("MPN_doll_"))      # a Doll nasce em toda ilha a partir da terceira: regra do dono (18/12/2026)
	ok(hostis.is_empty(), "nenhum pirata ou marinheiro solto %s" % str(hostis.map(func(n) -> String: return "%s em %s" % [n.name, str(n.global_position - c)])))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(caminho))
	print("%s falhas=%d" % [ID.to_upper(), falhas])
	quit(1 if falhas else 0)


## O que só esta ilha tem; `c` = centro da ilha.
func extra(_cena: Node, _p: CharacterBody3D, _c: Vector3) -> void:
	pass


func um_chefe(cena: Node, p: CharacterBody3D, niveis: Vector2i, especie: String, covil: Vector3) -> void:
	# segura o jogador perto do covil para o relevo ganhar colisão
	p.global_position = covil + Vector3(0, 12, 34)
	p.velocity = Vector3.ZERO
	await quadros(240)
	var feras: Array = cena._animais.animais.filter(func(a) -> bool: return is_instance_valid(a) and a.especie == especie)
	ok(feras.size() == 1, "%s: um só (%d)" % [especie, feras.size()])
	if feras.size() == 1:
		var b: AnimalDaIlha = feras[0]
		var d := Vector2(b.ponto_de_origem.x - covil.x, b.ponto_de_origem.z - covil.z)
		ok(absf(d.x) <= 22.5 and absf(d.y) <= 20.5, "nasceu no covil (%.1f, %.1f)" % [d.x, d.y])
		var h := chao(covil)
		ok(not h.is_empty() and b.global_position.y < float(h.position.y) + 6.0 and b.global_position.y > float(h.position.y) - 3.0, "está no chão (fera %.1f, chão %.1f)" % [b.global_position.y, h.position.y if not h.is_empty() else NAN])
		await quadros(150)
		ok(int(b.get_meta("nivel", 0)) == niveis.y, "chefe no topo da faixa (nível %s de %s)" % [b.get_meta("nivel", 0), str(niveis)])
		# persegue dentro e larga fora
		var rumo := Vector3(covil.x - b.global_position.x, 0, covil.z - b.global_position.z)          # para o centro: chefe não ataca quem está fora do covil
		p.global_position = b.global_position + Vector3.UP + (rumo.normalized() if rumo.length() > 0.5 else Vector3.BACK) * 9.0
		var atacou := false
		for i in 600:
			await physics_frame
			atacou = atacou or b.combate.ativo()
			if atacou:
				break
		ok(atacou, "vê o jogador e ataca")
		if not atacou:
			print("    estado %s, a %.1f m do jogador, da âncora %.1f m, processa %s, visível %s, luta_com_chefe %s, congelado %s, intervalo %.1f, morrendo %s" % [AnimalDaIlha.Estado.keys()[b.estado],
				b.global_position.distance_to(p.global_position), b.global_position.distance_to(b.ponto_de_origem), b.is_physics_processing(), b.visible, ZonaDeCombate.luta_com_chefe,
				b.get_meta("is_frozen", false), b.combate._intervalo, p.get("morrendo")])
		var longe := 0.0
		for i in 900:                                        # o jogador recua devagar para o sul, sempre à vista dele
			var z := minf(b.global_position.z + 9.0, covil.z + 60.0)
			var g := chao(Vector3(covil.x, 0, z))
			p.global_position = Vector3(covil.x, (float(g.position.y) if not g.is_empty() else 3.0) + 1.0, z)
			p.velocity = Vector3.ZERO
			await physics_frame
			longe = maxf(longe, Vector2(b.global_position.x - covil.x, b.global_position.z - covil.z).length())
		ok(longe < 45.0, "não persegue para longe do covil (máximo %.1f m)" % longe)
