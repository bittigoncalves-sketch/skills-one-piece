extends SceneTree
## Fotos dos golpes do Braquiossauro na forma humana (partes do híbrido invocadas), de lado. Precisa de display (weston headless + vulkan).
var cam: Camera3D

func _init() -> void:
	rodar.call_deferred()

func quadros(n: int) -> void:
	for i in n: await physics_frame

func esperar(seg: float) -> void:
	await quadros(int(ceil(seg * Engine.physics_ticks_per_second)))

func foto(nome: String, j: Node3D) -> void:
	if cam == null:
		cam = Camera3D.new()
		current_scene.add_child(cam)
	var frente: Vector3 = -(j.get("_char_model") as Node3D).global_basis.z.normalized()
	var lado := frente.cross(Vector3.UP).normalized()
	cam.global_position = j.global_position + lado * 6.5 + Vector3.UP * 1.6 + frente * 2.0
	cam.look_at(j.global_position + Vector3.UP * 0.6 + frente * 2.0)
	cam.make_current()
	for i in 2: await process_frame
	await RenderingServer.frame_post_draw
	var pasta := OS.get_environment("SOP_FOTOS") if OS.get_environment("SOP_FOTOS") != "" else "/tmp"
	root.get_texture().get_image().save_png("%s/%s.png" % [pasta, nome])
	print("FOTO ", nome)

func rodar() -> void:
	if DisplayServer.get_name() == "headless":
		print("precisa de display"); quit(1); return
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://captura_braquio.json")
	DirAccess.remove_absolute("user://captura_braquio.json")
	root.get_node("GameFlow").start_story()
	await quadros(200)
	var j = get_first_node_in_group("player")
	j.set_meta("damage_immune", true)
	var id := FormaBraquiossauro.FRUTA
	var prog = ItensDoMod.progressao(self)
	prog.comer_fruta(id)
	prog.fruta_ativa = true
	prog.item_ativo = "fruta"
	modo.equipar_fruta(j, id)
	await quadros(30)
	var c = j.get_node("FrutaMinePiece")
	for plano in [["Z", 0.3, 0.3], ["X", 0.9, 0.0], ["C", 0.85, 0.35], ["V", 1.3, 0.0]]:
		c._recargas.clear()
		j.max_energy = 4000.0
		j.energy = 3000.0
		if not c.akuma.iniciar(plano[0]):
			print("não saiu ", plano[0]); continue
		if plano[0] != "X": c.akuma.soltar(plano[0])
		await esperar(plano[1])
		await foto("braq_%s" % plano[0], j)
		if plano[2] > 0.0:
			await esperar(plano[2])
			await foto("braq_%s2" % plano[0], j)
		if plano[0] == "X": c.akuma.soltar("X")
		await esperar(3.5)
	quit(0)
