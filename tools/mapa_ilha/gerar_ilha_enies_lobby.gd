extends "res://tools/mapa_ilha/gerador_de_ilha.gd"
# ============================================================================
#  ENIES LOBBY — a 18ª parada (11/12/2026, docs/ENIES_LOBBY_PLANO.md). Mangá cap. 375–430. Idempotente.
#
#    "$(./find_godot.sh)" --headless --path . --script tools/mapa_ilha/gerar_ilha_enies_lobby.gd
#    depois: decorar_ilhas.gd -- --so=enies_lobby
#
#  Anexo `mapas/historia/enies_lobby.json`. Sul = o píer; Mock Town no centro-sul; leste = o penhasco/sino de Noland;
#  oeste = a ruína da cidade de ouro; floresta tropical ao norte (a montanha do Cricket).
# ============================================================================


func _configurar() -> void:
	nome = "ENIES LOBBY"
	prefixo = "el_"
	base_id = "baseplate_enies_lobby"
	grupo = "ilha_enies_lobby"
	anexo = "enies_lobby.json"
	semente = 1818
	centro = Vector2(12300, 1200)
	meia = 160.0
	recorte = 30.0
	prefixos_chao_externo = ["el_"]
	costas_fixas = [[Vector2(0, 154), 50.0]]
	morros = [[Vector2(0, -105), 60.0, 22.0], [Vector2(95, -60), 40.0, 16.0]]
	morros_de_mata = 1
	hub = "vila"
	zona_do_cais = "cais"
	zonas = {
		"cais": {"centro": Vector2(0, 128), "raio": 14.0, "construcoes": [["storage_house", 9.0, Vector2(-15, -4), 0.0], ["el_portao", 0.0, Vector2(0, -16), 0.0]], "personagens": []},
		"ponte": {"centro": Vector2(0, 100), "raio": 4.0, "construcoes": [["el_ponte", 0.0, Vector2(0, 0), 0.0]], "personagens": []},
		"vila": {"centro": Vector2(0, 50), "raio": 42.0, "solo": SOLO_CALCADA,
			"construcoes": [["wt_praca", 0.0, Vector2(0, -6), 0.0], ["wt_casa_azul", 0.0, Vector2(-32, 30), 90.0], ["wt_casa_rosa", 0.0, Vector2(32, 30), -90.0],
				["wt_casa_rosa", 0.0, Vector2(-32, 58), 90.0], ["wt_casa_azul", 0.0, Vector2(32, 58), -90.0]],
			"personagens": [["npc_comida", 1]]},
		"tribunal": {"centro": Vector2(-85, -30), "raio": 26.0, "solo": SOLO_CALCADA, "construcoes": [["el_tribunal", 0.0, Vector2(0, 0), 0.0]], "personagens": []},
		"torre": {"centro": Vector2(95, -50), "raio": 34.0, "solo": SOLO_CALCADA, "construcoes": [["el_torre", 0.0, Vector2(0, 0), 0.0]], "personagens": []},
	}
	caminhos = [
		[Vector2(0, meia), Vector2(0, 128), Vector2(0, 90), Vector2(0, 50), Vector2(0, -10), Vector2(0, -60)],
		[Vector2(0, 20), Vector2(-45, -5), Vector2(-85, -30)],
		[Vector2(0, 20), Vector2(50, -20), Vector2(95, -50)],
	]
	areas_de_animais = [["gaivota", Vector2(0, 146), Vector2(50, 16), 3]]


func _solo_especial(_l: Vector2) -> int:
	return SOLO_CALCADA      # fortaleza de pedra (docs/ENIES_LOBBY_PLANO.md)


## Fosso de água entre a vila e o cais (a "cachoeira" da fortaleza, versão linear); a ponte el_ponte o atravessa em x = 0.
func _e_canal(l: Vector2) -> bool:
	return absf(l.y - 100.0) < 5.0


func _altura_extra(l: Vector2) -> float:
	return -7.0 if _e_canal(l) else 0.0
