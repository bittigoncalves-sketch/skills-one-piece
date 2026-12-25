extends SceneTree
## Capturas do aprimoramento da Dawn Island (03/12/2026) no jogo de verdade: o Partys Bar aberto com a Makino, os animais quadrados na fazenda,
## na vila e no Colubo, e o duelo do Higuma (Z, mira, vitória). ABRE JANELA: rodar só na tela oculta (weston + Xwayland :98), nunca na do dono.
##   DISPLAY=:98 VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json "$(./find_godot.sh)" --display-driver x11 --path . \
##     --script tools/dev_tests/capturar_dawn_aprimoramento.gd
## Saída: art_src/validation/dawn_island/apr_<nome>.png · save temporário `user://capturar_dawn_apr.json` (o save do dono não é tocado).
## O FPS que aparece nas fotos é o do Vulkan por software: não é medida de desempenho.

const PASTA := "res://art_src/validation/dawn_island"
const CENTRO := Vector3(2250, 0, 0)
var modo_historia: Node


func _init() -> void: _rodar.call_deferred()


func frames(n: int) -> void:
	for i in n: await physics_frame


func _rodar() -> void:
	await process_frame
	root.size = Vector2i(1280, 720)
	# Save LIMPO a cada rodada: o de uma rodada anterior guardava a missão aceita e o duelo começava no meio das fotos dos animais.
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://capturar_dawn_apr.json"))
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://capturar_dawn_apr.json")
	modo.set("ilha_de_teste", "ilha_vila_comercio")
	root.get_node("GameFlow").start_story()
	var p: Node3D = null
	for i in 3600:
		await physics_frame
		p = get_first_node_in_group("player")
		if p != null and current_scene != null and current_scene.get("missao_do_higuma") != null and p.global_position.x > 1900.0:
			break
	if p == null:
		push_error("sem jogador")
		quit(1)
		return
	modo_historia = current_scene
	await frames(600)                      # o streaming monta a ilha (10 peças por quadro)
	var cam := Camera3D.new()
	current_scene.add_child(cam)
	cam.far = 800.0
	var makino := _makino()
	print("MAKINO ", makino.global_position if makino != null else "AUSENTE")
	if makino != null:
		var frente := -makino.global_basis.z
		frente.y = 0.0
		frente = frente.normalized()
		var lado := Vector3(-frente.z, 0, frente.x)
		# 1) o bar visto da rua: a porta e as janelas abertas
		_mover(p, makino.global_position + frente * 16.0 + lado * 6.0)
		await frames(60)
		cam.current = true
		cam.global_position = makino.global_position + frente * 14.0 + lado * 3.0 + Vector3.UP * 2.6
		cam.look_at(makino.global_position + frente * 6.0 + Vector3.UP * 1.6)
		await frames(20)
		await _foto("apr_bar_fachada")
		# 2) por dentro: a Makino atrás do balcão
		cam.global_position = makino.global_position + frente * 5.0 + lado * 1.2 + Vector3.UP * 1.7
		cam.look_at(makino.global_position + Vector3.UP * 1.3)
		await frames(10)
		await _foto("apr_bar_makino")
	# 3) animais: fazenda, vila, Colubo — o jogador perto (o bicho só anda/aparece até 80 m dele)
	for alvo: Array in [["fazenda", Vector2(120, 105)], ["vila", Vector2(30, 165)], ["colubo_urso", Vector2(-20, -60)],
			["colubo_javali", Vector2(-40, 25)], ["cais_gaivotas", Vector2(-35, 225)]]:
		var l: Vector2 = alvo[1]
		_mover(p, CENTRO + Vector3(l.x + 12.0, 0, l.y + 12.0))
		await frames(180)
		var bicho := _bicho_mais_perto(CENTRO + Vector3(l.x, 0, l.y))
		if bicho == null:
			print("SEM_ANIMAL ", alvo[0])
			continue
		print("ANIMAL_PERTO ", alvo[0], " ", bicho.get("especie"), " ", bicho.global_position)
		var f := bicho.global_position
		cam.current = true
		cam.global_position = f + Vector3(4.5, 2.4, 5.5)
		cam.look_at(f + Vector3.UP * 0.6)
		await frames(10)
		await _foto("apr_animais_" + alvo[0])
	_contar_animais()
	# 4) o duelo do Higuma
	var prog: ProgressaoDoPersonagem = modo_historia.get("progressao")
	var m: MissaoDoHiguma = modo_historia.get("missao_do_higuma")
	prog.aceitar_missao("o_bandido_higuma")
	var g := m.geometria()
	if g.is_empty():
		push_error("sem geometria do duelo")
		quit(1)
		return
	_mover(p, g["centro"])
	for i in 1200:
		await process_frame
		if m.etapa != MissaoDoHiguma.Etapa.OCIOSO:
			break
	await frames(50)
	await _foto("apr_higuma_chegando")
	for i in 3000:
		await process_frame
		if m.etapa == MissaoDoHiguma.Etapa.DUELO and m.regras != null and is_instance_valid(m.tela) and m.tela.modo == HudDoDueloOeste.Modo.Z:
			break
	await frames(8)
	await _foto("apr_duelo_z")
	m._ao_apertar_z()
	await frames(2)
	await _foto("apr_duelo_z_tremendo")
	while m.regras != null and m.regras.fase == RegrasDoDueloOeste.Fase.Z:
		m._ao_apertar_z()
	await frames(3)
	var cam_d := root.get_camera_3d()
	var mira := cam_d.unproject_position(m.higuma.global_position + Vector3.UP * 1.0)
	Input.warp_mouse(mira)
	await frames(3)
	await _foto("apr_duelo_mira")
	m._ao_clicar(mira)
	await frames(20)
	await _foto("apr_duelo_vitoria")
	print("DUELO ", m.resultado, " missao=", prog.estado_da_missao("o_bandido_higuma"))
	modo.set("progresso_forcado", "")
	quit()


func _makino() -> NpcDaIlha:
	for n in current_scene.find_children("*", "NpcDaIlha", true, false):
		if (n as NpcDaIlha).tipo == "npc_makino":
			return n
	return null


func _mover(p: Node3D, onde: Vector3) -> void:
	var q := PhysicsRayQueryParameters3D.create(Vector3(onde.x, 150, onde.z), Vector3(onde.x, -30, onde.z))
	var h := root.get_world_3d().direct_space_state.intersect_ray(q)
	p.global_position = (h["position"] as Vector3) + Vector3.UP * 1.2 if not h.is_empty() else Vector3(onde.x, 6, onde.z)
	p.set("velocity", Vector3.ZERO)


func _bicho_mais_perto(de: Vector3) -> Node3D:
	var melhor: Node3D = null
	var menor := 70.0
	for a in get_nodes_in_group("animais"):
		var n := a as Node3D
		if n == null or not str(n.get("especie")).begins_with("dawn_animal_"):
			continue
		var d := Vector2(n.global_position.x - de.x, n.global_position.z - de.z).length()
		if d < menor:
			menor = d
			melhor = n
	return melhor


func _contar_animais() -> void:
	var conta := {}
	for a in get_nodes_in_group("animais"):
		var e := str(a.get("especie"))
		if e.begins_with("dawn_animal_"):
			conta[e] = int(conta.get(e, 0)) + 1
	print("ANIMAIS_DAWN ", conta)


func _foto(nome: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [PASTA, nome])
	print("FOTO ", nome)
