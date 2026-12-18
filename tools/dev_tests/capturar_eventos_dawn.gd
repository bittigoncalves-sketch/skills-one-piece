extends SceneTree
## Capturas da FAUNA e dos EVENTOS da Dawn Island no mapa vivo (04/12/2026, docs/DAWN_FAUNA_E_EVENTOS_PLANO.md).
## ABRE JANELA se rodado direto: usar a tela oculta (weston headless + Xwayland :98 + Vulkan lavapipe, ver memória vila-inicial).
##   DISPLAY=:98 VK_ICD_FILENAMES=.../lvp_icd.json "$(./find_godot.sh)" --display-driver x11 --path . --script tools/dev_tests/capturar_eventos_dawn.gd
## Saída: art_src/validation/dawn_island/eventos/<nome>.png. O FPS da tela oculta (renderizador de software) NÃO é medida de desempenho.
const PASTA := "res://art_src/validation/dawn_island/eventos"
const CENTRO := Vector3(2250, 0, 0)
var p: Node3D
var cam: Camera3D
var ev: EventosDaDawn


func _init() -> void: _rodar.call_deferred()


func frames(n: int) -> void:
	for i in n: await physics_frame


func _rodar() -> void:
	await process_frame
	root.size = Vector2i(1280, 720)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PASTA))
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://capturar_eventos_dawn.json")
	root.get_node("GameFlow").start_story()
	await frames(240)
	var espera := 0
	while get_first_node_in_group("player") == null and espera < 1800:
		await frames(30)
		espera += 30
	p = get_first_node_in_group("player")
	ev = current_scene.get("eventos_da_dawn")
	if p == null or ev == null:
		push_error("sem jogador/eventos")
		quit(1)
		return
	ev.agenda_ligada = false
	cam = Camera3D.new()
	current_scene.add_child(cam)
	cam.current = true
	cam.far = 900.0
	# Fauna da fazenda (o jogador perto, para os bichos ficarem visíveis e animados).
	await _ir(Vector2(120, 130))
	await frames(900)                     # streaming da ilha + população
	_sem_alvo()
	await _olhar(Vector2(120, 105), Vector3(0, 7, 22))
	await _foto("fauna_fazenda")
	# E1: Javali-Rei, com a faixa vermelha da investida.
	var E1 := preload("res://src/historia/dawn/eventos/evento_javali_rei.gd")
	await _ir(E1.CLAREIRA + Vector2(0, 30))
	await frames(120)
	ev.forcar("javali_rei")
	await frames(60)
	_sem_alvo()
	var chefe: AnimalDaIlha = ev.ativo.get("chefe")
	var alvo := Node3D.new()
	current_scene.add_child(alvo)
	alvo.global_position = chefe.global_position + Vector3(0, 0, 14)
	chefe.combate.iniciar("investida", alvo)
	await frames(35)
	cam.global_position = chefe.global_position + Vector3(7.5, 4.0, 9.0)
	cam.look_at(chefe.global_position + Vector3(0, 1.4, 4.0))
	await frames(2)
	await _foto("evento_javali_rei_aviso")
	cam.global_position = chefe.global_position + Vector3(-30, 14, 40)
	cam.look_at(chefe.global_position + Vector3.UP * 10.0)
	await _foto("evento_javali_rei_farol")
	ev._terminar()
	# E2: Estouro da Fazenda.
	var E2 := preload("res://src/historia/dawn/eventos/evento_estouro_da_fazenda.gd")
	await _ir(E2.VILA + Vector2(0, 25))
	await frames(60)
	ev.forcar("estouro")
	await frames(150)
	_sem_alvo()
	await _olhar(E2.PORTEIRA + Vector2(-22, 10), Vector3(-6, 12, 22))
	await _foto("evento_estouro")
	ev._terminar()
	# E3: Matilha da Lua, à noite.
	var ciclo: CicloDiaNoite = current_scene.get("ciclo_dia_noite")
	ciclo.definir_hora(23.0)
	ev.noite_forcada = 1
	var E3 := preload("res://src/historia/dawn/eventos/evento_matilha_da_lua.gd")
	await _ir(E3.CLAREIRA + Vector2(0, 30))
	await frames(120)
	ev.forcar("matilha")
	await frames(20)
	_sem_alvo()
	var alfa: AnimalDaIlha = ev.ativo.get("alfa")
	ev.ativo.uivar()
	await frames(25)
	cam.global_position = alfa.global_position + Vector3(3.0, 5.5, 8.0)
	cam.look_at(alfa.global_position + Vector3.UP * 1.4)
	await frames(2)
	await _foto("evento_matilha_uivo")
	ev._terminar()
	modo.set("progresso_forcado", "")
	quit()


func _ir(local: Vector2) -> void:
	var pos := CENTRO + Vector3(local.x, 0, local.y)
	p.global_position = Vector3(pos.x, _chao(pos) + 1.0, pos.z)
	if p is CharacterBody3D:
		(p as CharacterBody3D).velocity = Vector3.ZERO
	await frames(10)


## Ninguém persegue o jogador durante as fotos.
func _sem_alvo() -> void:
	for a in get_nodes_in_group("animais"):
		a.set("alvo", null)


func _olhar(local: Vector2, de: Vector3) -> void:
	var alvo := CENTRO + Vector3(local.x, 0, local.y)
	alvo.y = _chao(alvo) + 1.0
	cam.global_position = alvo + de
	cam.look_at(alvo)
	await frames(20)


func _chao(q: Vector3) -> float:
	var r := root.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(q.x, 120.0, q.z), Vector3(q.x, -20.0, q.z)))
	return float(r["position"].y) if not r.is_empty() else 2.0


func _foto(nome: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [PASTA, nome])
	print("FOTO ", nome)
