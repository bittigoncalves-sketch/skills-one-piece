extends SceneTree
## Chefe reage à luta (23/12/2026): porradão em quem ataca de longe/do ar e tropa igual à do jogador (`ReacaoDeChefe`).
const MAPA := "user://test_reacao.json"
const SAVE := "user://test_reacao_p.json"
var _ok := 0
var _f := 0
func ok(c: bool, n: String) -> void:
	if c: _ok += 1
	else: _f += 1
	print("  %s %s" % ["✅" if c else "FALHA", n])
func q(n: int) -> void:
	for i in n: await physics_frame
func _init() -> void: rodar.call_deferred()
func _bater(c: Node, j: Node) -> void:
	c.set_meta("autor_do_dano", j.get_instance_id())
	c.call("take_damage", 6.0, j.global_position)
	c.remove_meta("autor_do_dano")
func rodar() -> void:
	await process_frame
	var mapa: Dictionary = MapaArquivo.carregar("res://tools/dev_tests/fixtures/mapa_baseplate.json")["mapa"]
	mapa.pecas[0].tamanho = Vector3(160, 2, 160)
	MapaArquivo.salvar(MAPA, mapa)
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", MAPA)
	modo.set("progresso_forcado", SAVE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	root.get_node("GameFlow").start_story()
	await q(150)
	var prog = current_scene.get("progressao")
	var j: Node3D = get_first_node_in_group("player")
	prog.nivel = 23
	var est = load("res://src/historia/tripulantes/provisoes.gd").estado(prog)
	for id in ["a1", "a2", "a3"]:
		est.membros[id] = {"classe": "guerreiro", "segue": true, "morto": false, "lealdade": 50.0}
	var ficha: Dictionary = DadosEastBlue.ficha("kuro").duplicate(true)
	ficha["chefe"] = true
	var c := PersonagemMinePiece.new()
	c.montar(ficha, str(ficha.get("modelo", "")))
	c.position = j.global_position + Vector3(0, 0.2, -20)
	c.ponto_de_origem = c.position
	current_scene.add_child(c)
	await q(30)
	var r = c.get_node_or_null("ReacaoDeChefe")
	ok(r != null, "o chefe tem a reação")
	c.get_node("GolpesDeChefe").set("_livre_em", 9999.0)          # só a reação
	c.cerebro.set_physics_process(false)
	r.recarga = 0.0
	var vida := float(j.get("health"))
	_bater(c, j)
	await q(40)
	var perto := c.global_position.distance_to(j.global_position)
	ok(r.porradoes == 1 and perto < 8.0, "ferido a 20 m, aparece ao lado e soca (%d, %.1f m)" % [r.porradoes, perto])
	var tirou := vida - float(j.get("health"))
	ok(tirou > 0.0 and tirou <= 10.0, "o dano é baixo (%.1f)" % tirou)
	ok(r.tropa.size() == 3, "três aliados do jogador = três do chefe (%d)" % r.tropa.size())
	await q(150)
	var niveis: Array = r.tropa.map(func(p): return int(p.get("nivel")))
	ok(niveis == [23, 23, 23], "no nível dos aliados do jogador %s" % [niveis])
	ok(r.tropa.all(func(p): return Formacao.participa(p)), "a tropa entra em formação")
	r.recarga = 0.0
	var p0 := c.global_position
	j.global_position = Vector3(p0.x + 4.0, p0.y, p0.z)
	await q(5)
	_bater(c, j)
	await q(30)
	ok(r.porradoes == 1, "de perto e no chão não teletransporta")
	r.recarga = 0.0
	j.global_position = c.global_position + Vector3(1.0, 7.0, 0.0)
	_bater(c, j)
	await q(20)
	ok(r.porradoes == 2, "atacado do ar, sobe e derruba (%d)" % r.porradoes)
	var tropa: Array = r.tropa.duplicate()
	c.health = 1.0
	c.set_meta("damage_immune", false)
	for i in 20: _bater(c, j)
	await q(10)
	ok(not c.vivo() and tropa.all(func(p): return not is_instance_valid(p)), "chefe caiu: a tropa vai embora")
	est.membros.clear()
	r.dispensar(); r.chamar_tropa()
	ok(r.tropa.is_empty(), "sem aliados, o chefe luta sozinho")
	print("REACAO_DE_CHEFE %d ok, %d falhas" % [_ok, _f])
	quit(1 if _f > 0 else 0)
