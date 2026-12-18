extends "res://tools/mapa_ilha/gerador_de_ilha.gd"
# ============================================================================
#  AMAZON LILY — a 21ª parada (11/12/2026, docs/AMAZON_LILY_PLANO.md). Mangá cap. 514–524. Idempotente.
#
#    "$(./find_godot.sh)" --headless --path . --script tools/mapa_ilha/gerar_ilha_amazon_lily.gd
#    depois: decorar_ilhas.gd -- --so=amazon_lily
#
#  Anexo `mapas/historia/amazon_lily.json`. Sul = o píer; Mock Town no centro-sul; leste = o penhasco/sino de Noland;
#  oeste = a ruína da cidade de ouro; floresta tropical ao norte (a montanha do Cricket).
# ============================================================================


func _configurar() -> void:
	nome = "AMAZON LILY"
	prefixo = "am_"
	base_id = "baseplate_amazon_lily"
	grupo = "ilha_amazon_lily"
	anexo = "amazon_lily.json"
	semente = 2121
	centro = Vector2(14700, 1200)
	meia = 160.0
	recorte = 30.0
	prefixos_chao_externo = ["am_"]
	costas_fixas = [[Vector2(0, 154), 50.0]]
	morros = [[Vector2(0, -105), 60.0, 22.0], [Vector2(95, -60), 40.0, 16.0]]
	morros_de_mata = 1
	hub = "vila"
	zona_do_cais = "cais"
	zonas = {
		"cais": {"centro": Vector2(0, 128), "raio": 14.0, "construcoes": [["storage_house", 9.0, Vector2(-15, -4), 0.0]], "personagens": []},
		"arena": {"centro": Vector2(0, 100), "raio": 30.0, "construcoes": [["am_arena", 0.0, Vector2(0, 0), 0.0]], "personagens": []},
		"vila": {"centro": Vector2(0, 50), "raio": 42.0,
			"construcoes": [["am_cabana", 0.0, Vector2(-32, 30), 90.0], ["am_cabana", 0.0, Vector2(32, 30), -90.0],
				["am_cabana", 0.0, Vector2(-32, 58), 90.0], ["am_cabana", 0.0, Vector2(32, 58), -90.0]],
			"personagens": [["npc_comida", 1]]},
		"tribunal": {"centro": Vector2(-85, -30), "raio": 26.0, "construcoes": [["am_arvore", 0.0, Vector2(0, 0), 0.0], ["am_arvore", 0.0, Vector2(-22, 14), 0.0], ["am_cabana", 0.0, Vector2(20, 12), 0.0]], "personagens": []},
		"torre": {"centro": Vector2(95, -50), "raio": 30.0, "construcoes": [["am_palacio", 0.0, Vector2(0, 0), 0.0]], "personagens": []},
	}
	caminhos = [
		[Vector2(0, meia), Vector2(0, 128), Vector2(0, 90), Vector2(0, 50), Vector2(0, -10), Vector2(0, -60)],
		[Vector2(0, 20), Vector2(-45, -5), Vector2(-85, -30)],
		[Vector2(0, 20), Vector2(50, -20), Vector2(95, -50)],
	]
	areas_de_animais = [["gaivota", Vector2(0, 146), Vector2(50, 16), 3]]


func _solo_especial(_l: Vector2) -> int:
	return -1      # solo natural: terra e raízes (docs/AMAZON_LILY_PLANO.md)

