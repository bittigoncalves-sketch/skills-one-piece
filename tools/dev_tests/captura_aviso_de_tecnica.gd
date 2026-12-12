extends SceneTree
## Captura do aviso vermelho de técnica de um inimigo forte (05/12/2026). Tela oculta (weston headless + Xwayland :98 + lavapipe):
##   DISPLAY=:98 VK_ICD_FILENAMES=.../lvp_icd.json godot --display-driver x11 --path . --script tools/dev_tests/captura_aviso_de_tecnica.gd -- <pasta> [id]
var saida := "/tmp/aviso_de_tecnica"
var quem := "cabaji"


func q(n: int) -> void:
	for i in n:
		await physics_frame


func foto(nome: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [saida, nome])
	print("CAPTURA ", nome)


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0:
		saida = a[0]
	if a.size() > 1:
		quem = a[1]
	DirAccess.make_dir_recursive_absolute(saida)
	root.size = Vector2i(1280, 720)
	_rodar.call_deferred()


func _avisos() -> Array:
	var g := root.get_node_or_null("AvisosDeTecnica")
	return [] if g == null else g.get_children().filter(func(n) -> bool: return n is MeshInstance3D and (n as MeshInstance3D).visible)


func _rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://captura_aviso_de_tecnica.json")
	root.get_node("GameFlow").start_story()
	var j: CharacterBody3D = null
	var limite := Time.get_ticks_msec() + 300000
	while Time.get_ticks_msec() < limite and j == null:
		await physics_frame
		j = get_first_node_in_group("player")
	await q(90)
	j.set_meta("damage_immune", false)
	j.max_health = 1.0e9
	j.health = 1.0e9
	IaDoMod.ligada = true
	var pers := PersonagemMinePiece.new()
	pers.montar(DadosEastBlue.ficha(quem), str(DadosEastBlue.ficha(quem).get("modelo", "")))
	pers.position = j.global_position + Vector3(0, 0, -8.0)
	pers.ponto_de_origem = pers.position
	current_scene.add_child(pers)
	await q(3)
	if pers.cerebro != null:
		pers.cerebro.alvo = j
	if j.has_method("aplicar_mira"):
		j.call("aplicar_mira", PI * 0.75, -0.45, 1.0, 20.0)    # câmera de lado e de cima: o chão aparece
	var ponto := j.global_position
	var fotos := 0
	limite = Time.get_ticks_msec() + 240000
	while Time.get_ticks_msec() < limite and fotos < 3:
		await physics_frame
		j.global_position = ponto
		j.velocity = Vector3.ZERO
		j.health = j.max_health
		if not _avisos().is_empty():
			await q(4)
			await foto("%02d_aviso_inicio" % fotos)
			await q(12)
			await foto("%02d_aviso_enchendo" % fotos)
			fotos += 1
			while not _avisos().is_empty():
				await physics_frame
				j.global_position = ponto
				j.velocity = Vector3.ZERO
	print("CAPTURA_AVISO ok (%d avisos fotografados)" % fotos)
	IaDoMod.ligada = false
	quit(0)
