extends SceneTree
## Números de dano (17/12/2026): um por golpe em inimigo (inclusive o golpe final), nenhum no jogador nem em aliado.
var falhas := 0

func ok(c: bool, m: String) -> void:
	print(("  ✅ " if c else "  ❌ ") + m)
	if not c: falhas += 1

func _init() -> void:
	rodar.call_deferred()

func quadros(n: int) -> void:
	for i in n: await physics_frame

func numeros() -> Array:
	return get_nodes_in_group(DanoFlutuante.GRUPO).map(func(l): return l.text)

func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://test_dano.json")
	root.get_node("GameFlow").start_story()
	await quadros(150)
	var j: Node3D = get_first_node_in_group("player")
	j.set_meta("damage_immune", true)
	ok(current_scene.find_children("*", "DanoFlutuante", true, false).size() == 1, "o modo história liga os números")
	var p := PersonagemMinePiece.new()
	p.montar(DadosEastBlue.ficha("pirate"), "mp_pirate")
	p.renasce = false
	current_scene.add_child(p)
	p.global_position = j.global_position + Vector3(6, 0, 0)
	p.process_mode = Node.PROCESS_MODE_DISABLED
	await quadros(5)
	var antes := p.health
	p.health -= 7.0
	await quadros(2)
	ok(numeros() == ["7"], "um número por dano: %s" % str(numeros()))
	p.health += 3.0
	await quadros(2)
	ok(numeros() == ["7"], "cura não gera número")
	p.health = 0.0
	p.queue_free()
	await quadros(2)
	ok(numeros().size() == 2, "golpe final aparece mesmo com o corpo sumindo: %s (vida era %.0f)" % [str(numeros()), antes])
	j.set("health", float(j.get("health")) - 3.0)
	await quadros(2)
	ok(numeros().size() == 2, "dano no jogador não gera número")
	await quadros(90)
	ok(numeros().is_empty(), "o número some sozinho")
	print("RESULTADO: %d falha(s)" % falhas)
	quit(1 if falhas > 0 else 0)
