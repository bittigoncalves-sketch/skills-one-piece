extends SceneTree
# Mede o tempo de ABRIR o Modo História (04/12/2026): do início até o jogador existir, e as etapas do `MonitorDeCarga`.
# Critério do `MapaMontador` (gatilho): abrir o Modo História não pode passar de 3 s.
#   "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/medir_entrada_historia.gd [-- --mapa=res://outro.json]
func _init() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	var arq := "user://medir_entrada.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arq))
	var mh: GDScript = load("res://src/historia/ModoHistoria.gd")
	mh.set("progresso_forcado", arq)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--mapa="):
			mh.set("mapa_forcado", a.trim_prefix("--mapa="))
	var t0 := Time.get_ticks_msec()
	root.get_node("GameFlow").start_story()
	for i in 6000:
		await process_frame
		if get_first_node_in_group("player") != null and current_scene != null and current_scene.get("_hud") != null:
			break
	var total := Time.get_ticks_msec() - t0
	await create_timer(0.5).timeout
	var soma := {}
	for e in MonitorDeCarga.etapas:
		var n := str(e["nome"])
		if n.begins_with("Relevo") or n.begins_with("Fundo do mar") or n.begins_with("Montando") or n.begins_with("Lendo o arquivo"):
			soma[n] = int(soma.get(n, 0)) + int(e.get("ms", 0))
	for n in soma:
		if int(soma[n]) >= 20:
			print("  %5d ms  %s" % [int(soma[n]), n])
	print("ENTRADA_HISTORIA %d ms (até o jogador e o HUD)" % total)
	quit(0)
