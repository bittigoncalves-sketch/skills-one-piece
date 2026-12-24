extends "res://tools/dev_tests/captura_ilha_ninho.gd"
## FOTOS da Ilha do Cânion. SOP_FOTO=<pasta> SOP_CAPTURA=captura_ilha_canion flock /tmp/sop_godot.lock bash tools/dev_tests/run_captura_npcs.sh


func lugares() -> Array:
	return [["fera_triceratops", "ilha_canion", Vector3(5650, 0, -622)]]


func cenas() -> Dictionary:
	return {"nome": "canion", "de": Vector3(5610, 48, -430), "para": Vector3(5650, 3, -600), "boss": Vector3(5642, 5, -628), "golpes": [["chifrada", "aviso", 0.7, 6.0], ["pisao", "aviso", 0.8, 6.0], ["investida", "corrida", 0.35, 16.0]]}
