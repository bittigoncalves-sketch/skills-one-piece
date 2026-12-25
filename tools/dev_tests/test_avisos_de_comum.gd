extends SceneTree
## Aviso vermelho em INIMIGO COMUM (12/12/2026, modo chefe para todos). 23/12/2026: a IA do mod saiu dos inimigos (19/12); mede o cérebro atual pela VIDA do jogador.
## Marinheiro e pirata lutando de verdade. Cada golpe que acerta o jogador deve ter sido
## precedido pela área vermelha, com pelo menos o tempo da tabela (carga × dano) entre o aviso e o 1º dano — inclusive os jabs de 0,05 s (aviso 0,1 s).
##   "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_avisos_de_comum.gd [-- --id=pirate]
var _falhas := 0
var _dbg_sk := -1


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


## O aviso do atirador de mosquete é a mira laser vermelha.
func _laser_aceso(pers: Node) -> bool:
	var atirador := pers.get_node_or_null("AtiradorDeMosquete") as AtiradorDeMosquete
	return atirador != null and is_instance_valid(atirador._laser) and atirador._laser.visible


func _rodar() -> void:
	var ids := ["pirate", "marine"]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--id="):
			ids = [a.trim_prefix("--id=")]
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://test_avisos_de_comum.json")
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
	var ponto := j.global_position
	var casos := []
	for id in ids:                                          # os DOIS jeitos de lutar, sempre (antes o sorteio escolhia um): a semente decide o mosquete
		casos.append([id, 2, "soco"])
		casos.append([id, 0, "mosquete"])
	for caso: Array in casos:
		var id := "%s (%s)" % [caso[0], caso[2]]
		var pers := PersonagemMinePiece.new()
		pers.set_meta("semente_da_variante", caso[1])
		pers.montar(DadosEastBlue.ficha(caso[0]), str(DadosEastBlue.ficha(caso[0]).get("modelo", "")))
		pers.position = ponto + Vector3(0, 0, -3.0)
		pers.ponto_de_origem = pers.position
		current_scene.add_child(pers)
		await q(3)
		pers.cerebro.alvo = j
		var atira := pers.has_node("AtiradorDeMosquete")
		ok("%s: luta do jeito pedido" % id, atira == (caso[2] == "mosquete"))
		var a: Array = []                                  # [segundos de vermelho visível até o golpe; −1 = sem aviso]
		var distancias: Array = []
		var visto_desde := -1
		var visto_ate := -1
		var vida_antes: float = j.health
		var inicio := Engine.get_physics_frames()
		while Engine.get_physics_frames() - inicio < 1800:          # 30 s de jogo
			await physics_frame
			var agora := Engine.get_physics_frames()
			if j.health < vida_antes - 0.01:
				# a bala sai quando o laser apaga e ainda voa até o alvo: esse voo conta como avisado
				var folga := 6 + (ceili(pers.global_position.distance_to(ponto) / AtiradorDeMosquete.VELOCIDADE_DA_BALA * 60.0) if atira else 0)
				if atira:
					distancias.append(snappedf(pers.global_position.distance_to(ponto), 0.1))
				a.append((agora - visto_desde) / 60.0 if visto_desde >= 0 and agora - visto_ate <= folga else -1.0)
			vida_antes = j.health
			if not _avisos().is_empty() or _laser_aceso(pers):
				if visto_desde < 0 or agora - visto_ate > 6:
					visto_desde = agora
				visto_ate = agora
			j.global_position = ponto
			j.velocity = Vector3.ZERO
			if j.health < 5.0e8:
				j.health = j.max_health
				vida_antes = j.health
			if pers.cerebro.alvo == null:
				pers.cerebro.foi_atacado(j)
		var sem := a.filter(func(x: float) -> bool: return x < 0.0)
		var curtos := a.filter(func(x: float) -> bool: return x >= 0.0 and x < AvisosDeTecnica.AVISO_PISO - 0.05)
		print("  %s: %d golpes, vermelho visível antes de cada um (s): %s" % [id, a.size(), a])
		if atira:
			print("  %s: tiros recebidos de (m): %s" % [id, distancias])
		ok("%s lutou (golpes ≥ 1)" % id, a.size() >= 1)
		if atira:
			ok("%s: nenhum golpe acertou sem a área vermelha antes" % id, sem.is_empty())
			ok("%s: nenhum golpe acertou antes do aviso mínimo" % id, curtos.is_empty())
		else:                                      # 23/12/2026, dono: soco e chute rápidos não têm mais aviso
			ok("%s: soco e chute saem sem área vermelha (%d de %d)" % [id, sem.size(), a.size()], sem.size() == a.size())
		if pers.get_node_or_null("AtiradorDeMosquete") == null:
			for i in 120:                                    # some no meio do gesto: o soco não deixa disco nenhum
				await physics_frame
				j.global_position = ponto
			ok("%s: soco sem disco no chão" % id, _avisos().is_empty())
		pers.queue_free()
		await q(60)                                          # o estouro normal leva 0,3 s para apagar
		ok("%s: some no meio do golpe e não deixa vermelho no chão" % id, _avisos().is_empty())
	modo.set("mapa_forcado", "")
	modo.set("progresso_forcado", "")
	print("\nAVISOS_DE_COMUM %s" % ("TUDO OK" if _falhas == 0 else "%d FALHAS" % _falhas))
	quit(0 if _falhas == 0 else 1)
