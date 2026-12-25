extends SceneTree
## Faixa de dano do golpe básico contra o jogador (aprovada em 18/12/2026): comum 9–12, capitão 18–22, chefe 30–35 dos 100 de vida.
## Todas as fichas, nos três postos, pelo golpe de verdade (`_melee_vanilla`); e o soco do Arlong medido na vida do jogador.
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
	modo.set("progresso_forcado", "user://test_faixa_de_dano.json")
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
	IaDoMod.ligada = false
	var pers := _nascer("arlong", j)
	await q(3)
	pers.cerebro.set_physics_process(false)
	pers.cerebro.alvo = j
	var fora: Array[String] = []
	var testadas := 0
	for id: String in DadosEastBlue.ids():
		for posto: Array in [["comum", 9.0, 12.0], ["mini_chefe", 18.0, 22.0], ["chefe", 30.0, 35.0]]:
			var f: Dictionary = DadosEastBlue.ficha(id).duplicate()
			f.chefe = posto[0] == "chefe"
			f.mini_chefe = posto[0] == "mini_chefe"
			pers.ficha = f
			pers.lutador = false
			pers.global_position = j.global_position + Vector3(0, 0, -0.5)
			var c: CerebroMinePiece = pers.cerebro
			c.cancelar()
			c._melee_acerta_em = INF
			c._melee_espera = -INF
			c._melee_vanilla()
			var tira := c._melee_dano * StatusDoJogador.ESCALA_DA_VIDA
			testadas += 1
			if c._melee_acerta_em == INF or tira < float(posto[1]) - 0.01 or tira > float(posto[2]) + 0.01:
				fora.append("%s/%s %.0f" % [id, posto[0], tira])
	ok("%d combinações de ficha e posto na faixa; fora: %s" % [testadas, fora], testadas >= 300 and fora.is_empty())
	pers.queue_free()
	await q(3)
	# Na vida: o Arlong como chefe, descontado o aumento por nível (ele nasce por volta do 43).
	var a := _nascer("arlong", j)
	await q(3)
	a.cerebro.alvo = j
	j.max_health = 1000.0
	j.health = 1000.0
	var tirados: Array[float] = []
	var antes: float = j.health
	var fim := Time.get_ticks_msec() + 20000
	while Time.get_ticks_msec() < fim and tirados.size() < 4:
		j.global_position = a.global_position + Vector3(0, 0, 0.9)
		await physics_frame
		if j.health < antes - 0.5:
			tirados.append(antes - j.health)
		antes = j.health
	var fator := float(a.get_meta("fator_dano_nivel", 1.0))
	print("  golpes do Arlong na vida do jogador: %s (fator de nível %.3f)" % [tirados, fator])
	ok("Arlong acerta e nenhum golpe passa de 35 antes do nível (maior: %.1f)" % (float(tirados.max()) / fator if not tirados.is_empty() else -1.0),
		tirados.size() >= 2 and float(tirados.max()) / fator <= 35.5)
	print("RESULTADO falhas=%d" % _falhas)
	quit(1 if _falhas > 0 else 0)


func _nascer(id: String, j: Node3D) -> PersonagemMinePiece:
	var p := PersonagemMinePiece.new()
	var f: Dictionary = DadosEastBlue.ficha(id).duplicate()
	f.chefe = true
	p.montar(f, str(f.get("modelo", "")))
	p.position = j.global_position + Vector3(0, 0, -0.9)
	p.ponto_de_origem = p.position
	current_scene.add_child(p)
	return p
