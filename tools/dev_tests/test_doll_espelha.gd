extends SceneTree
## A Doll usa o combo do estilo que o jogador tem na mão e o dano fica na faixa de mini-chefe (18/12/2026).
const PROGRESSO := "user://test_doll_espelha.json"
var falhas := 0

func _init() -> void:
	_rodar.call_deferred()

func ok(sim: bool, msg: String) -> void:
	print(("OK " if sim else "FALHA ") + msg)
	falhas += 0 if sim else 1

func q(n: int) -> void:
	for i in n:
		await physics_frame

func _rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", PROGRESSO)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PROGRESSO))
	var p = load("res://src/historia/progressao.gd").carregar(PROGRESSO)
	p.corpo = "masculino"
	p.salvar(PROGRESSO)
	root.get_node("GameFlow").start_story()
	await q(120)
	var j: Node3D = get_first_node_in_group("player")
	var E: GDScript = load("res://src/historia/east_blue/combate_espelhado.gd")
	var dados: GDScript = load("res://src/historia/east_blue/dados_east_blue.gd")
	var doll: Node = load("res://src/historia/east_blue/personagem_mine_piece.gd").new()
	var ficha: Dictionary = dados.ficha("doll")
	doll.montar(ficha, str(ficha.get("modelo", "")))
	doll.renasce = false
	for com_espada in [false, true]:
		if com_espada:
			modo.dar_espada_de_teste(current_scene.progressao)
			current_scene.progressao.equipar_espada(true)
			current_scene.progressao.mudou.emit()
			await q(10)
		var tipo: String = E.tipo_do_jogador(j)
		ok(tipo == ("lamina" if com_espada else "punhos"), "estilo do jogador = " + tipo)
		var combo: Array = E.combo(j)
		ok(combo.size() >= 3 and str(combo[0].clipe).begins_with("sword" if com_espada else "punch"), "combo de %d golpes, começa com %s" % [combo.size(), combo[0].clipe])
		if not doll.is_inside_tree():
			doll.position = j.global_position + Vector3(1.4, 0.2, 0)
			doll.ponto_de_origem = doll.position
			current_scene.add_child(doll)
		ok(doll.lutador and doll.ia_do_mod == null, "a Doll luta pelo corpo a corpo (sem a IA do mod)")
		var maior := 0.0
		var golpes := 0
		j.set_meta("damage_immune", false)
		j.health = j.max_health
		var antes: float = j.health
		var lugar := j.global_position
		var t0 := Time.get_ticks_msec()
		while Time.get_ticks_msec() - t0 < 9000:
			await physics_frame
			j.velocity = Vector3.ZERO
			j.global_position = lugar
			if j.health < antes - 0.5:
				maior = maxf(maior, (antes - j.health) / j.max_health)
				golpes += 1
				j.health = j.max_health
			antes = j.health
		print("  golpes=", golpes, " maior=", snappedf(maior * 100.0, 0.1), "% da vida")
		ok(golpes >= 2 and maior >= 0.14 and maior <= 0.26, "%s: acerta e o golpe mais forte fica entre 14 e 26 %% da vida" % tipo)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PROGRESSO))
	print("DOLL_ESPELHA falhas=%d" % falhas)
	quit(1 if falhas else 0)
