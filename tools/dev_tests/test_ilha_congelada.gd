extends "res://tools/dev_tests/test_ilha_animais_raros.gd"
## CONGELADA no MAPA REAL (24/12/2026), lote 5 das ilhas de animais. Rodar: TETO_S=590 tools/dev_tests/testar.sh test_ilha_congelada


func dados() -> Dictionary:
	return {"id": "ilha_congelada", "chefes": [["fera_lapahn", Vector3(-6, 0, -40)]],
		"chao": [["chegada (borda oeste)", Vector3(-134, 0, 0)], ["cais", Vector3(0, 0, 126)], ["covil", Vector3(-6, 0, -40)], ["interior", Vector3(50, 0, 30)]],
		"estrada": [Vector2(0, 148), Vector2(0, 126), Vector2(14, 80), Vector2(4, 40), Vector2(-4, -8)]}
