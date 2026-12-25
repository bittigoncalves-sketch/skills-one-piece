extends SceneTree
## Fotos dos corpos novos (tripulações do Codex, Morgan, Chouchou, vaca do mar) no jogo. weston headless + vulkan; grava em $SOP_FOTOS.
var cam: Camera3D

func _init() -> void:
	rodar.call_deferred()

func quadros(n: int) -> void:
	for i in n: await physics_frame

func foto(nome: String, de: Vector3, para: Vector3) -> void:
	if cam == null:
		cam = Camera3D.new()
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
	modo.set("progresso_forcado", "user://captura_tripulacoes.json")
	DirAccess.remove_absolute("user://captura_tripulacoes.json")
	root.get_node("GameFlow").start_story()
	for i in 20000:
		await physics_frame
		if current_scene != null and current_scene.get_node_or_null("Mar/Perigos") != null: break
	await quadros(600)
	var j: CharacterBody3D = current_scene.jogador_local()
	var base := j.global_position + Vector3.UP * 60.0      # palco no ar, longe do mapa
	var chao := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(40, 1, 20)
	cs.shape = caixa
	chao.add_child(cs)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = caixa.size
	mi.mesh = bm
	chao.add_child(mi)
	current_scene.add_child(chao)
	chao.global_position = base - Vector3.UP * 0.5
	var nomes := ["arlong", "chew", "hatchan", "kuroobi", "kaneshiro", "pisaro", "shioyaki", "take", "mohji",
		"cabaji", "alvida", "buggy_secundario_01", "buggy_secundario_02", "buggy_secundario_03", "koby", "usopp", "sanji", "robin"]
	for i in nomes.size():
		var c := VariantesDeHumanoide.objeto_de_cena("pi_%s_ref" % nomes[i])
		current_scene.add_child(c)
		c.global_position = base + Vector3((i % 9 - 4) * 2.1, 0.0, 2.0 if i < 9 else -2.0)      # o objeto de cena olha para +Z
		if i >= 9: c.global_position.y += 0.0
		if i < 9:
			c.set_meta("frente", true)
	await quadros(40)
	cam = null
	for fileira in [[0, 2.0, "e1_fileira"], [1, -2.0, "e2_fileira"]]:
		for n in current_scene.get_children():
			if str(n.name).begins_with("pi_"):
				n.visible = absf(n.global_position.z - base.z - fileira[1]) < 0.5
		await foto(fileira[2], base + Vector3(0, 2.2, fileira[1] + 9.5), base + Vector3(0, 1.2, fileira[1]))
	quit(0)
