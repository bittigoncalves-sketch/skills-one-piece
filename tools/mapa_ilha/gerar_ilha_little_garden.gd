extends "res://tools/mapa_ilha/gerador_de_ilha.gd"
# ============================================================================
#  LITTLE GARDEN — a 12ª parada (11/12/2026, docs/LITTLE_GARDEN_PLANO.md). Mangá cap. 115–129. Idempotente.
#
#    "$(./find_godot.sh)" --headless --path . --script tools/mapa_ilha/gerar_ilha_little_garden.gd
#    depois: decorar_ilhas.gd -- --so=little_garden
#
#  Anexo `mapas/historia/little_garden.json`. Sul = o píer; centro = o acampamento dos gigantes; norte = o vale do duelo;
#  leste = o pântano do Mr. 3; mata densa por toda parte (a decoração é pesada).
# ============================================================================


func _configurar() -> void:
	nome = "LITTLE_GARDEN"
	prefixo = "lgd_"
	base_id = "baseplate_little_garden"
	grupo = "ilha_little_garden"
	anexo = "little_garden.json"
	semente = 1207
	centro = Vector2(7500, 1200)
	meia = 150.0
	recorte = 30.0
	prefixos_chao_externo = ["lgd_"]
	costas_fixas = [[Vector2(0, 144), 50.0]]
	morros = [[Vector2(-70, -100), 60.0, 16.0], [Vector2(70, -100), 50.0, 20.0], [Vector2(0, -125), 45.0, 26.0]]
	morros_de_mata = 0
	hub = "campo"
	zona_do_cais = "cais"
	zonas = {
		"cais": {"centro": Vector2(0, 118), "raio": 14.0, "construcoes": [["storage_house", 9.0, Vector2(-15, -4), 0.0]], "personagens": []},
		"campo": {"centro": Vector2(-10, 20), "raio": 34.0, "solo": SOLO_TERRA, "construcoes": [["lgd_casa", 0.0, Vector2(-12, -8), 0.0],
			["lgd_mesa", 0.0, Vector2(8, 26), 0.0], ["lgd_barril", 0.0, Vector2(-30, 4), 0.0], ["lgd_barril", 0.0, Vector2(18, 8), 0.0]], "personagens": [["npc_vivi", 1]]},
		"vale": {"centro": Vector2(0, -40), "raio": 28.0, "solo": SOLO_TERRA, "construcoes": [], "personagens": []},
		"pantano": {"centro": Vector2(60, -22), "raio": 22.0, "construcoes": [["lgd_ninho", 0.0, Vector2(8, 10), 0.0]], "personagens": []},
	}
	caminhos = [
		[Vector2(0, meia), Vector2(0, 118), Vector2(0, 70), Vector2(-10, 20)],
		[Vector2(-10, 20), Vector2(-4, -10), Vector2(0, -40)],
		[Vector2(-10, 20), Vector2(30, 0), Vector2(60, -22)],
	]
	areas_de_animais = [["gaivota", Vector2(0, 136), Vector2(50, 16), 3]]


func _modelos_proprios() -> Array:
	return ["lgd_vulcao", "lgd_arvore", "lgd_samambaia"]


## Vulcão ao fundo (além da borda norte), árvores colossais nas bordas e samambaias gigantes espalhadas (longe dos pontos do arco).
func _pecas_proprias(bib: BibliotecaDeModelos, _novas: Array[Dictionary]) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	var postos: Array = [["lgd_vulcao", Vector2(20, -meia - 30.0), 0.0], ["lgd_arvore", Vector2(-110, -30), 0.0], ["lgd_arvore", Vector2(112, -60), 90.0],
		["lgd_arvore", Vector2(-105, 60), 180.0], ["lgd_arvore", Vector2(108, 70), 0.0], ["lgd_arvore", Vector2(-40, -105), 90.0]]
	var rng := RandomNumberGenerator.new()
	rng.seed = 1207
	var evitar: Array = [Vector2(-10, 20), Vector2(0, -40), Vector2(60, -22), Vector2(0, 100)]
	while postos.size() < 30:
		var q := Vector2(rng.randf_range(-meia + 25, meia - 25), rng.randf_range(-meia + 30, meia - 45))
		if evitar.all(func(e: Vector2) -> bool: return q.distance_to(e) > 38.0) and absf(q.x) > 6.0:
			postos.append(["lgd_samambaia", q, rng.randf_range(0, 360)])
	for d: Array in postos:
		var m: String = d[0]
		var t := bib.tamanho_padrao(m)
		var fundo := -5.0 if m == "lgd_vulcao" else -1.0
		lista.append({"id": "%s%s_%d" % [prefixo, m.trim_prefix("lgd_"), lista.size()], "tipo": "modelo", "modelo": m, "grupo": prefixo + "construcoes",
			"posicao": Vector3(centro.x + (d[1] as Vector2).x, fundo + t.y * 0.5, centro.y + (d[1] as Vector2).y), "rotacao_graus": Vector3(0, float(d[2]), 0),
			"tamanho": t, "cor": Color.WHITE, "material": "liso", "grade_celula": 4.0, "colisao": m != "lgd_samambaia"})
	return lista
