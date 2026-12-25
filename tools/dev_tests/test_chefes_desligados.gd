extends SceneTree
## Só o Gorila-rei nasce; Harpia, gorila dos morros e serpente do mar ficam desligados (interruptores), áreas comuns seguem.
func _init() -> void:
	var f := 0
	var P := load("res://src/historia/animais/populacao_de_animais.gd")
	var chefe := {"especie": "harpia_-_animated_low_poly", "ficha": {"boss": true}}
	var rei := {"especie": "gorila_rei", "ficha": {"boss": true}}
	var comum := {"especie": "monkey_-_animated_low_poly", "ficha": {"boss": false}}
	if P.chefe_nasce(chefe): f += 1; print("FALHA: harpia nasce")
	if not P.chefe_nasce(rei): f += 1; print("FALHA: gorila-rei não nasce")
	if not P.chefe_nasce(comum): f += 1; print("FALHA: animal comum não nasce")
	var E := load("res://src/historia/mar/encontros_no_mar.gd")
	if E.SERPENTE_NASCE: f += 1; print("FALHA: serpente nasce")
	print("test_chefes_desligados: %d falhas" % f)
	quit(f)
