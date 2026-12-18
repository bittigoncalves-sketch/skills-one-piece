extends "res://tools/mapa_ilha/gerador_de_ilha.gd"
# ============================================================================
#  LOGUETOWN — a 9ª parada (11/12/2026, docs/LOGUETOWN_PLANO.md). Mangá cap. 96–100. Idempotente.
#
#    "$(./find_godot.sh)" --headless --path . --script tools/mapa_ilha/gerar_ilha_loguetown.gd
#    depois: decorar_ilhas.gd -- --so=loguetown
#
#  Anexo `mapas/historia/loguetown.json`. Sul (+z) = o porto; centro = a praça do cadafalso; oeste = a rua das lojas;
#  leste = a base da Marinha; norte = casario. Construções próprias: `tools/blender/construcoes_loguetown.py` (folhas L1–L2).
# ============================================================================


func _configurar() -> void:
	nome = "LOGUETOWN"
	prefixo = "lg_"
	base_id = "baseplate_loguetown"
	grupo = "ilha_loguetown"
	anexo = "loguetown.json"
	semente = 9601
	centro = Vector2(3050, 1200)
	meia = 160.0
	recorte = 30.0
	costas_fixas = [[Vector2(0, 150), 55.0]]          # o porto, ao sul, não é recortado
	prefixos_chao_externo = ["lg_"]
	morros = [[Vector2(-105, -105), 55.0, 7.0], [Vector2(110, -100), 55.0, 8.0]]
	morros_de_mata = 2
	hub = "praca"
	zona_do_cais = "cais"
	zonas = {
		"cais": {"centro": Vector2(0, 128), "raio": 16.0,
			"construcoes": [["storage_house", 10.0, Vector2(-16, -4), 0.0], ["storage_house", 9.0, Vector2(17, -6), 0.0]], "personagens": []},
		"praca": {"centro": Vector2(0, 0), "raio": 46.0, "solo": SOLO_CALCADA,
			"construcoes": [["lg_cadafalso", 0.0, Vector2(0, -2), 0],
				["lg_fonte", 0.0, Vector2(15, 6), 0],
				["lg_arco", 0.0, Vector2(0, -35), 0],
				["lg_casa_azul", 0.0, Vector2(-16, -33), 0],
				["lg_casa_verde", 0.0, Vector2(16, -33), 0],
				["lg_casa_vermelha", 0.0, Vector2(-28, -31), 0],
				["lg_casa_azul", 0.0, Vector2(28, -31), 0],
				["lg_casa_verde", 0.0, Vector2(-33, -18), 90],
				["lg_casa_azul", 0.0, Vector2(-33, -7), 90],
				["lg_casa_vermelha", 0.0, Vector2(-33, 24), 90],
				["lg_casa_vermelha", 0.0, Vector2(33, -23), -90],
				["lg_casa_verde", 0.0, Vector2(33, 8), -90],
				["lg_casa_azul", 0.0, Vector2(33, 23), -90],
				["lg_casa_vermelha", 0.0, Vector2(-23, 34), 180],
				["lg_casa_verde", 0.0, Vector2(-12, 34), 180],
				["lg_casa_azul", 0.0, Vector2(12, 34), 180],
				["lg_casa_vermelha", 0.0, Vector2(23, 34), 180],
				["lg_poste", 0.0, Vector2(-22, -22), 0],
				["lg_poste", 0.0, Vector2(22, -22), 0],
				["lg_poste", 0.0, Vector2(-22, 22), 0],
				["lg_poste", 0.0, Vector2(22, 22), 0],
				["lg_poste", 0.0, Vector2(-7, 24), 0],
				["lg_poste", 0.0, Vector2(7, 24), 0],
				["lg_poste", 0.0, Vector2(-10, -24), 0],
				["lg_poste", 0.0, Vector2(10, -24), 0],
				["lg_corrente", 0.0, Vector2(-16, -23), 0],
				["lg_corrente", 0.0, Vector2(16, -23), 0],
				["lg_corrente", 0.0, Vector2(-16, 23), 0],
				["lg_corrente", 0.0, Vector2(16, 23), 0]], "personagens": []},
		"lojas": {"centro": Vector2(-70, 8), "raio": 26.0, "solo": SOLO_CALCADA,
			"construcoes": [["lg_loja_espadas", 0.0, Vector2(0, -11), 0],
				["lg_casa_verde", 0.0, Vector2(-14, -11), 0],
				["lg_casa_vermelha", 0.0, Vector2(14, -11), 0],
				["lg_bar_roger", 0.0, Vector2(9, 13), 180],
				["lg_casa_azul", 0.0, Vector2(-8, 13), 180],
				["vila_barraca", 4.0, Vector2(-19, 3), 90.0],
				["lg_poste", 0.0, Vector2(-7, -4), 0],
				["lg_poste", 0.0, Vector2(8, 5), 0]],
			"personagens": [["npc_ipponmatsu", 1], ["npc_comida", 1]]},
		"marinha": {"centro": Vector2(76, -10), "raio": 28.0, "solo": SOLO_CALCADA,
			"construcoes": [["lg_qg_marinha", 0.0, Vector2(12, 0), -90],
				["lg_poste", 0.0, Vector2(-3, -9), 0],
				["lg_poste", 0.0, Vector2(-3, 9), 0],
				["lg_corrente", 0.0, Vector2(-2, -17), 90],
				["lg_corrente", 0.0, Vector2(-2, 17), 90]], "personagens": []},
		"casario": {"centro": Vector2(0, -80), "raio": 24.0,
			"construcoes": [["lg_casa_verde", 0.0, Vector2(-18, -6), 0],
				["lg_casa_azul", 0.0, Vector2(-6, -11), 0],
				["lg_casa_vermelha", 0.0, Vector2(7, -11), 0],
				["lg_casa_verde", 0.0, Vector2(19, -6), 0],
				["lg_poste", 0.0, Vector2(-5, 6), 0],
				["lg_poste", 0.0, Vector2(5, 6), 0]], "personagens": []},
	}
	caminhos = [
		# porto → praça do cadafalso → casario
		[Vector2(0, meia), Vector2(0, 128), Vector2(0, 80), Vector2(0, 40), Vector2(0, 0), Vector2(0, -40), Vector2(0, -80)],
		[Vector2(0, 8), Vector2(-40, 10), Vector2(-70, 8)],                                   # praça → lojas
		[Vector2(0, -6), Vector2(40, -10), Vector2(76, -10)],                                 # praça → base da Marinha
	]
	areas_de_animais = [["gato", Vector2(-50, 30), Vector2(40, 20), 3], ["gaivota", Vector2(0, 140), Vector2(60, 16), 4]]
