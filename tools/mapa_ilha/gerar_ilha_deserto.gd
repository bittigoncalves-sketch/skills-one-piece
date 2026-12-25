extends "res://tools/mapa_ilha/gerador_de_ilha.gd"
# ============================================================================
#  ILHA DO DESERTO (24/12/2026, docs/PLANO_ILHAS_DE_ANIMAIS_GIGANTES.md §3, lote 6). Dunas altas, rochas gastas pelo vento, cactos e um oásis no caminho; o
#  chefe é o escorpião gigante. ADAPTAÇÃO nossa: na obra ele é do deserto de Alabasta (Grand Line). Secundária: fora da JORNADA. Idempotente.
#
#    tools/dev_tests/godot_seguro.sh -s res://tools/mapa_ilha/gerar_ilha_deserto.gd
#    depois: tools/dev_tests/godot_seguro.sh -s res://tools/mapa_ilha/decorar_ilhas.gd -- --so=deserto
# ============================================================================
const COVIL := Vector2(12, -52)
const LARGOS := [[Vector2(12, -52), 29.0], [Vector2(0, 156), 26.0], [Vector2(-46, 44), 18.0]]       # chão plano: covil, cais e oásis


func _configurar() -> void:
	nome = "DESERTO"
	prefixo = "drt_"
	base_id = "baseplate_deserto"
	grupo = "ilha_deserto"
	anexo = "ilhas_de_animais.json"
	semente = 4850
	centro = Vector2(4850, 700)
	meia = 192.0
	recorte = 24.0
	costas_fixas = [[Vector2(0, 184), 50.0], [Vector2(-186, 0), 42.0]]
	morros = [[Vector2(-104, -104), 46.0, 11.0], [Vector2(116, 20), 42.0, 8.0]]
	hub = "covil"
	zona_do_cais = "cais"
	zonas = {
		"cais": {"centro": Vector2(0, 156), "raio": 13.0, "solo": SOLO_CALCADA, "construcoes": [["vila_placa", 0.0, Vector2(8, 4), 180.0]], "personagens": []},
		"covil": {"centro": COVIL, "raio": 29.0, "solo": SOLO_DESERTO, "construcoes": [["large_bone", 7.0, Vector2(21, -17), 40.0], ["rocha_do_deserto", 7.5, Vector2(-23, -16), 20.0],
			["large_bone", 5.0, Vector2(-22, 15), 200.0]], "personagens": []},
		"oasis": {"centro": Vector2(-46, 44), "raio": 16.0, "solo": SOLO_DESERTO, "construcoes": [["alb_oasis", 0.0, Vector2(0, 0), 0.0]], "personagens": []},
	}
	caminhos = [[Vector2(0, meia), Vector2(0, 156), Vector2(-20, 92), Vector2(-18, 40), Vector2(6, -22)]]
	areas_de_animais = [["gaivota", Vector2(0, 170), Vector2(80, 16), 3]]


## Dunas de crista torta, suaves de um lado e íngremes do outro; somem no covil, no cais e no oásis.
func _altura_extra(l: Vector2) -> float:
	var perto := 1.0
	for z: Array in LARGOS:
		perto = minf(perto, smoothstep(float(z[1]), float(z[1]) + 18.0, l.distance_to(z[0])))
	var fase := fposmod((l.x - l.y * 0.4 + ruido.get_noise_2dv(l * 0.6) * 34.0) / 46.0, 1.0)
	var crista := fase / 0.7 if fase < 0.7 else (1.0 - fase) / 0.3
	return 6.0 * smoothstep(0.0, 1.0, crista) * perto


func _solo_especial(_l: Vector2) -> int:
	return SOLO_DESERTO


func _solo_da_estrada(_l: Vector2) -> int:
	return SOLO_CALCADA


func _pecas_proprias(_bib: BibliotecaDeModelos, _novas: Array[Dictionary]) -> Array[Dictionary]:
	return [{"id": prefixo + "chefe_escorpiao", "tipo": "area_animais", "grupo": prefixo + "animais", "especie": "fera_escorpiao", "quantidade": 1,
		"posicao": Vector3(centro.x + COVIL.x, _chao(COVIL) + 3.0, centro.y + COVIL.y), "rotacao_graus": Vector3.ZERO,
		"tamanho": Vector3(50, 6.8, 50), "cor": Color("#f04040"), "material": "liso", "colisao": false}]


func _modelos_proprios() -> Array:
	return ["fera_escorpiao"]
