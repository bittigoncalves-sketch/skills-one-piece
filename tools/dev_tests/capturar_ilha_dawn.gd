extends SceneTree
## Capturas da Dawn Island no mapa vivo (03/12/2026; era a da Vila de Comércio): uma vista aérea e uma por zona. ABRE JANELA: avisar o dono antes.
##   "$(./find_godot.sh)" --path . --script tools/dev_tests/capturar_ilha_dawn.gd
## Saída: art_src/validation/dawn_island/ilha_<zona>.png

const PASTA := "res://art_src/validation/dawn_island"
const CENTRO := Vector3(2250, 0, 0)
const ZONAS := {"praca": Vector2(0, 165), "mercado": Vector2(-75, 150), "cais": Vector2(-35, 225), "dadan": Vector2(-75, -25),
	"arvore": Vector2(65, -75), "gray_terminal": Vector2(0, -160), "edge_town": Vector2(0, -226)}


func _init() -> void: _rodar.call_deferred()


func frames(n: int) -> void:
	for i in n: await physics_frame


func _rodar() -> void:
	await process_frame
	root.size = Vector2i(1280, 720)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PASTA))
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://capturar_ilha_dawn.json")
	root.get_node("GameFlow").start_story()
	await frames(240)
	var p: Node3D = get_first_node_in_group("player")
	var espera := 0
	while p == null and espera < 1800:
		await frames(30)
		espera += 30
		p = get_first_node_in_group("player")
	if p == null:
		push_error("sem jogador depois de %d quadros" % espera)
		quit(1)
		return
	# O jogador longe (no mar a oeste), para ninguém entrar em combate durante as fotos.
	p.global_position = CENTRO + Vector3(-300, 3, 30)
	var cam := Camera3D.new()
	current_scene.add_child(cam)
	cam.current = true
	cam.far = 1500.0
	cam.global_position = CENTRO + Vector3(0, 380, 380)
	cam.look_at(CENTRO)
	await frames(900)       # o streaming monta as peças da ilha aos poucos (10 por quadro) quando o jogador chega a 700 m
	await _foto("ilha_aerea")
	for zid in ZONAS:
		var c: Vector2 = ZONAS[zid]
		var alvo := CENTRO + Vector3(c.x, _chao(CENTRO + Vector3(c.x, 0, c.y)) + 2.0, c.y)
		cam.global_position = alvo + Vector3(0, 10, 30)
		cam.look_at(alvo)
		await frames(40)
		await _foto("ilha_" + zid)
		# De perto: a 7 m do chefe da zona (o personagem mais perto do centro).
		for pers in get_nodes_in_group("personagens_east_blue"):
			if (pers as Node3D).global_position.distance_to(alvo) < 60.0:
				print("PERSONAGEM_PERTO ", pers.name, " ", (pers as Node3D).global_position)
		var chefe: Node3D = null
		var menor := INF
		for pers in get_nodes_in_group("personagens_east_blue"):
			var d := (pers as Node3D).global_position.distance_to(alvo)
			if d < menor:
				menor = d
				chefe = pers
		if chefe != null:
			var frente := -chefe.global_transform.basis.z
			cam.global_position = chefe.global_position + frente * 6.0 + Vector3(2.0, 2.2, 0)
			cam.look_at(chefe.global_position + Vector3.UP * 1.2)
			await frames(5)
			await _foto("perto_" + zid)
	modo.set("progresso_forcado", "")
	quit()


## Altura do chão por raio vindo de cima (a encosta do Colubo passa de 13 m: com y fixo a câmera ficava dentro do morro).
func _chao(p: Vector3) -> float:
	var q := PhysicsRayQueryParameters3D.create(Vector3(p.x, 120.0, p.z), Vector3(p.x, -20.0, p.z))
	var r := root.get_world_3d().direct_space_state.intersect_ray(q)
	return float(r["position"].y) if not r.is_empty() else 2.0


func _foto(nome: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [PASTA, nome])
