extends SceneTree
## Canhões no leme: bordo pelo lado, tiros = canhões do bordo limitados pela tripulação, alvo mais próximo ou à frente (18/12/2026).
var falhas := 0

func _init() -> void:
	_rodar.call_deferred()

func ok(sim: bool, msg: String) -> void:
	print(("OK " if sim else "FALHA ") + msg)
	falhas += 0 if sim else 1

class Alvo extends Node3D:
	var health := 1000.0
	func take_damage(a: float, _d := Vector3.ZERO, _k := Vector3.ZERO, _s := 0.0) -> void:
		health -= a

func q(n: int) -> void:
	for i in n:
		await physics_frame

func _rodar() -> void:
	await process_frame
	var bib = load("res://src/world/mapa_montador.gd").biblioteca_em_uso()
	var mundo := Node3D.new()
	root.add_child(mundo)
	var C: GDScript = load("res://src/historia/navios/canhoes.gd")
	var barco = load("res://src/historia/navios/barco.gd").new()
	barco.configurar(bib, "navio_creme", bib.tamanho_padrao("navio_creme"))
	mundo.add_child(barco)
	await q(3)
	ok(C.canhoes_por_bordo(barco) == 4, "navio_creme: 4 canhões por bordo (%d)" % C.canhoes_por_bordo(barco))
	ok(C.tiros(barco, 2) == 2 and C.tiros(barco, 10) == 4 and C.tiros(barco, 0) == 0, "tiros = menor entre canhões do bordo e tripulantes")
	var direita := Alvo.new()
	var longe := Alvo.new()
	var esquerda := Alvo.new()
	for a in [[direita, Vector3(25, 0, 0)], [longe, Vector3(45, 0, 5)], [esquerda, Vector3(-30, 0, 0)]]:
		mundo.add_child(a[0])
		a[0].position = a[1]
		a[0].add_to_group("enemy")
	ok(C.alvo(barco, 1) == direita, "bordo direito mira o mais próximo da direita")
	ok(C.alvo(barco, -1) == esquerda, "bordo esquerdo mira o da esquerda")
	var salva = C.new()
	var r: Dictionary = salva.disparar(barco, 1, 3, mundo)
	ok(int(r.tiros) == 3 and r.alvo == direita, "3 tripulantes, 3 balas no alvo")
	ok(int(salva.disparar(barco, 1, 3, mundo).tiros) == 0, "o bordo recarrega")
	ok(int(salva.disparar(barco, -1, 0, mundo).tiros) == 0, "sem tripulante não há tiro")
	await q(120)
	ok(direita.health < 1000.0 and longe.health == 1000.0 and esquerda.health == 1000.0, "só o alvo daquele bordo apanha (%.0f)" % direita.health)
	for a in [direita, longe, esquerda]:
		a.remove_from_group("enemy")
	r = C.new().disparar(barco, 1, 2, mundo)
	await q(10)
	var balas := mundo.get_children().filter(func(n: Node) -> bool: return n.get_script() == load("res://src/historia/navios/bala_de_canhao.gd"))
	ok(int(r.tiros) == 2 and r.alvo == null and balas.size() == 2 and balas[0].global_position.z < -2.0, "sem alvo, a bala sai para a frente")
	print("CANHOES falhas=%d" % falhas)
	quit(1 if falhas else 0)
