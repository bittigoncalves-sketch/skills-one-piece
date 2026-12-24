extends "res://tools/dev_tests/test_ilha_animais_raros.gd"
## ILHA GIGANTE no MAPA REAL (24/12/2026), lote 7 das ilhas de animais. Rodar: TETO_S=590 tools/dev_tests/testar.sh test_ilha_gigante


func dados() -> Dictionary:
	return {"id": "ilha_gigante", "chefes": [["fera_tiranossauro", Vector3(-20, 0, -70)]],
		"chao": [["chegada (borda oeste)", Vector3(-294, 0, 0)], ["cais", Vector3(0, 0, 284)], ["covil", Vector3(-20, 0, -70)], ["ossada", Vector3(34, 0, 120)]],
		"estrada": [Vector2(0, 310), Vector2(0, 284), Vector2(-30, 220), Vector2(24, 160), Vector2(30, 104), Vector2(-34, 40), Vector2(-24, -38)]}
