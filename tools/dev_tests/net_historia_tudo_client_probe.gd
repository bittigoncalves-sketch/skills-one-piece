extends SceneTree
## Lado convidado de net_historia_tudo_host_probe.gd.
var falhas := 0

func _init() -> void:
	rodar.call_deferred()

func ok(c: bool, t: String) -> void:
	print(("PASS " if c else "FALHA ") + t)
	if not c: falhas += 1

func quadros(n: int) -> void:
	for i in n: await physics_frame

func tecla(codigo: int) -> void:
	for p in [true, false]:
		var e := InputEventKey.new()
		e.keycode = codigo
		e.physical_keycode = codigo
		e.pressed = p
		Input.parse_input_event(e)
		await quadros(3)

func rodar() -> void:
	DirAccess.remove_absolute("user://coop_fase_canhao")
	DirAccess.remove_absolute("user://coop_cliente_tudo.json")
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://coop_cliente_tudo.json")
	root.get_node("GameFlow").join_room("127.0.0.1", int(OS.get_environment("SOP_PORTA")))
	for i in 3600:
		await physics_frame
		if current_scene != null and current_scene.get("pronto") == true and current_scene.jogador_local() != null: break
	var c = current_scene
	await quadros(120)
	var p = c.progressao
	var eu = c.jogador_local()
	var ouro: int = p.ouro
	await quadros(700)
	ok(p.ouro > ouro, "CONVIDADO: recebeu pela rede o prêmio do abate do anfitrião")
	# MISSÃO de caça contada pelo abate do mundo do anfitrião
	var missoes = load("res://src/historia/missoes/missoes.gd")
	var id := ""                                        # a 1ª missão que conta abate de bandido ou macaco, com a cadeia cumprida
	var alvo := ""
	for chave in missoes.TABELA:
		if str(missoes.TABELA[chave].get("alvo", "")) in ["bandido", "macaco"]:
			id = chave
			alvo = str(missoes.TABELA[chave].alvo)
			break
	p.missoes[id] = {"estado": "aceita", "abates": 0}
	c.premio_de_abate(3, 0, [alvo])
	ok(id != "" and p.abates_da_missao(id) == 1, "CONVIDADO: o abate do anfitrião contou na missão %s (%d)" % [id, p.abates_da_missao(id)])
	c.baus_de_chefe.chance_de_fruta = 1.0
	var baus: int = c.baus_de_chefe.baus.size()
	c.premio_de_abate(20, 2, [], "", [eu.global_position + Vector3(3, 0, 0), 5000.0, "Chefe de teste"])
	ok(c.baus_de_chefe.baus.size() > baus, "CONVIDADO: ganhou o baú do chefe")
	# ESPADA e GUARDA
	var lamina: String = load("res://src/combat/epic_fight/laminas_epic_fight.gd").ids()[0]
	p.ganhar_equipamento(lamina)
	p.equipar_lamina(lamina, true)
	p.item_ativo = "espada"
	p.mudou.emit()
	await quadros(60)
	ok(eu.get_node("EspadaDaHistoria").ativa, "CONVIDADO: a espada está na mão dele")
	eu.combate_direcional.pedir_ataque(0)
	await quadros(90)
	eu.combate_direcional.erguer_guarda()
	await quadros(90)
	eu.combate_direcional.baixar_guarda()
	await quadros(30)
	# TODAS as frutas: come, espera a rede e aperta Z
	var lista: Array = load("res://src/combat/frutas_mine_piece/catalogo.gd").ids()
	lista.append_array(["suna_suna", "mera_mera", "goro_goro", "hie_hie", "moku_moku", "pika_pika", "magu_magu", "gura_gura", "yami_yami", "kira_kira", "bara_bara", "mochi_mochi", "susu_susu", "mero_mero", "atsu_atsu"])
	var feitas := 0
	var sem_efeito: Array = []
	for fruta in lista:
		if not p.comer_fruta(fruta): continue
		p.item_ativo = "fruta"
		p.mudou.emit()
		await quadros(45)
		if str(eu.current_fruit_id) != fruta:
			sem_efeito.append(fruta + "(não equipou)")
			continue
		eu.energy = eu.get("max_energy") if eu.get("max_energy") != null else 100.0
		var antes: float = eu.energy
		var menor := antes
		await tecla(KEY_Z)
		for i in 60:
			await physics_frame
			menor = minf(menor, eu.energy)
		if menor < antes - 1.0: feitas += 1
		else: sem_efeito.append(fruta)
	ok(feitas > 0, "CONVIDADO: a técnica Z cobrou energia em %d de %d frutas; sem cobrança: %s" % [feitas, lista.size(), ", ".join(sem_efeito)])
	# CANHÕES pelo convidado
	p.fruta = ""
	p.item_ativo = "luta"
	p.mudou.emit()
	await quadros(60)
	FileAccess.open("user://coop_fase_canhao", FileAccess.WRITE).store_string("1")
	var acoes := c.get_node("AcoesDoConvidado")
	for i in 900:
		if i % 30 == 0 and not acoes.ativo(): await tecla(KEY_Y)
		await physics_frame
		if acoes.ativo(): break
	ok(acoes.ativo(), "CONVIDADO: no leme")
	await quadros(60)
	acoes.disparar_canhoes(1)
	var viu := false
	for i in 120:
		await physics_frame
		for n in c.raiz_do_mapa.get_children():
			if n.has_meta("efeito_coop"): viu = true
	ok(viu, "CONVIDADO: viu a bala de canhão")
	await quadros(240)
	print("net_historia_tudo_client_probe: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
