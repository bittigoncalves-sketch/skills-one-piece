extends SceneTree
## Fotos REAIS da Hie Hie nova no modo história (precisa de display; ver docs/MODO_HISTORIA.md: weston headless + vulkan).
##   WAYLAND_DISPLAY=<socket> godot --display-driver wayland --rendering-driver vulkan --path . --script tools/dev_tests/captura_hie_nova.gd
## Grava /tmp/hie_*.png: braço no alto com a bola, tridentes convergindo, fragmentos, Ice Age nos blocos.
var jogador

class Alvo extends StaticBody3D:
	var health := 1000.0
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

## `de`/`para` em coordenadas do mundo. Câmera própria num SubViewport que enxerga o mesmo mundo do jogo.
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
	var caminho := "/tmp/hie_" + nome + ".png"
	vp.get_texture().get_image().save_png(caminho)
	print("CAPTURA " + caminho)
	vp.queue_free()

func limpar_alvos_da_cena(_manter: Node) -> void:
	for n in current_scene.get_children():
		if n is Alvo and n != _manter:
			n.queue_free()
	await quadros(2)

func rodar() -> void:
	if DisplayServer.get_name() == "headless":
		print("precisa de display (não rode em --headless)")
		quit(1)
		return
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://hie_captura.json")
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
	prog.fruta = "hie_hie"
	prog.fruta_ativa = true
	prog.skills["fruta"] = 1
	prog.item_ativo = prog.NENHUM_ITEM
	modo.equipar_fruta(jogador, "hie_hie")
	await quadros(20)
	var c = jogador.get_node("FrutaMinePiece")
	var h = c.hie
	# Piso de BLOCOS (a placa do mapa de teste é lisa): grama, terra, pedra, areia e madeira em manchas, para o gelo mostrar o tom.
	TiposDeBloco.iniciar()
	var grade := GradeVoxel.new()
	root.add_child(grade)
	var tipos := [TiposDeBloco.GRAMA, TiposDeBloco.AREIA, TiposDeBloco.TERRA, TiposDeBloco.PEDRA, TiposDeBloco.MADEIRA, TiposDeBloco.GRAMA]
	for x in range(-22, 23):
		for z in range(-22, 23):
			var t: int = tipos[(absi(int(floor(x / 3.0))) + absi(int(floor(z / 3.0)))) % tipos.size()]
			grade.definir(Vector3i(x, 0, z), t)
			grade.definir(Vector3i(x, -1, z), t)
	await quadros(60)
	jogador.global_position = Vector3(0, 0.88 + 1.2, 0)
	jogador.velocity = Vector3.ZERO
	await quadros(30)
	var p0: Vector3 = jogador.global_position
	var frente: Vector3 = -jogador._cam.global_basis.z
	frente.y = 0.0
	frente = frente.normalized()
	var lado := frente.cross(Vector3.UP).normalized()
	# alvos à frente (na altura do peito sobre a linha da mira)
	var cam: Camera3D = jogador._cam
	var f: Vector3 = -cam.global_basis.z
	var d := (cam.global_position.y - 0.9) / maxf(-f.y, 0.05) if f.y < -0.05 else 14.0
	var alvo := Alvo.new()
	current_scene.add_child(alvo)
	alvo.global_position = cam.global_position + f * d
	await quadros(3)
	# O tempo do jogo desacelera para a foto (o render com GPU de software é lento: sem isso a pose e a bola passam antes do clique).
	Engine.time_scale = 0.15
	# 1. Ice Ball: braço no alto, bola nascendo em cima da mão
	h.iniciar("C")
	var bola: Node = null
	for n in current_scene.get_children():
		if n.get_script() != null and n.get_script().get_global_name() == "HieBola":
			bola = n
	while is_instance_valid(bola) and bola._t < 0.40:
		await physics_frame
	await foto("1_bola_no_alto", p0 + lado * 4.0 + frente * 3.0 + Vector3.UP * 2.0, p0 + Vector3.UP * 2.2)
	h.soltar("C")                                          # soltar a tecla dispara a bola
	# 2. depois do disparo e do despedaço
	var impacto := alvo.global_position
	while is_instance_valid(bola):
		impacto = bola.global_position
		await physics_frame
	Engine.time_scale = 0.15
	var primeiro_caco: Node = null
	for n in current_scene.get_children():
		if n.get_script() != null and n.get_script().get_global_name() == "HieFragmento":
			primeiro_caco = n
	while is_instance_valid(primeiro_caco) and primeiro_caco._idade < 0.22:         # os cacos já se espalharam, ainda no ar
		await physics_frame
	await foto("2_fragmentos", impacto + (-frente) * 4.2 + lado * 2.8 + Vector3.UP * 2.6, impacto + Vector3.UP * 0.9, 62.0)
	Engine.time_scale = 1.0
	await quadros(80)
	# 3. tridentes EM VOO (tempo lento), convergindo no alvo
	await limpar_alvos_da_cena(alvo)
	var alvo2 := Alvo.new()
	current_scene.add_child(alvo2)
	alvo2.global_position = alvo.global_position + lado * 0.0
	await quadros(3)
	Engine.time_scale = 0.08
	h.iniciar("Z")
	h.soltar("Z")
	for i in 10:
		await physics_frame
	await foto("3_tridentes_em_voo", p0 + lado * 3.5 - frente * 2.5 + Vector3.UP * 2.4, alvo2.global_position + Vector3.UP * 0.4, 60.0)
	Engine.time_scale = 1.0
	await quadros(100)
	# 3b. águia em voo
	Engine.time_scale = 0.12
	h.iniciar("X")
	h.soltar("X")
	var aguia: Node = null
	for n in current_scene.get_children():
		if n.get_script() != null and n.get_script().get_global_name() == "HieAguia":
			aguia = n
	while is_instance_valid(aguia) and aguia._percorrido < 9.0:
		await physics_frame
	if is_instance_valid(aguia):
		await foto("3b_aguia_em_voo", aguia.global_position - aguia.direcao * 5.0 + lado * 2.5 + Vector3.UP * 2.2, aguia.global_position + aguia.direcao * 3.0, 62.0)
	Engine.time_scale = 1.0
	await quadros(150)
	# 4. Ice Age: casas de teste (cenário) e o personagem ganhando gelo; fotos logo depois do disparo (tempo lento) e de cima
	for i in 3:
		var casa := MeshInstance3D.new()
		var caixa := BoxMesh.new()
		caixa.size = Vector3(4.0, 3.2, 4.0)
		casa.mesh = caixa
		var tinta := StandardMaterial3D.new()
		tinta.albedo_color = [Color(0.72, 0.55, 0.35), Color(0.55, 0.3, 0.2), Color(0.85, 0.82, 0.75)][i]
		casa.material_override = tinta
		casa.layers = 1 << 10
		current_scene.add_child(casa)
		casa.global_position = p0 + frente * (9.0 + 5.0 * i) + lado * (4.0 * (i - 1)) + Vector3.UP * 1.6
	await quadros(3)
	Engine.time_scale = 0.15
	h.iniciar("V")
	for i in 20:
		await physics_frame
	h.soltar("V")
	for i in 14:
		await physics_frame
	await foto("4_ice_age_onda", p0 + lado * 5.0 - frente * 3.5 + Vector3.UP * 2.2, p0 + frente * 7.0 + Vector3.UP * 1.0, 70.0)
	Engine.time_scale = 1.0
	await quadros(60)
	await foto("4_ice_age_cima", p0 + Vector3.UP * 30.0 + frente * 8.0, p0 + frente * 8.0, 70.0)
	await foto("4_ice_age_perto", p0 - frente * 3.0 + lado * 2.5 + Vector3.UP * 2.0, p0 + frente * 9.0 + Vector3.UP * 1.2, 62.0)
	await foto("4_ice_age_personagem", p0 + frente * 3.2 + lado * 1.2 + Vector3.UP * 1.4, p0 + Vector3.UP * 1.0, 50.0)
	print("captura_hie_nova: fim")
	quit(0)
