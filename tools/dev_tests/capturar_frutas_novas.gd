extends SceneTree
# ============================================================================
#  FOTOS das formas novas das frutas (09/12/2026): Mero (Love Beam, petrificação, Mellow), Pika (C, V), Inu lobo (V), Okuchi (C, V), no mapa do teste
#  (fixture), com um boneco de pedra-de-toque como alvo. Sem janela na tela do dono (weston headless + Xwayland :98 + lavapipe):
#    DISPLAY=:98 VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json godot --display-driver x11 --path . --script tools/dev_tests/capturar_frutas_novas.gd -- <pasta>
# ============================================================================
var saida := ""
var j: Node3D


func q(n: int) -> void:
	for i in n:
		await process_frame


func _init() -> void:
	_executar.call_deferred()


class Boneco extends CharacterBody3D:
	var health := 100000.0
	func take_damage(valor: float, _de = null, _a = null, _b = null) -> void:
		health -= valor
	func _ready() -> void:
		add_to_group("enemy")
		var m := MeshInstance3D.new()
		var c := CapsuleMesh.new()
		c.radius = 0.4
		c.height = 1.8
		m.mesh = c
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.55, 0.38, 0.25)
		m.material_override = mat
		m.position.y = 0.9
		add_child(m)
		var col := CollisionShape3D.new()
		var s := CapsuleShape3D.new()
		s.radius = 0.4
		s.height = 1.8
		col.shape = s
		col.position.y = 0.9
		add_child(col)


func foto(nome: String) -> void:
	await q(2)
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(saida.path_join(nome + ".png"))
	print("foto: ", nome)


func cena(fruta: String, tecla: String, distancia: float, esperas: Array, nome: String, camera_para_tras := 7.0) -> void:
	var raiz := current_scene
	var base := j.global_position
	var dir := Vector3(0, 0, -1)
	var boneco := Boneco.new()
	raiz.add_child(boneco)
	boneco.global_position = base + dir * distancia
	var cam := Camera3D.new()
	cam.far = 500.0
	raiz.add_child(cam)
	cam.global_position = base + Vector3(3.2, 2.6, camera_para_tras)
	cam.look_at(base + dir * (distancia * 0.55) + Vector3(0, 1.2, 0))
	cam.make_current()
	var e = load("res://src/combat/akumas/akuma_efeito.gd").criar(j, fruta, tecla, true, dir, base + dir * distancia, base + Vector3(0, 1.0, 0), 7)
	var k := 0
	for espera in esperas:
		await q(int(espera))
		await foto("%s_%d" % [nome, k])
		k += 1
	if is_instance_valid(e):
		e.queue_free()
	boneco.queue_free()
	cam.queue_free()
	await q(20)


## Foto da QUEBRA da petrificação: espera o alvo perder a marca `mero_petrificado` (fim do efeito) e fotografa logo depois.
func cena_quebra(nome: String) -> void:
	var raiz := current_scene
	var base := j.global_position
	var dir := Vector3(0, 0, -1)
	var boneco := Boneco.new()
	raiz.add_child(boneco)
	boneco.global_position = base + dir * 6.0
	var cam := Camera3D.new()
	cam.far = 500.0
	raiz.add_child(cam)
	cam.global_position = base + Vector3(2.4, 2.0, 1.5)
	cam.look_at(boneco.global_position + Vector3(0, 1.0, 0))
	cam.make_current()
	var e = load("res://src/combat/akumas/akuma_efeito.gd").criar(j, "mero_mero", "X", true, dir, base + dir * 6.0, base + Vector3(0, 1.0, 0), 7)
	var viu := false
	for i in 4000:
		await q(1)
		if boneco.has_meta("mero_petrificado"):
			viu = true
		elif viu:
			break
	print("QUEBRA: marca vista=%s, alvo liberado; fotografando" % viu)
	for k in 3:
		await foto("%s_%d" % [nome, k])
		await q(3)
	if is_instance_valid(e):
		e.queue_free()
	boneco.queue_free()
	cam.queue_free()
	await q(20)


func _executar() -> void:
	var args := OS.get_cmdline_user_args()
	saida = args[0] if args.size() > 0 else "user://capturas_frutas"
	DirAccess.make_dir_recursive_absolute(saida)
	root.size = Vector2i(1280, 720)
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://capturar_frutas.json")
	root.get_node("GameFlow").start_story()
	await q(240)
	j = get_first_node_in_group("player")
	j.set_meta("damage_immune", true)
	j.global_position = Vector3(8, 1.5, 8)
	j.velocity = Vector3.ZERO
	await q(60)
	# rodada 3: Love Beam em VOO (alvo longe, fotos coladas no disparo)
	await cena_quebra("mero6_quebra")
	print("CAPTURA_FRUTAS ok")
	quit(0)
