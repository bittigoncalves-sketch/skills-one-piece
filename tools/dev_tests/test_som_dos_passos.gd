extends SceneTree
## Verifica passos no Player real: andando, parado, no ar e ao teletransportar.

var falhas := 0

func _init() -> void:
	_rodar.call_deferred()

func ok(condicao: bool, descricao: String) -> void:
	print(("OK: " if condicao else "FALHA: ") + descricao)
	if not condicao:
		falhas += 1

func tecla(codigo: Key, pressionada: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = codigo
	e.keycode = codigo
	e.pressed = pressionada
	Input.parse_input_event(e)

func quadros(n: int) -> void:
	for i in n:
		await physics_frame

func _rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://teste_som_dos_passos.json")
	root.get_node("GameFlow").start_story()
	await quadros(120)
	var j = current_scene.jogador_local()
	if j == null:
		ok(false, "Player carregado")
		quit(1)
		return
	var passos = j._som_dos_passos
	await quadros(45)
	var antes: int = passos._emitidos
	ok(antes == 0, "parado não emite passos")
	tecla(KEY_W, true)
	await quadros(150)
	tecla(KEY_W, false)
	await quadros(30)
	var andou: int = passos._emitidos
	ok(andou > antes, "caminhada real emite passos (%d)" % andou)
	ok(not (AudioFX._cache.get("passo", []) as Array).is_empty(), "som gerado e disponível")
	await quadros(90)
	ok(passos._emitidos == andou, "ficar parado não repete os passos")
	tecla(KEY_SHIFT, true)
	tecla(KEY_W, true)
	await quadros(100)
	tecla(KEY_W, false)
	tecla(KEY_SHIFT, false)
	await quadros(30)
	ok(passos._emitidos > andou, "corrida real emite passos")
	# Controle direto do componente: sem apoio e teleporte não geram passo.
	var teste = load("res://src/player/som_dos_passos.gd").new()
	teste.atualizar(j, false, false, true)
	for i in 30:
		j.global_position += Vector3(0.1, 0, 0)
		teste.atualizar(j, false, false, true)
	ok(teste._emitidos == 0, "deslocamento sem apoio não gera passos")
	j.global_position += Vector3(20, 0, 0)
	teste.atualizar(j, true, false, true)
	ok(teste._emitidos == 0, "teleporte não gera passos")
	for i in 25:
		j.global_position += Vector3(0.1, 0, 0)
		teste.atualizar(j, true, false, false)
	var emissores := current_scene.find_children("*", "AudioStreamPlayer3D", true, false)
	var variantes: Array = AudioFX._cache.get("passo", [])
	ok(teste._emitidos > 0 and emissores.any(func(s: Node) -> bool: return (s as AudioStreamPlayer3D).stream in variantes),
		"cópia remota usa emissor de passo espacial")
	print("SOM_DOS_PASSOS: %d falhas" % falhas)
	quit(1 if falhas else 0)
