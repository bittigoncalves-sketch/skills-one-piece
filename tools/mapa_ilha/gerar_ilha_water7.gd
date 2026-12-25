extends "res://tools/mapa_ilha/gerador_de_ilha.gd"
# ============================================================================
#  WATER 7 — a 17ª parada (11/12/2026, docs/WATER7_PLANO.md). Mangá cap. 322–430. Idempotente.
#
#    "$(./find_godot.sh)" --headless --path . --script tools/mapa_ilha/gerar_ilha_water7.gd
#    depois: decorar_ilhas.gd -- --so=water7
#
#  Anexo `mapas/historia/water7.json`. Sul = o píer; Mock Town no centro-sul; leste = o penhasco/sino de Noland;
#  oeste = a ruína da cidade de ouro; floresta tropical ao norte (a montanha do Cricket).
# ============================================================================


func _configurar() -> void:
	nome = "WATER 7"
	prefixo = "wt_"
	base_id = "baseplate_water7"
	grupo = "ilha_water7"
	anexo = "water7.json"
	semente = 1717
	centro = Vector2(11500, 1200)
	meia = 170.0
	recorte = 30.0
	prefixos_chao_externo = ["wt_"]
	costas_fixas = [[Vector2(0, 154), 50.0]]
	morros = [[Vector2(0, -105), 60.0, 22.0], [Vector2(95, -60), 40.0, 16.0]]
	morros_de_mata = 1
	hub = "vila"
	zona_do_cais = "cais"
	zonas = {
		"cais": {"centro": Vector2(0, 128), "raio": 14.0, "construcoes": [["storage_house", 9.0, Vector2(-15, -4), 0.0]], "personagens": []},
		"vila": {"centro": Vector2(0, 50), "raio": 42.0, "solo": SOLO_CALCADA,
			"construcoes": [["wt_praca", 0.0, Vector2(0, -6), 0.0], ["wt_casa_azul", 0.0, Vector2(-32, 30), 90.0], ["wt_casa_rosa", 0.0, Vector2(32, 30), -90.0],
				["wt_casa_rosa", 0.0, Vector2(-32, 58), 90.0], ["wt_casa_azul", 0.0, Vector2(32, 58), -90.0]],
			"personagens": [["npc_comida", 1]]},
		"estaleiro": {"centro": Vector2(-85, -30), "raio": 20.0, "solo": SOLO_CALCADA, "construcoes": [["wt_estaleiro", 0.0, Vector2(0, 0), 0.0]], "personagens": []},
		"trem": {"centro": Vector2(95, -50), "raio": 18.0, "solo": SOLO_CALCADA, "construcoes": [["wt_estacao", 0.0, Vector2(0, 0), 0.0]], "personagens": []},
	}
	caminhos = [
		[Vector2(0, meia), Vector2(0, 128), Vector2(0, 90), Vector2(0, 50), Vector2(0, -10), Vector2(0, -60)],
		[Vector2(0, 20), Vector2(-45, -5), Vector2(-85, -30)],
		[Vector2(0, 20), Vector2(50, -20), Vector2(95, -50)],
	]
	areas_de_animais = [["gaivota", Vector2(0, 146), Vector2(50, 16), 3]]


func _solo_especial(_l: Vector2) -> int:
	return SOLO_CALCADA      # cidade de pedra (docs/WATER7_PLANO.md)


## Canais: duas faixas norte-sul ao lado da praça (x = ±25, ~4,4 m de largura); o solo desce abaixo do mar.
func _e_canal(l: Vector2) -> bool:
	return absf(absf(l.x) - 25.0) < 2.2 and l.y > 26.0 and l.y < 62.0


func _altura_extra(l: Vector2) -> float:
	return -7.0 if _e_canal(l) else 0.0
