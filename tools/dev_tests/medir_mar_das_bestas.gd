extends SceneTree
## No mapa real: cada besta do mar tem um ponto de mar para onde ir? (23/12/2026)
func _init() -> void: rodar.call_deferred()
func rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://medir_mar.json")
	root.get_node("GameFlow").start_story()
	for i in 900:
		await physics_frame
	for b in get_nodes_in_group("bestas_do_mar"):
		print("MAR %s praia=%s mar=%s estado=%s boss=%s" % [b.especie, b.praia.snappedf(0.1), b.mar.snappedf(0.1) if b.mar != Vector3.INF else "NENHUM", b.estado, b.boss()])
	# Segue a primeira pacífica: posição, estado e em quem encosta, a cada 5 s, por 150 s.
	var b: CharacterBody3D
	for x in get_nodes_in_group("bestas_do_mar"):
		if not x.boss():
			b = x
			break
	for i in 30:
		if b == null:
			break
		await create_timer(5.0).timeout
		var toca := []
		for k in b.get_slide_collision_count():
			var col := b.get_slide_collision(k).get_collider()
			toca.append("%s n=%s" % [col.name if col != null else "?", b.get_slide_collision(k).get_normal().snappedf(0.1)])
		print("SEGUE %ds %s pos=%s vel=%s destino=%s nadando=%s rot=%.0f toca=%s" % [(i + 1) * 5, b.estado, b.global_position.snappedf(0.1), b.velocity.snappedf(0.1), b._destino.snappedf(0.1), b.nadando, rad_to_deg(b.rotation.y), toca])
	print("MAR_FIM")
	quit(0)
