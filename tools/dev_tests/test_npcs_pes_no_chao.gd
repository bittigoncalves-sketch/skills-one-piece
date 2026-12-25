extends SceneTree
# ============================================================================
#  NPCs com os PÉS no chão (04/12/2026, print do dono: guarda, Barba Negra e outros flutuando 1–3,5 m).
#  Em cada ilha visitada: o nó do NPC está no chão e a sola do corpo desenhado fica a menos de 10 cm da origem.
#    "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_npcs_pes_no_chao.gd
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
	for ilha in ["ilha_inicial", "ilha_dos_macacos", "ilha_vila_comercio"]:
		cena.call("ir_a_ilha", ilha)
		await create_timer(25.0).timeout
		var n_ok := 0
		for n in get_nodes_in_group("npc"):
			if not (n is NpcDaIlha) or str(cena.call("Ilhas_ilha_em", n.global_position)) != ilha: continue
			var corpo: Node3D = n.get("_corpo")
			var sola := NpcDaIlha.mais_baixo(corpo, n.global_transform.affine_inverse())
			ok("%s/%s: sola do corpo nos pés (%.2f m)" % [ilha, n.tipo, sola], absf(sola) < 0.10)
			var p: Vector3 = n.global_position
			var qq := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.3, p + Vector3.DOWN * 40.0)
			qq.exclude = [n.get_rid(), j.get_rid()]
			var h := j.get_world_3d().direct_space_state.intersect_ray(qq)
			var gap: float = p.y - (h["position"] as Vector3).y if not h.is_empty() else 999.0
			ok("%s/%s: no chão (%.2f m)" % [ilha, n.tipo, gap], absf(gap) <= 0.25)
			n_ok += 1
		ok("%s: há NPCs medidos (%d)" % [ilha, n_ok], n_ok > 0)
		var vistos := 0
		for n in _todos(cena):
			if not (n is Node3D) or str(cena.call("Ilhas_ilha_em", n.global_position)) != ilha: continue
			var nm := str(n.name).to_lower() + " " + str(n.get_meta("modelo", "")).to_lower() + " " + str(n.get_meta("id", "")).to_lower()
			if not (nm.contains("npc") or nm.contains("personagem") or n.is_in_group("moradores")) or n is NpcDaIlha: continue
			var p: Vector3 = n.global_position
			var qq := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.3, p + Vector3.DOWN * 40.0)
			var ex: Array[RID] = [j.get_rid()]
			if n is CollisionObject3D: ex.append(n.get_rid())
			qq.exclude = ex
			var h := j.get_world_3d().direct_space_state.intersect_ray(qq)
			var gap: float = p.y - (h["position"] as Vector3).y if not h.is_empty() else 999.0
			vistos += 1
			ok("%s/%s: morador no chão (%.2f m)" % [ilha, n.name, gap], absf(gap) <= 0.25)
			if false:
				print("OUTRO %s %s cls=%s meta=%s y=%.2f gap=%.2f col=%s pai=%s" % [ilha, n.name, n.get_class(), n.get_meta("modelo", ""), p.y, gap, (h["collider"].name if not h.is_empty() else ""), n.get_parent().name])
		print("OUTROS %s vistos=%d" % [ilha, vistos])
	print("\nNPCS_PES_NO_CHAO %d/%d" % [oks, oks + falhas])
	quit(1 if falhas > 0 else 0)

func _todos(n: Node) -> Array:
	var out := []
	for c in n.get_children():
		out.append(c)
		if c.get_child_count() > 0 and c.get_child_count() < 4000 and not (c is NpcDaIlha):
			out.append_array(_todos(c))
	return out

func _baixos(r: Node, inv: Transform3D, tipo: String) -> void:
	if r is MeshInstance3D and r.is_visible_in_tree() and r.mesh != null:
		var y: float = (inv * r.global_transform * r.get_aabb()).position.y
		if y < -0.3:
			print("  BAIXO %s %s y=%.2f aabb=%s skin=%s pai=%s" % [tipo, r.get_path(), y, r.get_aabb(), r.skin != null, r.get_parent().name])
	for c in r.get_children():
		_baixos(c, inv, tipo)
