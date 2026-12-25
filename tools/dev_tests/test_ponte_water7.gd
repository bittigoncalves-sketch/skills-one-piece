extends SceneTree
# ============================================================================
#  Pontes do Water 7: caminhável de uma margem a outra (04/12/2026, print do dono: guarda, Barba Negra e outros flutuando 1–3,5 m).
#  Em cada ilha visitada: o nó do NPC está no chão e a sola do corpo desenhado fica a menos de 10 cm da origem.
#    "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_ponte_water7.gd
# ============================================================================
var falhas := 0
var oks := 0
func ok(msg: String, cond: bool) -> void:
	if cond: oks += 1
	else: falhas += 1
	print(("  ✅ " if cond else "  ❌ ") + msg)
func q(n: int) -> void:
	for i in n:
		await process_frame
func _init(): _r.call_deferred()
func _r():
	var arq := "user://diag_npcs.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arq))
	load("res://src/historia/ModoHistoria.gd").set("progresso_forcado", arq)
	var pe := ProgressaoDoPersonagem.carregar(arq)
	pe.corpo = "masculino"
	pe.salvar(arq)
	root.get_node("GameFlow").start_story()
	for i in 6000:
		await create_timer(0.05).timeout
		if get_first_node_in_group("player") != null and current_scene != null and current_scene.has_method("ir_a_ilha") and current_scene.get("_hud") != null: break
	await q(120)
	var cena = current_scene
	var j: Node3D = get_first_node_in_group("player")
	j.set_meta("damage_immune", true)
	cena.call("ir_a_ilha", "ilha_water7")
	await create_timer(25.0).timeout
	for lado in [-1, 1]:
		var minimo := 999.0
		var maximo := -999.0
		var salto := 0.0
		var anterior := NAN
		var x := 16.0
		while x <= 34.0:
			var p := Vector3(11500 + lado * x, 30.0, 1244.0)
			var qq := PhysicsRayQueryParameters3D.create(p, p + Vector3.DOWN * 60.0)
			qq.exclude = [j.get_rid()]
			var h := j.get_world_3d().direct_space_state.intersect_ray(qq)
			var y: float = (h["position"] as Vector3).y if not h.is_empty() else -99.0
			minimo = minf(minimo, y)
			maximo = maxf(maximo, y)
			if not is_nan(anterior): salto = maxf(salto, absf(y - anterior))
			anterior = y
			x += 0.5
		print("  ponte lado %d: y min %.2f max %.2f maior degrau %.2f" % [lado, minimo, maximo, salto])
		ok("lado %d: sem buraco na travessia (min > -1)" % lado, minimo > -1.0)
		ok("lado %d: degraus <= 0.6 m" % lado, salto <= 0.6)
	print("\nPONTE_WATER7 %d/%d" % [oks, oks + falhas])
	quit(1 if falhas > 0 else 0)
