extends "res://tools/dev_tests/test_ilha_animais_raros.gd"
## TUNDRA no MAPA REAL (24/12/2026), lote 5 das ilhas de animais. Rodar: TETO_S=590 tools/dev_tests/testar.sh test_ilha_tundra


func dados() -> Dictionary:
	return {"id": "ilha_tundra", "chefes": [["fera_white_walkie", Vector3(18, 0, -34)]],
		"chao": [["chegada (borda oeste)", Vector3(-134, 0, 0)], ["cais", Vector3(0, 0, 126)], ["covil", Vector3(18, 0, -34)], ["interior", Vector3(50, 0, 30)]],
		"estrada": [Vector2(0, 148), Vector2(0, 126), Vector2(-14, 66), Vector2(8, 16), Vector2(15, -10)]}
