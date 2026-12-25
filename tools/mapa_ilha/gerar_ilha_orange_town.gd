extends "res://tools/mapa_ilha/gerador_de_ilha.gd"
# ============================================================================
#  ORANGE TOWN — a 5ª ilha da jornada do Luffy (10/12/2026, docs/ORANGE_TOWN_PLANO.md). Idempotente.
#
#    "$(./find_godot.sh)" --headless --path . --script tools/mapa_ilha/gerar_ilha_orange_town.gd [-- --saida=<caminho>]
#    depois: decorar_ilhas.gd -- --so=orange_town
#
#  Mora num ANEXO do mapa (`mapas/historia/orange_town.json`, ver `MapaArquivo`). Casas (inteiras e bombardeadas), loja e circo são
#  próprios (`tools/blender/construcoes_orange_town.py`, folhas O1–O4 do Codex).
#  Sul (+z) = porto; meio = rua principal e praça; oeste = loja do Chouchou; norte (−z) = o circo do Buggy; nordeste = o canhão.
# ============================================================================


func _configurar() -> void:
	nome = "ORANGE_TOWN"
	prefixo = "ot_"
	base_id = "baseplate_orange_town"
	grupo = "ilha_orange_town"
	anexo = "orange_town.json"
	semente = 2511
	centro = Vector2(3750, -1050)
	meia = 192.0
	recorte = 40.0
	prefixos_chao_externo = ["dawn_", "vila_", "ot_"]
	costas_fixas = [[Vector2(10, 176), 60.0], [Vector2(-192, 0), 50.0]]
	morros = [
		[Vector2(0, -178), 85.0, 8.0], [Vector2(-150, -60), 70.0, 7.0], [Vector2(150, -70), 70.0, 7.0],
		[Vector2(140, 110), 35.0, 3.0],
	]
	morros_de_mata = 3
	hub = "praca"
	zona_do_cais = "cais"
	zonas = {
		"cais": {"centro": Vector2(10, 158), "raio": 14.0,
			"construcoes": [["storage_house", 10.0, Vector2(13, -4), 0.0]],
			"personagens": [["npc_nami_ot", 1]]},
		"praca": {"centro": Vector2(0, 70), "raio": 24.0, "solo": SOLO_CALCADA,
			"construcoes": [["vila_poco", 0.0, Vector2(-9, -4), 0.0], ["ot_casa_sobrado", 0.0, Vector2(-18, -17), 90.0],
				["ot_casa_toldo", 0.0, Vector2(18, -17), -90.0]],
			"personagens": [["npc_boodle", 1]]},
		"loja": {"centro": Vector2(-66, 70), "raio": 15.0,
			"construcoes": [["ot_loja_chouchou", 0.0, Vector2(0, -6), 0.0]],
			"personagens": []},
		"rua_do_porto": {"centro": Vector2(3, 116), "raio": 22.0,
			"construcoes": [["ot_casa_toldo", 0.0, Vector2(-15, -9), 90.0], ["ot_casa_enxaimel", 0.0, Vector2(-15, 8), 90.0],
				["ot_casa_enxaimel", 0.0, Vector2(15, -9), -90.0], ["ot_casa_sobrado", 0.0, Vector2(15, 8), -90.0]],
			"personagens": []},
		"rua_do_circo": {"centro": Vector2(1, -22), "raio": 22.0,
			"construcoes": [["ot_ruina_toldo", 0.0, Vector2(-14, -9), 90.0], ["ot_casa_sobrado", 0.0, Vector2(-14, 9), 90.0],
				["ot_casa_toldo", 0.0, Vector2(15, -9), -90.0], ["ot_ruina_enxaimel", 0.0, Vector2(15, 9), -90.0]],
			"personagens": []},
		"mercado": {"centro": Vector2(60, 90), "raio": 20.0,
			"construcoes": [["vila_barraca", 4.0, Vector2(-10, -10), 90.0], ["vila_barraca", 4.0, Vector2(10, -10), -90.0],
				["village_market", 13.0, Vector2(0, 10), 180.0]],
			"personagens": [["npc_comida", 1], ["npc_ferreiro", 1]]},
		"casas_leste": {"centro": Vector2(52, 26), "raio": 24.0,
			"construcoes": [["ot_casa_toldo", 0.0, Vector2(-9, -11), 0.0], ["ot_casa_enxaimel", 0.0, Vector2(11, -11), 0.0],
				["ot_casa_sobrado", 0.0, Vector2(-9, 12), 180.0], ["ot_casa_enxaimel", 0.0, Vector2(11, 12), 180.0]],
			"personagens": []},
		"casas_oeste": {"centro": Vector2(-52, 20), "raio": 24.0,
			"construcoes": [["ot_ruina_sobrado", 0.0, Vector2(-9, -11), 0.0], ["ot_ruina_toldo", 0.0, Vector2(11, -11), 0.0],
				["ot_casa_enxaimel", 0.0, Vector2(-9, 12), 180.0], ["ot_ruina_enxaimel", 0.0, Vector2(11, 12), 180.0]],
			"personagens": []},
		"circo": {"centro": Vector2(0, -100), "raio": 30.0, "solo": SOLO_TERRA,
			"construcoes": [["ot_circo_buggy", 0.0, Vector2(0, 0), 0.0]],
			"personagens": []},
		"canhao": {"centro": Vector2(66, -66), "raio": 24.0, "solo": SOLO_TERRA,
			"construcoes": [],
			"personagens": []},
	}
	caminhos = [
		# espinha: píer → cais → praça → rua norte → circo
		[Vector2(10, meia), Vector2(10, 158), Vector2(6, 130), Vector2(0, 100), Vector2(0, 70), Vector2(0, 30), Vector2(2, -10),
			Vector2(0, -50), Vector2(0, -78)],
		[Vector2(0, 74), Vector2(-30, 78), Vector2(-50, 78), Vector2(-66, 76)],            # praça → loja
		[Vector2(0, 76), Vector2(28, 84), Vector2(60, 90)],                                # praça → mercado
		[Vector2(0, 30), Vector2(26, 27), Vector2(52, 26)],                                # rua → casas do leste
		[Vector2(0, 26), Vector2(-26, 22), Vector2(-52, 20)],                              # rua → casas do oeste
		[Vector2(0, -50), Vector2(30, -62), Vector2(52, -66), Vector2(62, -66)],           # rua → canhão
		[Vector2(-188, 0), Vector2(-130, 18), Vector2(-92, 62), Vector2(-80, 82), Vector2(-66, 76)],         # chegada oeste → loja
	]
	areas_de_animais = [
		["gato", Vector2(-30, 55), Vector2(50, 30), 2], ["gaivota", Vector2(10, 165), Vector2(40, 24), 3],
		["coelho", Vector2(-120, -40), Vector2(50, 40), 3], ["cervo", Vector2(120, -50), Vector2(50, 40), 2],
	]


func _modelos_proprios() -> Array:
	return []
