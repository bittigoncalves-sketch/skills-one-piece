extends SceneTree
## Registra a Makino e a cena do Sabo no Modo História, com mapa e câmera reais.

func _init() -> void:
	_rodar.call_deferred()

func quadros(n: int) -> void:
	for i in n:
		await physics_frame

func foto(nome: String) -> void:
	await RenderingServer.frame_post_draw
	var caminho := "res://art_src/validation/correcao_gameplay_dawn/" + nome + ".png"
	var erro := root.get_texture().get_image().save_png(caminho)
	print("CAPTURA_DAWN ", caminho, " status=", erro)

func _rodar() -> void:
	root.size = Vector2i(1280, 720)
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://captura_correcoes_dawn.json")
	modo.set("ilha_de_teste", "ilha_vila_comercio")
	root.get_node("GameFlow").start_story()
	var jogador: Node3D
	var makino: NpcDaIlha
	for i in 3600:
		await physics_frame
		jogador = get_first_node_in_group("player") as Node3D
		for n in get_nodes_in_group("npc"):
			if n is NpcDaIlha and n.tipo == "npc_makino":
				makino = n
		if jogador != null and makino != null:
			break
	if jogador == null or makino == null:
		push_error("Makino ou jogador ausente")
		quit(1)
		return
	var frente := -makino.global_basis.z
	frente.y = 0.0
	jogador.global_position = makino.global_position + frente.normalized() * 2.8 + Vector3.UP * ConversaComNpc._meia_altura(jogador)
	jogador.set("velocity", Vector3.ZERO)
	await quadros(40)
	var conversa := ConversaComNpc.new()
	current_scene.add_child(conversa)
	conversa.set_process(false)
	conversa.comecar(jogador, makino)
	await quadros(4)
	await foto("makino_camera_conversa")
	conversa.terminar()
	conversa.queue_free()
	var cena := CenaDeMissao.new()
	cena.jogador_de = func() -> Node3D: return jogador
	current_scene.add_child(cena)
	if not cena.tocar_missao("o_bandido_higuma", CenaDeMissao.OFERTA):
		push_error("Não foi possível iniciar a oferta da Makino")
		quit(1)
		return
	print("MAKINO_GEOMETRIA ", cena._g, " jogador=", jogador.global_position)
	for p: Dictionary in cena.cena._planos:
		print("MAKINO_PLANO de=", p["de"], " para=", p["para"], " bloqueado=", cena._bate(p["para"], p["de"]))
	await quadros(50)
	await foto("makino_oferta_mapa_real")
	cena.cena.set_process(false)
	for i in range(1, 4):
		cena.cena._process(10.0)
		cena.cena._process(0.6)
		await quadros(5)
		await foto("makino_oferta_plano_%d" % (i + 1))
	cena.pular()
	await quadros(2)
	if not cena.tocar_missao("o_bandido_higuma", CenaDeMissao.ENTREGA):
		push_error("Não foi possível iniciar a entrega da Makino")
		quit(1)
		return
	cena.cena._process(1.0)
	await quadros(5)
	await foto("makino_entrega_plano_1")
	for i in range(1, 3):
		cena.cena._process(10.0)
		cena.cena._process(0.6)
		await quadros(5)
		await foto("makino_entrega_plano_%d" % (i + 1))
	cena.pular()
	await quadros(2)
	# Mesmo Player do mapa, recebendo dano pelo funil normal: câmera próxima
	# para registrar o flash e a reação antes de ir à costa.
	var camera_dano := Camera3D.new()
	current_scene.add_child(camera_dano)
	camera_dano.global_position = jogador.global_position + Vector3(-1.8, 0.8, -0.55)
	camera_dano.look_at(jogador.global_position + Vector3.UP * 0.4, Vector3.UP)
	camera_dano.current = true
	jogador.set_meta("damage_immune", false)
	jogador.set("health", jogador.get("max_health"))
	await quadros(2)
	await foto("jogador_antes_do_dano")
	jogador.call("take_damage", 4.0, jogador.global_position + Vector3.LEFT, Vector3.ZERO, 0.3)
	await quadros(4)
	await foto("jogador_reacao_dano")
	camera_dano.queue_free()
	var lugares: LugaresDeHistoria = current_scene.get("lugares_de_historia")
	var ponto: Node3D = lugares.pontos["o_barco_do_sabo"]
	jogador.global_position = Vector3(ponto.global_position.x, 30, ponto.global_position.z)
	jogador.set("velocity", Vector3.ZERO)
	jogador.set_physics_process(false)
	await quadros(180)
	lugares._medir_chao(ponto)
	print("PONTO_SABO ", ponto.global_position, " medido=", ponto.get_meta("chao_medido"))
	var planos := lugares._planos_sabo(ponto.global_position)
	lugares.cena.set_process(false)
	if not lugares.cena.tocar(planos, func(_pulou: bool) -> void: lugares._limpar_objetos()):
		push_error("Não foi possível iniciar cena do Sabo")
		quit(1)
		return
	lugares.cena._process(3.6)
	lugares.cena._process(1.95)
	await quadros(20)
	await foto("sabo_mapa_real")
	quit()
