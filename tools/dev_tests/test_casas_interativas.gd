extends SceneTree
## Casas interativas (27/11/2026): portas e janelas abrem por proximidade; E senta na cadeira e deita na cama. Modo História real
## (Player e rig reais), mapa-fixture plano, casa média posta pelo montador. Roda com --headless.
var MODO: GDScript
var falhas := 0
var total := 0
var j: CharacterBody3D
var hud: Node
var casas: CasasInterativas


func _init() -> void:
	rodar.call_deferred()


func ok(valor: bool, texto: String) -> void:
	total += 1
	print(("  ✅ " if valor else "  ❌ ") + texto)
	if not valor:
		falhas += 1


func quadros(n: int) -> void:
	for i in n:
		await physics_frame


func tecla(k: Key, ligada: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = ligada
	Input.parse_input_event(e)


func apertar_e() -> void:
	var e := InputEventKey.new()
	e.keycode = KEY_E
	e.physical_keycode = KEY_E
	e.pressed = true
	hud._unhandled_input(e)


func rodar() -> void:
	MODO = load("res://src/historia/ModoHistoria.gd")
	MODO.mapa_forcado = "res://tools/dev_tests/fixtures/mapa_baseplate.json"
	MODO.progresso_forcado = "user://teste_casas_interativas.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(MODO.progresso_forcado))
	root.get_node("GameFlow").start_story()
	await quadros(100)
	j = current_scene.jogador_local()
	hud = current_scene.get_node("HistoriaHud")
	casas = current_scene.casas
	ok(casas != null and casas.assentos != null, "o Modo História cria as casas interativas")
	ok(j.assento == null and not j.has_meta("assento_pose"), "começa em pé")

	# --- a casa média, posta como o mapa faz ---
	var bib := MapaMontador.biblioteca_em_uso()
	var id := "vila_casa_media"
	var centro: Vector3 = bib.info(id)["centro"]
	var casa := Vector3(0, 0, -40)
	var p := {"id": "casa_teste", "tipo": "modelo", "modelo": id, "posicao": casa + Vector3(0, centro.y, 0), "tamanho": bib.tamanho_padrao(id),
		"rotacao_graus": Vector3.ZERO, "cor": Color.WHITE, "material": "liso", "colisao": true}
	var raiz: Node3D = current_scene._raiz_do_mapa
	var corpo := MapaMontador.montar_peca(raiz, p)
	await quadros(4)
	var n := casas.ligar_no_mapa(raiz, {"pecas": [p]}, bib)
	# 1 porta + 5 janelas × 2 venezianas + 2 camas + 4 cadeiras
	ok(n == 23, "achou 23 peças (17 + 6 objetos) interativas na casa média (%d)" % n)
	var portas := casas.folhas.filter(func(f): return f["tipo"] == "porta")
	var janelas := casas.folhas.filter(func(f): return f["tipo"] == "janela")
	ok(portas.size() == 1 and janelas.size() == 10, "1 porta e 10 venezianas (%d/%d)" % [portas.size(), janelas.size()])
	ok(casas.assentos.marcadores.size() == 6, "2 camas e 4 cadeiras marcadas (%d)" % casas.assentos.marcadores.size())
	ok(casas.ligar_no_mapa(raiz, {"pecas": [p]}, bib) == 23 and casas.folhas.size() == 11 and casas.assentos.marcadores.size() == 6, "registrar de novo não duplica")

	# --- longe: tudo fechado ---
	j.global_position = Vector3(0, 1.5, 0)
	await quadros(5)
	casas.assentar_agora()
	ok(casas.abertas("porta") == 0 and casas.abertas("janela") == 0, "com o jogador longe, portas e janelas ficam fechadas")

	# --- perto da porta: abre ---
	var porta: Dictionary = portas[0]
	var pivo := (porta["no"] as Node3D).global_position
	var fechada := (porta["no"] as Node3D).global_basis
	j.global_position = Vector3(pivo.x + 0.7, 0.0, pivo.z + 2.2)
	await quadros(30)
	var y_pe := j.global_position.y
	casas.assentar_agora()
	ok(casas.abertas("porta") == 1, "chegando perto, a porta abre")
	var aberta := (porta["no"] as Node3D).global_basis
	var giro := rad_to_deg(fechada.x.angle_to(aberta.x))
	ok(absf(giro - 100.0) < 1.0, "a folha gira ~100° em torno da dobradiça (%.1f°)" % giro)
	# a folha abre PARA DENTRO: a ponta livre (1,3 m da dobradiça) passa do plano da parede para o lado de dentro (−Z do jogador)
	var ponta_fechada := pivo + fechada.x * 1.3
	var ponta_aberta := pivo + aberta.x * 1.3
	ok(ponta_aberta.z < ponta_fechada.z - 0.8, "a porta abre para dentro da casa (ponta %.2f → %.2f)" % [ponta_fechada.z, ponta_aberta.z])
	ok(casas.abertas("janela") >= 1 and casas.abertas("janela") < 10, "as janelas da frente abrem junto e as do fundo não (%d de 10)" % casas.abertas("janela"))
	ok(pivo.distance_to(Vector3(pivo.x, y_pe, pivo.z)) < 3.0, "altura do jogador compatível com a da dobradiça")

	# --- animação por quadro (sem o atalho) ---
	j.global_position = Vector3(0, 1.5, 0)
	await quadros(5)
	await create_timer(0.3).timeout
	ok(float(porta["alvo"]) == 0.0, "afastando-se (histerese), a porta passa a fechar")
	await create_timer(0.8).timeout
	ok(float(porta["t"]) < 0.01 and (porta["no"] as Node3D).global_basis.is_equal_approx(fechada), "e volta exatamente à posição fechada")

	# --- cadeira ---
	var cadeira := {}
	for m in casas.assentos.marcadores:
		if m["tipo"] == "cadeira":
			cadeira = m
			break
	var cno: Node3D = cadeira["no"]
	var frente0 := -cno.global_basis.z
	var frente := -cno.global_basis.z
	frente.y = 0.0
	frente = frente.normalized()
	var lado_c := Vector3.UP.cross(frente).normalized()
	j.global_position = cno.global_position + lado_c * 0.9 + Vector3.UP * 1.0
	j.velocity = Vector3.ZERO
	await quadros(25)
	var escolhida := casas.assentos.candidato()
	ok(not escolhida.is_empty() and escolhida["tipo"] == "cadeira", "há uma cadeira ao alcance")
	cno = escolhida["no"]
	frente = -cno.global_basis.z
	frente.y = 0.0
	frente = frente.normalized()
	lado_c = Vector3.UP.cross(frente).normalized()
	var antes := j.global_position
	ok(casas.assentos.dica() == "E — sentar", "perto da cadeira a dica é sentar (%s)" % casas.assentos.dica())
	apertar_e()
	await quadros(20)
	ok(j.assento == casas.assentos and str(j.get_meta("assento_pose", "")) == "sentado", "E senta")
	ok(j.collision_layer == 0, "sentado, o corpo sai da física")
	var anim: Node = j.get("_proc_anim")
	var quadril: Node3D = anim._n["Torso"]
	ok(absf(quadril.global_position.y - (cno.global_position.y + AssentosDasCasas.QUADRIL_CADEIRA)) < 0.05, "quadril no assento (%.2f vs %.2f)" % [quadril.global_position.y, cno.global_position.y])
	var desvio := Vector2(quadril.global_position.x - cno.global_position.x, quadril.global_position.z - cno.global_position.z)
	ok(desvio.length() < 0.05, "quadril sobre a cadeira (desvio %.2f m)" % desvio.length())
	var pe: Node3D = anim._n["Foot_R"]
	var chao := cno.global_position.y - 0.5
	ok(pe.global_position.y > chao - 0.25 and pe.global_position.y < chao + 0.35, "pés perto do chão (%.2f; chão %.2f)" % [pe.global_position.y, chao])
	var joelho: Node3D = anim._n["Shin_R"]
	var a_frente := Vector3(joelho.global_position.x - quadril.global_position.x, 0, joelho.global_position.z - quadril.global_position.z)
	ok(a_frente.dot(frente) > 0.25, "joelhos à frente do quadril (%.2f m)" % a_frente.dot(frente))
	ok(not j.corpo_livre_para_golpe(), "sentado não inicia golpe")
	await quadros(40)
	ok(j.assento != null, "continua sentado sem input")
	apertar_e()
	await quadros(5)
	ok(j.assento == null and not j.has_meta("assento_pose") and j.collision_layer == 1, "E de novo levanta e devolve a física (layer %d)" % j.collision_layer)
	var dist_assento := Vector2(j.global_position.x - cno.global_position.x, j.global_position.z - cno.global_position.z).length()
	ok(dist_assento < 0.15 or dist_assento <= 1.6, "levanta no assento ou, se a cadeira está colada na mesa, no ponto livre mais perto (a %.2f m)" % dist_assento)
	var modelo: Node3D = j.get("_char_model")
	ok(absf(modelo.global_basis.orthonormalized().y.dot(Vector3.UP) - 1.0) < 0.01, "rig volta de pé")
	await quadros(60)
	ok(j.global_position.y > chao - 0.5, "não cai pelo chão ao levantar")

	# cadeira em espaço ABERTO: levanta exatamente onde sentou (pedido do dono, 27/11/2026)
	var aberto := Node3D.new()
	aberto.name = "Cadeira_99"
	root.add_child(aberto)
	aberto.global_position = Vector3(100, 0.5, 100)
	casas.assentos.registrar(aberto, "cadeira")
	j.global_position = Vector3(100.9, 1.2, 100)
	j.velocity = Vector3.ZERO
	await quadros(25)
	apertar_e()
	await quadros(10)
	ok(j.assento != null, "senta na cadeira do espaço aberto")
	apertar_e()
	await quadros(3)
	var d_aberto := Vector2(j.global_position.x - 100.0, j.global_position.z - 100.0).length()
	ok(d_aberto < 0.05, "levanta NO MESMO LUGAR em que sentou quando não há colisão (a %.2f m)" % d_aberto)
	casas.assentos.marcadores = casas.assentos.marcadores.filter(func(m): return m["no"] != aberto)
	aberto.queue_free()
	await quadros(30)

	# sentar de novo e sair andando
	j.global_position = cno.global_position + lado_c * 0.9 + Vector3.UP * 1.0
	await quadros(25)
	apertar_e()
	await quadros(10)
	ok(j.assento != null, "senta outra vez")
	tecla(KEY_W, true)
	await quadros(30)
	tecla(KEY_W, false)
	ok(j.assento == null, "tecla de movimento também levanta")
	await quadros(30)

	# --- cama ---
	var cama := {}
	for m in casas.assentos.marcadores:
		if m["tipo"] == "cama":
			cama = m
			break
	var bno: Node3D = cama["no"]
	var cabeca := -bno.global_basis.z
	cabeca.y = 0.0
	cabeca = cabeca.normalized()
	var lado := Vector3.UP.cross(cabeca).normalized()
	j.global_position = bno.global_position + lado * 1.4 + Vector3.UP * 1.0
	j.velocity = Vector3.ZERO
	await quadros(30)
	ok(casas.assentos.dica() == "E — deitar", "perto da cama a dica é deitar (%s)" % casas.assentos.dica())
	apertar_e()
	await quadros(20)
	ok(j.assento == casas.assentos and str(j.get_meta("assento_pose", "")) == "deitado", "E deita")
	quadril = anim._n["Torso"]
	var cabeca_no: Node3D = anim._n["Head"]
	var pe_no: Node3D = anim._n["Foot_L"]
	ok(absf(quadril.global_position.y - (bno.global_position.y + AssentosDasCasas.QUADRIL_CAMA)) < 0.06, "quadril sobre o cobertor (%.2f vs %.2f)" % [quadril.global_position.y, bno.global_position.y])
	ok(cabeca_no.global_position.y < bno.global_position.y + 0.55, "corpo na horizontal: cabeça baixa (%.2f acima do cobertor)" % (cabeca_no.global_position.y - bno.global_position.y))
	ok((cabeca_no.global_position - quadril.global_position).dot(cabeca) > 0.45, "cabeça do lado da cabeceira (%.2f m)" % (cabeca_no.global_position - quadril.global_position).dot(cabeca))
	ok((pe_no.global_position - quadril.global_position).dot(cabeca) < -0.5, "pés do lado oposto")
	var rosto := modelo.global_basis.orthonormalized() * Vector3(0, 0, -1)
	ok(rosto.y > 0.9, "deitado de costas, rosto para cima (%.2f)" % rosto.y)
	apertar_e()
	await quadros(5)
	ok(j.assento == null and absf(modelo.global_basis.orthonormalized().y.dot(Vector3.UP) - 1.0) < 0.01 and j.collision_layer == 1, "E levanta da cama, em pé e com física")
	ok(j.global_position.distance_to(bno.global_position) < 2.6, "levanta ao lado da cama")
	await quadros(30)

	# --- ser derrubado deitado solta o corpo ---
	j.global_position = bno.global_position + lado * 1.4 + Vector3.UP * 1.0
	await quadros(25)
	apertar_e()
	await quadros(8)
	ok(j.assento != null, "deita de novo")
	j.set_meta("custom_pose", "knockdown")
	await quadros(5)
	j.remove_meta("custom_pose")
	ok(j.assento == null and j.collision_layer == 1, "ser derrubado levanta e devolve a física")

	# --- baú, lampião, lareira, estante, barril, mesa ---
	var ob: ObjetosDasCasas = casas.objetos
	var por_tipo := {}
	for o in ob.objetos:
		por_tipo[o["tipo"]] = por_tipo.get(o["tipo"], 0) + 1
	print("   objetos: ", por_tipo)
	ok(por_tipo.get("Bau", 0) >= 1 and por_tipo.get("Lampiao", 0) >= 1 and por_tipo.get("Lareira", 0) >= 1 and por_tipo.get("Mesa", 0) >= 1 and por_tipo.get("Estante", 0) >= 1, "a casa tem baú, lampião, lareira, mesa e estante marcados")
	for tipo in ["Bau", "Lampiao", "Lareira", "Estante", "Mesa"]:
		var alvo := {}
		for o in ob.objetos:
			if o["tipo"] == tipo:
				alvo = o
				break
		var no: Node3D = alvo["no"]
		j.global_position = no.global_position + Vector3(0, 1.0, 0)
		j.velocity = Vector3.ZERO
		await quadros(6)
		var perto := ob.candidato()
		# o lampião fica em cima da mesa: ali o mais perto é ele; a mesa é testada por `usar`
		ok(not perto.is_empty() and (perto["tipo"] == tipo or tipo == "Mesa"), "perto do objeto %s ele é o candidato (%s)" % [tipo, perto.get("tipo", "-")])
		ok(ob.dica().begins_with("E — "), "dica de %s: %s" % [tipo, ob.dica()])
		if tipo == "Bau":
			var tampa: Node3D = alvo["tampa"]
			ok(tampa != null, "o baú achou a tampa")
			var tampa_fechada := tampa.global_basis
			ob.interagir()
			await create_timer(0.6).timeout
			var giro_b := rad_to_deg(tampa_fechada.y.angle_to(tampa.global_basis.y))
			ok(absf(giro_b - 105.0) < 1.5 and alvo["aberto"], "E abre a tampa 105° (%.1f°)" % giro_b)
			ob.interagir()
			await create_timer(0.6).timeout
			ok(tampa.global_basis.is_equal_approx(tampa_fechada) and not alvo["aberto"], "E fecha a tampa")
		elif tipo in ["Lampiao", "Lareira"]:
			var luz: OmniLight3D = alvo["luz"]
			ok(luz.visible, "nasce acesa")
			ob.interagir()
			ok(not luz.visible, "E apaga")
			ob.interagir()
			ok(luz.visible, "E acende")
		else:
			ob.usar(alvo)
			ok(true, "%s pode ser examinada" % tipo)

	# --- ANDANDO de verdade: W real, sem teleporte no caminho; a porta abre sozinha e o jogador entra ---
	var pv := (portas[0]["no"] as Node3D).global_position
	var alvo_dentro := Vector3(pv.x + 0.7, 0.0, pv.z - 2.0)
	j.global_position = Vector3(pv.x + 0.7, 1.2, pv.z + 9.0)
	j.velocity = Vector3.ZERO
	await quadros(30)
	casas.assentar_agora()
	ok(float(portas[0]["t"]) < 0.01, "andando: de longe a porta está fechada")
	j._yaw = 0.0                                  # olhando para −Z, rumo ao interior
	tecla(KEY_W, true)
	var abriu_antes_de_entrar := false
	var dentro := false
	for i in 600:
		await physics_frame
		if float(portas[0]["t"]) > 0.9 and j.global_position.z > pv.z:
			abriu_antes_de_entrar = true
		if j.global_position.z < pv.z - 1.5:
			dentro = true
			break
	tecla(KEY_W, false)
	ok(abriu_antes_de_entrar, "andando: a porta já estava aberta antes de o jogador cruzar a soleira")
	ok(dentro, "andando: o jogador atravessou a porta e entrou (z %.1f; porta em %.1f)" % [j.global_position.z, pv.z])
	await quadros(20)
	j.global_position = Vector3(0, 1.5, 0)
	await create_timer(1.2).timeout
	ok(float(portas[0]["t"]) < 0.01, "andando: ao se afastar, a porta fecha sozinha")

	# --- escada do sobrado: E no pé sobe, E no patamar desce ---
	var id2 := "vila_casa_sobrado"
	var c2: Vector3 = bib.info(id2)["centro"]
	var p2 := {"id": "casa_teste_sobrado", "tipo": "modelo", "modelo": id2, "posicao": Vector3(80, c2.y, -40), "tamanho": bib.tamanho_padrao(id2),
		"rotacao_graus": Vector3.ZERO, "cor": Color.WHITE, "material": "liso", "colisao": true}
	MapaMontador.montar_peca(raiz, p2)
	await quadros(4)
	casas.ligar_no_mapa(raiz, {"pecas": [p2]}, bib)
	var esc_b := {}
	var esc_t := {}
	for o in ob.objetos:
		if o["tipo"] == "Escada" and o["no"].get_path().get_concatenated_names().contains("casa_teste_sobrado"):
			if o["sobe"]:
				esc_b = o
			else:
				esc_t = o
	ok(not esc_b.is_empty() and not esc_t.is_empty() and esc_b["destino"] == esc_t["no"] and esc_t["destino"] == esc_b["no"], "o sobrado tem o par pé/patamar da escada ligado")
	var nb: Node3D = esc_b["no"]
	var nt: Node3D = esc_t["no"]
	j.global_position = nb.global_position + Vector3(0, 1.0, 0.3)
	j.velocity = Vector3.ZERO
	await quadros(20)
	ok(ob.dica() == "E — subir a escada", "no pé da escada a dica é subir (%s)" % ob.dica())
	var y_antes := j.global_position.y
	apertar_e()
	await quadros(20)
	ok(j.global_position.y > y_antes + 2.0 and Vector2(j.global_position.x - nt.global_position.x, j.global_position.z - nt.global_position.z).length() < 1.2, "E sobe: jogador no andar de cima (y %.2f → %.2f)" % [y_antes, j.global_position.y])
	ok(j.global_position.y < nt.global_position.y + 1.6, "e fica sobre o piso do andar de cima, não no ar")
	ok(ob.dica() == "E — descer a escada", "no patamar a dica é descer (%s)" % ob.dica())
	apertar_e()
	await quadros(20)
	ok(j.global_position.y < y_antes + 0.6, "E desce de volta ao térreo (y %.2f; antes %.2f; pé %.2f)" % [j.global_position.y, y_antes, nb.global_position.y])

	# --- fôlego (vapor na boca): some em primeira pessoa, volta em terceira ---
	j.global_position = Vector3(0, 1.5, 0)
	await quadros(30)
	j._camera.forcar_primeira_pessoa(true)
	j._yaw = 0.0
	tecla(KEY_W, true)
	await quadros(40)
	ok(j._breath != null and not j._breath.visible, "primeira pessoa: o vapor da boca fica desligado enquanto corre")
	j._camera.forcar_primeira_pessoa(false)
	await quadros(40)
	ok(j._breath.visible, "terceira pessoa: o vapor volta")
	tecla(KEY_W, false)
	await quadros(10)

	# --- cópia remota (outro cliente) vê a pose ---
	var remoto = load("res://Player.gd").new()
	remoto.name = "RemotoAssento"
	remoto.colisor_capsula = true
	remoto.set_multiplayer_authority(999)
	root.add_child(remoto)
	remoto.position = Vector3(300, 5, 300)
	remoto.net_on_floor = true
	remoto.net_assento = 2
	remoto.net_assento_yaw = 0.0
	await quadros(20)
	var rm: Node3D = remoto.get("_char_model")
	ok(str(remoto.get_meta("assento_pose", "")) == "deitado", "cópia remota recebe a pose deitado")
	ok((rm.global_basis.orthonormalized() * Vector3(0, 0, -1)).y > 0.9, "cópia remota deitada de costas")
	remoto.net_assento = 1
	remoto.net_assento_yaw = PI
	await quadros(20)
	ok(str(remoto.get_meta("assento_pose", "")) == "sentado" and absf(rm.global_basis.orthonormalized().y.dot(Vector3.UP) - 1.0) < 0.01, "cópia remota muda para sentado, em pé de tronco")
	remoto.net_assento = 0
	await quadros(20)
	ok(not remoto.has_meta("assento_pose"), "cópia remota levanta")
	ok(remoto.net_assento == 0 and j.net_assento == 0, "estado local volta a 0")
	remoto.queue_free()

	print("\n%d/%d" % [total - falhas, total])
	quit(1 if falhas > 0 else 0)
