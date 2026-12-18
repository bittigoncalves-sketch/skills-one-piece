extends "res://tools/mapa_ilha/gerador_de_ilha.gd"
# ============================================================================
#  SKYPIEA — a 16ª parada (11/12/2026, docs/SKYPIEA_PLANO.md). Mangá cap. 237–302. Idempotente.
#
#    "$(./find_godot.sh)" --headless --path . --script tools/mapa_ilha/gerar_ilha_skypiea.gd
#    depois: decorar_ilhas.gd -- --so=skypiea
#
#  Anexo `mapas/historia/skypiea.json`. Sul = o píer; Mock Town no centro-sul; leste = o penhasco/sino de Noland;
#  oeste = a ruína da cidade de ouro; floresta tropical ao norte (a montanha do Cricket).
# ============================================================================


func _configurar() -> void:
	nome = "SKYPIEA"
	prefixo = "sk_"
	base_id = "baseplate_skypiea"
	grupo = "ilha_skypiea"
	anexo = "skypiea.json"
	semente = 1616
	centro = Vector2(10700, 1200)
	meia = 170.0
	recorte = 30.0
	prefixos_chao_externo = ["sk_"]
	costas_fixas = [[Vector2(0, 154), 50.0]]
	morros = [[Vector2(0, -105), 60.0, 22.0], [Vector2(95, -60), 40.0, 16.0]]
	morros_de_mata = 1
	hub = "vila"
	zona_do_cais = "cais"
	zonas = {
		"cais": {"centro": Vector2(0, 128), "raio": 14.0, "construcoes": [["sk_coluna", 0.0, Vector2(-30, -12), 0.0]], "personagens": []},
		"vila": {"centro": Vector2(0, 50), "raio": 42.0, "solo": SOLO_NEVE,
			"construcoes": [["sk_concha_r", 0.0, Vector2(-24, 28), 90.0], ["sk_concha_b", 0.0, Vector2(24, 28), -90.0],
				["sk_concha_a", 0.0, Vector2(-24, 56), 90.0], ["sk_concha_l", 0.0, Vector2(24, 56), -90.0]],
			"personagens": [["npc_comida", 1]]},
		"feijoeiro": {"centro": Vector2(-85, -30), "raio": 20.0, "solo": SOLO_NEVE, "construcoes": [["sk_feijoeiro", 0.0, Vector2(0, 0), 0.0]], "personagens": []},
		"altar": {"centro": Vector2(95, -50), "raio": 18.0, "solo": SOLO_NEVE, "construcoes": [["sk_altar", 0.0, Vector2(4, -8), 0.0]], "personagens": []},
	}
	caminhos = [
		[Vector2(0, meia), Vector2(0, 128), Vector2(0, 90), Vector2(0, 50), Vector2(0, -10), Vector2(0, -60)],
		[Vector2(0, 20), Vector2(-45, -5), Vector2(-85, -30)],
		[Vector2(0, 20), Vector2(50, -20), Vector2(95, -50)],
	]
	areas_de_animais = [["gaivota", Vector2(0, 146), Vector2(50, 16), 3]]


func _solo_especial(_l: Vector2) -> int:
	return SOLO_NEVE      # nuvem: a ilha toda branca (docs/SKYPIEA_PLANO.md)
