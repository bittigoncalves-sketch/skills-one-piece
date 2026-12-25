extends "res://tools/mapa_ilha/gerador_de_ilha.gd"
# ============================================================================
#  ILHA DO CÂNION (24/12/2026, docs/PLANO_ILHAS_DE_ANIMAIS_GIGANTES.md §3, lote 4). Ilha de PEDRA de 256 m: um planalto cortado por um cânion, com o
#  tricerátops de Little Garden (anime, ep. 70) na bacia do meio. A ilha é ADAPTAÇÃO nossa. Secundária: fora da JORNADA. Idempotente.
#
#    tools/dev_tests/godot_seguro.sh -s res://tools/mapa_ilha/gerar_ilha_canion.gd
#    depois: tools/dev_tests/godot_seguro.sh -s res://tools/mapa_ilha/decorar_ilhas.gd -- --so=canion
#
#  As paredes fazem parte da luta: a investida do tricerátops acaba nelas e ele fica tonto.
# ============================================================================
const BACIA := Vector2(0, -22)
const RAIO_DA_BACIA := 27.0
const PAREDE := 11.0                    # m do planalto acima do fundo
const CORREDORES := [[Vector2(0, 100), Vector2(-9, 42), 7.5], [Vector2(-9, 42), BACIA, 7.5], [Vector2(-128, 2), Vector2(-62, -12), 8.0], [Vector2(-62, -12), BACIA, 7.5]]


func _configurar() -> void:
	nome = "CANION"
	prefixo = "can_"
	base_id = "baseplate_canion"
	grupo = "ilha_canion"
	anexo = "ilhas_de_animais.json"
	semente = 70
	centro = Vector2(5650, -600)
	meia = 128.0
	recorte = 18.0
	costas_fixas = [[Vector2(0, 122), 44.0], [Vector2(-122, 2), 36.0]]
	morros = [[Vector2(58, -74), 34.0, 17.0], [Vector2(-52, -76), 26.0, 10.0], [Vector2(66, 30), 26.0, 8.0]]
	hub = "bacia"
	zona_do_cais = "cais"
	zonas = {
		"cais": {"centro": Vector2(0, 98), "raio": 12.0, "solo": SOLO_CALCADA, "construcoes": [["vila_placa", 0.0, Vector2(8, 4), 180.0]], "personagens": []},
		"bacia": {"centro": BACIA, "raio": RAIO_DA_BACIA, "solo": SOLO_ESTRADA, "construcoes": [["large_bone", 3.0, Vector2(18, -17), 40.0], ["skull", 1.8, Vector2(22, -10), 250.0],
			["large_bone", 2.4, Vector2(-15, -20), 120.0]], "personagens": []},
	}
	caminhos = [[Vector2(0, meia), Vector2(0, 100), Vector2(-9, 42), Vector2(-3, 8)], [Vector2(-116, 2), Vector2(-62, -12), Vector2(-26, -19)]]
	areas_de_animais = [["gaivota", Vector2(0, 112), Vector2(60, 14), 3]]


## Planalto em volta do cânion: 0 no fundo, `PAREDE` a 3 m da borda, com um degrau de estrato no meio da parede.
func _altura_extra(l: Vector2) -> float:
	var d := l.distance_to(BACIA) - RAIO_DA_BACIA
	for c: Array in CORREDORES:
		d = minf(d, _dist_segmento(l, c[0], c[1]) - float(c[2]))
	d = minf(d, l.distance_to(Vector2(0, 100)) - 24.0)                  # largo do cais: cabem os vendedores
	d += ruido_fino.get_noise_2dv(l) * 1.5
	return PAREDE * (0.6 * smoothstep(0.0, 2.0, d) + 0.4 * smoothstep(5.0, 7.0, d))


func _solo_especial(_l: Vector2) -> int:
	return SOLO_CALCADA


func _pecas_proprias(_bib: BibliotecaDeModelos, _novas: Array[Dictionary]) -> Array[Dictionary]:
	return [{"id": prefixo + "chefe_triceratops", "tipo": "area_animais", "grupo": prefixo + "animais", "especie": "fera_triceratops", "quantidade": 1,
		"posicao": Vector3(centro.x + BACIA.x, _chao(BACIA) + 3.0, centro.y + BACIA.y), "rotacao_graus": Vector3.ZERO,
		"tamanho": Vector3(44, 6.8, 40), "cor": Color("#f04040"), "material": "liso", "colisao": false}]


func _modelos_proprios() -> Array:
	return ["fera_triceratops"]
