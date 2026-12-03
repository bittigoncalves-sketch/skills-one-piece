extends SceneTree
## Capturas da Vila de Comércio no mapa vivo (02/12/2026): uma vista aérea e uma por zona.
##   "$(./find_godot.sh)" --path . --script tools/dev_tests/capturar_ilha_vila_comercio.gd
## Saída: art_src/validation/vila_comercio/ilha_<zona>.png

const PASTA := "res://art_src/validation/vila_comercio"
const CENTRO := Vector3(2250, 0, 0)
const ZONAS := {"circo": Vector2(48, 62)}


func _init() -> void: _rodar.call_deferred()


func frames(n: int) -> void:
	for i in n: await physics_frame


func _rodar() -> void:
	await process_frame
	root.size = Vector2i(1280, 720)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PASTA))
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://capturar_ilha_vila_comercio.json")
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
	p.global_position = CENTRO + Vector3(-120, 3, 30)
	var cam := Camera3D.new()
	current_scene.add_child(cam)
	cam.current = true
	cam.far = 1500.0
	cam.global_position = CENTRO + Vector3(0, 230, 200)
	cam.look_at(CENTRO)
	await frames(900)       # o streaming monta as peças da ilha aos poucos (10 por quadro) quando o jogador chega a 700 m
	await _foto("ilha_aerea")
	for zid in ZONAS:
		var c: Vector2 = ZONAS[zid]
		var alvo := CENTRO + Vector3(c.x, 2.0, c.y)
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


func _foto(nome: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [PASTA, nome])
