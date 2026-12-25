extends SceneTree
## Espada/katana corta a ação do inimigo comum; chefe e mini-chefe seguem (18/12/2026).
const PROGRESSO := "user://test_lamina_interrompe.json"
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
	var classe = load("res://src/historia/east_blue/personagem_mine_piece.gd")
	var dados = load("res://src/historia/east_blue/dados_east_blue.gd")
	for caso in [["comum", {}, true], ["chefe", {"chefe": true}, false], ["mini-chefe", {"mini_chefe": true}, false]]:
		var alvo: Node = classe.new()
		var ficha: Dictionary = dados.ficha("pirate")
		alvo.montar(ficha, str(ficha.get("modelo", "")))
		alvo.position = j.global_position + Vector3(30, 1, 30)
		alvo.ponto_de_origem = alvo.position
		current_scene.add_child(alvo)
		await q(20)
		alvo.ficha = alvo.ficha.duplicate()
		alvo.ficha.merge(caso[1], true)
		alvo.health = 100000.0
		alvo.max_health = 100000.0
		var arma: Node = j.get_node("EspadaDaHistoria")
		# sem lâmina: nada é cortado
		arma.set_physics_process(false)
		arma.set_process(false)
		arma.set("ativa", false)
		alvo.set_meta("autor_do_dano", j.get_instance_id())
		alvo.take_damage(5.0, j.global_position)
		ok(not alvo.interrompido(), "%s: soco não interrompe" % caso[0])
		arma.set("ativa", true)
		alvo.cerebro._melee_acerta_em = alvo.cerebro._tempo + 5.0
		alvo.take_damage(5.0, j.global_position)
		ok(alvo.interrompido() == caso[2], "%s: lâmina interrompe = %s" % [caso[0], caso[2]])
		if caso[2]:
			ok(alvo.cerebro._melee_acerta_em == INF, "%s: o golpe preparado se perdeu" % caso[0])
			ok(alvo.ia_do_mod == null or alvo.ia_do_mod.process_mode == Node.PROCESS_MODE_DISABLED, "%s: técnica parada" % caso[0])
			await create_timer(1.0).timeout
			await q(3)
			ok(not alvo.interrompido() and (alvo.ia_do_mod == null or alvo.ia_do_mod.process_mode == Node.PROCESS_MODE_INHERIT), "%s: volta a agir" % caso[0])
		alvo.queue_free()
		await q(3)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PROGRESSO))
	print("LAMINA_INTERROMPE falhas=%d" % falhas)
	quit(1 if falhas else 0)
