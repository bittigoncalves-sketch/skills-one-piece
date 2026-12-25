extends SceneTree
## Exercita J e o kanabo no Modo História usando um save e um mapa isolados.
var falhas := 0

func _init() -> void:
	_rodar.call_deferred()

func quadros(qtd: int) -> void:
	for i in qtd:
		await physics_frame

func conferir(ok: bool, descricao: String) -> void:
	print("SEIRYU_J ", "PASS " if ok else "FALHA ", descricao)
	if not ok:
		falhas += 1

func _rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://test_seiryu_transformacao.json")
	root.get_node("GameFlow").start_story()
	for i in 1200:
		await physics_frame
		if current_scene != null and current_scene.has_method("jogador_local") and current_scene.jogador_local() != null:
			break
	var jogador = current_scene.jogador_local()
	jogador.global_position = Vector3(0, 2, -24)
	jogador.set_meta("damage_immune", true)
	jogador.capacidades.can_use_fruit = true
	await quadros(70)
	# O Modo História reequipa a partir da progressão ao sincronizar a forma.
	# Simular apenas equipar_fruta() deixa a hotbar apontando para Luta e gera
	# uma troca artificial ao terminar J.
	current_scene.progressao.comer_fruta("uo_uo_seiryu")
	current_scene.progressao.sincronizar_itens_do_jogo()
	# No mapa de teste os nove slots podem vir ocupados; garantir que o item
	# de habilidade da fruta esteja efetivamente em um slot da hotbar.
	current_scene.progressao.inventario.slots[InventarioMinecraft.HOTBAR_INI + 1] = InventarioMinecraft.nova(ItensDoJogo.tag("fruta"), 1)
	current_scene.progressao.item_ativo = "fruta"
	current_scene.progressao.mudou.emit()
	await quadros(30)
	print("SEIRYU_J progressao fruta=", current_scene.progressao.fruta, " ativa=", current_scene.progressao.fruta_ativa, " itens=", current_scene.progressao.itens_da_barra(), " em_uso=", current_scene.progressao.item_em_uso(), " equipada=", current_scene.progressao.fruta_a_equipar(), " atual=", jogador.current_fruit_id)
	var c = jogador.get_node_or_null("FrutaMinePiece")
	conferir(is_instance_valid(c) and c.has_method("transformar"), "controlador")
	if not is_instance_valid(c) or not c.has_method("transformar"):
		quit(1)
		return
	var arma: Node3D = c.akuma.kanabo_seiryu.arma
	c.transformar()
	await quadros(30)
	conferir(is_instance_valid(c) and c.forma_atual() > 0, "J ativa a forma")
	conferir(is_instance_valid(arma) and arma.is_visible_in_tree(), "maça visível na forma")
	conferir(is_instance_valid(arma) and arma.global_position.distance_to(jogador._rig.item_handle.global_position) < 0.02, "maça acompanha a mão")
	var origem: Vector3 = jogador.global_position
	var teclas := ["Z", "X"] if OS.get_environment("SEIRYU_PEGAS") == "1" else ["Z", "X", "C", "V", "B", "N"]
	for tecla in teclas:
		jogador.global_position = origem
		jogador.velocity = Vector3.ZERO
		jogador.energy = 1000
		jogador.max_energy = 1000
		c._recargas.clear()
		await quadros(4)
		var iniciou: bool = c.akuma.iniciar(tecla)
		conferir(iniciou, tecla + " inicia durante transformação")
		if tecla != "V" and tecla != "N":
			c.akuma.soltar(tecla)
		var amostra := {"Z": 20, "X": 32, "C": 40, "V": 55, "B": 55, "N": 90}
		await quadros(amostra[tecla])
		if tecla == "N":
			c.akuma.soltar(tecla)
			await quadros(8)
		if tecla in ["Z", "X", "B", "N"]:
			var anim = jogador._proc_anim
			print("SEIRYU_J PEGAS ", tecla, " ombro_e=", anim._n["UpperArm_L"].global_position, " cotovelo_e=", anim._n["ForeArm_L"].global_position, " mao_e=", jogador._rig.item_handle_l.global_position, " mao_d=", jogador._rig.item_handle.global_position, " arma=", arma.global_position, " eixo=", -arma.global_basis.z.normalized())
			var ponta := -arma.global_basis.z.normalized()
			# desde 15/12 a maça segue a manobra do golpe (seiryu_manobra.gd): a mão esquerda fica no cabo, mas a ponta já não aponta sempre para a frente
			var mao_e: Vector3 = jogador._rig.item_handle_l.global_position
			conferir(Geometry3D.get_closest_point_to_segment(mao_e, arma.global_position, arma.global_position + ponta * 2.0).distance_to(mao_e) < 0.12, "mão esquerda no cabo em " + tecla)
			conferir(arma.global_position.y + ponta.y * 2.0 > jogador.global_position.y - 1.0, "ponta acima do chão em " + tecla)
			if OS.get_environment("SEIRYU_PEGAS") == "1":
				await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://art_src/validation/seiryu_kanabo/pegada_" + tecla.to_lower() + ".png"))
		conferir(is_instance_valid(arma) and arma.is_visible_in_tree() and arma.global_position.distance_to(jogador._rig.item_handle.global_position) < (0.30 if tecla in ["Z", "X", "B", "N"] else 0.04), "maça acompanha a mão durante " + tecla + " transformado")
		if tecla == "V":
			c.akuma.soltar(tecla)
		c.akuma.cancelar()
		await quadros(70)
		print("SEIRYU_J estado ", tecla, " fruta=", jogador.current_fruit_id, " pos=", jogador.global_position, " morrendo=", jogador.morrendo, " hp=", jogador.health)
	print("SEIRYU_J antes retorno controlador=", c, " fruta=", jogador.current_fruit_id)
	c.transformar()
	await quadros(30)
	print("SEIRYU_J apos J controlador=", c, " atual=", jogador.get_node_or_null("FrutaMinePiece"), " fruta=", jogador.current_fruit_id, " forma_node=", jogador.get_node_or_null("FormaZoan"))
	conferir(is_instance_valid(c) and c.has_method("forma_atual") and c.forma_atual() == 0, "J desfaz a forma")
	conferir(is_instance_valid(arma) and arma.is_visible_in_tree(), "maça visível ao retornar")
	print("SEIRYU_J FINAL falhas=", falhas)
	quit(1 if falhas else 0)
