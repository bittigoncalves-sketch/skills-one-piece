extends SceneTree
# Fotos de Orange Town no jogo (tela oculta): tools/dev_tests/run_captura_orange_town.sh → art_src/validation/orange_town/jogo/
const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")
const SAIDA := "res://art_src/validation/orange_town/jogo/%s.png"
const C := Vector3(3750, 0, -1050)
## nome: [onde a câmera fica, para onde olha] — locais à ilha
const VISTAS := {
	"01_porto": [Vector3(34, 22, 196), Vector3(0, 4, 90)],
	"02_praca": [Vector3(0, 12, 104), Vector3(0, 5, 55)],
	"03_loja": [Vector3(-60, 8, 86), Vector3(-66, 5, 64)],
	"04_bairro_bombardeado": [Vector3(-26, 17, 44), Vector3(-54, 4, 18)],
	"05_circo": [Vector3(12, 14, -52), Vector3(0, 11, -100)],
	"06_picadeiro": [Vector3(0, 6, -88), Vector3(0, 4, -104)],
	"07_canhao": [Vector3(57, 6, -55), Vector3(66, 3.5, -69)],
	"08_alto": [Vector3(0, 220, 150), Vector3(0, 0, -10)],
}


func _init() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	var arq := "user://captura_orange_town.json"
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
	var cena := current_scene
	var prog: ProgressaoDoPersonagem = cena.get("progressao")
	var j: Node3D = get_first_node_in_group("player")
	j.set_meta("damage_immune", true)
	prog.desbloqueios["ilha_quinta"] = true
	cena.call("ir_a_ilha", Ilhas.QUINTA)
	await create_timer(14.0).timeout
	for camada in root.find_children("*", "CanvasLayer", true, false):
		(camada as CanvasLayer).visible = false
	var cam := Camera3D.new()
	cam.far = 900.0
	cam.fov = 65.0
	root.add_child(cam)
	for nome: String in VISTAS:
		var v: Array = VISTAS[nome]
		var olho: Vector3 = C + v[0]
		j.global_position = C + (v[1] as Vector3) * Vector3(1, 0, 1) + Vector3(0, 6, 0)     # carrega o entorno
		j.set("velocity", Vector3.ZERO)
		j.visible = false
		if nome == "07_canhao":
			prog.missoes["a_despedida_do_coby"] = {"estado": "entregue", "abates": 1}
		await create_timer(5.0).timeout
		cam.global_position = olho
		cam.look_at(C + v[1], Vector3.UP)
		cam.make_current()
		for k in 20:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path(SAIDA % nome))
		print("CAPTURA ", nome)
	quit(0)
