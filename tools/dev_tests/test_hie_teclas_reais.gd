extends SceneTree
## Hie nova pelo caminho REAL do jogador (27/11/2026): comer a fruta pela progressão, apertar Z/X/C/V com eventos de teclado de verdade.
##   godot --headless --path . --script tools/dev_tests/test_hie_teclas_reais.gd
var total := 0
var falhas := 0
var j: Node

func _init() -> void:
	rodar.call_deferred()

func ok(v: bool, t: String) -> void:
	total += 1
	if not v:
		falhas += 1
	print(("PASS " if v else "FALHA ") + t)

func quadros(n: int) -> void:
	for i in n:
		await physics_frame
		await process_frame

func tecla(k: Key) -> void:
	for pressionada in [true, false]:
		var e := InputEventKey.new()
		e.keycode = k
		e.physical_keycode = k
		e.pressed = pressionada
		Input.parse_input_event(e)
		await quadros(2)

func contar(nome: String) -> int:
	var n := 0
	for f in current_scene.get_children():
		if f.get_script() != null and f.get_script().get_global_name() == nome:
			n += 1
	return n

func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.mapa_forcado = "res://tools/dev_tests/fixtures/mapa_baseplate.json"
	var save_real := OS.get_cmdline_user_args().has("--save-real")      # cópia do save do dono em user://hie_save_real_copia.json
	modo.progresso_forcado = "user://hie_save_real_copia.json" if save_real else "user://test_hie_teclas_reais.json"
	if not save_real:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(modo.progresso_forcado))
	root.get_node("GameFlow").start_story()
	await quadros(150)
	j = current_scene.jogador_local()
	var prog = current_scene.progressao
	if not save_real:
		prog.comer_fruta("hie_hie")
	await quadros(30)
	j.max_energy = 2000.0
	j.energy = 2000.0
	print("  fruta=%s controlador=%s perfil=%s" % [j.current_fruit_id, j.get_node_or_null("FrutaMinePiece"), j.perfil_de_frutas])
	var c = j.get_node_or_null("FrutaMinePiece")
	ok(c != null and c.get("hie") != null, "o controlador do mod tem o módulo da Hie nova")
	var hud = current_scene.get_node("HistoriaHud")
	await quadros(10)
	ok(hud._tecnicas.visible, "o painel de técnicas está visível")
	print("  linhas do painel: %s" % [hud._tecnicas.slots_na_tela()])
	var e0: float = j.energy
	await tecla(KEY_Z)
	await quadros(3)
	print("  energia gasta: %.1f" % (e0 - j.energy))
	ok(contar("HieTridente") == 5, "Z (tecla de verdade) solta os 5 tridentes (%d)" % contar("HieTridente"))
	await quadros(80)
	j.energy = 2000.0
	await tecla(KEY_X)
	await quadros(3)
	ok(contar("HieAguia") == 1, "X solta a águia")
	await quadros(300)
	await tecla(KEY_C)
	await quadros(3)
	ok(contar("HieBola") == 1, "C cria a Ice Ball")
	await quadros(400)
	await tecla(KEY_V)
	await quadros(3)
	ok(contar("HieEra") == 1, "V cria a Ice Age")
	print("test_hie_teclas_reais: %d verificações, %d falhas" % [total, falhas])
	quit(1 if falhas > 0 else 0)
