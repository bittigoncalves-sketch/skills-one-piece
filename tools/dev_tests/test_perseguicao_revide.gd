extends SceneTree
## B3 (05/12/2026, bug dos jogadores de teste: "jogadores abusando do fato de não serem perseguidos a longas distâncias por inimigos").
## No jogo real (mapa de teste): um pirata comum atingido de 40 m da casa dele VEM atrás (antes a zona era 28 m e ele ficava parado);
## se o agressor foge para além do revide (70 m), ele desiste e volta com a vida CHEIA; sem levar dano, a zona continua a de casa.
##   "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_perseguicao_revide.gd
var _falhas := 0


func ok(rotulo: String, cond: bool) -> void:
	print(("  ok  " if cond else "  FALHA  ") + rotulo)
	if not cond:
		_falhas += 1


func q(n: int) -> void:
	for i in n:
		await physics_frame


func _init() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://test_perseguicao_revide.json")
	root.get_node("GameFlow").start_story()
	var j: CharacterBody3D = null
	var limite := Time.get_ticks_msec() + 180000
	while Time.get_ticks_msec() < limite and j == null:
		await physics_frame
		j = get_first_node_in_group("player")
	if j == null:
		ok("jogo montado", false)
		quit(1)
		return
	await q(60)
	j.set_meta("damage_immune", true)
	IaDoMod.ligada = false                                   # só o cérebro (perseguição); as técnicas não importam aqui
	var casa := Vector3(0, 1.0, -10.0)
	var p := PersonagemMinePiece.new()
	p.montar(DadosEastBlue.ficha("pirate"), str(DadosEastBlue.ficha("pirate").get("modelo", "")))
	p.position = casa
	p.ponto_de_origem = casa
	current_scene.add_child(p)
	await q(5)
	var c = p.cerebro
	ok("sem dano, a zona é a de casa (%.0f m)" % c.zona_de_perseguicao(), is_equal_approx(c.zona_de_perseguicao(), c.ZONA))

	print("-- tiro de 40 m da casa --")
	var longe := casa + Vector3(40.0, 0.0, 0.0)
	j.global_position = longe + Vector3.UP * 0.9
	p.take_damage(p.max_health * 0.5, j.global_position)     # o dano de verdade (acorda e registra o agressor)
	var veio := false
	for i in 240:
		j.global_position = longe + Vector3.UP * 0.9
		j.velocity = Vector3.ZERO
		await physics_frame
		if c.alvo == j and p.global_position.distance_to(casa) > 8.0:
			veio = true
			break
	ok("levou dano a 40 m da casa: persegue o agressor (zona %.0f m; andou %.1f m)" % [c.zona_de_perseguicao(), p.global_position.distance_to(casa)], veio)
	ok("a vida NÃO volta enquanto persegue (%.0f/%.0f)" % [p.health, p.max_health], p.health < p.max_health)

	print("-- o agressor foge para 150 m --")
	var fuga := casa + Vector3(150.0, 0.0, 0.0)
	var curou := false
	for i in 240:
		j.global_position = fuga + Vector3.UP * 0.9
		j.velocity = Vector3.ZERO
		await physics_frame
		if c.curas_ao_desistir > 0:
			curou = true
			break
	ok("o agressor escapou além do revide: o pirata desiste (alvo=%s)" % [c.alvo], curou and c.alvo == null)
	ok("e volta com a vida cheia (%.0f/%.0f)" % [p.health, p.max_health], is_equal_approx(p.health, p.max_health))

	print("-- tiro de 85 m da casa (fora do alcance desde o começo), outro pirata --")
	p.queue_free()
	var casa2 := Vector3(-20, 1.0, 30.0)
	var p2 := PersonagemMinePiece.new()
	p2.montar(DadosEastBlue.ficha("pirate"), str(DadosEastBlue.ficha("pirate").get("modelo", "")))
	p2.position = casa2
	p2.ponto_de_origem = casa2
	current_scene.add_child(p2)
	var tiro := casa2 + Vector3(85.0, 0.0, 0.0)
	for i in 10:
		j.global_position = tiro + Vector3.UP * 0.9
		await physics_frame
	p2.take_damage(p2.max_health * 0.5, j.global_position)
	for i in 90:
		j.global_position = tiro + Vector3.UP * 0.9
		await physics_frame
	print("  [dbg] latente=%s modo=%s curas=%d" % [Povoamento.esta_latente(p2), p2.process_mode, p2.cerebro.curas_ao_desistir])
	p = p2
	ok("atingido de fora do alcance: não fica com o dano (%.0f/%.0f)" % [p.health, p.max_health], is_equal_approx(p.health, p.max_health))

	modo.set("mapa_forcado", "")
	modo.set("progresso_forcado", "")
	print("\nPERSEGUICAO_REVIDE %s" % ("TUDO OK" if _falhas == 0 else "%d FALHAS" % _falhas))
	quit(1 if _falhas > 0 else 0)
