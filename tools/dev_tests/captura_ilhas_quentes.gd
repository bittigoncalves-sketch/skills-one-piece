extends "res://tools/dev_tests/captura_ilha_ninho.gd"
## FOTOS das Árvores Gigantes e do Deserto (SOP_ILHA=arvores|deserto). SOP_FOTO=<pasta> SOP_CAPTURA=captura_ilhas_quentes flock /tmp/sop_godot.lock bash tools/dev_tests/run_captura_npcs.sh
var mata := OS.get_environment("SOP_ILHA") != "deserto"


func lugares() -> Array:
	return [["fera_louva_a_deus", "ilha_arvores", Vector3(1290, 0, 954)]] if mata else [["fera_escorpiao", "ilha_deserto", Vector3(4862, 0, 648)]]


func cenas() -> Dictionary:
	if mata:
		return {"nome": "arvores", "de": Vector3(1230, 50, 1170), "para": Vector3(1295, 6, 975), "boss": Vector3(1287, 6, 950),
			"golpes": [["foices", "aviso", 0.95, 5.0], ["bote", "aviso", 0.9, 6.0], ["corte_x", "aviso", 0.8, 7.0]]}
	return {"nome": "deserto", "de": Vector3(4770, 52, 880), "para": Vector3(4858, 4, 675), "boss": Vector3(4858, 6, 644),
		"golpes": [["pincas", "aviso", 0.6, 6.0], ["ferroada", "contatos", 0.02, 8.0], ["emerge", "aviso", 0.2, 14.0, "cava"], ["emerge", "aviso", 0.99, 14.0]]}
