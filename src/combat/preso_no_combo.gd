class_name PresoNoCombo
extends RefCounted
## PRESO NO COMBO (18/12/2026, pedido do dono: no V da esgrima "o inimigo não consegue feri-lo ou se mover"). Dois prazos em quadros de física, num meta
## do próprio corpo, que expiram sozinhos: o alvo fica PRESO (não anda, não age, não é empurrado) e o autor fica IMUNE.
const PRESO := "preso_no_combo_ate"
const IMUNE := "imune_no_combo_ate"


static func _marcar(no: Node, meta: String, segundos: float) -> void:
	if no != null and is_instance_valid(no):
		no.set_meta(meta, Engine.get_physics_frames() + ceili(segundos * Engine.physics_ticks_per_second))


## Vale para QUALQUER prisão do jogo (19/12/2026, pedido do dono): além de não se mover, o inimigo é INTERROMPIDO (corta o golpe em preparo e
## não começa outro). Quem tem cérebro próprio (feras, selvagem, besta do mar) consulta `preso` no próprio laço: `test_prisao_de_criaturas`. Um prazo novo nunca encurta o que já valia.
static func prender(alvo: Node, segundos: float) -> void:
	if alvo == null or not is_instance_valid(alvo):
		return
	var tps := float(Engine.physics_ticks_per_second)
	var ate := maxi(int(alvo.get_meta(PRESO, 0)), Engine.get_physics_frames() + ceili(segundos * tps))
	alvo.set_meta(PRESO, ate)
	if alvo.has_method("interromper"):
		alvo.call("interromper", (ate - Engine.get_physics_frames()) / tps)


## Solta antes do prazo (acordou com dano, arremesso): tira o "preso" e a interrupção.
static func liberar(alvo: Node) -> void:
	if alvo == null or not is_instance_valid(alvo):
		return
	alvo.remove_meta(PRESO)
	if int(alvo.get("_interrompido_ate_ms") if alvo.get("_interrompido_ate_ms") != null else 0) > 1:
		alvo.set("_interrompido_ate_ms", 1)          # 1 = vencido: o corpo religa a própria IA no quadro seguinte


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
	liberar(alvo)
