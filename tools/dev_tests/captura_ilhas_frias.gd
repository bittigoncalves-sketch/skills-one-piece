extends "res://tools/dev_tests/captura_ilha_ninho.gd"
## FOTOS da Tundra e do Deserto Congelado (SOP_ILHA=tundra|congelada). SOP_FOTO=<pasta> SOP_CAPTURA=captura_ilhas_frias flock /tmp/sop_godot.lock bash tools/dev_tests/run_captura_npcs.sh
var tundra := OS.get_environment("SOP_ILHA") != "congelada"


func lugares() -> Array:
	return [["fera_white_walkie", "ilha_tundra", Vector3(668, 0, 816)]] if tundra else [["fera_lapahn", "ilha_congelada", Vector3(-6, 0, 1160)]]


func cenas() -> Dictionary:
	if tundra:
		return {"nome": "tundra", "de": Vector3(600, 46, 990), "para": Vector3(655, 3, 840), "boss": Vector3(664, 6, 812), "golpes": [["pisada", "aviso", 0.95, 6.0], ["mordida", "aviso", 0.6, 6.0], ["disparada", "corrida", 0.35, 16.0]]}
	return {"nome": "congelada", "de": Vector3(-56, 46, 1345), "para": Vector3(0, 4, 1190), "boss": Vector3(-8, 6, 1156), "golpes": [["garras", "aviso", 0.4, 4.0], ["esmaga", "aviso", 0.95, 10.0], ["avalanche", "aviso", 0.8, 9.0]]}
