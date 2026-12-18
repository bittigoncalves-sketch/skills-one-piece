extends "res://tools/dev_tests/test_golpes_proprios.gd"
## CAMADA DE CINEMA (13/12): o golpe deixa fita, clarão e impacto; respeita o teto de luzes/fitas; e não sobra nada na cena.
##   godot --headless --path . --script tools/dev_tests/test_cinema_dos_golpes.gd

const Cinema = preload("res://src/combat/apresentacao/apresentacao_de_golpe.gd")


func contar() -> Dictionary:
	var r := {"fitas": 0, "luzes": 0, "faiscas": 0, "estrelas": 0}
	for n in current_scene.get_children():
		if n is Node3D and n.get_script() == Cinema:
			r.fitas += 1
		elif n is OmniLight3D and n.shadow_enabled == false and is_equal_approx(n.omni_range, 6.0):
			r.luzes += 1
		elif n is CPUParticles3D and n.one_shot and n.mesh is BoxMesh:
			r.faiscas += 1
		elif n is MeshInstance3D and n.mesh is ArrayMesh and n.material_override != null and n.material_override.blend_mode == BaseMaterial3D.BLEND_MODE_ADD:
			r.estrelas += 1
	return r


func rodar() -> void:
	modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://cinema.json")
	root.get_node("GameFlow").start_story()
	await quadros(200)
	jogador = get_first_node_in_group("player")
	physics_frame.connect(func() -> void:
		if is_instance_valid(jogador):
			jogador.capacidades.can_use_fruit = true)
	jogador.set_meta("damage_immune", true)
	DanoDaHistoria.ligar_para(true)
	await equipar("neko_neko_leopard")
	jogador.global_position = Vector3(0.0, 1.6, -24.0)
	await quadros(90)
	base = jogador.global_position
	solo = c.pe()
	d = s._horizontal()
	lado = Vector3(-d.z, 0.0, d.x)
	await preparar()
	var a := alvo(2.0)
	await quadros(2)
	var maximo := {"fitas": 0, "luzes": 0, "faiscas": 0, "estrelas": 0}
	jogador.energy = 3000.0
	c.usar_tecla("Z", true)
	c.usar_tecla("Z", false)
	for i in 90:
		await physics_frame
		var agora := contar()
		for k in maximo:
			maximo[k] = maxi(maximo[k], agora[k])
	ok(a.hits > 0, "o golpe acertou")
	ok(maximo.fitas >= 2, "fitas nos membros (%d)" % maximo.fitas)
	ok(maximo.estrelas >= 1, "estrela na emissão/no impacto (%d)" % maximo.estrelas)
	ok(maximo.faiscas >= 1, "faíscas no acerto (%d)" % maximo.faiscas)
	ok(maximo.luzes <= Cinema.MAX_LUZES, "no máximo %d luzes (%d)" % [Cinema.MAX_LUZES, maximo.luzes])
	for i in 40:                                           # rajada de impactos e de rastros: o teto segura
		Cinema.acerto(jogador, jogador.global_position + d * 2.0, true)
		Cinema.rastros(jogador, 0.3)
	var pico := contar()
	ok(pico.faiscas <= Cinema.MAX_IMPACTOS + 1 and pico.luzes <= Cinema.MAX_LUZES and pico.fitas <= Cinema.MAX_FITAS, "teto respeitado sob rajada (%s)" % str(pico))
	await esperar(2.5)
	var fim := contar()
	ok(fim.fitas == 0 and fim.luzes == 0 and fim.faiscas == 0 and fim.estrelas == 0, "nada sobra na cena (%s)" % str(fim))
	await equipar("yami_yami")
	await preparar()
	Cinema.rastros(jogador, 0.5)
	Cinema.clarao(jogador, "yami_yami")
	await quadros(2)
	var y := contar()
	ok(y.fitas == 0 and y.estrelas == 0, "a Yami fica de fora (%s)" % str(y))
	print("test_cinema_dos_golpes: %d verificações, %d falhas" % [total, falhas])
	quit(1 if falhas > 0 else 0)
