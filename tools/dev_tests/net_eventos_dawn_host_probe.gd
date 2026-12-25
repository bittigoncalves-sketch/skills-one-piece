extends SceneTree
## SONDA CO-OP DOS EVENTOS DA DAWN — LADO HOST (04/12/2026). Suba primeiro; depois net_eventos_dawn_client_probe.gd.
## O anfitrião força a Caçada ao Javali-Rei (o evento roda SÓ no servidor) e tira metade da vida do chefe; o convidado deve ver o chefe e a vida.
var falhas := 0

func ok(c: bool, t: String) -> void:
	print(("PASS " if c else "FALHA ") + t)
	if not c:
		falhas += 1

func _init() -> void:
	rodar.call_deferred()

func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	# mapa REAL: a fixture não tem o terreno da Dawn (o chefe caía no vazio na 1ª rodada)
	modo.set("progresso_forcado", "user://coop_eventos_host.json")
	root.get_node("GameFlow").create_room_historia()
	var jogadores: Node = null
	for i in 1800:
		await physics_frame
		jogadores = current_scene.get_node_or_null("Players") if current_scene != null else null
		if jogadores != null and jogadores.get_node_or_null("1") != null:
			break
	var ev: EventosDaDawn = current_scene.get("eventos_da_dawn")
	ok(ev != null, "HOST: EventosDaDawn existe no servidor")
	ev.agenda_ligada = false
	var eu: Node3D = jogadores.get_node("1")
	eu.global_position = ev.ponto(Vector2(-35, 60)) + Vector3.UP * 2.0          # na Dawn, perto da clareira do Javali-Rei
	print("HOST: esperando o convidado...")
	var entrou := false
	for i in 36000:
		await physics_frame
		if jogadores.get_child_count() >= 2:
			entrou = true
			break
	ok(entrou, "HOST: o convidado entrou")
	for i in 600:
		await physics_frame
	ok(ev.forcar("javali_rei"), "HOST: forçou a Caçada ao Javali-Rei")
	var chefe: AnimalDaIlha = ev.ativo.get("chefe")
	ok(chefe != null, "HOST: o chefe nasceu")
	for i in 600:
		await physics_frame
	chefe.health = chefe.max_health * 0.5                                    # o convidado deve ver a vida cair
	for i in 900:
		await physics_frame
	ok(ev.id_ativo == "javali_rei", "HOST: o evento continua ativo (%s)" % ev.id_ativo)
	ev._terminar()
	for i in 600:                                                             # o convidado confere que o chefe sumiu
		await physics_frame
	print("HOST FIM falhas=%d" % falhas)
	modo.set("progresso_forcado", "")
	quit(falhas)
