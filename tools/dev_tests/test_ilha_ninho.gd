extends "res://tools/dev_tests/test_ilha_animais_raros.gd"
## ILHA DO NINHO no MAPA REAL (24/12/2026): mini ilha do pássaro gigante. Rodar: TETO_S=590 tools/dev_tests/testar.sh test_ilha_ninho


func dados() -> Dictionary:
	return {"id": "ilha_ninho", "chefes": [["fera_passaro_gigante", Vector3(-8, 0, -16)]],
		"chao": [["chegada (borda oeste)", Vector3(-44, 0, 0)], ["cais", Vector3(0, 0, 42)], ["arena", Vector3(-8, 0, -16)], ["ninho", Vector3(35, 0, -27)]],
		"estrada": [Vector2(0, 58), Vector2(0, 42), Vector2(-3, 22), Vector2(-8, 4)]}
