extends SceneTree
## Captura renderizada da Moku nova (Z/X/C/V) e da Goro V em área, no Modo História real (02/12/2026).
## DISPLAY=:98 VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/nvidia_icd.json godot --display-driver x11 -s tools/dev_tests/captura_moku_goro.gd -- <saida>
## Também imprime FPS e quadro pior por segundo (MOKUPERF).
var jogador
var falhas := 0
var total := 0

class Alvo extends CharacterBody3D:
	var health := 1000.0
	var hits := 0
	var recebido := 0.0
	func _ready() -> void:
		add_to_group(AlvosDeGolpe.GRUPO)
		var hb := Node3D.new()
		hb.name = "Hurtbox"
		add_child(hb)
		var c := CollisionShape3D.new()
		var cap := CapsuleShape3D.new()
		cap.radius = 0.4
		cap.height = 1.7
		c.shape = cap
		hb.add_child(c)
		var corpo := MeshInstance3D.new()
		var cm := CapsuleMesh.new()
		cm.radius = 0.4
		cm.height = 1.7
		corpo.mesh = cm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.85, 0.35, 0.25)
		corpo.material_override = mat
		corpo.position.y = 0.85
		add_child(corpo)
	func take_damage(valor: float, _origem: Vector3, _empurrao: Vector3, _stun: float) -> void:
		hits += 1
		recebido += valor
		health -= valor

func _init() -> void:
	rodar.call_deferred()

func conferir(condicao: bool, mensagem: String) -> void:
	total += 1
	if not condicao:
		falhas += 1
	print(("PASS " if condicao else "FALHA ") + mensagem)

func quadros(n: int) -> void:
	for i in n:
		if is_instance_valid(jogador):
			jogador.capacidades.can_use_fruit = true
			jogador.max_energy = 4000.0
			jogador.energy = maxf(jogador.energy, 2000.0)
		await physics_frame
		await process_frame

func criar_alvo(p: Vector3) -> Alvo:
	var a := Alvo.new()
	current_scene.add_child(a)
	a.global_position = p
	return a

var saida := "res://art_src/validation/moku_goro"
var _acc := 0.0
var _n := 0
var _pior := 0.0

func _process(dt: float) -> bool:
	_acc += dt
	_n += 1
	_pior = maxf(_pior, dt)
	if _acc >= 1.0:
		print("MOKUPERF fps=%.0f pior=%.1f ms" % [_n / _acc, _pior * 1000.0])
		_acc = 0.0
		_n = 0
		_pior = 0.0
	return false

var tremor_max := 0.0
func foto(nome: String) -> void:
	print("TREMOR|%s|%.2f" % [nome, tremor_max])       # maior trauma da câmera desde a foto anterior
	tremor_max = 0.0
	await process_frame
	await process_frame
	var img := root.get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path(saida) + "/" + nome + ".png")
	print("FOTO " + nome)

func rodar() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		saida = args[0]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(saida))
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://captura_moku_goro.json")
	root.get_node("GameFlow").start_story()
	await quadros(260)
	jogador = get_first_node_in_group("player")
	process_frame.connect(func() -> void:
		if is_instance_valid(jogador) and jogador._camera != null: tremor_max = maxf(tremor_max, jogador._camera.trauma()))
	if not is_instance_valid(jogador):
		printerr("Jogador não carregou")
		quit(1)
		return
	physics_frame.connect(func() -> void:
		if is_instance_valid(jogador): jogador.capacidades.can_use_fruit = true)
	var prog = current_scene.get("progressao")
	prog.fruta = "moku_moku"
	prog.fruta_ativa = true
	prog.skills["fruta"] = maxi(1, int(prog.skills.get("fruta", 0)))
	prog.item_ativo = prog.NENHUM_ITEM
	modo.equipar_fruta(jogador, "moku_moku")
	await quadros(30)
	var c = jogador.get_node("FrutaMinePiece")
	var m = c.moku
	var inicio: Vector3 = jogador.global_position
	var dir: Vector3 = m.direcao()
	var plano := Vector3(dir.x, 0.0, dir.z).normalized()
	for k in 3:
		criar_alvo(inicio + plano * (6.0 + 4.0 * k) + plano.cross(Vector3.UP) * (1.5 * (k - 1)))
	await quadros(20)
	await foto("moku_0_parado")
	for t: String in ["Z", "X", "C", "V"]:
		jogador.global_position = inicio
		jogador.energy = 3000.0
		await quadros(10)
		c.usar_tecla(t, true)
		await quadros(int(MokuRegras.PREPARO[t] * 60.0) + 4)
		await foto("moku_%s_1_segurando" % t)
		c.usar_tecla(t, false)
		var instantes := [8, 22, 45] if t != "V" else [20, 70, 160]
		var ja := 0
		for i in instantes.size():
			await quadros(instantes[i] - ja)
			ja = instantes[i]
			await foto("moku_%s_%d_golpe" % [t, i + 2])
			if t == "C" and i == 0:                       # o C visto de lado no meio do jato (silhueta da lança e do jato)
				var cj := root.get_viewport().get_camera_3d()
				var lado_c := Camera3D.new()
				current_scene.add_child(lado_c)
				lado_c.global_position = jogador.global_position + plano.cross(Vector3.UP) * 6.0 + Vector3.UP * 1.2
				lado_c.look_at(jogador.global_position + Vector3.UP * 0.9)
				lado_c.make_current()
				await foto("moku_C_2b_lado")
				if cj != null: cj.make_current()
				lado_c.queue_free()
		await quadros(150 if t == "V" else 60)
	# F: Corpo de Fumaça — sobe e avança (posição empurrada à mão: a captura não tem teclado)
	jogador.global_position = inicio
	jogador.energy = 3000.0
	await quadros(140)
	c.usar_tecla("F", true)
	await quadros(20)
	await foto("moku_F_1_vira_fumaca")
	for k in 40:
		jogador.global_position += Vector3.UP * 0.08 + plano * 0.12
		await quadros(1)
	await foto("moku_F_2_voando")
	var cam_jogo := root.get_viewport().get_camera_3d()
	var lateral := Camera3D.new()                     # vista de lado: julgar o núcleo e a fumaça sugada sem a câmera dentro dela
	current_scene.add_child(lateral)
	lateral.global_position = jogador.global_position + plano.cross(Vector3.UP) * 7.0 + Vector3.UP * 1.5
	lateral.look_at(jogador.global_position + Vector3.UP * 0.9)
	lateral.make_current()
	for k in 30:
		jogador.global_position += plano * 0.1
		await quadros(1)
	await foto("moku_F_2b_lado")
	if cam_jogo != null: cam_jogo.make_current()
	lateral.queue_free()
	c.usar_tecla("F", true)
	await quadros(15)
	await foto("moku_F_3_volta")
	await quadros(60)
	prog.fruta = "goro_goro_mine_piece"
	modo.equipar_fruta(jogador, "goro_goro_mine_piece")
	await quadros(30)
	var g = null
	for filho in jogador.get_children():
		if filho.get_script() != null and filho.get_script().get_global_name() == "GoroGoroMinePiece":
			g = filho
	if g != null:
		jogador.global_position = inicio
		jogador.energy = 3000.0
		await quadros(10)
		g.usar_tecla("V", true)
		await quadros(2)
		g.usar_tecla("V", false)
		for i in [20, 55, 90, 150, 230, 320]:
			await quadros(i - (0 if i == 20 else 0))
			await foto("goro_V_%03d" % i)
	print("CAPTURA ok")
	quit(0)
