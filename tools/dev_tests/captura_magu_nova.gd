extends SceneTree
## Fotos REAIS da Magu Magu nova no modo história (precisa de display: weston headless + vulkan, ver docs/MODO_HISTORIA.md):
##   weston --backend=headless --renderer=gl --socket=wayland-magu --width=1280 --height=720 &
##   WAYLAND_DISPLAY=wayland-magu godot --display-driver wayland --rendering-driver vulkan --path . --script tools/dev_tests/captura_magu_nova.gd
## Grava /tmp/magu_*.png: cabeça segurada, braço gigante segurado e voando, braço do C e meteoros em arco, monstro.
var jogador

class Alvo extends StaticBody3D:
	var health := 100000.0
	func _ready() -> void:
		add_to_group(AlvosDeGolpe.GRUPO)
		collision_layer = 1
		collision_mask = 0
		var f := CapsuleShape3D.new()
		f.radius = 0.4
		f.height = 1.7
		var col := CollisionShape3D.new()
		col.shape = f
		add_child(col)
		var hb := Node3D.new()
		hb.name = "Hurtbox"
		add_child(hb)
		var c2 := CollisionShape3D.new()
		c2.shape = f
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
	func take_damage(valor: float, _o: Vector3, _i: Vector3, _s: float) -> void:
		health -= valor

func _init() -> void:
	rodar.call_deferred()

func quadros(n: int) -> void:
	for i in n:
		if is_instance_valid(jogador):
			jogador.capacidades.can_use_fruit = true
			jogador.max_energy = 2000.0
			jogador.energy = 2000.0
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
	vp.get_texture().get_image().save_png("/tmp/magu_" + nome + ".png")
	print("CAPTURA /tmp/magu_" + nome + ".png")
	vp.queue_free()

func rodar() -> void:
	if DisplayServer.get_name() == "headless":
		print("precisa de display (não rode em --headless)")
		quit(1)
		return
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://magu_captura.json")
	root.get_node("GameFlow").start_story()
	await quadros(200)
	jogador = get_first_node_in_group("player")
	jogador.set_meta("damage_immune", true)
	var avancos = McEntidade.de(jogador).conquistas_do_jogador()
	for d in McConquistas.definicoes().values():
		if d != null:
			for criterio in d.criterios:
				avancos.award(d, criterio)
	var prog = current_scene.get("progressao")
	prog.fruta = "magu_magu"
	prog.fruta_ativa = true
	prog.skills["fruta"] = 1
	prog.item_ativo = prog.NENHUM_ITEM
	modo.equipar_fruta(jogador, "magu_magu")
	await quadros(20)
	var c = jogador.get_node("FrutaMinePiece")
	var m = c.magu
	jogador.global_position = Vector3(0, 0.88 + 1.2, 0)
	jogador.velocity = Vector3.ZERO
	await quadros(30)
	var p0: Vector3 = jogador.global_position
	var frente: Vector3 = -jogador._cam.global_basis.z
	frente.y = 0.0
	frente = frente.normalized()
	var lado := frente.cross(Vector3.UP).normalized()
	var peito := p0 + Vector3.UP * 0.4
	# ---- Z: a cabeça parada à frente (de lado e de 3/4 pela frente)
	var alvo := Alvo.new()
	current_scene.add_child(alvo)
	alvo.global_position = p0 + frente * 12.0
	await quadros(3)
	m.iniciar("Z")
	await quadros(40)
	await foto("z_lado", peito + lado * 5.0, peito + frente * 1.0)
	await foto("z_frente", peito + frente * 5.5 + lado * 2.0, peito)
	m.soltar("Z")
	await quadros(8)
	await foto("z_avanco", peito + lado * 6.0 + frente * 2.0, peito + frente * 2.0)
	await quadros(80)
	# ---- X: o braço gigante segurado (de lado e por trás) e voando
	jogador.global_position = p0
	jogador.velocity = Vector3.ZERO
	await quadros(30)
	alvo.global_position = p0 + frente * 24.0 + Vector3.UP * 0.9
	m.iniciar("X")
	await quadros(70)
	await foto("x_lado", peito + lado * 9.0 + frente * 2.0, peito + frente * 2.0, 60.0)
	await foto("x_costas", p0 - frente * 4.0 + Vector3.UP * 2.2 + lado * 1.0, p0 + frente * 5.0 + Vector3.UP * 1.2, 70.0)
	m.soltar("X")
	await quadros(6)
	await foto("x_voando", peito + lado * 10.0 + frente * 6.0, peito + frente * 7.0, 60.0)
	await quadros(100)
	# ---- C: braço erguido e meteoros em arco
	jogador.global_position = p0
	jogador.velocity = Vector3.ZERO
	await quadros(30)
	m.iniciar("C")
	await quadros(40)
	await foto("c_braco_frente", p0 + frente * 4.5 + lado * 1.5 + Vector3.UP * 1.6, p0 + Vector3.UP * 1.5, 60.0)
	await foto("c_braco_lado", p0 + lado * 5.0 + Vector3.UP * 1.4, p0 + Vector3.UP * 1.5, 60.0)
	m.soltar("C")
	await quadros(35)
	await foto("c_meteoros", p0 + lado * 16.0 + Vector3.UP * 5.0, p0 + frente * 7.0 + Vector3.UP * 3.0, 62.0)
	await quadros(30)
	await foto("c_meteoros2", p0 + lado * 16.0 + Vector3.UP * 5.0, p0 + frente * 7.0 + Vector3.UP * 3.0, 62.0)
	await quadros(200)
	# ---- V: o monstro segurado (parado), a forma, o arremesso das gotas
	jogador.global_position = p0
	jogador.velocity = Vector3.ZERO
	await quadros(30)
	alvo.global_position = p0 + frente * 10.0 + Vector3.UP * 0.9
	m.iniciar("V")
	await quadros(50)
	await foto("v_frente", p0 + frente * 6.0 + Vector3.UP * 1.6 + lado * 1.5, p0 + Vector3.UP * 1.0, 60.0)
	await foto("v_lado", p0 + lado * 6.5 + Vector3.UP * 1.3, p0 + Vector3.UP * 1.0, 60.0)
	await foto("v_costas", p0 - frente * 5.5 + Vector3.UP * 2.0 + lado * 1.0, p0 + Vector3.UP * 1.0, 60.0)
	m.soltar("V")
	await quadros(20)
	m.clique(true)
	m.clique(false)
	await quadros(10)
	await foto("v_recuo", p0 + lado * 6.0 + Vector3.UP * 1.5, p0 + Vector3.UP * 1.2, 62.0)
	await quadros(8)
	await foto("v_arremesso", p0 + lado * 6.0 + Vector3.UP * 1.5, p0 + Vector3.UP * 1.2, 62.0)
	await quadros(6)
	await foto("v_gotas", p0 + lado * 9.0 + Vector3.UP * 2.5 - frente * 3.0, p0 + frente * 5.0 + Vector3.UP * 1.0, 62.0)
	await quadros(40)
	for i in 40:                                              # o monstro anda: o chão queima por onde passa
		jogador.global_position += lado * 0.22
		await quadros(1)
	await foto("v_chao", jogador.global_position + frente * 5.0 + Vector3.UP * 5.5 - lado * 3.0, jogador.global_position - lado * 4.0, 60.0)
	await quadros(300)
	print("captura_magu_nova: pronto")
	quit(0)
