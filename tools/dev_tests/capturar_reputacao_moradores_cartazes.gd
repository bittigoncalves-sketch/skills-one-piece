extends SceneTree
# ============================================================================
#  FOTOS DA META 04/12/2026 para o dono aprovar: moradores na praça da Dawn + painel de reputação, conversa com um morador e um cartaz de procurado.
#    DISPLAY=:1 "$(./find_godot.sh)" --path . --script tools/dev_tests/capturar_reputacao_moradores_cartazes.gd -- <pasta>
#  ⚠️ Abre janela na tela (sem Xvfb): só com o dono avisado.
# ============================================================================

var saida := ""


func _init() -> void:
	_executar.call_deferred()


func q(n: int) -> void:
	for i in n:
		await process_frame


func foto(nome: String) -> void:
	await q(4)
	await RenderingServer.frame_post_draw
	var img := root.get_viewport().get_texture().get_image()
	img.save_png(saida.path_join(nome + ".png"))
	print("foto: ", saida.path_join(nome + ".png"))


func _olhar(j: Node3D, alvo: Vector3) -> void:
	var d := alvo - j.global_position
	j.set("_yaw", atan2(-d.x, -d.z))
	if j.get("_pitch") != null:
		j.set("_pitch", -0.12)


func _executar() -> void:
	var args := OS.get_cmdline_user_args()
	saida = args[0] if args.size() > 0 else "user://capturas_reputacao"
	DirAccess.make_dir_recursive_absolute(saida)
	root.size = Vector2i(1280, 720)
	var arquivo := "user://capturar_reputacao.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arquivo))
	load("res://src/historia/ModoHistoria.gd").set("progresso_forcado", arquivo)
	var pe := ProgressaoDoPersonagem.carregar(arquivo)
	pe.corpo = "masculino"
	pe.salvar(arquivo)
	root.get_node("GameFlow").start_story()
	for i in 6000:
		await q(1)
		if get_first_node_in_group("player") != null and current_scene != null and current_scene.get("moradores_da_dawn") != null and current_scene.get("_hud") != null:
			break
	await q(200)
	var cena := current_scene
	var prog: ProgressaoDoPersonagem = cena.get("progressao")
	var hud: Node = cena.get("_hud")
	var j: Node3D = get_first_node_in_group("player")
	j.set_meta("damage_immune", true)
	cena.call("ir_a_ilha", "ilha_vila_comercio")
	await q(400)
	var povo: MoradoresDaDawn = cena.get("moradores_da_dawn")
	j.global_position = povo.ponto(Vector2(-14, 182)) + Vector3.UP * 1.2
	j.velocity = Vector3.ZERO
	_olhar(j, povo.ponto(Vector2(0, 160)))
	Reputacao.registrar(prog, "roubar_morador")
	Reputacao.registrar(prog, "matar_marinheiro")
	Reputacao.registrar(prog, "derrotar_pirata")
	await q(600)
	await foto("1_praca_moradores_e_painel")
	# Conversa com o morador mais perto.
	var perto: MoradorDaDawn = null
	for m in povo.vivos():
		if perto == null or m.global_position.distance_to(j.global_position) < perto.global_position.distance_to(j.global_position):
			perto = m
	j.global_position = perto.global_position - perto.global_basis.z * 1.5 + Vector3.UP * 0.9
	j.velocity = Vector3.ZERO
	await q(10)
	povo.conversar(perto)
	await q(90)
	await foto("2_conversa_com_morador")
	hud.call("caixa_de_fala").call("pular")
	await q(60)
	# Cartazes: passa de 1000 e vai até o primeiro.
	while not Reputacao.raids_liberadas(prog):
		Reputacao.registrar(prog, "matar_oficial_marinha")
	var cartazes: CartazesDeProcurado = cena.get("cartazes_de_procurado")
	await q(60)
	for c in cartazes.cartazes:
		if str(c.get_meta("ilha")) != "ilha_vila_comercio":
			continue
		var n := int(c.get_meta("estagio"))
		print("cartaz %d em %s normal %s parede %s" % [n, c.global_position, c.global_basis.z, c.get_meta("parede", "?")])
		var frente: Vector3 = c.global_basis.z
		j.global_position = c.global_position + Vector3(frente.x, 0, frente.z).normalized() * 2.4 - Vector3.UP * 0.3
		j.velocity = Vector3.ZERO
		var d := c.global_position - j.global_position
		for i in 90:
			j.call("aplicar_mira", atan2(-d.x, -d.z), -0.05, 1.0 / 60.0, 20.0)      # a API de mira do Player (o `_yaw` cru era sobrescrito)
			await q(1)
		await foto("3_cartaz_raid_%d" % n)
	await foto("4_painel_com_cartazes_liberados")
	quit(0)
