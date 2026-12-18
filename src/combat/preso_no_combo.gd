class_name PresoNoCombo
extends RefCounted
## PRESO NO COMBO (18/12/2026, pedido do dono: no V da esgrima "o inimigo não consegue feri-lo ou se mover"). Dois prazos em quadros de física, num meta
## do próprio corpo, que expiram sozinhos: o alvo fica PRESO (não anda, não age, não é empurrado) e o autor fica IMUNE.
const PRESO := "preso_no_combo_ate"
const IMUNE := "imune_no_combo_ate"


static func _marcar(no: Node, meta: String, segundos: float) -> void:
	if no != null and is_instance_valid(no):
		no.set_meta(meta, Engine.get_physics_frames() + ceili(segundos * Engine.physics_ticks_per_second))


static func prender(alvo: Node, segundos: float) -> void:
	_marcar(alvo, PRESO, segundos)


static func imunizar(autor: Node, segundos: float) -> void:
	_marcar(autor, IMUNE, segundos)


static func preso(no: Node) -> bool:
	return Engine.get_physics_frames() < int(no.get_meta(PRESO, 0))


static func imune(no: Node) -> bool:
	return Engine.get_physics_frames() < int(no.get_meta(IMUNE, 0))


static func soltar(autor: Node, alvo: Node) -> void:
	for par in [[autor, IMUNE], [alvo, PRESO]]:
		if par[0] != null and is_instance_valid(par[0]):
			(par[0] as Node).remove_meta(par[1])
