extends SceneTree
## Exercita captura, save e corpo de bordo com ambos os modelos novos.

func _init() -> void:
	_rodar.call_deferred()

func _rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://piratas_referencia_recrutamento_teste.json")
	root.get_node("GameFlow").start_story()
	for i in 180: await physics_frame
	var jogador := get_first_node_in_group("player") as Node3D
	var sistema = get_first_node_in_group("recrutamento_historia")
	var prog := current_scene.get("progressao") as ProgressaoDoPersonagem
	if jogador == null or sistema == null or prog == null:
		printerr("FALHA: cena de recrutamento incompleta")
		quit(1)
		return
	var falhas := 0
	var bib := MapaMontador.biblioteca_em_uso()
	var corpos: Array[TripulanteHumano] = []
	var posicao := jogador.global_position
	jogador.visible = false
	for id in ["pi_pirate_m_ref", "pi_pirate_f_ref"]:
		var p := PersonagemMinePiece.new()
		p.montar(DadosEastBlue.ficha("pirate").duplicate(true), id)
		current_scene.add_child(p)
		p.global_position = jogador.global_position + Vector3(0, 0, -4)
		p.health = p.max_health * 0.1
		var resultado: int = sistema.capturar(p, false)
		var encontrados: Dictionary = prog.dados_de("recrutas")
		var chave := ""
		for k in encontrados:
			if encontrados[k] is Dictionary and str((encontrados[k] as Dictionary).get("modelo", "")) == id: chave = str(k)
		var arquivo := "user://piratas_referencia_%s_teste.json" % id
		var salvo := prog.salvar(arquivo) == OK
		var recarregado := ProgressaoDoPersonagem.carregar(arquivo)
		var dados := Tripulacao.ficha_recrutada(recarregado, chave) if recarregado != null and not chave.is_empty() else {}
		var bordo := TripulanteHumano.new()
		current_scene.add_child(bordo)
		bordo.montar(chave, bib, dados)
		bordo.global_position = posicao + Vector3(-1.2 if id.contains("_m_") else 1.2, 0, -4)
		corpos.append(bordo)
		var corpo_ok := bordo.find_child("PirataRef_head__0", true, false) != null
		var clipes := bordo.find_child("AnimationPlayer", true, false) as AnimationPlayer
		var ok: bool = resultado == sistema.Resultado.CAPTURADO and salvo and str(dados.get("modelo", "")) == id and corpo_ok and clipes != null
		print("RECRUTA ", id, " captura=", resultado, " salvo=", salvo, " persistiu=", str(dados.get("modelo", "")), " corpo=", corpo_ok, " clipes=", clipes != null)
		if not ok: falhas += 1
		await process_frame
	if DisplayServer.get_name() != "headless":
		var cam := Camera3D.new()
		current_scene.add_child(cam)
		cam.global_position = posicao + Vector3(1, 1.7, 0)
		cam.look_at(posicao + Vector3(0, 1, -4), Vector3.UP)
		cam.current = true
		for i in 8: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://art_src/blender/piratas_referencia/recrutas_bordo.png")
	for corpo in corpos: corpo.queue_free()
	quit(1 if falhas else 0)
