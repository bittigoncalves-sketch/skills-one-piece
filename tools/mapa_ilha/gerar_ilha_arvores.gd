extends "res://tools/mapa_ilha/gerador_de_ilha.gd"
# ============================================================================
#  ILHA DAS ÁRVORES GIGANTES (24/12/2026, docs/PLANO_ILHAS_DE_ANIMAIS_GIGANTES.md §3, lote 6). Árvores de 26 m com colisão no tronco, um tronco oco que se
#  atravessa por dentro e a clareira do louva-a-deus. ADAPTAÇÃO nossa: na obra ele é da selva de Jaya (Grand Line). Secundária: fora da JORNADA. Idempotente.
#
#    tools/dev_tests/godot_seguro.sh -s res://tools/mapa_ilha/gerar_ilha_arvores.gd
#    depois: tools/dev_tests/godot_seguro.sh -s res://tools/mapa_ilha/decorar_ilhas.gd -- --so=arvores
# ============================================================================
const COVIL := Vector2(-10, -46)


func _configurar() -> void:
	nome = "ARVORES"
	prefixo = "arv_"
	base_id = "baseplate_arvores"
	grupo = "ilha_arvores"
	anexo = "ilhas_de_animais.json"
	semente = 1300
	centro = Vector2(1300, 1000)
	meia = 192.0
	recorte = 30.0
	costas_fixas = [[Vector2(0, 184), 50.0], [Vector2(-186, 0), 42.0]]
	morros = [[Vector2(-104, -100), 48.0, 9.0], [Vector2(112, -96), 44.0, 12.0], [Vector2(110, 62), 40.0, 7.0], [Vector2(-104, 70), 40.0, 6.0]]
	hub = "covil"
	zona_do_cais = "cais"
	zonas = {
		"cais": {"centro": Vector2(0, 156), "raio": 13.0, "solo": SOLO_CALCADA, "construcoes": [["vila_placa", 0.0, Vector2(8, 4), 180.0]], "personagens": []},
		"covil": {"centro": COVIL, "raio": 27.0, "solo": SOLO_ESTRADA, "construcoes": [], "personagens": []},
		"tronco": {"centro": Vector2(6, 46), "raio": 9.0, "solo": SOLO_ESTRADA, "construcoes": [["tronco_oco", 16.0, Vector2(0, 0), 90.0]], "personagens": []},
	}
	# Quatro árvores fecham a clareira; as outras são da decoração.
	for k in 4:
		var v := COVIL + Vector2.from_angle(PI * 0.25 + k * PI * 0.5) * 42.0
		zonas["raiz_%d" % k] = {"centro": v, "raio": 8.0, "solo": SOLO_MATA, "construcoes": [["arvore_colossal", 14.0 + 1.5 * k, Vector2.ZERO, 70.0 * k]], "personagens": []}
	caminhos = [[Vector2(0, meia), Vector2(0, 156), Vector2(22, 100), Vector2(6, 62), Vector2(6, 30), Vector2(-8, -20)]]
	areas_de_animais = [["gaivota", Vector2(0, 170), Vector2(80, 16), 3]]


func _pecas_proprias(_bib: BibliotecaDeModelos, _novas: Array[Dictionary]) -> Array[Dictionary]:
	return [{"id": prefixo + "chefe_louva_a_deus", "tipo": "area_animais", "grupo": prefixo + "animais", "especie": "fera_louva_a_deus", "quantidade": 1,
		"posicao": Vector3(centro.x + COVIL.x, _chao(COVIL) + 3.0, centro.y + COVIL.y), "rotacao_graus": Vector3.ZERO,
		"tamanho": Vector3(46, 6.8, 46), "cor": Color("#f04040"), "material": "liso", "colisao": false}]


func _modelos_proprios() -> Array:
	return ["fera_louva_a_deus"]
