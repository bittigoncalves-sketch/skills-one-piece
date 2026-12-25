extends "res://tools/dev_tests/test_ilha_animais_raros.gd"
## ILHA DESERTO no MAPA REAL (24/12/2026), lote 6 das ilhas de animais. Rodar: TETO_S=590 tools/dev_tests/testar.sh test_ilha_deserto


func dados() -> Dictionary:
	return {"id": "ilha_deserto", "chefes": [["fera_escorpiao", Vector3(12, 0, -52)]],
		"chao": [["chegada (borda oeste)", Vector3(-166, 0, 0)], ["cais", Vector3(0, 0, 156)], ["covil", Vector3(12, 0, -52)], ["interior", Vector3(50, 0, 40)]],
		"estrada": [Vector2(0, 180), Vector2(0, 156), Vector2(-20, 92), Vector2(-18, 40), Vector2(6, -22)]}
