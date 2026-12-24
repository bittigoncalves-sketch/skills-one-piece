extends "res://tools/dev_tests/test_ilha_animais_raros.gd"
## ILHA ARVORES no MAPA REAL (24/12/2026), lote 6 das ilhas de animais. Rodar: TETO_S=590 tools/dev_tests/testar.sh test_ilha_arvores


func dados() -> Dictionary:
	return {"id": "ilha_arvores", "chefes": [["fera_louva_a_deus", Vector3(-10, 0, -46)]],
		"chao": [["chegada (borda oeste)", Vector3(-166, 0, 0)], ["cais", Vector3(0, 0, 156)], ["covil", Vector3(-10, 0, -46)], ["interior", Vector3(60, 0, 20)]],
		"estrada": [Vector2(0, 180), Vector2(0, 156), Vector2(22, 100), Vector2(6, 62), Vector2(6, 30), Vector2(-8, -20)]}
