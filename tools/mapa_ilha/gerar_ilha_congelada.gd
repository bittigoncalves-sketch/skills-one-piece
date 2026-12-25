extends "res://tools/mapa_ilha/gerador_de_ilha.gd"
# ============================================================================
#  DESERTO CONGELADO (24/12/2026, docs/PLANO_ILHAS_DE_ANIMAIS_GIGANTES.md §3, lote 5). Dunas de neve sem uma árvore, agulhas e arcos de gelo; o chefe é o
#  Lapahn de Drum. ADAPTAÇÃO nossa: na obra ele é da Grand Line. Secundária: fora da JORNADA. Idempotente.
#
#    tools/dev_tests/godot_seguro.sh -s res://tools/mapa_ilha/gerar_ilha_congelada.gd
#    depois: tools/dev_tests/godot_seguro.sh -s res://tools/mapa_ilha/decorar_ilhas.gd -- --so=congelada
# ============================================================================
const COVIL := Vector2(-6, -40)
const LARGOS := [[Vector2(-6, -40), 26.0], [Vector2(0, 126), 26.0]]       # chão plano: covil e cais


func _configurar() -> void:
	nome = "CONGELADA"
	prefixo = "dcg_"
	base_id = "baseplate_congelada"
	grupo = "ilha_congelada"
	anexo = "ilhas_de_animais.json"
	semente = 1200
	centro = Vector2(0, 1200)
	meia = 160.0
	recorte = 22.0
	costas_fixas = [[Vector2(0, 152), 46.0], [Vector2(-154, 0), 40.0]]
	morros = [[Vector2(-88, -92), 40.0, 12.0], [Vector2(84, -98), 34.0, 9.0]]
	hub = "covil"
	zona_do_cais = "cais"
	zonas = {
		"cais": {"centro": Vector2(0, 126), "raio": 13.0, "solo": SOLO_CALCADA, "construcoes": [["vila_placa", 0.0, Vector2(8, 4), 180.0]], "personagens": []},
		"covil": {"centro": COVIL, "raio": 26.0, "solo": SOLO_NEVE, "construcoes": [["gelo_agulhas", 6.3, Vector2(19, -15), 0.0], ["gelo_agulhas", 4.9, Vector2(-20, -13), 130.0],
			["gelo_agulhas", 3.9, Vector2(-21, 12), 250.0]], "personagens": []},
		"arco": {"centro": Vector2(4, 40), "raio": 9.0, "solo": SOLO_NEVE, "construcoes": [["gelo_arco", 17.0, Vector2(0, 0), 0.0]], "personagens": []},
	}
	caminhos = [[Vector2(0, meia), Vector2(0, 126), Vector2(14, 80), Vector2(4, 40), Vector2(-4, -8)]]
	areas_de_animais = [["gaivota", Vector2(0, 140), Vector2(70, 16), 3]]


## Dunas: cristas compridas e tortas, íngremes só de um lado; somem no covil e no cais.
func _altura_extra(l: Vector2) -> float:
	var perto := 1.0
	for z: Array in LARGOS:
		perto = minf(perto, smoothstep(float(z[1]), float(z[1]) + 16.0, l.distance_to(z[0])))
	var fase := fposmod((l.y + l.x * 0.35 + ruido.get_noise_2dv(l * 0.7) * 26.0) / 34.0, 1.0)
	var crista := fase / 0.72 if fase < 0.72 else (1.0 - fase) / 0.28
	return 4.2 * smoothstep(0.0, 1.0, crista) * perto


func _solo_especial(_l: Vector2) -> int:
	return SOLO_NEVE


func _solo_da_estrada(_l: Vector2) -> int:
	return SOLO_CALCADA


func _pecas_proprias(_bib: BibliotecaDeModelos, _novas: Array[Dictionary]) -> Array[Dictionary]:
	return [{"id": prefixo + "chefe_lapahn", "tipo": "area_animais", "grupo": prefixo + "animais", "especie": "fera_lapahn", "quantidade": 1,
		"posicao": Vector3(centro.x + COVIL.x, _chao(COVIL) + 3.0, centro.y + COVIL.y), "rotacao_graus": Vector3.ZERO,
		"tamanho": Vector3(44, 6.8, 44), "cor": Color("#f04040"), "material": "liso", "colisao": false}]


func _modelos_proprios() -> Array:
	return ["fera_lapahn"]
