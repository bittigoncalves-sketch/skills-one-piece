extends Node
## Capturas focadas do remaster Kiro em combate real. Salva quadros durante
## cada fase, em câmera lateral e traseira, para inspeção visual do dono.
var saida := "res://art_src/validation/kiro_remaster"
var jogador: Player
var cam: Camera3D
var frente := Vector3.FORWARD


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		saida = args[0]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(saida))
	_rodar.call_deferred()


func _esperar(qtd: int) -> void:
	for _i in qtd:
		await get_tree().process_frame


func _foto(nome: String, lado: bool) -> void:
	var base := jogador.global_position
	var pisao := nome.begins_with("07_x") or nome.begins_with("08_x") or nome.begins_with("09_x") or nome.begins_with("10_x") or nome.begins_with("11_x") or nome.begins_with("12_x")
	if lado:
		cam.global_position = base + frente.cross(Vector3.UP).normalized() * (9.0 if pisao else 7.0) + Vector3.UP * (3.8 if pisao else 2.5) - frente * 1.8
		cam.look_at(base + frente * (0.8 if pisao else 5.0) + Vector3.UP * 0.9)
	else:
		cam.global_position = base - frente * (8.0 if pisao else 7.0) + Vector3.UP * (4.0 if pisao else 3.0) + frente.cross(Vector3.UP).normalized() * 1.4
		cam.look_at(base + frente * (0.8 if pisao else 6.0) + Vector3.UP * 0.8)
	cam.make_current()
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var pasta := ProjectSettings.globalize_path(saida)
	get_viewport().get_texture().get_image().save_png("%s/%s_%s.png" % [pasta, nome, "lateral" if lado else "traseira"])
	print("KIRO_CAPTURE ", nome, " lado=" if lado else " traseira=", Time.get_ticks_msec())


func _iniciar_kiro(controlador: ControladorFrutaDoMod, tecla: String) -> bool:
	# Mira horizontal repetível no harness. A execução em jogo segue usando a
	# mira 3D fornecida pelo controlador do jogador.
	var era_autoridade := jogador._is_authority
	jogador._is_authority = false
	controlador.kiro.mira_cliente = frente
	var iniciou: bool = controlador.kiro.iniciar(tecla)
	jogador._is_authority = era_autoridade
	return iniciou


