extends SceneTree
# Fotos da Vila Syrup no jogo (tela oculta): tools/dev_tests/run_captura_little_garden.sh → art_src/validation/little_garden/jogo/
const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")
const SAIDA := "res://art_src/validation/little_garden/jogo/%s.png"
const C := Vector3(7500, 0, 1200)
## nome: [onde a câmera fica, para onde olha] — locais à ilha
const VISTAS := {
	"01_porto": [Vector3(30, 24, 200), Vector3(0, 14, -40)],
	"02_campo": [Vector3(20, 10, 60), Vector3(-10, 3, 20)],
	"03_vale": [Vector3(14, 12, -10), Vector3(0, 4, -42)],
	"04_pantano": [Vector3(30, 10, 0), Vector3(60, 2, -22)],
	"05_alto": [Vector3(60, 160, 200), Vector3(0, 0, -20)],
}


func _init() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	var arq := "user://captura_little_garden.json"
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
	cena.call("ir_a_ilha", Ilhas.DECIMA_SEGUNDA)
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
