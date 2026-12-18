extends "res://tools/mapa_ilha/gerador_de_ilha.gd"
# ============================================================================
#  JAYA — a 15ª parada (11/12/2026, docs/JAYA_PLANO.md). Mangá cap. 218–236. Idempotente.
#
#    "$(./find_godot.sh)" --headless --path . --script tools/mapa_ilha/gerar_ilha_jaya.gd
#    depois: decorar_ilhas.gd -- --so=jaya
#
#  Anexo `mapas/historia/jaya.json`. Sul = o píer; Mock Town no centro-sul; leste = o penhasco/sino de Noland;
#  oeste = a ruína da cidade de ouro; floresta tropical ao norte (a montanha do Cricket).
# ============================================================================


func _configurar() -> void:
	nome = "JAYA"
	prefixo = "jy_"
	base_id = "baseplate_jaya"
	grupo = "ilha_jaya"
	anexo = "jaya.json"
	semente = 1515
	centro = Vector2(9900, 1200)
	meia = 160.0
	recorte = 30.0
	prefixos_chao_externo = ["jy_"]
	costas_fixas = [[Vector2(0, 154), 50.0]]
	morros = [[Vector2(0, -105), 60.0, 22.0], [Vector2(95, -60), 40.0, 16.0]]
	morros_de_mata = 1
	hub = "vila"
	zona_do_cais = "cais"
	zonas = {
		"cais": {"centro": Vector2(0, 128), "raio": 14.0, "construcoes": [["storage_house", 9.0, Vector2(-15, -4), 0.0]], "personagens": []},
		"vila": {"centro": Vector2(0, 50), "raio": 42.0, "solo": SOLO_TERRA,
			"construcoes": [["jy_casa_torta", 0.0, Vector2(-24, 28), 90.0], ["jy_casa_torta", 0.0, Vector2(24, 28), -90.0],
				["jy_casa_torta", 0.0, Vector2(-24, 56), 90.0], ["jy_casa_torta", 0.0, Vector2(24, 56), -90.0], ["jy_bar", 0.0, Vector2(0, 8), 0.0], ["jy_cadafalso", 0.0, Vector2(-14, -4), 0.0], ["jy_cabana", 0.0, Vector2(0, -62), 0.0]],
			"personagens": [["npc_cricket", 1], ["npc_comida", 1]]},
		"ruinas": {"centro": Vector2(-85, -30), "raio": 20.0, "solo": SOLO_TERRA, "construcoes": [["jy_ruina", 0.0, Vector2(-4, -10), 0.0]], "personagens": []},
		"sino": {"centro": Vector2(95, -50), "raio": 18.0, "solo": SOLO_TERRA, "construcoes": [["jy_sino", 0.0, Vector2(4, -8), 0.0]], "personagens": []},
	}
	caminhos = [
		[Vector2(0, meia), Vector2(0, 128), Vector2(0, 90), Vector2(0, 50), Vector2(0, -10), Vector2(0, -60)],
		[Vector2(0, 20), Vector2(-45, -5), Vector2(-85, -30)],
		[Vector2(0, 20), Vector2(50, -20), Vector2(95, -50)],
	]
	areas_de_animais = [["gaivota", Vector2(0, 146), Vector2(50, 16), 3]]
