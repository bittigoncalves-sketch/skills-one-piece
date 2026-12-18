extends "res://tools/mapa_ilha/gerador_de_ilha.gd"
# ============================================================================
#  DRUM ISLAND — a 13ª parada (11/12/2026, docs/DRUM_PLANO.md). Mangá cap. 130–154. Idempotente.
#
#    "$(./find_godot.sh)" --headless --path . --script tools/mapa_ilha/gerar_ilha_drum.gd
#    depois: decorar_ilhas.gd -- --so=drum
#
#  Anexo `mapas/historia/drum.json`, TODA em neve (solo `neve`, 11/12/2026). Sul = o píer; centro = a vila; norte = a montanha
#  com o castelo no topo; oeste = a cerejeira do Hiriluk.
# ============================================================================


func _configurar() -> void:
	nome = "DRUM"
	prefixo = "drm_"
	base_id = "baseplate_drum"
	grupo = "ilha_drum"
	anexo = "drum.json"
	semente = 1308
	centro = Vector2(8300, 1200)
	meia = 160.0
	recorte = 30.0
	prefixos_chao_externo = ["drm_"]
	costas_fixas = [[Vector2(0, 154), 50.0]]
	morros = [[Vector2(0, -105), 70.0, 34.0], [Vector2(-95, -40), 45.0, 18.0]]
	morros_de_mata = 0
	hub = "vila"
	zona_do_cais = "cais"
	zonas = {
		"cais": {"centro": Vector2(0, 128), "raio": 14.0, "solo": SOLO_NEVE, "construcoes": [["storage_house", 9.0, Vector2(-15, -4), 0.0]], "personagens": []},
		"vila": {"centro": Vector2(0, 40), "raio": 40.0, "solo": SOLO_NEVE,
			"construcoes": [["drm_casa", 0.0, Vector2(-24, 6), 90.0], ["drm_casa", 0.0, Vector2(24, 6), -90.0],
				["drm_casa", 0.0, Vector2(-24, 34), 90.0], ["drm_casa", 0.0, Vector2(24, 34), -90.0], ["drm_igreja", 0.0, Vector2(-30, 60), 90.0]],
			"personagens": [["npc_vivi", 1], ["npc_comida", 1]]},
		"castelo": {"centro": Vector2(0, -95), "raio": 24.0, "solo": SOLO_NEVE, "construcoes": [], "personagens": []},
		"cerejeira": {"centro": Vector2(-95, -40), "raio": 16.0, "solo": SOLO_NEVE, "construcoes": [], "personagens": []},
	}
	caminhos = [
		[Vector2(0, meia), Vector2(0, 128), Vector2(0, 80), Vector2(0, 40), Vector2(0, -10), Vector2(0, -60), Vector2(0, -88)],
		[Vector2(0, 0), Vector2(-50, -20), Vector2(-95, -40)],
	]
	areas_de_animais = [["gaivota", Vector2(0, 146), Vector2(50, 16), 3]]


func _solo_especial(_l: Vector2) -> int:
	return SOLO_NEVE


func _modelos_proprios() -> Array:
	return ["drm_castelo", "drm_sakura"]


## O Castelo de Drum no alto da montanha e a cerejeira do Hiriluk (peças postas à mão, pé na altura do relevo).
func _pecas_proprias(bib: BibliotecaDeModelos, _novas: Array[Dictionary]) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for d: Array in [["drm_castelo", Vector2(0, -100), 0.0], ["drm_sakura", Vector2(-95, -40), 0.0]]:
		var m: String = d[0]
		var l: Vector2 = d[1]
		var t := bib.tamanho_padrao(m)
		lista.append({"id": "%s%s" % [prefixo, m.trim_prefix("drm_")], "tipo": "modelo", "modelo": m, "grupo": prefixo + "construcoes",
			"posicao": Vector3(centro.x + l.x, _altura_da_grade(l) - 0.6 + t.y * 0.5, centro.y + l.y), "rotacao_graus": Vector3(0, float(d[2]), 0),
			"tamanho": t, "cor": Color.WHITE, "material": "liso", "grade_celula": 4.0, "colisao": true})
	return lista
