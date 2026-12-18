extends SceneTree
## Barco, passageiro e câmera na implementação real da cena da Dawn.

var falhas := 0

func _init() -> void:
	_rodar.call_deferred()

func ok(condicao: bool, descricao: String) -> void:
	print(("OK: " if condicao else "FALHA: ") + descricao)
	if not condicao:
		falhas += 1

func _rodar() -> void:
	await process_frame
	var mundo := Node3D.new()
	root.add_child(mundo)
	var lugares := LugaresDeHistoria.new()
	lugares.biblioteca = BibliotecaDeModelos.padrao()
	mundo.add_child(lugares)
	var planos := lugares._planos_sabo(Vector3(2260, 4, -242))
	ok(CenaCinematografica.validos(planos), "roteiro da cena válido")
	var barco: Node3D = lugares._objetos[0] if not lugares._objetos.is_empty() else null
	var sabo: Node3D = barco.get_node_or_null("Sabo") if barco != null else null
	ok(barco != null and sabo != null and sabo.is_visible_in_tree(), "Sabo real está visível e é filho do barco")
	if barco == null or sabo == null:
		quit(1)
		return
	var partida := barco.global_position
	ok((-barco.global_basis.z).normalized().dot(Vector3.RIGHT) > 0.99, "proa aponta para a direção da viagem")
	var animadores := sabo.find_children("*", "AnimationPlayer", true, false)
	ok(animadores.any(func(a: Node) -> bool: return (a as AnimationPlayer).current_animation == "idle"), "Sabo tem animação de repouso")
	lugares.cena.set_process(false)
	ok(lugares.cena.tocar(planos, func(_pulou: bool) -> void: lugares._limpar_objetos()), "cena começa")
	lugares.cena._process(3.6)
	var x0 := barco.global_position.x
	var pos_local := sabo.position
	lugares.cena._process(1.95)
	var cam: Camera3D = lugares.cena._camera
	ok(barco.global_position.x > x0 and sabo.position == pos_local, "barco avança e passageiro acompanha")
	ok(cam != null and cam.is_position_in_frustum(sabo.global_position + Vector3.UP * 0.65), "câmera acompanha Sabo durante a fala")
	lugares.cena._process(1.95)
	ok(absf(barco.global_position.x - (partida.x + 35.0)) < 0.01, "barco termina a travessia antes do tiro")
	lugares.cena.pular()
	await process_frame
	ok(lugares._objetos.is_empty() and not is_instance_valid(barco), "pular limpa barco e passageiro")
	print("BARCO_SABO: %d falhas" % falhas)
	quit(1 if falhas else 0)
