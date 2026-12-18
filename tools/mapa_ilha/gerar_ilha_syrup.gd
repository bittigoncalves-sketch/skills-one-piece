extends "res://tools/mapa_ilha/gerador_de_ilha.gd"
# ============================================================================
#  VILA SYRUP — a 6ª ilha da jornada do Luffy (10/12/2026, docs/SYRUP_VILLAGE_PLANO.md). Idempotente.
#
#    "$(./find_godot.sh)" --headless --path . --script tools/mapa_ilha/gerar_ilha_syrup.gd
#    depois: decorar_ilhas.gd -- --so=syrup
#
#  Anexo `mapas/historia/syrup_village.json`. Mansão, portão, cerca e casas próprias (`tools/blender/construcoes_syrup.py`, folhas S1–S2).
#  Norte (−z) = a praia da batalha e a LADEIRA entre dois morros; meio = a vila; noroeste = a mansão da Kaya; sul = o porto (Going Merry).
# ============================================================================


func _configurar() -> void:
	nome = "SYRUP"
	prefixo = "sy_"
	base_id = "baseplate_syrup"
	grupo = "ilha_syrup"
	anexo = "syrup_village.json"
	semente = 2641
	centro = Vector2(4420, -1050)
	meia = 224.0
	recorte = 40.0
	prefixos_chao_externo = ["dawn_", "vila_", "ot_", "sy_"]
	costas_fixas = [[Vector2(0, -214), 55.0], [Vector2(20, 208), 60.0]]
	morros = [
		[Vector2(-108, -160), 60.0, 9.0], [Vector2(108, -160), 60.0, 9.0],      # mata dos dois lados do desfiladeiro
		[Vector2(-170, 40), 80.0, 9.0], [Vector2(165, -30), 85.0, 10.0], [Vector2(150, 140), 45.0, 4.0],
	]
	morros_de_mata = 4
	hub = "vila"
	zona_do_cais = "cais"
	zonas = {
		"cais": {"centro": Vector2(20, 188), "raio": 16.0,
			"construcoes": [["storage_house", 10.0, Vector2(15, -5), 0.0], ["sy_casa_pescador", 0.0, Vector2(-17, -6), 0.0]], "personagens": []},
		"vila": {"centro": Vector2(0, 80), "raio": 26.0, "solo": SOLO_CALCADA,
			"construcoes": [["vila_poco", 0.0, Vector2(-8, -3), 0.0], ["sy_casa_azul", 0.0, Vector2(-20, -18), 90.0],
				["sy_casa_verde", 0.0, Vector2(22, -30), -90.0], ["sy_casa_verde", 0.0, Vector2(-20, 12), 90.0],
				["sy_casa_azul", 0.0, Vector2(20, 12), -90.0]],
			"personagens": [["npc_usopp", 1], ["npc_comida", 1]]},
		"casas_leste": {"centro": Vector2(66, 54), "raio": 24.0,
			"construcoes": [["sy_casa_verde", 0.0, Vector2(-9, -11), 0.0], ["sy_casa_pescador", 0.0, Vector2(11, -11), 0.0],
				["sy_casa_azul", 0.0, Vector2(2, 12), 180.0]], "personagens": []},
		"mercado": {"centro": Vector2(-62, 112), "raio": 20.0,
			"construcoes": [["vila_barraca", 4.0, Vector2(-8, -8), 90.0], ["vila_barraca", 4.0, Vector2(8, -8), -90.0],
				["village_market", 13.0, Vector2(0, 14), 180.0]],
			"personagens": [["npc_ferreiro", 1]]},
		# a mansão no fundo (oeste), o jardim da luta no meio, o portão na estrada (leste); cerca em volta
		"mansao": {"centro": Vector2(-106, -34), "raio": 36.0, "solo": SOLO_TERRA,
			"construcoes": [["sy_mansao_kaya", 0.0, Vector2(-20, 0), 90.0], ["sy_portao", 0.0, Vector2(28, 0), 90.0],
				["sy_cerca", 0.0, Vector2(-24, -21), 0.0],
				["sy_cerca", 0.0, Vector2(-24, 21), 0.0],
				["sy_cerca", 0.0, Vector2(-16, -21), 0.0],
				["sy_cerca", 0.0, Vector2(-16, 21), 0.0],
				["sy_cerca", 0.0, Vector2(-8, -21), 0.0],
				["sy_cerca", 0.0, Vector2(-8, 21), 0.0],
				["sy_cerca", 0.0, Vector2(0, -21), 0.0],
				["sy_cerca", 0.0, Vector2(0, 21), 0.0],
				["sy_cerca", 0.0, Vector2(8, -21), 0.0],
				["sy_cerca", 0.0, Vector2(8, 21), 0.0],
				["sy_cerca", 0.0, Vector2(16, -21), 0.0],
				["sy_cerca", 0.0, Vector2(16, 21), 0.0],
				["sy_cerca", 0.0, Vector2(24, -21), 0.0],
				["sy_cerca", 0.0, Vector2(24, 21), 0.0],
				["sy_cerca", 0.0, Vector2(-31, -16), 90.0],
				["sy_cerca", 0.0, Vector2(-31, -8), 90.0],
				["sy_cerca", 0.0, Vector2(-31, 0), 90.0],
				["sy_cerca", 0.0, Vector2(-31, 8), 90.0],
				["sy_cerca", 0.0, Vector2(-31, 16), 90.0],
				["sy_cerca", 0.0, Vector2(28, -16), 90.0],
				["sy_cerca", 0.0, Vector2(28, -8), 90.0],
				["sy_cerca", 0.0, Vector2(28, 8), 90.0],
				["sy_cerca", 0.0, Vector2(28, 16), 90.0]],
			"personagens": [["npc_kaya", 1], ["npc_merry", 1]]},
		"praia_norte": {"centro": Vector2(0, -198), "raio": 12.0, "construcoes": [], "personagens": []},
		"alto_da_ladeira": {"centro": Vector2(0, -112), "raio": 14.0, "solo": SOLO_TERRA, "construcoes": [], "personagens": []},
	}
	caminhos = [
		# porto → vila → alto da ladeira → praia norte
		[Vector2(20, meia), Vector2(20, 188), Vector2(10, 150), Vector2(0, 110), Vector2(0, 80), Vector2(0, 40), Vector2(4, -20),
			Vector2(0, -70), Vector2(0, -116), Vector2(0, -150), Vector2(0, -196)],
		[Vector2(0, 62), Vector2(34, 58), Vector2(66, 54)],                                  # vila → casas do leste
		[Vector2(0, 96), Vector2(-32, 108), Vector2(-62, 112)],                              # vila → mercado
		[Vector2(4, -20), Vector2(-40, -30), Vector2(-76, -34), Vector2(-106, -34)],         # estrada da mansão
	]
	areas_de_animais = [
		["gato", Vector2(-30, 60), Vector2(50, 30), 2], ["gaivota", Vector2(0, -200), Vector2(60, 24), 3],
		["coelho", Vector2(-140, 70), Vector2(50, 40), 3], ["cervo", Vector2(130, 30), Vector2(50, 50), 3],
	]


## A LADEIRA da batalha: a rampa sobe 9 m da praia norte (z −186) ao alto (z −126) entre dois paredões, e desce suave rumo à vila.
const ALTO := 9.0
const PAREDAO := 8.0


func _altura_extra(l: Vector2) -> float:
	var x := absf(l.x)
	var rampa := ALTO * smoothstep(-186.0, -126.0, l.y) * (1.0 - smoothstep(-100.0, -46.0, l.y))
	rampa *= 1.0 - smoothstep(48.0, 92.0, x)
	var paredao := PAREDAO * smoothstep(11.0, 17.0, x) * (1.0 - smoothstep(40.0, 66.0, x))
	paredao *= smoothstep(-208.0, -184.0, l.y) * (1.0 - smoothstep(-132.0, -112.0, l.y))
	return rampa + paredao
