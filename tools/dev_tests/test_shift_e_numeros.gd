extends SceneTree
## 23/12/2026 (dono: "correndo com o shift ele não consegue clicar no número 1; se clicar, o efeito visual do shift desaparece").
##   tools/dev_tests/testar.sh test_shift_e_numeros
var falhas := 0
var prog
var j


func _init() -> void:
	_rodar.call_deferred()


func ok(msg: String, c: bool) -> void:
	falhas += int(not c)
	print(("  ok    " if c else "  FALHA ") + msg)


func _tecla(k: Key, solta := false) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = not solta
	e.shift_pressed = Input.is_key_pressed(KEY_SHIFT)
	Input.parse_input_event(e)


func _estado() -> Dictionary:
	var ap: AnimationPlayer = null
	for a: AnimationPlayer in j.find_children("*", "AnimationPlayer", true, false):
		if a.is_playing():
			ap = a
	return {"ativo": prog.item_em_uso(), "slot": prog.inventario.selecionado, "correndo": j.esta_correndo(), "vel": snappedf(Vector2(j.velocity.x, j.velocity.z).length(), 0.1),
		"combate": snappedf(j.get("_combate_t"), 0.01), "loco": j.get("_loco_chao").estado, "fov": snappedf(j.get("_cam").fov, 0.1) if j.get("_cam") else 0.0,
		"clipe": ap.current_animation if ap else "", "vel_clipe": snappedf(ap.speed_scale, 0.01) if ap else 0.0, "modo": j.get("combat_mode")}


func _rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	var arq := "user://test_shift_e_numeros.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arq))
	modo.set("progresso_forcado", arq)
	var pe := ProgressaoDoPersonagem.carregar(arq)
	pe.corpo = "masculino"
	pe.salvar(arq)
	root.get_node("GameFlow").start_story()
	for i in 600:
		await create_timer(0.05).timeout
		if get_first_node_in_group("player") != null and current_scene.get("progressao") != null and current_scene.get("_hud") != null:
			break
	await create_timer(2.0).timeout
	j = get_first_node_in_group("player")
	prog = current_scene.get("progressao")
	var inv: InventarioMinecraft = prog.inventario
	for s in 9:
		print("  slot ", s + 1, ": ", InventarioMinecraft.id_de(inv.pilha(InventarioMinecraft.HOTBAR_INI + s)))
	for giro in 2:                    # ida e volta: a corrida não bate na borda
		j.global_position = Vector3(0, 1.2, 0)
		_tecla(KEY_SHIFT)
		_tecla(KEY_W)
		await create_timer(1.0).timeout
		print("  antes   ", _estado())
		for n: Key in [KEY_6, KEY_1, KEY_8, KEY_1, KEY_2, KEY_1]:
			var tinha: bool = not inv.pilha(InventarioMinecraft.HOTBAR_INI + (n - KEY_1)).isEmpty()
			_tecla(n)
			await create_timer(0.3).timeout
			_tecla(n, true)
			await create_timer(0.2).timeout
			var e := _estado()
			print("  shift+", n - KEY_0, " ", e)
			ok("Shift+%d mantém a corrida" % (n - KEY_0), e["correndo"] and e["vel"] > 4.0)
			ok("Shift+%d escolhe o slot" % (n - KEY_0), not tinha or e["slot"] == n - KEY_1)
		_tecla(KEY_W, true)
		_tecla(KEY_SHIFT, true)
		await create_timer(0.5).timeout
	print("SHIFT_E_NUMEROS falhas ", falhas)
	quit(falhas)
