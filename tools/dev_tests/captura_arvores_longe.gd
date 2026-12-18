extends SceneTree
## Fotos das árvores a várias distâncias (bug de textura ao longe). Precisa de display: weston headless + vulkan.
## Grava em $SOP_FOTOS (ou /tmp).
var cam: Camera3D

func _init() -> void:
	rodar.call_deferred()

func quadros(n: int) -> void:
	for i in n: await physics_frame

func foto(nome: String, de: Vector3, para: Vector3) -> void:
	if cam == null:
		cam = Camera3D.new()
		cam.far = 3000.0
		current_scene.add_child(cam)
	cam.global_position = de
	cam.look_at(para)
	cam.make_current()
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	var pasta := OS.get_environment("SOP_FOTOS") if OS.get_environment("SOP_FOTOS") != "" else "/tmp"
	root.get_texture().get_image().save_png("%s/%s.png" % [pasta, nome])
	print("FOTO ", nome)

func rodar() -> void:
	if DisplayServer.get_name() == "headless":
		print("precisa de display"); quit(1); return
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://captura_arvores.json")
	DirAccess.remove_absolute("user://captura_arvores.json")
	root.get_node("GameFlow").start_story()
	for i in 20000:
		await physics_frame
		if current_scene != null and current_scene.get_node_or_null("Mar/Perigos") != null: break
	await quadros(600)
	var cena: Node = current_scene
	var j: CharacterBody3D = cena.jogador_local()
	var prog = cena.progressao
	var chao := j.global_position
	var mapa: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://mapas/historia/baseplate.json"))
	# a árvore de floresta mais perto do jogador dá o bosque a fotografar
	var alvo := Vector3.ZERO
	var melhor := INF
	for p: Dictionary in mapa.pecas:
		var m := str(p.get("modelo", ""))
		if m.begins_with("floresta_tree_") and not m.contains("stump"):
			var v := Vector3(p.posicao[0], p.posicao[1], p.posicao[2])
			var d := v.distance_to(chao)
			if d < melhor:
				melhor = d
				alvo = v
	print("FOTO alvo ", alvo, " a ", melhor)
	var dir := (chao - alvo); dir.y = 0; dir = dir.normalized()
	for d in [15, 45, 90, 170]:
		j.global_position = alvo + dir * float(d) + Vector3.UP * 2.0
		j.velocity = Vector3.ZERO
		j.set_physics_process(false)
		await quadros(150)
		await foto("arv_%d" % d, alvo + dir * float(d) + Vector3.UP * (6.0 + d * 0.08), alvo + Vector3.UP * 4.0)
	quit(0)
