extends SceneTree
## SONDA DO CO-OP DO MODO HISTÓRIA — LADO HOST (2 processos, 30/11/2026). Suba ESTE primeiro (porta 24565 fixa):
##   godot --headless --path . --script tools/dev_tests/net_historia_host_probe.gd      e depois      ... net_historia_client_probe.gd
## Cria a sala do Modo História, espera um convidado e confere que o servidor tem os DOIS jogadores ("1" e o id do convidado).
var falhas := 0

func ok(c: bool, t: String) -> void:
	print(("PASS " if c else "FALHA ") + t)
	if not c:
		falhas += 1

func _init() -> void:
	rodar.call_deferred()

func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://coop_host.json")
	root.get_node("GameFlow").create_room_historia()
	var jogadores: Node = null
	for i in 1800:
		await physics_frame
		jogadores = current_scene.get_node_or_null("Players") if current_scene != null else null
		if jogadores != null and jogadores.get_node_or_null("1") != null:
			break
	ok(jogadores != null and jogadores.get_node_or_null("1") != null, "HOST: o jogador do anfitrião nasceu pelo spawner")
	ok(root.get_node("GameFlow").modo_da_sala == "historia", "HOST: a sala é do modo história")
	print("HOST: esperando o convidado...")
	var convidado := ""
	for i in 36000:                                              # até ~10 min
		await physics_frame
		if jogadores != null and jogadores.get_child_count() >= 2:
			for n in jogadores.get_children():
				if n.name != &"1":
					convidado = str(n.name)
			break
	ok(convidado != "", "HOST: o convidado entrou e nasceu (id %s)" % convidado)
	for i in 180:                                                # deixa o convidado montar o "inimigo" dele (nó de mesmo nome na raiz do mapa)
		await physics_frame
	ok(jogadores != null and jogadores.get_node_or_null(convidado) != null, "HOST: o convidado continua no mundo")
	var pc = jogadores.get_node_or_null(convidado)
	var energia_cheia: float = pc.energy if pc != null else 0.0
	ok(pc != null and pc.perfil_de_frutas != null and pc.capacidades.can_use_fruit, "HOST: no servidor o jogador do convidado tem a fruta que ele levou")
	var gastou := false
	for i in 900:                                                # o convidado pede a técnica Z; o servidor valida e cobra a energia
		await physics_frame
		if pc != null and (pc.energy < energia_cheia - 10.0 or pc._get_skills_container().get_child_count() > 0):
			gastou = true
			break
	print("HOST: energia do convidado %.1f (cheia %.1f), filhos da caixa de skills=%d, fruta=%s, modo=%s" % [pc.energy if pc != null else -1.0, energia_cheia, pc._get_skills_container().get_child_count() if pc != null else -1, str(pc.current_fruit_id), str(pc.combat_mode)])
	ok(gastou, "HOST: a técnica Z pedida pelo convidado foi executada no servidor (a Suna criou o efeito na caixa de skills do jogador dele)")
	# COMBATE (etapa 2b): um "inimigo" que CONTA os golpes recebidos, 1,5 m ao lado do convidado; o convidado bate pelo clique e o servidor valida e aplica.
	var fonte := GDScript.new()
	fonte.source_code = "extends StaticBody3D\nvar golpes := 0.0\nvar health := 100.0\nfunc take_damage(a, _o = Vector3.ZERO, _k = Vector3.ZERO, _h = 0.0):\n\tgolpes += a\n\thealth -= a\n"
	fonte.reload()
	var raiz0: Node3D = current_scene._raiz_do_mapa
	var alvo := StaticBody3D.new()
	alvo.set_script(fonte)
	alvo.name = "fantoche_golpe"
	alvo.add_to_group("enemy")
	raiz0.add_child(alvo)
	var jc: Node3D = jogadores.get_node_or_null(convidado) as Node3D
	alvo.global_position = (jc.global_position if jc != null else Vector3.ZERO) + Vector3(1.5, 0.0, 0.0)
	var levou := false
	for i in 1800:
		await physics_frame
		if alvo.get("golpes") > 0.0:
			levou = true
			break
	ok(levou, "HOST: o golpe do convidado chegou ao inimigo, validado pelo servidor (dano %s)" % str(alvo.get("golpes")))
	var dano_servidor: float = current_scene.DANO_DO_CONVIDADO
	var golpes_certos: bool = float(alvo.get("golpes")) >= dano_servidor
	ok(golpes_certos, "HOST: o dano aplicado é o do servidor (%s), não um valor mandado pelo cliente" % str(current_scene.DANO_DO_CONVIDADO))
	# um golpe LONGE não vale: o servidor recusa
	alvo.global_position += Vector3(30.0, 0.0, 0.0)
	var antes := float(alvo.get("golpes"))
	var aceitou: bool = current_scene.golpe_de_convidado(int(convidado), "fantoche_golpe")
	ok(not aceitou and is_equal_approx(float(alvo.get("golpes")), antes), "HOST: um golpe de longe (30 m) é RECUSADO pelo servidor")
	for i in 240:                                                # deixa o pacote com a vida nova chegar ao convidado
		await physics_frame
	alvo.queue_free()
	for i in 300:                                                # o convidado monta o nó "fantoche_teste" dele antes de este começar a andar
		await physics_frame
	# ESPELHO: uma entidade do grupo "enemy" sob a raiz do mapa anda 9 m e depois some; o convidado tem de ver os dois.
	var raiz: Node3D = current_scene._raiz_do_mapa
	var fant := StaticBody3D.new()
	fant.name = "fantoche_teste"
	fant.add_to_group("enemy")
	raiz.add_child(fant)
	fant.global_position = Vector3(0.0, 1.0, -5.0)
	for i in 100:
		await physics_frame
		fant.global_position.x += 0.09
	for i in 60:
		await physics_frame
	fant.queue_free()
	ok(true, "HOST: o inimigo de teste andou %.1f m e foi liberado" % 9.0)
	for i in 300:
		await physics_frame
	# SOCO DIRECIONAL do convidado (24/12/2026): o mesmo golpe é repetido pelo corpo dele AQUI, e é este que fere.
	var soco := StaticBody3D.new()
	soco.set_script(fonte)
	soco.name = "soco_teste"
	soco.add_to_group("enemy")
	var forma := CollisionShape3D.new()
	var capsula := CapsuleShape3D.new()
	forma.shape = capsula
	soco.add_child(forma)
	raiz.add_child(soco)
	var socado := false
	for i in 1500:
		await physics_frame
		var c: Node3D = jogadores.get_node_or_null(convidado)
		if c == null:
			break
		soco.global_position = c.global_position - c._char_model.global_basis.z * 1.1
		if soco.get("golpes") > 0.0:
			socado = true
			break
	ok(socado, "HOST: o soco direcional do convidado feriu no anfitrião (dano %.1f)" % float(soco.get("golpes")))
	var copia: Node3D = jogadores.get_node_or_null(convidado)
	ok(copia != null and copia.get("combate_direcional") != null and copia.get("entrada_combate_direcional") == null, "HOST: o corpo do convidado tem o combate e não lê o teclado daqui")
	FileAccess.open("user://coop_soco_conferido", FileAccess.WRITE).store_string("1")
	for i in 1500:
		await physics_frame
	print("net_historia_host_probe: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
