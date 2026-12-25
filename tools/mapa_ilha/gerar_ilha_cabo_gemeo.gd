extends "res://tools/mapa_ilha/gerador_de_ilha.gd"
# ============================================================================
#  CABO GÊMEO — a 10ª parada, entrada da Grand Line (11/12/2026, docs/CABO_GEMEO_PLANO.md). Mangá cap. 101–105. Idempotente.
#
#    "$(./find_godot.sh)" --headless --path . --script tools/mapa_ilha/gerar_ilha_cabo_gemeo.gd
#    depois: decorar_ilhas.gd -- --so=cabo_gemeo
#
#  Anexo `mapas/historia/cabo_gemeo.json`. Norte (−z) = o paredão da Reverse Mountain; oeste = o farol do Crocus; leste = a costa
#  onde a Laboon bate a cabeça; sul = o píer.
# ============================================================================


func _configurar() -> void:
	nome = "CABO_GEMEO"
	prefixo = "cg_"
	base_id = "baseplate_cabo_gemeo"
	grupo = "ilha_cabo_gemeo"
	anexo = "cabo_gemeo.json"
	semente = 1051
	centro = Vector2(5900, 1200)
	meia = 128.0
	recorte = 30.0
	prefixos_chao_externo = ["cg_"]
	costas_fixas = [[Vector2(0, 122), 45.0], [Vector2(122, 0), 45.0]]
	morros = [[Vector2(-80, -85), 55.0, 12.0], [Vector2(75, -90), 50.0, 10.0]]
	morros_de_mata = 0
	hub = "cabo"
	zona_do_cais = "cais"
	zonas = {
		"cais": {"centro": Vector2(0, 96), "raio": 14.0, "construcoes": [["storage_house", 9.0, Vector2(-15, -4), 0.0]], "personagens": []},
		"cabo": {"centro": Vector2(0, 0), "raio": 30.0, "construcoes": [], "personagens": []},
		"farol": {"centro": Vector2(-52, 6), "raio": 24.0, "solo": SOLO_TERRA, "construcoes": [["cg_farol", 0.0, Vector2(-12, -20), 0.0]],
			"personagens": [["npc_crocus", 1]]},
		"costa_leste": {"centro": Vector2(92, 0), "raio": 18.0, "construcoes": [], "personagens": []},
	}
	caminhos = [
		[Vector2(0, meia), Vector2(0, 96), Vector2(0, 50), Vector2(0, 0)],
		[Vector2(0, 0), Vector2(-30, 2), Vector2(-52, 6)],
		[Vector2(0, 0), Vector2(48, 2), Vector2(92, 0)],
	]
	areas_de_animais = [["gaivota", Vector2(60, 40), Vector2(40, 30), 5]]


func _modelos_proprios() -> Array:
	return ["cg_montanha"]


## A Reverse Mountain fica ALÉM da borda norte da placa (o pé dentro do mar): peça posta à mão, sem assentar no relevo.
func _pecas_proprias(bib: BibliotecaDeModelos, _novas: Array[Dictionary]) -> Array[Dictionary]:
	var t := bib.tamanho_padrao("cg_montanha")
	return [{"id": prefixo + "reverse_mountain", "tipo": "modelo", "modelo": "cg_montanha", "grupo": prefixo + "construcoes",
		"posicao": Vector3(centro.x, -5.0 + t.y * 0.5, centro.y - meia - 20.0), "rotacao_graus": Vector3.ZERO,
		"tamanho": t, "cor": Color.WHITE, "material": "liso", "grade_celula": 4.0, "colisao": true}]
