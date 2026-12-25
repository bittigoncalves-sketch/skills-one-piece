extends "res://tools/mapa_ilha/gerador_de_ilha.gd"
# ============================================================================
#  ALABASTA — a 14ª parada (11/12/2026, docs/ALABASTA_PLANO.md). Mangá cap. 155–217 (resumido em 6 missões). Idempotente.
#
#    "$(./find_godot.sh)" --headless --path . --script tools/mapa_ilha/gerar_ilha_alabasta.gd
#    depois: decorar_ilhas.gd -- --so=alabasta
#
#  Anexo `mapas/historia/alabasta.json`, TODA em areia. Sul = o píer; Nanohana no centro-sul; o deserto a oeste; o cassino
#  Rain Dinner a leste; o palácio de Alubarna ao norte. Casas provisórias (adobe próprio quando as folhas A1–A3 chegarem).
# ============================================================================


func _configurar() -> void:
	nome = "ALABASTA"
	prefixo = "alb_"
	base_id = "baseplate_alabasta"
	grupo = "ilha_alabasta"
	anexo = "alabasta.json"
	semente = 1414
	centro = Vector2(9100, 1200)
	meia = 192.0
	recorte = 30.0
	prefixos_chao_externo = ["alb_"]
	costas_fixas = [[Vector2(0, 186), 50.0]]
	morros = [[Vector2(-110, 40), 50.0, 8.0], [Vector2(110, 60), 45.0, 7.0]]
	morros_de_mata = 0
	hub = "vila"
	zona_do_cais = "cais"
	zonas = {
		"cais": {"centro": Vector2(0, 160), "raio": 14.0, "solo": SOLO_DESERTO, "construcoes": [["storage_house", 9.0, Vector2(-15, -4), 0.0]], "personagens": []},
		"vila": {"centro": Vector2(0, 60), "raio": 44.0, "solo": SOLO_DESERTO,
			"construcoes": [["alb_casa_a", 0.0, Vector2(-26, 40), 90.0], ["alb_casa_b", 0.0, Vector2(26, 40), -90.0],
				["alb_casa_c", 0.0, Vector2(-26, 66), 90.0], ["alb_casa_a", 0.0, Vector2(26, 66), -90.0], ["alb_mercado", 0.0, Vector2(-12, 14), 0.0]],
			"personagens": [["npc_vivi", 1], ["npc_comida", 1]]},
		"deserto": {"centro": Vector2(-90, 0), "raio": 30.0, "solo": SOLO_DESERTO, "construcoes": [["alb_oasis", 0.0, Vector2(-6, -12), 0.0], ["alb_tumba", 0.0, Vector2(-36, 30), 90.0]], "personagens": []},
		"cassino": {"centro": Vector2(85, -40), "raio": 34.0, "solo": SOLO_DESERTO, "construcoes": [["alb_cassino", 0.0, Vector2(0, -14), 0.0]], "personagens": []},
		"palacio": {"centro": Vector2(0, -130), "raio": 34.0, "solo": SOLO_CALCADA, "construcoes": [["alb_palacio", 0.0, Vector2(0, -6), 0.0], ["alb_muralha", 0.0, Vector2(-34, 10), 90.0], ["alb_muralha", 0.0, Vector2(34, 10), 90.0]], "personagens": []},
	}
	caminhos = [
		[Vector2(0, meia), Vector2(0, 160), Vector2(0, 110), Vector2(0, 60), Vector2(0, -20), Vector2(0, -100)],
		[Vector2(0, 40), Vector2(-45, 20), Vector2(-90, 0)],
		[Vector2(0, 20), Vector2(45, -10), Vector2(85, -40)],
	]
	areas_de_animais = [["gaivota", Vector2(0, 176), Vector2(50, 16), 3]]


func _solo_especial(_l: Vector2) -> int:
	return SOLO_DESERTO
