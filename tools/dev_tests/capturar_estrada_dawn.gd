extends SceneTree
## Fotos da estrada da Dawn Island e do cavalo da Makino no amarradouro (03/12/2026). ABRE JANELA: só na tela oculta.
##   DISPLAY=:98 VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json "$(./find_godot.sh)" --display-driver x11 --path . --script tools/dev_tests/capturar_estrada_dawn.gd
## Saída: art_src/validation/dawn_island/estrada_<vista>.png
const PASTA := "res://art_src/validation/dawn_island"
const CENTRO := Vector3(2250, 0, 0)
const SAVE := "user://capturar_estrada_dawn.json"


func _init() -> void: _rodar.call_deferred()


func _rodar() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	var modo_gd = load("res://src/historia/ModoHistoria.gd")
	modo_gd.set("progresso_forcado", SAVE)
	modo_gd.set("ilha_de_teste", "ilha_vila_comercio")
	root.get_node("GameFlow").start_story()
	var p: CharacterBody3D = null
	for i in 3600:
		await physics_frame
		p = get_first_node_in_group("player")
		if p != null and p.global_position.x > 1900.0:
			break
	p.set_meta("damage_immune", true)
	var cav := root.find_child("CavaloDaMakino", true, false) as CavaloDaMakino
	cav.progressao.missoes[CavaloDaMakino.MISSAO] = {"estado": "entregue", "abates": 1}
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.far = 900.0
	# [nome, onde o jogador fica (carrega os blocos), câmera, alvo]
	var vistas := [
		["praca", Vector3(-10, 6, 185), Vector3(-60, 55, 250), Vector3(-10, 2, 175)],
		["amarradouro", Vector3(-12, 6, 190), Vector3(-6, 5, 196), Vector3(-17, 2.5, 187)],
		["colubo", Vector3(-90, 12, 10), Vector3(-150, 45, 40), Vector3(-88, 8, -20)],
		["goa", Vector3(0, 8, -170), Vector3(45, 40, -140), Vector3(0, 6, -205)],
		["oeste", Vector3(-180, 8, 8), Vector3(-230, 40, 60), Vector3(-160, 4, 10)],
	]
	for v: Array in vistas:
		p.global_position = CENTRO + (v[1] as Vector3)
		p.velocity = Vector3.ZERO
		for i in 240:
			await physics_frame
		cav.atualizar()
		for i in 30:
			await physics_frame
		cam.global_position = CENTRO + (v[2] as Vector3)
		cam.look_at(CENTRO + (v[3] as Vector3))
		cam.current = true
		await _foto("estrada_" + str(v[0]))
	quit()


func _foto(nome: String) -> void:
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [PASTA, nome])
	print("FOTO ", nome)
