extends "res://tools/mapa_ilha/gerador_de_ilha.gd"
# ============================================================================
#  ILHA DA MONTANHA (24/12/2026, docs/PLANO_ILHAS_DE_ANIMAIS_GIGANTES.md §3, lote 7). Uma montanha só, com a estrada subindo em espiral até o ninho do
#  dragão milenar. O dragão é do East Blue no ANIME (Ilha Navio de Guerra, 54–61); esta ilha é ADAPTAÇÃO nossa. Secundária: fora da JORNADA. Idempotente.
#
#    tools/dev_tests/godot_seguro.sh -s res://tools/mapa_ilha/gerar_ilha_montanha.gd
#    depois: tools/dev_tests/godot_seguro.sh -s res://tools/mapa_ilha/decorar_ilhas.gd -- --so=montanha
# ============================================================================
const PICO := Vector2(-4, -26)
const ALTURA := 28.0
const DEGRAU := 4.0                    # m de cada paredão de rocha; entre eles, um patamar
const RAIO_DO_PICO := 33.0              # platô do ninho
const PE_DA_MONTANHA := 112.0


func _configurar() -> void:
	nome = "MONTANHA"
	prefixo = "mon_"
	base_id = "baseplate_montanha"
	grupo = "ilha_montanha"
	anexo = "ilhas_de_animais.json"
	semente = 54
	centro = Vector2(4250, 900)
	meia = 160.0
	recorte = 20.0
	costas_fixas = [[Vector2(0, 152), 46.0], [Vector2(-154, 0), 38.0]]
	morros = [[Vector2(112, -104), 30.0, 9.0], [Vector2(-112, -108), 30.0, 11.0]]
	hub = "covil"
	zona_do_cais = "cais"
	zonas = {
		"cais": {"centro": Vector2(0, 126), "raio": 13.0, "solo": SOLO_CALCADA, "construcoes": [["vila_placa", 0.0, Vector2(8, 4), 180.0]], "personagens": []},
		"covil": {"centro": PICO, "raio": 29.0, "solo": SOLO_ESTRADA, "construcoes": [["ninho_gigante", 12.0, Vector2(-15, -22), 20.0], ["large_bone", 6.0, Vector2(20, -19), 60.0]], "personagens": []},
	}
	# Sobe pelo leste, contorna por trás e chega ao ninho pelo sul: ~330 m para 28 m de subida.
	caminhos = [[Vector2(0, meia), Vector2(0, 126), Vector2(48, 92), Vector2(88, 40), Vector2(94, -26), Vector2(60, -92), Vector2(-4, -110), Vector2(-66, -84), Vector2(-78, -26), Vector2(-52, 20), Vector2(-14, 12)]]
	areas_de_animais = [["gaivota", Vector2(0, 142), Vector2(70, 14), 3]]


## Cone de degraus de rocha com o topo plano.
func _altura_extra(l: Vector2) -> float:
	var d := l.distance_to(PICO)
	var t := clampf((PE_DA_MONTANHA - d) / (PE_DA_MONTANHA - RAIO_DO_PICO), 0.0, 1.0)
	var h := ALTURA * t + ruido_fino.get_noise_2dv(l) * 1.2 * smoothstep(0.02, 0.2, t) * (1.0 - smoothstep(0.85, 1.0, t))
	return clampf(DEGRAU * (floorf(h / DEGRAU) + smoothstep(0.62, 1.0, fposmod(h, DEGRAU) / DEGRAU)), 0.0, ALTURA)


func _solo_especial(l: Vector2) -> int:
	return SOLO_CALCADA if l.distance_to(PICO) < 84.0 + ruido.get_noise_2dv(l) * 14.0 else -1


func _pecas_proprias(_bib: BibliotecaDeModelos, _novas: Array[Dictionary]) -> Array[Dictionary]:
	return [{"id": prefixo + "chefe_dragao_milenar", "tipo": "area_animais", "grupo": prefixo + "animais", "especie": "fera_dragao_milenar", "quantidade": 1,
		"posicao": Vector3(centro.x + PICO.x, _chao(PICO) + 3.0, centro.y + PICO.y), "rotacao_graus": Vector3.ZERO,
		"tamanho": Vector3(50, 6.8, 50), "cor": Color("#f04040"), "material": "liso", "colisao": false}]


func _modelos_proprios() -> Array:
	return ["fera_dragao_milenar"]
