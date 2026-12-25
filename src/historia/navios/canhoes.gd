extends RefCounted
## CANHÕES DO NAVIO (18/12/2026, pedido do dono): no leme, clique esquerdo dispara o bordo esquerdo e o direito o bordo direito, no inimigo mais
## próximo daquele lado; sem alvo, a bala sai para a frente. Tiros por salva = canhões do bordo (metade do total da ficha) limitados pelos
## tripulantes a bordo — é a tripulação que carrega e dispara para o capitão.

const Bala := preload("res://src/historia/navios/bala_de_canhao.gd")
const ALCANCE := 70.0
const RECARGA := 4.0           # s por bordo
const ARCO := 0.35             # o alvo precisa estar para aquele lado (cosseno com o través)
const INTERVALO := 0.12        # s entre os canhões da salva

var _pronto_em := {-1: 0, 1: 0}


static func canhoes_por_bordo(barco: Node) -> int:
	return int(ceil(float((barco.get("ficha") as Dictionary).get("canhoes", 0)) * 0.5))


static func tiros(barco: Node, tripulantes: int) -> int:
	return mini(canhoes_por_bordo(barco), maxi(tripulantes, 0))


## Inimigo mais próximo do lado `lado` (-1 esquerda, +1 direita) dentro do alcance, ou null.
static func alvo(barco: Node3D, lado: int) -> Node3D:
	var traves := barco.global_basis.x * float(lado)
	var melhor: Node3D = null
	var menor := ALCANCE
	for n in barco.get_tree().get_nodes_in_group("enemy"):
		var e := n as Node3D
		if e == null or e == barco or not e.is_inside_tree() or (e.get("health") != null and float(e.get("health")) <= 0.0):
			continue
		var para := e.global_position - barco.global_position
		para.y = 0.0
		var d := para.length()
		if d < menor and d > 0.1 and para.normalized().dot(traves) >= ARCO:
			menor = d
			melhor = e
	return melhor


## Dispara a salva. Devolve {"tiros": n, "motivo": "", "alvo": Node3D|null}.
func disparar(barco: Node3D, lado: int, tripulantes: int, autor: Node) -> Dictionary:
	var saida := {"tiros": 0, "motivo": "", "alvo": null}
	if canhoes_por_bordo(barco) <= 0:
		saida.motivo = "Este navio não tem canhões"
		return saida
	if tripulantes <= 0:
		saida.motivo = "Sem tripulantes para os canhões"
		return saida
	var agora := Time.get_ticks_msec()
	if agora < int(_pronto_em[lado]):
		saida.motivo = "Recarregando"
		return saida
	_pronto_em[lado] = agora + int(RECARGA * 1000.0)
	var quantos := tiros(barco, tripulantes)
	var mira := alvo(barco, lado)
	var casco: Vector3 = barco.get("tamanho_casco")
	for i in quantos:
		var z := 0.0 if quantos == 1 else lerpf(-casco.z * 0.28, casco.z * 0.28, float(i) / (quantos - 1))
		var boca := barco.to_global(Vector3(float(lado) * casco.x * 0.5, float(barco.get("altura_conves")) * 0.6, z))
		var destino: Vector3
		if mira != null:
			destino = mira.global_position + Vector3(randf_range(-1.5, 1.5), 1.0, randf_range(-1.5, 1.5))
		else:
			destino = boca - barco.global_basis.z * ALCANCE * 0.6 + barco.global_basis.x * randf_range(-1.5, 1.5)
			destino.y = barco.global_position.y
		var bala: Node3D = Bala.new()
		bala.configurar(boca, destino, i * INTERVALO, autor, barco)
		barco.get_parent().add_child(bala)
		bala.global_position = boca
	saida.tiros = quantos
	saida.alvo = mira
	return saida
