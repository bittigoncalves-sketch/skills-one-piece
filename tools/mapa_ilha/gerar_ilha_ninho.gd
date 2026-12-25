extends "res://tools/mapa_ilha/gerador_de_ilha.gd"
# ============================================================================
#  ILHA DO NINHO (24/12/2026, docs/PLANO_ILHAS_DE_ANIMAIS_GIGANTES.md §3, lote 4). MINI ilha de 128 m: o pássaro gigante que levou o Luffy no bico até
#  Orange Town (mangá cap. 8). A ilha e o ninho são ADAPTAÇÃO nossa. Secundária: fora da JORNADA. Idempotente.
#
#    tools/dev_tests/godot_seguro.sh -s res://tools/mapa_ilha/gerar_ilha_ninho.gd
#    depois: tools/dev_tests/godot_seguro.sh -s res://tools/mapa_ilha/decorar_ilhas.gd -- --so=ninho
#
#  Sul = o píer e o trio do cais; centro-norte = a arena do pássaro, limpa; nordeste = o morro do ninho, marco visto do mar.
# ============================================================================
const ARENA := Vector2(-8, -16)
const NINHO := Vector2(35, -27)


## A arena usa SOLO_ESTRADA: o SOLO_TERRA sai do mesmo verde da grama (decisão do dono em `RelevoEmBlocos.COR_DOS_SOLOS`), com capim por cima do vermelho.
func _configurar() -> void:
	nome = "NINHO"
	prefixo = "nin_"
	base_id = "baseplate_ninho"
	grupo = "ilha_ninho"
	anexo = "ilhas_de_animais.json"
	semente = 808
	centro = Vector2(4300, 300)
	meia = 64.0
	recorte = 7.0
	largura_trilha = 2.2
	costas_fixas = [[Vector2(0, 60), 30.0], [Vector2(-60, 0), 26.0]]
	morros = [[NINHO, 24.0, 15.0]]
	hub = "arena"
	zona_do_cais = "cais"
	zonas = {
		"cais": {"centro": Vector2(0, 42), "raio": 8.0, "construcoes": [["vila_placa", 0.0, Vector2(7, 4), 180.0]], "personagens": []},
		"arena": {"centro": ARENA, "raio": 20.0, "solo": SOLO_ESTRADA, "construcoes": [["large_bone", 2.2, Vector2(-20, -8), 40.0], ["skull", 1.3, Vector2(-19, 9), 120.0]], "personagens": []},
		"ninho": {"centro": NINHO, "raio": 7.0, "solo": SOLO_ESTRADA, "construcoes": [["ninho_gigante", 10.5, Vector2(0, 0), 20.0]], "personagens": []},
	}
	caminhos = [[Vector2(0, meia), Vector2(0, 42), Vector2(-3, 22), Vector2(-8, 4)]]
	areas_de_animais = [["gaivota", Vector2(0, 50), Vector2(40, 12), 2]]


## A área do chefe é a arena: ele não sai dela.
func _pecas_proprias(_bib: BibliotecaDeModelos, _novas: Array[Dictionary]) -> Array[Dictionary]:
	return [{"id": prefixo + "chefe_passaro_gigante", "tipo": "area_animais", "grupo": prefixo + "animais", "especie": "fera_passaro_gigante", "quantidade": 1,
		"posicao": Vector3(centro.x + ARENA.x, _chao(ARENA) + 3.0, centro.y + ARENA.y), "rotacao_graus": Vector3.ZERO,
		"tamanho": Vector3(38, 6.8, 36), "cor": Color("#f04040"), "material": "liso", "colisao": false}]


func _modelos_proprios() -> Array:
	return ["fera_passaro_gigante", "ninho_gigante"]
