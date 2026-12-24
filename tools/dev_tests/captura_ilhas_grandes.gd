extends "res://tools/dev_tests/captura_ilha_ninho.gd"
## FOTOS da Montanha e da Ilha Gigante (SOP_ILHA=montanha|gigante). SOP_FOTO=<pasta> SOP_CAPTURA=captura_ilhas_grandes flock /tmp/sop_godot.lock bash tools/dev_tests/run_captura_npcs.sh
var monte := OS.get_environment("SOP_ILHA") != "gigante"


func lugares() -> Array:
	return [["fera_dragao_milenar", "ilha_montanha", Vector3(4246, 0, 874)]] if monte else [["fera_tiranossauro", "ilha_gigante", Vector3(1080, 0, -1020)]]


func cenas() -> Dictionary:
	if monte:
		return {"nome": "montanha", "de": Vector3(4300, 58, 1085), "para": Vector3(4248, 18, 880), "boss": Vector3(4246, 30, 868),
			"golpes": [["cauda", "aviso", 0.9, 8.0], ["mergulho", "aviso", 0.75, 14.0], ["rajada", "aviso", 0.97, 10.0], ["rugido", "aviso", 0.97, 8.0]]}
	return {"nome": "gigante", "de": Vector3(1130, 90, -640), "para": Vector3(1100, 8, -1000), "boss": Vector3(1080, 8, -1026),
		"golpes": [["mordida", "aviso", 0.95, 7.0], ["giro", "aviso", 0.95, 8.0], ["investida", "aviso", 0.8, 13.0], ["rugido", "aviso", 0.97, 8.0]]}
