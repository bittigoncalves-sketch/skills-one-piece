extends "res://tools/mapa_ilha/gerador_de_ilha.gd"
# ============================================================================
#  ILHA DOS ANIMAIS RAROS (23/12/2026, docs/PLANO_ILHAS_DE_ANIMAIS_GIGANTES.md §2). Mangá cap. 22, a ilha do Gaimon. Secundária: fora da JORNADA. Idempotente.
#
#    tools/dev_tests/godot_seguro.sh -s res://tools/mapa_ilha/gerar_ilha_animais_raros.gd
#    depois: tools/dev_tests/godot_seguro.sh -s res://tools/mapa_ilha/decorar_ilhas.gd -- --so=animais_raros
#
#  Anexo `mapas/historia/ilhas_de_animais.json` (o mesmo das outras ilhas de feras). Sul = o píer; centro = o morro de topo plano com os baús vazios;
#  norte = o bosque do urso-tigre; leste = a clareira do tigre-elefante; oeste = o brejo da tartaruga-vaca.
# ============================================================================
const COVIL_NORTE := Vector2(0, -92)
const CLAREIRA_LESTE := Vector2(98, 4)
const BREJO_OESTE := Vector2(-98, 10)


func _configurar() -> void:
	nome = "ANIMAIS_RAROS"
	prefixo = "anr_"
	base_id = "baseplate_animais_raros"
	grupo = "ilha_animais_raros"
	anexo = "ilhas_de_animais.json"
	semente = 2212
	centro = Vector2(4450, -150)
	meia = 160.0
	recorte = 26.0
	costas_fixas = [[Vector2(0, 154), 50.0], [Vector2(-154, 0), 44.0]]
	morros = [[Vector2(0, 0), 64.0, 15.0], [Vector2(62, -78), 34.0, 7.0], [Vector2(-64, -80), 36.0, 8.0]]
	morros_de_mata = 3
	hub = "morro"
	zona_do_cais = "cais"
	zonas = {
		"cais": {"centro": Vector2(0, 122), "raio": 14.0, "construcoes": [["vila_placa", 0.0, Vector2(7, 2), 180.0]], "personagens": []},
		"morro": {"centro": Vector2(0, 0), "raio": 13.0, "construcoes": [["chest_closed", 1.6, Vector2(0, -5), 0.0], ["chest_closed", 1.6, Vector2(4.5, -3), -35.0],
			["chest_closed", 1.6, Vector2(-4.5, -3), 35.0], ["chest_closed", 1.6, Vector2(6, 2), -80.0], ["chest_closed", 1.6, Vector2(-6, 2), 80.0]], "personagens": []},
		"covil_norte": {"centro": COVIL_NORTE, "raio": 27.0, "solo": SOLO_ESTRADA, "construcoes": [["floresta_boulder_01", 9.0, Vector2(-13, -21), 20.0],
			["floresta_boulder_01", 10.0, Vector2(12, -22), 200.0], ["floresta_boulder_01", 7.0, Vector2(0, -25), 90.0], ["large_bone", 2.6, Vector2(-17, -8), 30.0],
			["large_bone", 2.2, Vector2(16, -10), 110.0], ["skull", 1.6, Vector2(-15, -12), 15.0], ["floresta_fallen_log", 5.0, Vector2(20, 6), 70.0]], "personagens": []},
		"clareira_leste": {"centro": CLAREIRA_LESTE, "raio": 26.0, "solo": SOLO_ESTRADA, "construcoes": [["floresta_fallen_log", 6.0, Vector2(18, -17), 40.0],
			["floresta_fallen_log", 5.0, Vector2(21, 14), -30.0], ["floresta_boulder_01", 5.0, Vector2(23, -6), 60.0], ["large_bone", 2.4, Vector2(4, 23), 80.0]], "personagens": []},
		"brejo_oeste": {"centro": BREJO_OESTE, "raio": 26.0, "solo": SOLO_ESTRADA, "construcoes": [["floresta_boulder_01", 8.0, Vector2(-22, -10), 10.0],
			["floresta_boulder_01", 6.0, Vector2(-20, 15), 130.0], ["floresta_fallen_log", 5.0, Vector2(4, -23), 15.0], ["skull", 1.4, Vector2(-8, 22), 200.0]], "personagens": []},
	}
	caminhos = [
		# do píer dá a volta no morro por oeste e sobe em espiral até os baús
		[Vector2(0, meia), Vector2(0, 122), Vector2(0, 80), Vector2(-34, 56), Vector2(-58, 14), Vector2(-46, -32), Vector2(-8, -48), Vector2(28, -30), Vector2(30, 2), Vector2(10, 6)],
		[Vector2(-30, -44), Vector2(-14, -64), COVIL_NORTE],
		[Vector2(0, 80), Vector2(44, 62), Vector2(76, 30), CLAREIRA_LESTE],
		[Vector2(-58, 14), BREJO_OESTE],
	]
	areas_de_animais = [["gaivota", Vector2(0, 142), Vector2(60, 16), 3]]


## A área do chefe é o próprio covil: ele não sai dela (`AnimalDaIlha`, comportamento de chefe). `y` igual ao das áreas do gerador.
func _pecas_proprias(_bib: BibliotecaDeModelos, _novas: Array[Dictionary]) -> Array[Dictionary]:
	var r: Array[Dictionary] = []
	for c: Array in [["urso_tigre", COVIL_NORTE], ["tigre_elefante", CLAREIRA_LESTE], ["tartaruga_vaca", BREJO_OESTE]]:
		var onde: Vector2 = c[1]
		r.append({"id": prefixo + "chefe_" + c[0], "tipo": "area_animais", "grupo": prefixo + "animais", "especie": "fera_" + c[0], "quantidade": 1,
			"posicao": Vector3(centro.x + onde.x, _chao(onde) + 3.0, centro.y + onde.y), "rotacao_graus": Vector3.ZERO,
			"tamanho": Vector3(44, 6.8, 40), "cor": Color("#f04040"), "material": "liso", "colisao": false})
	return r


func _modelos_proprios() -> Array:
	return ["fera_urso_tigre", "fera_tigre_elefante", "fera_tartaruga_vaca"]
