extends "res://tools/mapa_ilha/gerador_de_ilha.gd"
# ============================================================================
#  MARINEFORD — a 22ª parada (11/12/2026, docs/MARINEFORD_PLANO.md). Mangá cap. 550–580. Idempotente.
#
#    "$(./find_godot.sh)" --headless --path . --script tools/mapa_ilha/gerar_ilha_marineford.gd
#    depois: decorar_ilhas.gd -- --so=marineford
#
#  Anexo `mapas/historia/marineford.json`. Sul = o píer; Mock Town no centro-sul; leste = o penhasco/sino de Noland;
#  oeste = a ruína da cidade de ouro; floresta tropical ao norte (a montanha do Cricket).
# ============================================================================


func _configurar() -> void:
	nome = "MARINEFORD"
	prefixo = "mf_"
	base_id = "baseplate_marineford"
	grupo = "ilha_marineford"
	anexo = "marineford.json"
	semente = 2222
	centro = Vector2(15500, 1200)
	meia = 160.0
	recorte = 30.0
	prefixos_chao_externo = ["mf_"]
	costas_fixas = [[Vector2(0, 154), 50.0]]
	morros = [[Vector2(0, -105), 60.0, 22.0], [Vector2(95, -60), 40.0, 16.0]]
	morros_de_mata = 1
	hub = "vila"
	zona_do_cais = "cais"
	zonas = {
		"cais": {"centro": Vector2(0, 128), "raio": 14.0, "construcoes": [["storage_house", 9.0, Vector2(-15, -4), 0.0]], "personagens": []},
		"arena": {"centro": Vector2(0, 100), "raio": 30.0, "construcoes": [["mf_praca", 0.0, Vector2(0, 0), 0.0]], "personagens": []},
		"vila": {"centro": Vector2(0, 50), "raio": 42.0,
			"construcoes": [["mf_barraca", 0.0, Vector2(-32, 30), 90.0], ["mf_barraca", 0.0, Vector2(32, 30), -90.0],
				["mf_barraca", 0.0, Vector2(-32, 58), 90.0], ["mf_barraca", 0.0, Vector2(32, 58), -90.0]],
			"personagens": [["npc_comida", 1]]},
		"tribunal": {"centro": Vector2(-85, -30), "raio": 26.0, "construcoes": [["mf_torre", 0.0, Vector2(0, 0), 0.0], ["mf_torre", 0.0, Vector2(-22, 14), 0.0], ["mf_barraca", 0.0, Vector2(20, 12), 0.0]], "personagens": []},
		"torre": {"centro": Vector2(95, -50), "raio": 30.0, "construcoes": [["mf_quartel", 0.0, Vector2(0, 0), 0.0]], "personagens": []},
	}
	caminhos = [
		[Vector2(0, meia), Vector2(0, 128), Vector2(0, 90), Vector2(0, 50), Vector2(0, -10), Vector2(0, -60)],
		[Vector2(0, 20), Vector2(-45, -5), Vector2(-85, -30)],
		[Vector2(0, 20), Vector2(50, -20), Vector2(95, -50)],
	]
	areas_de_animais = [["gaivota", Vector2(0, 146), Vector2(50, 16), 3]]


func _solo_especial(_l: Vector2) -> int:
	return -1      # solo natural: terra e raízes (docs/MARINEFORD_PLANO.md)

