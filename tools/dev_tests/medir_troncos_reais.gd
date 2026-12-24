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
	var por := int(OS.get_environment("TRONCOS_POR_ILHA")) if OS.has_environment("TRONCOS_POR_ILHA") else 5
	var grupos := {}
	for s in esconde.sementes:
		var ilha := "%d_%d" % [roundi(s.posicao.x / 600.0), roundi(s.posicao.z / 600.0)]
		if not grupos.has(ilha):
			grupos[ilha] = []
		grupos[ilha].append(s)
	print("TRONCOS %d árvores em %d regiões" % [esconde.sementes.size(), grupos.size()])
	var soltas := 0
	var vistas := 0
	for ilha: String in grupos:
		var lista: Array = grupos[ilha]
		for k in mini(por, lista.size()):
			var s = lista[(k * lista.size()) / mini(por, lista.size())]
			p.global_position = s.posicao + Vector3(3.0, 2.5, 0.0)
			p.velocity = Vector3.ZERO
			for i in 240:
				await physics_frame
				if i > 90 and p.is_on_floor():
					break
			var g = null
			for grade in esconde.grades:
				if grade.gerador != null and grade.gerador.arvores.has(s):
					g = grade
			if g == null:
				continue
			vistas += 1
			var base := Vector3i(s.cx, s.cy0, s.cz)
			var tipo: int = TiposDeBloco.tipo_de(g.obter(base))
			var embaixo: int = g.obter(base + Vector3i.DOWN)
			# folga real: raio do lado do tronco? não: do centro da base para baixo, ignorando o próprio tronco (a face de baixo olha para baixo)
			var q := PhysicsRayQueryParameters3D.create(s.posicao + Vector3.UP * 0.02, s.posicao + Vector3.DOWN * 6.0, 1)
			q.hit_back_faces = false
			q.exclude = [p.get_rid()]
			var hit := p.get_world_3d().direct_space_state.intersect_ray(q)
			var folga: float = s.posicao.y - hit.position.y if not hit.is_empty() else 99.0
			if tipo == TiposDeBloco.TRONCO and folga > 0.05:
				soltas += 1
				print("SOLTA %s %s folga=%.2f m embaixo=%d forma=%d em %s" % [ilha, s.id, folga, embaixo, s.forma, s.posicao])
			if k < 2:
				await _andar_contra(s, ilha)
	print("TRONCOS_FIM vistas=%d soltas=%d tentativas=%d presos=%d" % [vistas, soltas, tentativas, presos])
	quit(0)


func _andar_contra(s, ilha: String) -> void:
	for lado in 8:
		for pula: bool in [false, true]:
			var fora := Vector3.FORWARD.rotated(Vector3.UP, lado * TAU / 8.0)
			p._parkour.cancelar()
			p.global_position = s.posicao + fora * 2.6 + Vector3.UP * 1.2
			p.velocity = Vector3.ZERO
			p.rotation.y = 0.0
			_virar(-fora)
			await quadros(25)
			tentativas += 1
			tecla(KEY_W, true)
			await quadros(45)
			if pula:
				tecla(KEY_SPACE, true)
				await quadros(4)
				tecla(KEY_SPACE, false)
			await quadros(45)
			tecla(KEY_W, false)
			var encostou := p.global_position
			var assumiu: bool = p._parkour.assumiu()
			# recuar: 0,75 s de S precisa afastar
			tecla(KEY_S, true)
			await quadros(45)
			tecla(KEY_S, false)
			var recuo := ((p.global_position - encostou) * Vector3(1, 0, 1)).length()
			# de lado: 0,75 s de D
			var antes := p.global_position
			tecla(KEY_D, true)
			await quadros(45)
			tecla(KEY_D, false)
			var de_lado := ((p.global_position - antes) * Vector3(1, 0, 1)).length()
			var dist: float = ((encostou - s.posicao) * Vector3(1, 0, 1)).length()
			if recuo < 0.5 or assumiu:
				presos += 1
				print("PRESO %s %s lado=%d pula=%s dist=%.2f alto=%.2f recuo=%.2f lado=%.2f parkour=%s chao=%s" % [ilha, s.id, lado, pula, dist, encostou.y - s.posicao.y, recuo, de_lado, assumiu, p.is_on_floor()])


func _virar(r: Vector3) -> void:
	var yaw := atan2(-r.x, -r.z)
	if p.get("_cam_pivot") != null:
		p._cam_pivot.rotation.y = yaw
	for n in ["_yaw", "yaw", "_cam_yaw"]:
		if p.get(n) != null:
			p.set(n, yaw)
