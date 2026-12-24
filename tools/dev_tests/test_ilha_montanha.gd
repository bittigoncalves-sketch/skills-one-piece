extends "res://tools/dev_tests/test_ilha_animais_raros.gd"
## ILHA DA MONTANHA no MAPA REAL (24/12/2026), lote 7 das ilhas de animais. Rodar: TETO_S=590 tools/dev_tests/testar.sh test_ilha_montanha


func dados() -> Dictionary:
	return {"id": "ilha_montanha", "chefes": [["fera_dragao_milenar", Vector3(-4, 0, -26)]],
		"chao": [["chegada (borda oeste)", Vector3(-134, 0, 0)], ["cais", Vector3(0, 0, 126)], ["covil", Vector3(-4, 0, -26)], ["encosta", Vector3(94, 0, -26)]],
		"estrada": [Vector2(0, 150), Vector2(0, 126), Vector2(48, 92), Vector2(88, 40), Vector2(94, -26), Vector2(60, -92), Vector2(-4, -110), Vector2(-66, -84), Vector2(-78, -26), Vector2(-52, 20), Vector2(-14, 12)]}
