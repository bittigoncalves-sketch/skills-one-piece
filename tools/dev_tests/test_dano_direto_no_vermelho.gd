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


func _registro(centro: Vector3, raio: float, idade_ms: int = 0) -> Dictionary:
	return {"skill": "100", "chave": "pirate:100", "t0": Time.get_ticks_msec() - idade_ms, "tc0": 0, "origem": centro, "frente": Vector3.FORWARD, "partida": centro,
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

	print("-- jogador DENTRO da área da técnica, aviso já completo: imediato --")
	await q(90)
	pers.set_meta(AvisosDeTecnica.META, _registro(j.global_position, 4.0, 200))
	j.health = j.max_health
	alvo.hurt(fonte, 7.0)
	ok("dentro da área já mostrada e completa o dano é imediato", j.health < j.max_health)

	print("-- jogador dentro da área mas o aviso ainda ENCHENDO: espera completar --")
	await q(90)
	pers.set_meta(AvisosDeTecnica.META, _registro(j.global_position, 4.0, 0))
	AvisosDeTecnica.tabela()["pirate:100"] = {"primeiro": 0.6, "dano": 9.0, "forma": "disco", "raio": 3.0}
	j.health = j.max_health
	var t1 := Time.get_ticks_msec()
	alvo.hurt(fonte, 7.0)
	ok("o dano NÃO foi imediato (aviso incompleto)", j.health >= j.max_health)
	var t_cheio := -1
	while Time.get_ticks_msec() - t1 < 2500 and t_cheio < 0:
		await physics_frame
		if j.health < j.max_health:
			t_cheio = Time.get_ticks_msec()
	ok("o dano veio só depois da carga (%.2f s, carga 0,6 s)" % ((t_cheio - t1) / 1000.0), t_cheio >= 0 and (t_cheio - t1) >= 550)

	print("-- ESQUIVA: jogador sai do disco durante o aviso e NÃO leva o dano --")
	await q(90)
	pers.set_meta(AvisosDeTecnica.META, _registro(j.global_position + Vector3(40, 0, 0), 3.0))
	j.health = j.max_health
	var onde := j.global_position
	alvo.hurt(fonte, 7.0)
	alvo.hurt(fonte, 5.0)                                    # 2º dano do mesmo inimigo no mesmo disco: também revalida no impacto
	j.global_position = onde + Vector3(12, 0, 0)             # saiu do disco de 1,5 m antes do estouro
	await q(120)
	ok("quem saiu do disco não levou NENHUM dos dois danos", j.health >= j.max_health)
	j.global_position = onde
	print("-- aviso -> morte -> renascimento antes da soltura: o dano da vida anterior NÃO sai --")
	await q(90)
	pers.set_meta(AvisosDeTecnica.META, _registro(j.global_position + Vector3(40, 0, 0), 3.0))
	j.health = j.max_health
	alvo.hurt(fonte, 7.0)
	await q(3)
	j.set_meta("morreu_em", Time.get_ticks_msec())          # o que Player.die_and_respawn grava; o corpo é reutilizado e a vida volta cheia
	await q(120)
	ok("renasceu antes da soltura: sem dano", j.health >= j.max_health)
	j.remove_meta("morreu_em")
	print("-- fogo/efeito contínuo dentro de um golpe só pega sobre o vermelho --")
	var ag2 := Time.get_ticks_msec() - 1000
	AvisosDeTecnica._em_range = 1
	AvisosDeTecnica._ctx_cubo = {"area": {"forma": 0, "a": j.global_position + Vector3(40, 0, 0), "b": j.global_position, "m": 3.0}, "chave": "pirate:100", "nasc": ag2, "area_pronto": ag2, "area_ate": ag2 + 5000, "disco": null}
	alvo.clearFire()
	alvo.setSecondsOnFire(2)
	ok("fora do vermelho: não incendeia", not alvo.isOnFire())
	AvisosDeTecnica._ctx_cubo = {"area": {"forma": 0, "a": j.global_position, "b": j.global_position, "m": 3.0}, "chave": "pirate:100", "nasc": ag2, "area_pronto": ag2, "area_ate": ag2 + 5000, "disco": null}
	alvo.setSecondsOnFire(2)
	ok("dentro do vermelho: incendeia", alvo.isOnFire())
	alvo.clearFire()
	AvisosDeTecnica._em_range = 0
	AvisosDeTecnica._ctx_cubo = null
	alvo.setSecondsOnFire(2)
	ok("fora de golpe de inimigo (ambiente): incendeia normal", alvo.isOnFire())
	alvo.clearFire()
	print("-- o atacante some/morre durante a espera: o dano NÃO sai --")
	await q(90)
	var pers2 := PersonagemMinePiece.new()
	pers2.montar(DadosEastBlue.ficha("pirate"), str(DadosEastBlue.ficha("pirate").get("modelo", "")))
	pers2.position = j.global_position + Vector3(0, 0, -30.0)
	current_scene.add_child(pers2)
	await q(3)
	pers2.set_meta(AvisosDeTecnica.META, _registro(j.global_position + Vector3(40, 0, 0), 3.0))
	var fonte2 := McFonteDeDano.de(&"minecraft:mob_attack", McEntidade.de(pers2))
	j.health = j.max_health
	alvo.hurt(fonte2, 7.0)
	pers2.queue_free()                                       # despawn durante o aviso
	await q(120)
	ok("despawn do atacante durante a espera: sem dano", j.health >= j.max_health)
	print("-- janelas do descritor: antes do prazo, dentro, depois que o aviso some (skill mantida) --")
	var ag := Time.get_ticks_msec()
	var area := {"forma": 0, "a": j.global_position, "b": j.global_position, "m": 4.0}
	var desc := {"area": area, "chave": "pirate:100", "area_pronto": ag + 200, "area_ate": ag + 600, "disco": null}
	AvisosDeTecnica._ctx_cubo = desc
	ok("antes do prazo (aviso incompleto): fora do vermelho", not AvisosDeTecnica.vitima_no_vermelho(alvo))
	await create_timer(0.25).timeout
	ok("depois do prazo, dentro da janela: no vermelho", AvisosDeTecnica.vitima_no_vermelho(alvo))
	await create_timer(0.5).timeout
	ok("aviso sumiu (janela vencida, skill mantida): fora do vermelho", not AvisosDeTecnica.vitima_no_vermelho(alvo))
	AvisosDeTecnica._ctx_cubo = null
	IaDoMod.ligada = true
	modo.set("mapa_forcado", "")
	modo.set("progresso_forcado", "")
	print("\nDANO_DIRETO_NO_VERMELHO %s" % ("TUDO OK" if _falhas == 0 else "%d FALHAS" % _falhas))
	quit(0 if _falhas == 0 else 1)
