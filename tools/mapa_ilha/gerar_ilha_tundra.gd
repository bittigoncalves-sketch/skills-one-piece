extends "res://tools/mapa_ilha/gerador_de_ilha.gd"
# ============================================================================
#  ILHA DA TUNDRA (24/12/2026, docs/PLANO_ILHAS_DE_ANIMAIS_GIGANTES.md §3, lote 5). Colinas baixas com manchas de neve sobre o capim, pinheiros ralos e
#  lagoas rasas; o chefe é o White Walkie de Drum. ADAPTAÇÃO nossa: na obra ele é da Grand Line. Secundária: fora da JORNADA. Idempotente.
#
#    tools/dev_tests/godot_seguro.sh -s res://tools/mapa_ilha/gerar_ilha_tundra.gd
#    depois: tools/dev_tests/godot_seguro.sh -s res://tools/mapa_ilha/decorar_ilhas.gd -- --so=tundra
# ============================================================================
const COVIL := Vector2(18, -34)


func _configurar() -> void:
	nome = "TUNDRA"
	prefixo = "tun_"
	base_id = "baseplate_tundra"
	grupo = "ilha_tundra"
	anexo = "ilhas_de_animais.json"
	semente = 135
	centro = Vector2(650, 850)
	meia = 160.0
	recorte = 30.0
	costas_fixas = [[Vector2(0, 152), 46.0], [Vector2(-154, 0), 40.0]]
	morros = [[Vector2(-78, -84), 44.0, 9.0], [Vector2(92, -88), 40.0, 11.0], [Vector2(98, 46), 38.0, 6.0], [Vector2(-86, 62), 34.0, 5.0]]
	hub = "covil"
	zona_do_cais = "cais"
	zonas = {
		"cais": {"centro": Vector2(0, 126), "raio": 13.0, "solo": SOLO_CALCADA, "construcoes": [["vila_placa", 0.0, Vector2(8, 4), 180.0]], "personagens": []},
		"covil": {"centro": COVIL, "raio": 25.0, "solo": SOLO_ESTRADA, "construcoes": [["large_bone", 6.0, Vector2(16, -15), 60.0], ["gelo_bloco", 4.0, Vector2(-17, -15), 20.0]], "personagens": []},
	}
	caminhos = [[Vector2(0, meia), Vector2(0, 126), Vector2(-14, 66), Vector2(8, 16), Vector2(15, -10)]]
	areas_de_animais = [["gaivota", Vector2(0, 140), Vector2(70, 16), 3]]


## Neve em manchas grandes; no alto dos morros, sempre.
func _solo_especial(l: Vector2) -> int:
	for m: Array in morros:
		if l.distance_to(m[0]) < float(m[1]) * 0.62:
			return SOLO_NEVE
	return SOLO_NEVE if ruido.get_noise_2dv(l * 1.6) + ruido_fino.get_noise_2dv(l) * 0.25 > -0.02 else -1


func _pecas_proprias(_bib: BibliotecaDeModelos, _novas: Array[Dictionary]) -> Array[Dictionary]:
	return [{"id": prefixo + "chefe_white_walkie", "tipo": "area_animais", "grupo": prefixo + "animais", "especie": "fera_white_walkie", "quantidade": 1,
		"posicao": Vector3(centro.x + COVIL.x, _chao(COVIL) + 3.0, centro.y + COVIL.y), "rotacao_graus": Vector3.ZERO,
		"tamanho": Vector3(42, 6.8, 42), "cor": Color("#f04040"), "material": "liso", "colisao": false}]


func _modelos_proprios() -> Array:
	return ["fera_white_walkie"]
