extends "res://tools/mapa_ilha/gerador_de_ilha.gd"
# ============================================================================
#  WHISKEY PEAK — a 11ª parada (11/12/2026, docs/WHISKEY_PEAK_PLANO.md). Mangá cap. 106–114. Idempotente.
#
#    "$(./find_godot.sh)" --headless --path . --script tools/mapa_ilha/gerar_ilha_whiskey_peak.gd
#    depois: decorar_ilhas.gd -- --so=whiskey_peak
#
#  Anexo `mapas/historia/whiskey_peak.json`. Sul = o porto; centro = a rua da festa; norte = os morros-cacto.
# ============================================================================


func _configurar() -> void:
	nome = "WHISKEY_PEAK"
	prefixo = "wp_"
	base_id = "baseplate_whiskey_peak"
	grupo = "ilha_whiskey_peak"
	anexo = "whiskey_peak.json"
	semente = 1106
	centro = Vector2(6700, 1200)
	meia = 144.0
	recorte = 30.0
	prefixos_chao_externo = ["wp_"]
	costas_fixas = [[Vector2(0, 138), 50.0]]
	morros = [[Vector2(-90, -95), 55.0, 14.0], [Vector2(0, -110), 50.0, 18.0], [Vector2(90, -95), 55.0, 14.0]]
	morros_de_mata = 0
	hub = "rua"
	zona_do_cais = "cais"
	zonas = {
		"cais": {"centro": Vector2(0, 112), "raio": 14.0, "construcoes": [["storage_house", 9.0, Vector2(-15, -4), 0.0]], "personagens": []},
		"rua": {"centro": Vector2(0, 10), "raio": 54.0, "solo": SOLO_TERRA,
			"construcoes": [["wp_saloon", 0.0, Vector2(0, -48), 0],
				["wp_igreja", 0.0, Vector2(30, -46), 0],
				["wp_casa", 0.0, Vector2(-22, -30), 90],
				["wp_casa_tabua", 0.0, Vector2(22, -30), -90],
				["wp_casa_tabua", 0.0, Vector2(-22, -14), 90],
				["wp_casa", 0.0, Vector2(22, -14), -90],
				["wp_casa", 0.0, Vector2(-22, 2), 90],
				["wp_casa_tabua", 0.0, Vector2(22, 2), -90],
				["wp_casa_tabua", 0.0, Vector2(-22, 18), 90],
				["wp_casa", 0.0, Vector2(22, 18), -90],
				["wp_mesa", 0.0, Vector2(-10, 2), 0],
				["wp_mesa", 0.0, Vector2(10, 2), 0],
				["wp_mesa", 0.0, Vector2(-10, 16), 0],
				["wp_mesa", 0.0, Vector2(10, 16), 0],
				["wp_mesa", 0.0, Vector2(-10, 30), 0],
				["wp_mesa", 0.0, Vector2(10, 30), 0]],
			"personagens": [["npc_igaram", 1], ["npc_vivi", 1], ["npc_comida", 1]]},
	}
	caminhos = [[Vector2(0, meia), Vector2(0, 112), Vector2(0, 60), Vector2(0, 10), Vector2(0, -40), Vector2(0, -60)]]
	areas_de_animais = [["gaivota", Vector2(0, 130), Vector2(50, 16), 3]]


func _modelos_proprios() -> Array:
	return ["wp_cacto"]


## Os três morros-cacto atrás da cidade: peças postas à mão (o pé enterrado nos morros do relevo, sem achatar o terreno).
func _pecas_proprias(bib: BibliotecaDeModelos, _novas: Array[Dictionary]) -> Array[Dictionary]:
	var t := bib.tamanho_padrao("wp_cacto")
	var lista: Array[Dictionary] = []
	for d: Array in [[0.0, -112.0, 0.0], [-88.0, -92.0, 180.0], [88.0, -94.0, 0.0]]:
		lista.append({"id": "%scacto_%d" % [prefixo, lista.size()], "tipo": "modelo", "modelo": "wp_cacto", "grupo": prefixo + "construcoes",
			"posicao": Vector3(centro.x + float(d[0]), -3.0 + t.y * 0.5, centro.y + float(d[1])), "rotacao_graus": Vector3(0, float(d[2]), 0),
			"tamanho": t, "cor": Color.WHITE, "material": "liso", "grade_celula": 4.0, "colisao": true})
	return lista
