extends "res://tools/mapa_ilha/gerador_de_ilha.gd"
# ============================================================================
#  THRILLER BARK — a 19ª parada (11/12/2026, docs/THRILLER_BARK_PLANO.md). Mangá cap. 442–489. Idempotente.
#
#    "$(./find_godot.sh)" --headless --path . --script tools/mapa_ilha/gerar_ilha_thriller_bark.gd
#    depois: decorar_ilhas.gd -- --so=thriller_bark
#
#  Anexo `mapas/historia/thriller_bark.json`. Sul = o píer; Mock Town no centro-sul; leste = o penhasco/sino de Noland;
#  oeste = a ruína da cidade de ouro; floresta tropical ao norte (a montanha do Cricket).
# ============================================================================


func _configurar() -> void:
	nome = "THRILLER BARK"
	prefixo = "tb_"
	base_id = "baseplate_thriller_bark"
	grupo = "ilha_thriller_bark"
	anexo = "thriller_bark.json"
	semente = 1919
	centro = Vector2(13100, 1200)
	meia = 160.0
	recorte = 30.0
	prefixos_chao_externo = ["tb_"]
	costas_fixas = [[Vector2(0, 154), 50.0]]
	morros = [[Vector2(0, -105), 60.0, 22.0], [Vector2(95, -60), 40.0, 16.0]]
	morros_de_mata = 1
	hub = "vila"
	zona_do_cais = "cais"
	zonas = {
		"cais": {"centro": Vector2(0, 128), "raio": 14.0, "construcoes": [["storage_house", 9.0, Vector2(-15, -4), 0.0], ["tb_proa", 0.0, Vector2(18, -22), 0.0]], "personagens": []},
		"cemiterio": {"centro": Vector2(0, 100), "raio": 24.0, "solo": SOLO_CALCADA, "construcoes": [["tb_cemiterio", 0.0, Vector2(0, 0), 0.0]], "personagens": []},
		"vila": {"centro": Vector2(0, 50), "raio": 42.0, "solo": SOLO_CALCADA,
			"construcoes": [["wt_praca", 0.0, Vector2(0, -6), 0.0], ["wt_casa_azul", 0.0, Vector2(-32, 30), 90.0], ["wt_casa_rosa", 0.0, Vector2(32, 30), -90.0],
				["wt_casa_rosa", 0.0, Vector2(-32, 58), 90.0], ["wt_casa_azul", 0.0, Vector2(32, 58), -90.0]],
			"personagens": [["npc_comida", 1]]},
		"tribunal": {"centro": Vector2(-85, -30), "raio": 26.0, "solo": SOLO_CALCADA, "construcoes": [["tb_mansao", 0.0, Vector2(0, 0), 0.0]], "personagens": []},
		"torre": {"centro": Vector2(95, -50), "raio": 34.0, "solo": SOLO_CALCADA, "construcoes": [["tb_salao", 0.0, Vector2(0, 0), 0.0]], "personagens": []},
	}
	caminhos = [
		[Vector2(0, meia), Vector2(0, 128), Vector2(0, 90), Vector2(0, 50), Vector2(0, -10), Vector2(0, -60)],
		[Vector2(0, 20), Vector2(-45, -5), Vector2(-85, -30)],
		[Vector2(0, 20), Vector2(50, -20), Vector2(95, -50)],
	]
	areas_de_animais = [["gaivota", Vector2(0, 146), Vector2(50, 16), 3]]


func _solo_especial(_l: Vector2) -> int:
	return SOLO_CALCADA      # navio de pedra e madeira (docs/THRILLER_BARK_PLANO.md)

