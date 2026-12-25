extends SceneTree
## Fotos da cena da perda da Kaya e do túmulo (consequências), no mapa real. Uso: run_captura_npcs.sh com SOP_CAPTURA=captura_perda_da_kaya.
const R := preload("res://src/historia/consequencias/regras.gd")
const PASTA := "res://art_src/validation/consequencias/"


func _init() -> void:
	_rodar.call_deferred()


func _foto(nome: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(PASTA + nome + ".png")
	print("CAPTURA ", nome)


func _rodar() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PASTA))
	var arq := "user://captura_perda.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arq))
	load("res://src/historia/ModoHistoria.gd").set("progresso_forcado", arq)
	var pe := ProgressaoDoPersonagem.carregar(arq)
	pe.corpo = "masculino"
	pe.salvar(arq)
	root.get_node("GameFlow").start_story()
	for i in 3000:
		await create_timer(0.05).timeout
		if get_first_node_in_group("player") != null and current_scene != null and current_scene.has_method("ir_a_ilha") and current_scene.get("_hud") != null:
			break
	await create_timer(4.0).timeout
	var j := get_first_node_in_group("player") as Node3D
	var prog: ProgressaoDoPersonagem = current_scene.get("progressao")
	var arco: ArcoDoKuro = current_scene.get("arco_do_kuro")
	current_scene.call("ir_a_ilha", "ilha_syrup")
	await create_timer(14.0).timeout
	j.global_position = Vector3(4420 - 100, 12, -1050 - 20)
	await create_timer(4.0).timeout
	prog.sistemas[R.CHAVE] = {"v": 1, "crises": {"syrup_kaya": {"estado": R.ARMADA, "segundos": 412.0, "quedas": 1, "fora": 0.0, "por": "", "contada": false}}}
	await create_timer(1.0).timeout
	await _foto("1_hud_da_crise")
	R.perder(prog, "syrup_kaya", "tempo")
	for i in 100:
		await create_timer(0.1).timeout
		if arco.cena.rodando():
			break
	await create_timer(2.2).timeout
	await _foto("2_kuro_no_jardim")
	await create_timer(4.2).timeout
	await _foto("3_merry_no_tumulo")
	arco.cena.pular()
	await create_timer(1.0).timeout
	var t: Node3D = arco.get("_tumulo")
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.global_position = t.global_transform * Vector3(2.0, 1.8, 3.6)
	cam.look_at(t.global_position + Vector3(0, 0.7, 0))
	cam.current = true
	await create_timer(0.5).timeout
	await _foto("4_tumulo_de_perto")
	quit()
