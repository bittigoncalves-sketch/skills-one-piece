extends SceneTree
## Fotos REAIS da Suna Suna nova no modo história (precisa de display: weston headless + vulkan, ver docs/MODO_HISTORIA.md):
##   weston --backend=headless --renderer=gl --socket=wayland-suna --width=1280 --height=720 &
##   WAYLAND_DISPLAY=wayland-suna godot --display-driver wayland --rendering-driver vulkan --path . --script tools/dev_tests/captura_suna_nova.gd
## Grava /tmp/sunag_*.png: lâmina (segurando e correndo), tornado, areia movediça, Ground Secco.
var jogador

class Alvo extends CharacterBody3D:
	var health := 100000.0
	func _ready() -> void:
		add_to_group(AlvosDeGolpe.GRUPO)
		collision_layer = 4
		collision_mask = 1
		var cap := CapsuleShape3D.new()
		cap.radius = 0.4
		cap.height = 1.7
		var col := CollisionShape3D.new()
		col.shape = cap
		add_child(col)
		var hb := Node3D.new()
		hb.name = "Hurtbox"
		add_child(hb)
		var c2 := CollisionShape3D.new()
		c2.shape = cap
		hb.add_child(c2)
		var m := MeshInstance3D.new()
		var cm := CapsuleMesh.new()
		cm.radius = 0.4
		cm.height = 1.7
		m.mesh = cm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.85, 0.2, 0.15)
		m.material_override = mat
		add_child(m)
	func _physics_process(dt: float) -> void:
		velocity.y -= 25.0 * dt
		velocity.x *= 0.92
		velocity.z *= 0.92
		move_and_slide()
	func take_damage(valor: float, _o: Vector3, _i: Vector3, _s: float) -> void:
		health -= valor

func _init() -> void:
	rodar.call_deferred()

func quadros(n: int) -> void:
	for i in n:
		await physics_frame
		await process_frame

func foto(nome: String, de: Vector3, para: Vector3, fov := 55.0) -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(960, 640)
	vp.world_3d = jogador.get_world_3d()
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var cam := Camera3D.new()
	cam.fov = fov
	vp.add_child(cam)
	cam.global_position = de
	cam.look_at(para)
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png("/tmp/sunag_" + nome + ".png")
	print("CAPTURA /tmp/sunag_" + nome + ".png")
	vp.queue_free()

func rodar() -> void:
	if DisplayServer.get_name() == "headless":
		print("precisa de display (não rode em --headless)")
		quit(1)
		return
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://suna_captura.json")
	root.get_node("GameFlow").start_story()
	await quadros(200)
	jogador = get_first_node_in_group("player")
	physics_frame.connect(func() -> void:
		if is_instance_valid(jogador):
			jogador.capacidades.can_use_fruit = true
			jogador.max_energy = 4000.0
			jogador.energy = 3500.0)
	jogador.set_meta("damage_immune", true)
	var avancos = McEntidade.de(jogador).conquistas_do_jogador()
	for d in McConquistas.definicoes().values():
		if d != null:
			for criterio in d.criterios:
				avancos.award(d, criterio)
	var prog = current_scene.get("progressao")
	prog.fruta = "suna_suna"
	prog.fruta_ativa = true
	prog.skills["fruta"] = 1
	prog.item_ativo = prog.NENHUM_ITEM
	modo.equipar_fruta(jogador, "suna_suna")
	await quadros(20)
	var s = jogador.get_node("FrutaMinePiece").suna_nova
	jogador.global_position = Vector3(0, 0.88 + 1.2, 0)
	jogador.velocity = Vector3.ZERO
	await quadros(30)
	var p0: Vector3 = jogador.global_position
	var f: Vector3 = s._horizontal()
	var lado := f.cross(Vector3.UP).normalized()
	var peito := p0 + Vector3.UP * 0.3
	var alvos := []
	for i in 4:
		var a := Alvo.new()
		current_scene.add_child(a)
		a.global_position = p0 + f * (8.0 + i * 3.0) + lado * (float(i) - 1.5) * 2.0
		alvos.append(a)
	await quadros(30)
	# ---- Z
	s.iniciar("Z")
	await quadros(45)
	await foto("z_segurando", peito + lado * 5.0 + f * 1.5, peito + f * 2.5, 55.0)
	s.soltar("Z")
	await quadros(14)
	await foto("z_correndo", peito + lado * 6.0 + f * 5.0, peito + f * 5.0, 58.0)
	await quadros(110)
	# ---- X
	var ponto: Vector3 = s.ponto_mirado()
	alvos[1].global_position = ponto + Vector3(1.5, 1.0, 0.0)
	s.iniciar("X")
	await quadros(60)
	await foto("x_segurando", ponto + lado * 8.0 + Vector3.UP * 2.0, ponto + Vector3.UP * 2.0, 60.0)
	s.soltar("X")
	await quadros(80)
	await foto("x_ativo", ponto + lado * 9.0 + Vector3.UP * 3.0 + f * 2.0, ponto + f * 3.0 + Vector3.UP * 2.0, 62.0)
	await quadros(230)
	# ---- C
	ponto = s.ponto_mirado()
	alvos[2].global_position = ponto + Vector3(1.8, 1.0, 0.0)
	s.iniciar("C")
	await quadros(50)
	await foto("c_segurando", ponto + lado * 6.0 + Vector3.UP * 4.0, ponto, 60.0)
	s.soltar("C")
	await quadros(100)
	await foto("c_ativo", ponto + lado * 6.0 + Vector3.UP * 4.5, ponto, 62.0)
	await quadros(360)
	# ---- V
	s.iniciar("V")
	await quadros(45)
	await foto("v_segurando", p0 + lado * 4.5 + Vector3.UP * 1.3, p0 + Vector3.UP * 0.5, 55.0)
	s.soltar("V")
	await quadros(30)
	await foto("v_onda", p0 + Vector3.UP * 16.0 + lado * 3.0 - f * 5.0, p0 + f * 4.0, 68.0)
	await quadros(90)
	await foto("v_deserto", p0 + Vector3.UP * 18.0 + lado * 3.0 - f * 6.0, p0 + f * 5.0, 72.0)
	await quadros(60)
	# ---- Z no AR: bala
	await quadros(int(SunaRegras.RECARGA["Z"] * 60.0) + 30)
	jogador.velocity.y = 14.0
	await quadros(6)
	s.iniciar("Z")
	await quadros(30)
	await foto("z_ar_bala_segurando", p0 + lado * 4.0 + Vector3.UP * 2.5 + f * 1.5, p0 + f * 2.0 + Vector3.UP * 1.5, 60.0)
	if s._bala != null:
		var b: SunaBala = s._bala
		b.soltar((alvos[0].global_position + Vector3.UP * 0.9 - b.global_position).normalized())
		s._bala = null
		s.cancelar()
	await quadros(12)
	await foto("z_ar_bala_voando", p0 + lado * 6.0 + Vector3.UP * 3.0 + f * 5.0, p0 + f * 6.0 + Vector3.UP * 1.0, 62.0)
	await quadros(30)
	await foto("z_ar_explosao", p0 + lado * 10.0 + Vector3.UP * 3.5 + f * 6.0, alvos[0].global_position + Vector3.UP * 1.5, 62.0)
	print("captura_suna_nova: pronto")
	quit(0)
