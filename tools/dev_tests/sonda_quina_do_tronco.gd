extends SceneTree
## Troncos no mapa REAL (23/12/2026, dono: "o jogador fica paralisado no tronco" e "árvores não encostam no chão").
## Para árvores sorteadas de cada ilha: a folga entre a base do tronco e o chão, e andar contra o tronco de 8 lados, pular e recuar.
##   TRONCOS_POR_ILHA=6 tools/dev_tests/testar.sh medir_troncos_reais
var p: CharacterBody3D
var presos := 0
var tentativas := 0


func quadros(n: int) -> void:
	for i in n:
		await physics_frame


func tecla(k: Key, on: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = on
	Input.parse_input_event(e)


func _init() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://medir_troncos.json")
	root.get_node("GameFlow").start_story()
	var esconde: Node
	for i in 6000:
		await physics_frame
		p = get_first_node_in_group("player") as CharacterBody3D
		esconde = get_first_node_in_group("arvores_distantes")
		if p != null and esconde != null and i > 200:
			break
	if p == null or esconde == null:
		print("TRONCOS sem jogador ou sem árvores")
		quit(1)
		return
	p.set_meta("damage_immune", true)
	var s = null
	for x in esconde.sementes:
		if x.id == OS.get_environment("ARVORE") or (OS.get_environment("ARVORE") == "" and x.id == "pine_trees_63"):
			s = x
	p.global_position = s.posicao + Vector3(3.0, 2.5, 0.0)
	await quadros(240)
	for margem: float in [0.001]:
		var travou := 0
		var quais := []
		for k in 24:
			var ang := (1 + 2 * (k % 4)) * TAU / 8.0 + (k / 4 - 2) * 0.004
			var fora := Vector3.FORWARD.rotated(Vector3.UP, ang)
			p.global_position = s.posicao + fora * 2.6 + Vector3.UP * 1.2
			p.velocity = Vector3.ZERO
			_virar(-fora)
			await quadros(20)
			tecla(KEY_W, true)
			await quadros(90)
			tecla(KEY_W, false)
			await quadros(2)
			var a := p.global_position
			tecla(KEY_S, true)
			await quadros(20)
			tecla(KEY_S, false)
			if ((p.global_position - a) * Vector3(1, 0, 1)).length() < 0.2:
				travou += 1
				quais.append(roundi(rad_to_deg(ang)))
		print("SONDA margem=%.3f travou=%d de 24 em %s" % [margem, travou, quais])
	print("SONDA_FIM")
	quit(0)


func _virar(r: Vector3) -> void:
	var yaw := atan2(-r.x, -r.z)
	if p.get("_cam_pivot") != null:
		p._cam_pivot.rotation.y = yaw
	for n in ["_yaw", "yaw", "_cam_yaw"]:
		if p.get(n) != null:
			p.set(n, yaw)
