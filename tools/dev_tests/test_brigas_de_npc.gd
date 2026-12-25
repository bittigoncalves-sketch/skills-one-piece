extends SceneTree
## Marinha × pirata, chefes de facções diferentes e socorro entre marinheiros (18/12/2026).
const PROGRESSO := "user://test_brigas_de_npc.json"
var falhas := 0
var j: Node3D
var dados: GDScript
var classe: GDScript

func _init() -> void:
	_rodar.call_deferred()

func ok(sim: bool, msg: String) -> void:
	print(("OK " if sim else "FALHA ") + msg)
	falhas += 0 if sim else 1

func q(n: int) -> void:
	for i in n:
		await physics_frame

func novo(id: String, onde: Vector3, extra := {}) -> Node:
	var p: Node = classe.new()
	var ficha: Dictionary = dados.ficha(id).duplicate()
	ficha.merge(extra, true)
	p.montar(ficha, str(ficha.get("modelo", "")))
	p.position = onde
	p.ponto_de_origem = onde
	current_scene.add_child(p)
	return p

func _rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", PROGRESSO)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PROGRESSO))
	var prog = load("res://src/historia/progressao.gd").carregar(PROGRESSO)
	prog.corpo = "masculino"
	prog.salvar(PROGRESSO)
	root.get_node("GameFlow").start_story()
	await q(120)
	j = get_first_node_in_group("player")
	dados = load("res://src/historia/east_blue/dados_east_blue.gd")
	classe = load("res://src/historia/east_blue/personagem_mine_piece.gd")
	var base := j.global_position + Vector3(14, 1, 14)         # acordados, e o outro NPC sempre mais perto que o jogador
	for par in [["marinha x pirata", "marine", "pirate", {}], ["pirata x pirata comum", "pirate", "pirate", {}]]:
		var a := novo(par[1], base)
		var b := novo(par[2], base + Vector3(1.2, 0, 0), par[3])
		await q(10)
		a.max_health = 500.0
		a.health = 500.0
		b.max_health = 500.0
		b.health = 500.0
		await q(420)
		var brigou: bool = a.health < 500.0 or b.health < 500.0
		ok(brigou == (par[0] == "marinha x pirata"), "%s: brigou = %s (%.0f / %.0f)" % [par[0], brigou, a.health, b.health])
		if brigou:
			b.health = 51.0
			b.set_meta("autor_do_dano", a.get_instance_id())
			b.take_damage(400.0, a.global_position)
			ok(b.vivo() and b.health >= 49.9, "a briga não mata (ficou com %.0f de 500)" % b.health)
		a.queue_free()
		b.queue_free()
		await q(5)
	var c: GDScript = load("res://src/historia/east_blue/cerebro_mine_piece.gd")
	ok(c.rivais({"faccao": "pirata:a", "chefe": true}, {"faccao": "pirata:b", "mini_chefe": true}), "chefe x mini-chefe de bandos diferentes são rivais")
	ok(not c.rivais({"faccao": "pirata:a", "chefe": true}, {"faccao": "pirata:a", "chefe": true}), "mesmo bando não briga")
	ok(not c.rivais({"faccao": "aliado", "chefe": true}, {"faccao": "marinha", "chefe": true}), "aliado não entra")
	var ferido := novo("marine", base)
	var colega := novo("marine", base + Vector3(8, 0, 0))
	var distante := novo("marine", base + Vector3(40, 0, 0))
	await q(10)
	ferido.set_meta("autor_do_dano", j.get_instance_id())
	ferido.take_damage(1.0, j.global_position)
	ok(colega.cerebro._revide == j, "marinheiro a 8 m acode contra quem feriu")
	ok(distante.cerebro._revide == null, "marinheiro a 40 m não acode")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PROGRESSO))
	print("BRIGAS falhas=%d" % falhas)
	quit(1 if falhas else 0)
