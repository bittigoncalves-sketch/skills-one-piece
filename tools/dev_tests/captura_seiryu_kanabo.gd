extends SceneTree
## Integração do kanabo no caminho real do Modo História, com capturas de
## equipamento e dos golpes Z e X. Usa save e mapa isolados.
var jogador
var modo: GDScript
var falhas := 0

func _init() -> void:
	_rodar.call_deferred()

func _quadros(qtd: int) -> void:
	for i in qtd:
		await physics_frame

func _verificar(condicao: bool, mensagem: String) -> void:
	print("SEIRYU ", "PASS " if condicao else "FALHA ", mensagem)
	if not condicao:
		falhas += 1

func _foto(nome: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var saida := ProjectSettings.globalize_path("res://art_src/validation/seiryu_kanabo/")
	DirAccess.make_dir_recursive_absolute(saida)
	root.get_texture().get_image().save_png(saida + nome + ".png")

func _rodar() -> void:
	root.size = Vector2i(1280, 720)
	modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://captura_seiryu_kanabo.json")
	root.get_node("GameFlow").start_story()
	for i in 1200:
		await physics_frame
		if current_scene != null and current_scene.has_method("jogador_local") and current_scene.jogador_local() != null:
			break
	jogador = current_scene.jogador_local()
	if jogador == null:
		print("SEIRYU FALHA jogador ausente")
		quit(1)
		return
	jogador.global_position = Vector3(0, 2, -24)
	jogador.set_meta("damage_immune", true)
	jogador.capacidades.can_use_fruit = true
	await _quadros(70)
	var origem: Vector3 = jogador.global_position
	modo.equipar_fruta(jogador, "uo_uo_seiryu")
	await _quadros(30)
	var c = jogador.get_node_or_null("FrutaMinePiece")
	_verificar(c != null and is_instance_valid(c.akuma), "controlador Seiryu equipado")
	if c == null or not is_instance_valid(c.akuma):
		quit(1)
		return
	var componente: Node = c.akuma.kanabo_seiryu
	var arma: Node3D = componente.arma
	var peito: Node3D = jogador._proc_anim._n["Chest"]
	_verificar(is_instance_valid(arma) and arma.visible, "arma visível ao equipar")
	_verificar(_nas_costas(arma, peito), "arma equipada fica nas costas (pomo no peito + haste subindo à esquerda)")
	var camera := Camera3D.new()
	current_scene.add_child(camera)
	camera.fov = 45
	camera.global_position = jogador.global_position + Vector3(3.4, 2.1, 4.0)
	camera.look_at(jogador.global_position + Vector3.UP * 1.0)
	camera.make_current()
	await _foto("01_equipada")
	for tecla in ["Z", "X", "C", "V", "B", "N"]:
		jogador.global_position = origem
		jogador.velocity = Vector3.ZERO
		await _quadros(4)
		c._recargas.clear()
		jogador.energy = 1000
		jogador.max_energy = 1000
		var iniciou: bool = c.akuma.iniciar(tecla)
		_verificar(iniciou, tecla + " iniciou")
		if tecla != "V" and tecla != "N":
			c.akuma.soltar(tecla)
		var quadros_de_impacto := {"Z": 20, "X": 32, "C": 40, "V": 55, "B": 55, "N": 90}
		await _quadros(int(quadros_de_impacto[tecla]))
		if tecla == "N":
			c.akuma.soltar(tecla)
			await _quadros(8)
		if tecla in ["Z", "X", "B", "N"]:
			var ponta := -arma.global_basis.z.normalized()
			_verificar(is_instance_valid(arma) and arma.visible and arma.global_position.distance_to(jogador._rig.item_handle.global_position) < 0.25, tecla + " leva a arma às mãos")
			_verificar(jogador._rig.item_handle_l.global_position.distance_to(arma.global_position + ponta * 0.40) < 0.25, tecla + " mantém a mão esquerda no cabo")
			_verificar(componente.mix > 0.95, tecla + " sacou a maça das costas")
		else:
			_verificar(is_instance_valid(arma) and arma.visible and componente.mix < 0.05 and _nas_costas(arma, peito), tecla + " não usa a maça: fica nas costas")
		print("SEIRYU_POSE ", tecla, " nome=", jogador.get_meta("custom_pose", ""), " anim=", jogador._proc_anim._akg_state if jogador._proc_anim != null else "sem_animador", " tempo=", jogador._proc_anim._akg_t if jogador._proc_anim != null else -1)
		if tecla == "X":
			_verificar(jogador._proc_anim != null and jogador._proc_anim._akg_t < 0.9, "X reinicia a pose usada pelo Z")
			var golpe = c.akuma._golpe_vivo("X")
			if is_instance_valid(golpe):
				var frente_da_maca: Vector3 = -arma.global_basis.z.normalized()
				_verificar(frente_da_maca.dot(golpe.dir) > 0.9, "cabeça da maça acompanha a estocada da Flecha Vajra")
		if tecla == "N":
			_verificar(jogador._proc_anim != null and jogador._proc_anim._akg_t < 1.2, "N reinicia a pose ao disparar depois da carga")
		camera.global_position = jogador.global_position + Vector3(3.4, 2.1, 4.0)
		camera.look_at(jogador.global_position + Vector3.UP * 1.0)
		await _foto("02_" + tecla.to_lower())
		if tecla == "V":
			c.akuma.soltar(tecla)
		c.akuma.cancelar()
		await _quadros(70)
		_verificar(_nas_costas(arma, peito), tecla + " devolve a maça às costas ao terminar")
	jogador.capacidades.can_use_fruit = false
	await _quadros(3)
	_verificar(is_instance_valid(arma) and arma.visible, "arma permanece ao bloquear habilidades")
	jogador.capacidades.can_use_fruit = true
	jogador.morrendo = true
	await _quadros(3)
	_verificar(is_instance_valid(arma) and not arma.visible, "arma oculta durante a morte")
	jogador.morrendo = false
	await _quadros(3)
	_verificar(is_instance_valid(arma) and arma.visible, "arma volta quando o jogador está vivo")
	jogador._setup_character_model(jogador.character_id)
	await _quadros(5)
	arma = componente.arma
	_verificar(is_instance_valid(arma) and arma.get_parent() == jogador._rig.item_handle, "arma acompanha reconstrução do rig")
	modo.equipar_fruta(jogador, "")
	await _quadros(10)
	_verificar(not is_instance_valid(arma), "troca da fruta remove a arma")
	print("SEIRYU FINAL falhas=", falhas)
	quit(1 if falhas > 0 else 0)


## Pomo no tronco, atrás e abaixo da altura dos ombros; haste subindo e inclinada para a esquerda do personagem.
func _nas_costas(arma: Node3D, peito: Node3D) -> bool:
	if not is_instance_valid(arma) or not is_instance_valid(peito):
		return false
	var local: Vector3 = peito.global_transform.affine_inverse() * arma.global_position
	var eixo: Vector3 = peito.global_basis.orthonormalized().inverse() * (-arma.global_basis.z.normalized())
	return local.distance_to(preload("res://src/combat/akumas/seiryu_kanabo.gd").COSTAS_POMO) < 0.08 and eixo.y > 0.6 and eixo.x < -0.3
