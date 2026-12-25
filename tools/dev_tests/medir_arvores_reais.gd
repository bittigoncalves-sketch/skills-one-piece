extends SceneTree
## Árvores em blocos no mapa real (16/12/2026): quantos troncos/folhas há ao redor do jogador e quantos modelos antigos foram escondidos.
##   godot --headless --path . --script tools/dev_tests/medir_arvores_reais.gd
func frames(n: int) -> void:
	for i in n:
		await physics_frame
func _init() -> void:
	_rodar.call_deferred()
func _rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://medir_voxel_real.json")
	root.get_node("GameFlow").start_story()
	var espera := 0
	while (get_first_node_in_group("player") == null or current_scene == null or current_scene.find_child("Mapa", true, false) == null) and espera < 3000:
		await physics_frame
		espera += 1
	print('ARVREAL esperou ', espera)
	await frames(60)
	var j := get_first_node_in_group("player") as Node3D
	var raiz: Node = current_scene.find_child("Mapa", true, false) if current_scene != null else null
	print("ARVREAL jogador ", j, " raiz ", raiz)
	if j == null or raiz == null:
		quit(1)
		return
	var grades := raiz.find_children("*", "GradeVoxel", true, false)
	print("ARVREAL grades: ", grades.size())
	await frames(240)
	var ocultos := 0
	for n in raiz.find_children("*", "Node3D", true, false):
		if n.has_meta(&"arvore_em_blocos_oculta"):
			ocultos += 1
	print("ARVREAL modelos de árvore escondidos: ", ocultos)
	var achou := 0
	for n in current_scene.find_children("*", "", true, false):
		if str(n.name).contains("mestre_ferreiro") or str(n.name).contains("vila_npc_armeiro") or str(n.name).contains("vila_npc_vendedor_cartas"):
			achou += 1
			print("ARVREAL npc: ", n.get_path(), " loja=", (n.call("loja").get_script().resource_path if n.has_method("loja") and n.call("loja") != null else "-"))
	print("ARVREAL nós do mestre ferreiro: ", achou)
	var cel := GradeVoxel.celula_em(j.global_position)
	for g: GradeVoxel in grades:
		var gen: GeradorDeRelevo = g.gerador
		if gen == null or gen.arvores.is_empty():
			continue
		var perto := 0
		var melhor = null
		var d_melhor := INF
		for a: ArvoresEmBlocos.Semente in gen.arvores:
			var d := Vector2(a.cx - cel.x, a.cz - cel.z).length()
			if d < 30.0:
				perto += 1
			if d < d_melhor:
				d_melhor = d
				melhor = a
		print("ARVREAL grade com ", gen.arvores.size(), " árvores; a menos de 30 blocos do jogador: ", perto, "; mais próxima a ", snappedf(d_melhor, 0.1), " blocos")
		if melhor != null and d_melhor < 200.0:
			var tr := 0
			var fo := 0
			for y in range(melhor.cy0 - 2, melhor.cy0 + 30):
				var t := TiposDeBloco.tipo_de(g.obter(Vector3i(melhor.cx, y, melhor.cz)))
				if t == TiposDeBloco.TRONCO: tr += 1
				elif t == TiposDeBloco.FOLHAS: fo += 1
			print("ARVREAL  na coluna da mais próxima (", melhor.cx, ",", melhor.cz, ") base y=", melhor.cy0, ": troncos=", tr, " folhas=", fo, " altura=", melhor.altura, " forma=", melhor.forma)
			var chao := TiposDeBloco.tipo_de(g.obter(Vector3i(melhor.cx, melhor.cy0 - 1, melhor.cz)))
			print("ARVREAL  bloco sob a base: tipo ", chao, " | jogador y=", cel.y)
	quit()
