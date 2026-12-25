extends SceneTree
## Toda árvore em blocos do mapa real tem o tronco apoiado em bloco cheio (23/12/2026, dono: "árvores não estão encostando no chão").
func _init() -> void: rodar.call_deferred()
func rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://test_arvores_no_chao.json")
	root.get_node("GameFlow").start_story()
	var esconde: Node
	for i in 6000:
		await physics_frame
		esconde = get_first_node_in_group("arvores_distantes")
		if esconde != null and i > 200:
			break
	var vistas := 0
	var soltas := 0
	for grade in esconde.grades:
		if grade.gerador == null:
			continue
		for s in grade.gerador.arvores:
			vistas += 1
			var base: int = TiposDeBloco.tipo_de(grade.gerador.valor_em(Vector3i(s.cx, s.cy0, s.cz)))
			var embaixo: int = grade.gerador.valor_em(Vector3i(s.cx, s.cy0 - 1, s.cz))
			if base != TiposDeBloco.TRONCO or embaixo == TiposDeBloco.AR or embaixo >= 64:      # >= 64: bloco com pedaço faltando (laje, escada)
				soltas += 1
				if soltas <= 12:
					print("  FALHA %s base=%d embaixo=%d em %s" % [s.id, base, embaixo, s.posicao])
	print("ARVORES_NO_CHAO vistas=%d soltas=%d falhas=%d" % [vistas, soltas, soltas])
	quit(0 if soltas == 0 and vistas > 1000 else 1)
