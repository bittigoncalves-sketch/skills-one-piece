extends SceneTree
# Fotos da Vila Syrup no jogo (tela oculta): tools/dev_tests/run_captura_syrup.sh → art_src/validation/syrup_village/jogo/
const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")
const SAIDA := "res://art_src/validation/syrup_village/jogo/%s.png"
const C := Vector3(4420, 0, -1050)
## nome: [onde a câmera fica, para onde olha] — locais à ilha
const VISTAS := {
	"01_porto": [Vector3(44, 20, 222), Vector3(4, 5, 170)],
	"02_vila": [Vector3(0, 16, 122), Vector3(0, 5, 62)],
	"03_ladeira_da_praia": [Vector3(6, 12, -222), Vector3(0, 8, -130)],
	"04_casas": [Vector3(60, 18, 92), Vector3(66, 3, 52)],
	"05_mansao": [Vector3(-66, 14, -22), Vector3(-122, 6, -36)],
	"06_mansao_alto": [Vector3(-74, 44, 6), Vector3(-108, 2, -36)],
}


func _init() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	var arq := "user://captura_syrup.json"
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
	prog.desbloqueios["ilha_sexta"] = true
	cena.call("ir_a_ilha", Ilhas.SEXTA)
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
