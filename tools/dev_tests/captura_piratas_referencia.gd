extends SceneTree
## Sonda temporaria do Modo Historia: usa GLBs autorais sem substituir os modelos do jogo.

func _init() -> void:
	_rodar.call_deferred()

func _medir_passada(modelo: Node3D, anim: AnimationPlayer, novo: bool) -> Vector2:
	var inferior := INF
	var superior := -INF
	var apoios: Array[float] = []
	anim.play("walk")
	for amostra in 65:
		anim.seek(anim.get_animation("walk").length * float(amostra) / 64.0, true)
		var pe := INF
		for no in modelo.find_children("*", "MeshInstance3D", true, false):
			var nome := str(no.name).to_lower()
			if not (nome.contains("left_leg") or nome.contains("right_leg")):
				continue
			if novo and not nome.begins_with("pirataref_"):
				continue
			var malha := (no as MeshInstance3D).mesh
			var transformacao: Transform3D = modelo.global_transform.affine_inverse() * (no as Node3D).global_transform
			for superficie in malha.get_surface_count():
				var vertices: PackedVector3Array = malha.surface_get_arrays(superficie)[Mesh.ARRAY_VERTEX]
				for vertice in vertices:
					pe = minf(pe, (transformacao * vertice).y * modelo.scale.y)
		inferior = minf(inferior, pe)
		superior = maxf(superior, pe)
		apoios.append(pe / modelo.scale.y)
	if novo:
		var arquivo := FileAccess.open("/tmp/codex_piratas_apoios.json", FileAccess.WRITE)
		arquivo.store_string(JSON.stringify({"apoios": apoios, "duracao": anim.get_animation("walk").length}))
	return Vector2(inferior, superior)

func _rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://captura_piratas_ref.json")
	root.get_node("GameFlow").start_story()
	for i in 180: await physics_frame
	var jogador := get_first_node_in_group("player") as Node3D
	if jogador == null:
		printerr("jogador nao encontrado")
		quit(1)
		return
	var base := jogador.global_position
	jogador.visible = false
	var piratas: Array[PersonagemMinePiece] = []
	for par in [["vermelho", -1.2], ["azul", 1.2]]:
		var ficha := DadosEastBlue.ficha("pirate").duplicate(true)
		var p := PersonagemMinePiece.new()
		p.set_meta("semente_da_variante", 0 if par[0] == "vermelho" else 3)
		p.montar(ficha, str(ficha.modelo))
		current_scene.add_child(p)
		p.global_position = base + Vector3(par[1], 0, -4)
		p.set_physics_process(false)
		var anterior := p.get("_modelo") as Node3D
		var anim_original := p.player_de_animacao()
		if anim_original != null and anim_original.has_animation("walk"):
			print("PASSADA_ORIGINAL ", par[0], " ", _medir_passada(anterior, anim_original, false))
		p.remove_child(anterior)
		anterior.queue_free()
		var pbr := OS.get_cmdline_user_args().has("pbr")
		var caminho := "res://tools/dev_tests/fixtures/pirata_ref_%s%s.glb" % ["pbr_" if pbr else "", par[0]]
		var cena := load(caminho) as PackedScene
		if cena == null:
			printerr("nao carregou ", caminho)
			quit(1)
			return
		var modelo := cena.instantiate() as Node3D
		modelo.name = "ModeloReferencia"
		modelo.scale = Vector3.ONE * (p.altura_base / 2.45)
		p.add_child(modelo)
		p.set("_modelo", modelo)
		p.set("_anim", modelo.find_child("AnimationPlayer", true, false))
		var inferior := INF
		var superior := -INF
		for no in modelo.find_children("*", "MeshInstance3D", true, false):
			if str(no.name).contains("sabre"):
				continue
			var caixa := PersonagemMinePiece._caixa_no_repouso(no as MeshInstance3D, modelo)
			inferior = minf(inferior, caixa.position.y)
			superior = maxf(superior, caixa.end.y)
		var altura_visual := (superior - inferior) * modelo.scale.y
		var colisao: CollisionShape3D
		for filho in p.get_children():
			if filho is CollisionShape3D:
				colisao = filho as CollisionShape3D
				break
		if colisao == null or not (colisao.shape is CapsuleShape3D) or absf(altura_visual - p.altura_base) > 0.04:
			printerr("Altura ou colisao incorreta: ", par[0], " visual=", altura_visual, " alvo=", p.altura_base)
			quit(1)
			return
		print("MEDIDAS ", par[0], " visual=", altura_visual, " capsula=", (colisao.shape as CapsuleShape3D).height)
		var anim := p.player_de_animacao()
		anim.play("walk")
		var minimo_pe := INF
		var maximo_pe := -INF
		for amostra in 17:
			anim.seek(anim.get_animation("walk").length * float(amostra) / 16.0, true)
			var mais_baixo := INF
			for no in modelo.find_children("PirataRef_*_leg*", "MeshInstance3D", true, false):
				var caixa := PersonagemMinePiece._caixa_no_repouso(no as MeshInstance3D, modelo)
				mais_baixo = minf(mais_baixo, caixa.position.y * modelo.scale.y)
			minimo_pe = minf(minimo_pe, mais_baixo)
			maximo_pe = maxf(maximo_pe, mais_baixo)
		if is_inf(minimo_pe):
			printerr("Geometria das pernas nao encontrada")
			quit(1)
			return
		print("PASSADA ", par[0], " limites_y=", minimo_pe, " .. ", maximo_pe, " amostras=17 (AABB)")
		print("PASSADA_VERTICES ", par[0], " ", _medir_passada(modelo, anim, true), " amostras=65")
		piratas.append(p)
		print("PIRATA ", par[0], " altura_alvo=", p.altura_base, " escala=", modelo.scale, " clips=", p.player_de_animacao().get_animation_list().size())
	var cam := Camera3D.new()
	current_scene.add_child(cam)
	cam.global_position = base + Vector3(1, 1.7, 0)
	cam.look_at(base + Vector3(0, 1, -4), Vector3.UP)
	cam.current = true
	for clipe in ["idle", "walk", "punch_right"]:
		for p in piratas:
			p.tocar_clipe(clipe, 2.0)
			p.player_de_animacao().seek(0.2, true)
		for i in 3: await process_frame
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			var sufixo := "_pbr" if OS.get_cmdline_user_args().has("pbr") else ""
			root.get_texture().get_image().save_png("res://art_src/blender/piratas_referencia/historia_%s%s.png" % [clipe, sufixo])
	var ciclo := get_first_node_in_group("ciclo_dia_noite") as CicloDiaNoite
	if ciclo != null and DisplayServer.get_name() != "headless":
		ciclo.pausado = true
		for p in piratas: p.tocar_clipe("idle", 2.0)
		for par_hora in [["dia", 12.0], ["entardecer", 18.2], ["noite", 0.0]]:
			ciclo.definir_hora(par_hora[1])
			for i in 4: await process_frame
			await RenderingServer.frame_post_draw
			var sufixo := "_pbr" if OS.get_cmdline_user_args().has("pbr") else ""
			root.get_texture().get_image().save_png("res://art_src/blender/piratas_referencia/luz_%s%s.png" % [par_hora[0], sufixo])
	print("SONDA_HISTORIA_CONCLUIDA")
	quit()