func _rodar() -> void:
	await get_tree().process_frame
	var fluxo := get_node("/root/GameFlow")
	reparent(fluxo)
	get_tree().current_scene = null
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://captura_kiro_remaster.json")
	fluxo.start_story()
	await _esperar(200)
	jogador = get_tree().get_first_node_in_group("player") as Player
	if not is_instance_valid(jogador):
		push_error("Captura Kiro: jogador nao apareceu")
		get_tree().quit(2)
		return
	jogador.set_meta("damage_immune", true)
	jogador.capacidades.can_use_fruit = true
	var progressao = get_tree().current_scene.get("progressao")
	if progressao != null:
		progressao.fruta = "kiro_kiro"
		progressao.fruta_ativa = true
		progressao.skills["fruta"] = 1
		progressao.item_ativo = progressao.NENHUM_ITEM
	modo.equipar_fruta(jogador, "kiro_kiro")
	await _esperar(30)
	var controlador := ControladorFrutaMinePiece.de(jogador) as ControladorFrutaDoMod
	if not is_instance_valid(controlador) or not is_instance_valid(controlador.kiro):
		push_error("Captura Kiro: controlador da fruta nao carregou")
		get_tree().quit(2)
		return
	jogador.max_energy = 3000.0
	jogador.energy = 3000.0
	frente = -jogador.global_basis.z.normalized()
	cam = Camera3D.new()
	cam.fov = 58.0
	get_tree().current_scene.add_child(cam)
	var alvo := BonecoDeDuelo.new()
	alvo.vida_maxima = 10000.0
	alvo.position = jogador.global_position + frente * 8.0
	get_tree().current_scene.add_child(alvo)
	await _esperar(4)
	if not _iniciar_kiro(controlador, "Z"):
		push_error("Captura Kiro: inicio do Z recusado")
		get_tree().quit(2)
		return
	await get_tree().create_timer(0.11).timeout
	await _foto("01_z_preparacao", true)
	await get_tree().create_timer(0.16).timeout
	await _foto("02_z_disparo", true)
	await get_tree().create_timer(0.22).timeout
	await _foto("03_z_onda", true)
	await _foto("04_z_onda", false)
	await get_tree().create_timer(0.42).timeout
	await _foto("05_z_acerto", true)
	await _foto("06_z_acerto", false)
	print("KIRO_DANO_Z health=", alvo.health, " alcance=", controlador.kiro.ALCANCE_Z, " velocidade=", controlador.kiro.VELOCIDADE_Z)
	await _esperar(40)
	jogador.energy = 3000.0
	controlador._recargas.clear()
	alvo.global_position = jogador.global_position + frente * 2.1
	var alvo_x2 := BonecoDeDuelo.new()
	alvo_x2.vida_maxima = 10000.0
	get_tree().current_scene.add_child(alvo_x2)
	alvo_x2.global_position = jogador.global_position + frente * 3.2 + frente.cross(Vector3.UP).normalized() * 0.6
	if not _iniciar_kiro(controlador, "X"):
		push_error("Captura Kiro: inicio do X recusado")
		get_tree().quit(2)
		return
	await get_tree().create_timer(0.20).timeout
	await _foto("07_x_perna_armada", true)
	await get_tree().create_timer(0.17).timeout
	await _foto("08_x_impacto", true)
	await _foto("09_x_impacto", false)
	await get_tree().create_timer(0.30).timeout
	await _foto("10_x_expansao", true)
	await _foto("11_x_expansao", false)
	await get_tree().create_timer(0.35).timeout
	await _foto("12_x_dissipacao", true)
	print("KIRO_DANO_X alvos=", alvo.health, " / ", alvo_x2.health, " raio=", controlador.kiro.ALCANCE_X)
	await _esperar(35)
	# Verifica a liberação aérea e a regra existente de bloqueio por parede sem
	# alterar custos, recargas ou limites do cast de produção.
	var pos_chao := jogador.global_position
	jogador.global_position = pos_chao + Vector3.UP * 10.0
	jogador.velocity = Vector3.ZERO
	for _i in 4:
		await get_tree().physics_frame
	jogador.energy = 3000.0
	controlador._recargas.clear()
	var alvo_ar := BonecoDeDuelo.new()
	alvo_ar.vida_maxima = 10000.0
	get_tree().current_scene.add_child(alvo_ar)
	alvo_ar.set_physics_process(false)
	alvo_ar.global_position = jogador.global_position + frente * 8.0 + frente.cross(Vector3.UP).normalized() * 0.8
	var disparou_no_ar := not jogador.is_on_floor()
	if _iniciar_kiro(controlador, "Z"):
		await get_tree().create_timer(0.95).timeout
		print("KIRO_AR health=", alvo_ar.health, " disparou_no_ar=", disparou_no_ar)
	else:
		push_error("Captura Kiro: Z aéreo recusado")
	controlador.kiro.cancelar()
	jogador.global_position = pos_chao
	jogador.velocity = Vector3.ZERO
	await _esperar(4)
	jogador.energy = 3000.0
	controlador._recargas.clear()
	var parede := StaticBody3D.new()
	parede.collision_layer = 1
	var forma_parede := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(4.0, 3.0, 0.5)
	forma_parede.shape = caixa
	parede.add_child(forma_parede)
	get_tree().current_scene.add_child(parede)
	parede.global_position = jogador.global_position + frente * 3.5 + Vector3.UP * 1.5
	var alvo_parede := BonecoDeDuelo.new()
	alvo_parede.vida_maxima = 10000.0
	get_tree().current_scene.add_child(alvo_parede)
	alvo_parede.set_physics_process(false)
	alvo_parede.global_position = jogador.global_position + frente * 8.0 + frente.cross(Vector3.UP).normalized() * 0.8
	if _iniciar_kiro(controlador, "Z"):
		await get_tree().create_timer(0.95).timeout
		print("KIRO_PAREDE health=", alvo_parede.health, " esperado=10000")
	else:
		push_error("Captura Kiro: Z com parede recusado")
	print("Capturas Kiro salvas em ", ProjectSettings.globalize_path(saida))
	get_tree().quit()
