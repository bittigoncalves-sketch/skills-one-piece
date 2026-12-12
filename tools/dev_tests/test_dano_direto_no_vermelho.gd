extends SceneTree
## Rede de segurança do dano (12/12/2026): `hurt` de inimigo que NÃO veio de um RangeAttack (raio, flecha, explosão, procedures com hurt direto) só acontece sobre uma área vermelha já mostrada.
##   "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_dano_direto_no_vermelho.gd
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


func _registro(centro: Vector3, raio: float) -> Dictionary:
	return {"skill": "100", "chave": "pirate:100", "t0": Time.get_ticks_msec(), "tc0": 0, "origem": centro, "frente": Vector3.FORWARD, "partida": centro,
		"travado": true, "aviso": null, "golpeou": true, "area": {"forma": 0, "a": centro, "b": centro, "m": raio}}


func _rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://test_dano_direto.json")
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
	IaDoMod.ligada = false
	var pers := PersonagemMinePiece.new()
	pers.montar(DadosEastBlue.ficha("pirate"), str(DadosEastBlue.ficha("pirate").get("modelo", "")))
	pers.position = j.global_position + Vector3(0, 0, -30.0)
	pers.ponto_de_origem = pers.position
	current_scene.add_child(pers)
	await q(3)
	var eu := McEntidade.de(pers)
	var alvo := McEntidade.de(j)
	var fonte := McFonteDeDano.de(&"minecraft:mob_attack", eu)
	var esperado := AvisosDeTecnica.segundos_de_aviso(0.05, 9.0)

	print("-- atacante sem registro de golpe: passa direto --")
	j.health = j.max_health
	alvo.hurt(fonte, 7.0)
	ok("dano sem registro de técnica é imediato", j.health < j.max_health)

	await q(90)                                              # passa a invulnerabilidade pós-dano do jogador
	print("-- área da técnica longe do jogador: o dano ESPERA com um disco --")
	pers.set_meta(AvisosDeTecnica.META, _registro(j.global_position + Vector3(40, 0, 0), 3.0))
	j.health = j.max_health
	var t0 := Time.get_ticks_msec()
	alvo.hurt(fonte, 7.0)
	ok("o dano NÃO foi imediato (fora da área)", j.health >= j.max_health)
	var g := root.get_node_or_null("AvisosDeTecnica")
	var disco_visto := g != null and g.get_children().any(func(n) -> bool: return n is MeshInstance3D and (n as MeshInstance3D).visible)
	ok("apareceu um disco vermelho sobre o jogador", disco_visto)
	var t_dano := -1
	while Time.get_ticks_msec() - t0 < 3000 and t_dano < 0:
		await physics_frame
		if j.health < j.max_health:
			t_dano = Time.get_ticks_msec()
	var espera := (t_dano - t0) / 1000.0 if t_dano >= 0 else -1.0
	ok("o dano veio %.2f s depois (tabela %.2f s)" % [espera, esperado], t_dano >= 0 and espera >= esperado - 0.05)

	print("-- jogador DENTRO da área da técnica: imediato --")
	await q(90)
	pers.set_meta(AvisosDeTecnica.META, _registro(j.global_position, 4.0))
	j.health = j.max_health
	alvo.hurt(fonte, 7.0)
	ok("dentro da área já mostrada o dano é imediato", j.health < j.max_health)
	IaDoMod.ligada = true
	modo.set("mapa_forcado", "")
	modo.set("progresso_forcado", "")
	print("\nDANO_DIRETO_NO_VERMELHO %s" % ("TUDO OK" if _falhas == 0 else "%d FALHAS" % _falhas))
	quit(0 if _falhas == 0 else 1)
