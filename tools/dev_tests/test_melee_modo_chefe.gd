extends SceneTree
## Melee vanilla no MODO CHEFE (12/12/2026): inimigo sem IA do mod não acerta na hora — marca o disco vermelho, espera o aviso da tabela e só acerta
## quem ainda está dentro do disco.   "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_melee_modo_chefe.gd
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


func _avisos() -> Array:
	var g := root.get_node_or_null("AvisosDeTecnica")
	return [] if g == null else g.get_children().filter(func(n) -> bool: return n is MeshInstance3D and (n as MeshInstance3D).visible)


func _rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://test_melee_modo_chefe.json")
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
	j.set_meta("damage_immune", false)
	j.max_health = 1.0e9
	j.health = 1.0e9
	IaDoMod.ligada = false                              # sem IA do mod: só o melee vanilla
	var ponto := j.global_position
	for caso in ["dentro", "fugiu"]:
		var pers := PersonagemMinePiece.new()
		pers.montar(DadosEastBlue.ficha("pirate"), str(DadosEastBlue.ficha("pirate").get("modelo", "")))
		pers.position = ponto + Vector3(0, 0, -1.0)
		pers.ponto_de_origem = pers.position
		current_scene.add_child(pers)
		await q(3)
		pers.cerebro.alvo = j
		j.health = j.max_health
		var t_aviso := -1
		var t_dano := -1
		var discos := 0
		var t0 := Time.get_ticks_msec()
		while Time.get_ticks_msec() - t0 < 8000 and t_dano < 0:
			await physics_frame
			j.velocity = Vector3.ZERO
			if t_aviso < 0 and pers.global_position.distance_to(j.global_position) > 1.3:
				pers.global_position = j.global_position + Vector3(0, 0, -1.2)      # o empurrão entre corpos às vezes o para um palmo além do alcance
			if t_aviso < 0 and pers.cerebro.alvo == null:
				pers.cerebro.foi_atacado(j)                 # mantém o alvo (a escolha de alvo do cérebro às vezes o larga no quadro 1)
			if caso == "dentro":
				j.global_position = ponto
			elif t_aviso >= 0:
				j.global_position = ponto + Vector3(0, 0, 40.0)    # saiu do disco durante o aviso
			discos += _avisos().size()
			if t_aviso < 0 and pers.cerebro._melee_acerta_em < INF:          # o preparo do gesto começou
				t_aviso = Time.get_ticks_msec()
			if j.health < j.max_health:
				t_dano = Time.get_ticks_msec()
		if caso == "dentro":
			ok("soco SEM disco vermelho (23/12/2026; vistos %d)" % discos, discos == 0)
			ok("o dano veio %.2f s depois do começo do gesto (preparo %.2f s)" % [(t_dano - t_aviso) / 1000.0, CerebroMinePiece.PREPARO_RAPIDO],
				t_aviso >= 0 and t_dano >= 0 and (t_dano - t_aviso) / 1000.0 >= CerebroMinePiece.PREPARO_RAPIDO - 0.1)
		else:
			ok("quem saiu do alcance durante o gesto NÃO apanhou (gesto %d, dano %d)" % [t_aviso, t_dano], t_aviso >= 0 and t_dano < 0)
		if t_aviso < 0:
			print("  DIAG caso=%s dist=%.2f alvo=%s vivo=%s ia=%s" % [caso, pers.global_position.distance_to(j.global_position), pers.cerebro.alvo, pers.vivo(), IaDoMod.ligada])
		pers.queue_free()
		await q(10)
	IaDoMod.ligada = true
	modo.set("mapa_forcado", "")
	modo.set("progresso_forcado", "")
	print("\nMELEE_MODO_CHEFE %s" % ("TUDO OK" if _falhas == 0 else "%d FALHAS" % _falhas))
	quit(0 if _falhas == 0 else 1)
