extends SceneTree
## Ilha dos Macacos (05/12/2026, pedido do dono: "na ilha dos macacos só deve spawnar os macacos e os marinheiros e piratas de inimigos").
## No jogo real: força centenas de ciclos do spawn natural do mod em volta de pontos da ilha e confere que só nascem `marine` e `pirate`
## (antes vinham Buggy, Cabaji, Zoro, Arlong… pela regra east_blue); e que os bichos que atacam são só macacos (+ o Gorila-rei, opcional).
## Controle: os mesmos ciclos na Shells Town (sem elenco) fazem nascer outros personagens — prova de que o filtro é o que barra.
##   "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_inimigos_ilha_macacos.gd
const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")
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


## Força `n` ciclos em volta de `centro` (a ilha já povoada é a do jogador) e devolve {id: quantos nasceram}.
func ciclos(sp: SpawnNaturalMinePiece, centro: Vector3, n: int) -> Dictionary:
	var vistos := {}
	var anota := func(pers: PersonagemMinePiece) -> void:
		var id := str(pers.ficha.get("id", "?"))
		vistos[id] = int(vistos.get(id, 0)) + 1
	sp.nasceu.connect(anota)
	for i in n:
		sp.ciclo(centro)
		if i % 10 == 9:
			for p in sp.get("_vivos").duplicate():        # abre vaga sob o teto (8 MONSTER / 4 CREATURE) para seguir sorteando
				if is_instance_valid(p):
					p.queue_free()
			sp.set("_vivos", [] as Array[PersonagemMinePiece])
			await physics_frame
	sp.nasceu.disconnect(anota)
	return vistos


func _rodar() -> void:
	var arquivo := "user://test_inimigos_ilha_macacos.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arquivo))
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", arquivo)
	root.get_node("GameFlow").start_story()
	await q(300)
	var cena := current_scene
	var j: Node3D = get_first_node_in_group("player")
	if cena == null or j == null:
		ok("jogo montado", false)
		quit(1)
		return
	j.set_meta("damage_immune", true)
	cena.call("ir_a_ilha", Ilhas.MACACOS)
	await q(400)
	var sp := get_first_node_in_group("spawn_natural_mine_piece") as SpawnNaturalMinePiece
	ok("o spawn natural existe", sp != null)
	if sp == null:
		quit(1)
		return

	print("-- spawn natural do mod na Ilha dos Macacos --")
	var vistos := {}
	for c in [Vector3(1500, 0, 0), Vector3(1440, 0, -40), Vector3(1560, 0, 50), Vector3(1460, 0, 60)]:
		var v: Dictionary = await ciclos(sp, Vector3(c.x, j.global_position.y, c.z), 120)
		for k in v:
			vistos[k] = int(vistos.get(k, 0)) + int(v[k])
	var total := 0
	var proibidos := []
	for k in vistos:
		total += int(vistos[k])
		if not (k in ["marine", "pirate"]):
			proibidos.append(k)
	print("  nasceram: ", vistos)
	ok("nasceu gente (%d) — o teste exercitou o spawn" % total, total >= 20)
	ok("só marinheiro e pirata comuns nos Macacos (fora da lista: %s)" % [proibidos], proibidos.is_empty())
	ok("os dois aparecem", vistos.has("marine") and vistos.has("pirate"))

	print("-- bichos da ilha --")
	var hostis := {}
	for a in get_nodes_in_group("animais"):
		var an := a as AnimalDaIlha
		if an == null or str(an.get_meta("ilha", "")) != Ilhas.MACACOS:
			continue
		if not (str(an.ficha.get("comportamento", "")) in ["presa", "domestico"]):
			hostis[an.especie] = int(hostis.get(an.especie, 0)) + 1
	print("  bichos que atacam: ", hostis)
	ok("os bichos que atacam são só macacos e o Gorila-rei (%s)" % [hostis.keys()], hostis.keys().all(func(e) -> bool: return e in ["fauna_macaco", "gorila_rei"]) and hostis.has("fauna_macaco"))

	# 24/12/2026: Shells Town virou região só da Marinha, então o controle agora é o próprio sorteio, com e sem o elenco dos Macacos.
	print("-- controle: o sorteio sem elenco --")
	var outros := {}
	for i in 300:
		outros[str(sp._sortear("MONSTER", "").get("id", "?"))] = true
	ok("sem elenco, outros personagens saem no sorteio (%d tipos)" % outros.size(), outros.keys().any(func(k) -> bool: return not (k in ["marine", "pirate"])))

	modo.set("progresso_forcado", "")
	print("\nINIMIGOS_MACACOS %s" % ("TUDO OK" if _falhas == 0 else "%d FALHAS" % _falhas))
	quit(1 if _falhas > 0 else 0)
