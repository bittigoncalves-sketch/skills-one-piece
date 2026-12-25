extends SceneTree
## A imunidade física das logias do mod está DESLIGADA por padrão (interruptor) e a original segue chamável.
func _init() -> void:
	var f := 0
	var p: GDScript = load("res://src/minecraft/ajustadas/LogicLogiaAvoidProcedure.gd")
	if p == null:
		print("FALHA: não compila"); quit(1); return
	if p.IMUNIDADE_LOGIA != false: f += 1; print("FALHA: padrão deveria ser desligado")
	if p.execute(null, null, null, null) != false: f += 1; print("FALHA: desligada deve devolver false")
	var original: GDScript = load(p.ORIGINAL)
	if original == null or not original.has_method("execute"): f += 1; print("FALHA: original sumiu")
	var via_mc = Mc.proc(&"LogicLogiaAvoidProcedure")
	if via_mc.resource_path != "res://src/minecraft/ajustadas/LogicLogiaAvoidProcedure.gd": f += 1; print("FALHA: Mc.proc não usa a ajustada: ", via_mc.resource_path)
	print("test_logia_sem_imunidade: %d falhas" % f)
	quit(f)
