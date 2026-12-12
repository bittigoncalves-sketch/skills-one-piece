extends SceneTree
## Aviso vermelho em INIMIGO COMUM (12/12/2026, modo chefe para todos): marinheiro e pirata com a IA do mod real. Cada golpe que acerta o jogador deve ter sido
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
	IaDoMod.ligada = true
	var ponto := j.global_position
	for id in ids:
		var pers := PersonagemMinePiece.new()
		pers.montar(DadosEastBlue.ficha(id), str(DadosEastBlue.ficha(id).get("modelo", "")))
		pers.position = ponto + Vector3(0, 0, -3.0)
		pers.ponto_de_origem = pers.position
		current_scene.add_child(pers)
		await q(3)
		pers.cerebro.alvo = j
		AvisosDeTecnica.auditar = true
		AvisosDeTecnica.auditoria.clear()
		var t0 := Time.get_ticks_msec()
		while Time.get_ticks_msec() - t0 < 30000:
			await physics_frame
			j.global_position = ponto
			j.velocity = Vector3.ZERO
			j.health = j.max_health
			if pers.cerebro.alvo == null:
				pers.cerebro.foi_atacado(j)
		var a: Array = AvisosDeTecnica.auditoria
		var sem := a.filter(func(x: Array) -> bool: return float(x[1]) < 0.0)
		var curtos := a.filter(func(x: Array) -> bool: return float(x[1]) >= 0.0 and float(x[1]) < float(x[2]) - 0.05)
		var chaves := {}
		for x in a:
			chaves[x[0]] = true
		print("  %s: %d golpes que acertaram (%s), %d sem aviso, %d com aviso curto" % [id, a.size(), chaves.keys(), sem.size(), curtos.size()])
		for x in sem + curtos:
			print("   %s visível %.2f s, tabela %.2f s" % [x[0], x[1], x[2]])
		ok("%s lutou (golpes ≥ 1)" % id, a.size() >= 1)
		ok("%s: nenhum golpe acertou sem a área vermelha antes" % id, sem.is_empty())
		ok("%s: nenhum golpe acertou antes do tempo da tabela" % id, curtos.is_empty())
		pers.queue_free()
		await q(10)
	AvisosDeTecnica.auditar = false
	modo.set("mapa_forcado", "")
	modo.set("progresso_forcado", "")
	print("\nAVISOS_DE_COMUM %s" % ("TUDO OK" if _falhas == 0 else "%d FALHAS" % _falhas))
	quit(0 if _falhas == 0 else 1)
