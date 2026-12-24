extends "res://tools/mapa_ilha/gerador_de_ilha.gd"
# ============================================================================
#  ILHA GIGANTE (24/12/2026, docs/PLANO_ILHAS_DE_ANIMAIS_GIGANTES.md §3, lote 7). A maior das secundárias: 640 m de selva, um vulcão apagado ao norte, colunas de
#  rocha e o vale do tiranossauro. Ele é de Little Garden (GRAND LINE); aqui é ADAPTAÇÃO nossa. Secundária: fora da JORNADA. Idempotente.
#
#    tools/dev_tests/godot_seguro.sh -s res://tools/mapa_ilha/gerar_ilha_gigante.gd
#    depois: tools/dev_tests/godot_seguro.sh -s res://tools/mapa_ilha/decorar_ilhas.gd -- --so=gigante
# ============================================================================
const VALE := Vector2(-20, -70)
const VULCAO := Vector2(70, -205)
const RAIO_DO_VULCAO := 92.0
const ALTURA_DO_VULCAO := 64.0
const CRATERA := 24.0
const DEGRAU := 6.0


func _configurar() -> void:
	nome = "GIGANTE"
	prefixo = "gig_"
	base_id = "baseplate_gigante"
	grupo = "ilha_gigante"
	anexo = "ilhas_de_animais.json"
	semente = 640
	centro = Vector2(1100, -950)
	meia = 320.0
	recorte = 60.0
	costas_fixas = [[Vector2(0, 312), 60.0], [Vector2(-314, 0), 50.0]]
	morros = [[Vector2(-190, -170), 70.0, 16.0], [Vector2(200, -40), 64.0, 13.0], [Vector2(180, 150), 60.0, 10.0], [Vector2(-180, 150), 64.0, 11.0], [Vector2(-215, -20), 40.0, 8.0]]
	hub = "covil"
	zona_do_cais = "cais"
	zonas = {
		"cais": {"centro": Vector2(0, 284), "raio": 14.0, "solo": SOLO_CALCADA, "construcoes": [["vila_placa", 0.0, Vector2(8, 4), 180.0]], "personagens": []},
		"covil": {"centro": VALE, "raio": 34.0, "solo": SOLO_ESTRADA, "construcoes": [["large_bone", 9.0, Vector2(26, -22), 40.0], ["skull", 6.0, Vector2(-26, -22), 130.0], ["large_bone", 7.0, Vector2(-30, 14), 200.0]], "personagens": []},
		"ossada": {"centro": Vector2(34, 120), "raio": 16.0, "solo": SOLO_ESTRADA, "construcoes": [["large_bone", 13.0, Vector2(10, 0), 90.0], ["skull", 7.0, Vector2(-11, -5), 60.0]], "personagens": []},
	}
	caminhos = [[Vector2(0, meia), Vector2(0, 284), Vector2(-30, 220), Vector2(24, 160), Vector2(30, 104), Vector2(-34, 40), Vector2(-24, -38)]]
	areas_de_animais = [["gaivota", Vector2(0, 298), Vector2(110, 18), 4]]


## Vulcão apagado: cone com a cratera afundada.
func _altura_extra(l: Vector2) -> float:
	var d := l.distance_to(VULCAO)
	if d >= RAIO_DO_VULCAO:
		return 0.0
	var t := 1.0 - d / RAIO_DO_VULCAO
	var h := ALTURA_DO_VULCAO * pow(t, 1.35)
	if d < CRATERA:
		h = ALTURA_DO_VULCAO * pow(1.0 - CRATERA / RAIO_DO_VULCAO, 1.35) - (CRATERA - d) * 0.5
	else:
		h += ruido_fino.get_noise_2dv(l) * 2.0 * smoothstep(0.05, 0.3, t)
	return maxf(DEGRAU * (floorf(h / DEGRAU) + smoothstep(0.55, 1.0, fposmod(h, DEGRAU) / DEGRAU)), 0.0)


func _solo_especial(l: Vector2) -> int:
	return SOLO_CALCADA if l.distance_to(VULCAO) < 66.0 + ruido.get_noise_2dv(l) * 12.0 else -1


func _pecas_proprias(_bib: BibliotecaDeModelos, _novas: Array[Dictionary]) -> Array[Dictionary]:
	return [{"id": prefixo + "chefe_tiranossauro", "tipo": "area_animais", "grupo": prefixo + "animais", "especie": "fera_tiranossauro", "quantidade": 1,
		"posicao": Vector3(centro.x + VALE.x, _chao(VALE) + 3.0, centro.y + VALE.y), "rotacao_graus": Vector3.ZERO,
		"tamanho": Vector3(58, 6.8, 58), "cor": Color("#f04040"), "material": "liso", "colisao": false}]


func _modelos_proprios() -> Array:
	return ["fera_tiranossauro"]
