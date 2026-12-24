extends "res://tools/dev_tests/test_golpes_proprios.gd"
## Segurar Z/X/C/V (23/12/2026, docs/PEDIDO_23_12_LISTA_4.md): golpe de vários acertos segue enquanto a tecla está presa e o corpo fica no ar.
##   FORCAR=1 tools/dev_tests/testar.sh test_segurar_tecla        (SOP_FRUTAS=id,id filtra; SOP_PARTE=canal|ar escolhe a metade)
const VOLTAS := 3
const OUTRAS := ["hie_hie", "magu_magu", "suna_suna", "gura_gura", "moku_moku", "mera_mera", "kira_kira", "goro_goro_mine_piece"]
const MERGULHAM := [["tori_tori_phoenix", "Z"], ["mera_mera", "Z"]]          # a técnica manda no vertical: garra que desce sobre o alvo


func tela(t: String, apertou: bool) -> void:
	c.usar_tecla(t, apertou)


func turma() -> Array:
	var lista: Array = []
	var voa: bool = s.fruta_id == "ryu_ryu_pteranodon"          # sobe 2 m e atira de cima: os alvos ficam onde a mira toca o chão
	for frente: float in ([8.0, 10.0, 12.0] if voa else [2.2, 4.0, 6.5]):
		lista.append(alvo(frente, 0.0 if voa else mira_ao_lado(frente)))
	return lista


func soma(lista: Array) -> float:
	var n := 0.0
	for a in lista:
		if is_instance_valid(a):
			n += a.recebido
	return n


## Dano de um uso: `preso` s com a tecla apertada e o resto do golpe até acabar.
func medir(t: String, preso: float) -> Dictionary:
	await preparar()
	var lista := turma()
	await quadros(2)
	jogador.energy = 3000.0
	tela(t, true)
	await quadros(1)
	var golpe: Node = s._golpe_vivo(t)
	if golpe == null:
		tela(t, false)
		return {"saiu": false, "dano": 0.0, "voltas": 0, "vivo": false, "sobra": 0}
	if OS.get_environment("SOP_TRACO") != "":
		for i in 12:
			await esperar(preso / 12.0)
			print("TRACO %s vivo=%s t=%.2f canal=%s preso=%s segurando=%s energia=%.0f livre=%s" % [t, is_instance_valid(golpe), golpe.t if is_instance_valid(golpe) else -1.0, str(golpe.canal) if is_instance_valid(golpe) else "", golpe.canal_preso if is_instance_valid(golpe) else false, s.segurando, jogador.energy, jogador.corpo_livre_para_golpe()])
	else:
		await esperar(preso)
	var vivo: bool = is_instance_valid(golpe) and golpe.canal_preso
	var voltas: int = golpe.voltas_do_canal if is_instance_valid(golpe) else 0
	tela(t, false)
	await quadros(2)
	var solto: bool = not is_instance_valid(golpe) or not golpe.canal_preso
	for i in 60 * 10:                              # massas e presos duram mais que o golpe
		await quadros(1)
		if get_nodes_in_group("golpe_de_akuma").is_empty():
			break
	return {"saiu": true, "dano": soma(lista), "voltas": voltas, "vivo": vivo, "solto": solto, "sobra": get_nodes_in_group("golpe_de_akuma").size()}


func testar_canal(f: String, t: String) -> void:
	var trecho := AkumaRegras.canal(f, t)
	var volta := float(trecho[1]) - float(trecho[0])
	var toque: Dictionary = await medir(t, 0.05)
	ok(toque.saiu, "%s %s: o golpe sai pela tecla" % [f, t])
	if not toque.saiu:
		return
	ok(toque.voltas == 0, "%s %s: toque curto não repete" % [f, t])
	var preso: Dictionary = await medir(t, float(trecho[1]) + volta * VOLTAS)
	ok(preso.vivo and preso.voltas >= VOLTAS, "%s %s: segue com a tecla presa (%d voltas)" % [f, t, preso.voltas])
	ok(preso.get("solto", false), "%s %s: soltar encerra a repetição" % [f, t])
	ok(preso.dano > 0.0 and preso.dano >= toque.dano * 1.8, "%s %s: segurar fere mais que o toque (%.0f contra %.0f)" % [f, t, preso.dano, toque.dano])
	ok(preso.sobra == 0, "%s %s: nada sobra na cena (%d)" % [f, t, preso.sobra])


## Sem energia a rajada acaba sozinha.
func testar_energia(f: String, t: String) -> void:
	await preparar()
	jogador.energy = 3000.0
	tela(t, true)
	await physics_frame
	var golpe: Node = s._golpe_vivo(t)
	jogador.max_energy = 100.0
	jogador._vida.regen_energia_do_modo = 100.0 * preload("res://src/historia/status_do_jogador.gd").REGEN_DE_ENERGIA_PCT      # equipado com o máximo inflado do teste, regenerava 26/s
	jogador.energy = float(AkumaRegras.golpe(f, t).custo) * 0.5
	var ate := -1.0
	for i in 60 * 12:
		await physics_frame
		jogador.energy = minf(jogador.energy, 40.0) if i == 0 else jogador.energy
		if not is_instance_valid(golpe) or not golpe.canal_preso:
			ate = i / 60.0
			break
	ok(ate > 0.0, "%s %s: sem energia a rajada para sozinha (%.1f s)" % [f, t, ate])
	tela(t, false)
	await esperar(3.0)


func testar_no_ar(f: String, t: String) -> void:
	await preparar()
	jogador.energy = 3000.0
	jogador.global_position = base + Vector3.UP * 14.0
	jogador.velocity = Vector3.ZERO
	await physics_frame
	tela(t, true)
	await quadros(20)
	var y0: float = jogador.global_position.y
	var baixo := y0
	for i in 60:
		await quadros(1)
		baixo = minf(baixo, jogador.global_position.y)
	var preso: bool = jogador.sustentado_no_ar()
	print("AR %s %s: y0 %.2f mínimo %.2f fim %.2f sustentado=%s" % [f, t, y0, baixo, jogador.global_position.y, preso])
	if [f, t] in MERGULHAM:
		print("NOTA %s %s: o próprio golpe desce (mergulho)" % [f, t])
	else:
		ok(y0 - baixo < 0.4, "%s %s: segurando, não cai (desceu %.2f m)" % [f, t, y0 - baixo])
	tela(t, false)
	ok(not jogador.sustentado_no_ar(), "%s %s: soltar libera o corpo" % [f, t])
	for i in 60 * 7:
		await quadros(1)
		if jogador.is_on_floor():
			break
	for i in 60 * 8:                               # trocar de fruta no meio da transformação esconde o corpo por uns quadros
		if get_nodes_in_group("golpe_de_akuma").is_empty() and partes_ocultas().is_empty():
			break
		await quadros(1)
	ok(jogador.global_position.y < y0 - 1.0, "%s %s: solto, volta a cair" % [f, t])


## Projétil do molde antigo (Pika X, Mori X): tecla presa solta uma leva por vez.
func testar_rajada(f: String, t: String) -> void:
	var levas: Array[int] = []
	for preso: float in [0.05, float(AkumaRegras.golpe(f, t).rajada) * 4.5]:
		await preparar()
		jogador.energy = 3000.0
		tela(t, true)
		await esperar(preso)
		ok(preso < 0.1 or s._rajada == t, "%s %s: segue com a tecla presa" % [f, t])
		levas.append(s._rajada_n)
		tela(t, false)
		ok(s._rajada == "", "%s %s: soltar encerra" % [f, t])
		await esperar(2.0)
	ok(levas[0] == 0 and levas[1] >= 4, "%s %s: levas a mais, toque %d e presa %d" % [f, t, levas[0], levas[1]])


## Frutas com controle próprio (fora do molde nativo): só o corpo no ar.
func testar_outra(f: String) -> void:
	var goro := f == "goro_goro_mine_piece"          # nó próprio, sem o controlador das frutas do mod
	if goro:
		jogador.global_position = base
		current_scene.get("progressao").fruta = f
		current_scene.get("progressao").fruta_ativa = true
		modo.equipar_fruta(jogador, f)
		await quadros(15)
		c = jogador.get_node("GoroGoroMinePiece")
	else:
		await equipar(f)
	for t: String in ["Z", "X", "C", "V"]:
		if goro:
			c.recargas.clear()
		elif not c.mapa_de_teclas().has(t):
			continue
		else:
			c._recargas.clear()
		jogador.energy = 3000.0
		for i in 600:
			if jogador.corpo_livre_para_golpe() and (goro or not c.ativo):
				break
			await quadros(1)
		jogador.global_position = base + Vector3.UP * 14.0
		jogador.velocity = Vector3.ZERO
		await physics_frame
		tela(t, true)
		await quadros(12)
		var y0: float = jogador.global_position.y
		var baixo := y0
		for i in 50:
			await quadros(1)
			baixo = minf(baixo, jogador.global_position.y)
			if OS.get_environment("SOP_TRACO") != "" and i % 10 == 0:
				print("TRACO %s %s y %.2f vy %.2f tecla=%s livre=%s modo=%s" % [f, t, jogador.global_position.y, jogador.velocity.y, jogador._tecla_no_ar, jogador.corpo_livre_para_golpe(), c.get("ativo")])
		ok([f, t] in MERGULHAM or y0 - baixo < 0.4, "%s %s: segurando, não cai (desceu %.2f m)" % [f, t, y0 - baixo])          # Mera Z: o jato leva o corpo para a mira
		tela(t, false)
		ok(not jogador.sustentado_no_ar(), "%s %s: soltar libera o corpo" % [f, t])
		for i in 60 * 9:
			await quadros(1)
			if jogador.is_on_floor():
				break
		ok(jogador.global_position.y < y0 - 1.0, "%s %s: solto, volta a cair" % [f, t])
		await esperar(1.5)


func rodar() -> void:
	modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://segurar_tecla_teste.json")
	root.get_node("GameFlow").start_story()
	await quadros(200)
	jogador = get_first_node_in_group("player")
	physics_frame.connect(func() -> void:
		if is_instance_valid(jogador):
			jogador.capacidades.can_use_fruit = true)
	jogador.set_meta("damage_immune", true)
	DanoDaHistoria.ligar_para(true)
	var so := OS.get_environment("SOP_FRUTAS")
	var parte := OS.get_environment("SOP_PARTE")
	var lista: Array = AkumaRegras.CANAL.keys()
	base = Vector3(0.0, 1.0, -24.0)
	for f in AkumaRegras.GOLPES:
		if f not in lista:
			lista.append(f)
	var primeira := true
	var energia := false
	for f: String in lista:
		if so != "" and f not in so.split(","):
			continue
		await equipar(f)
		if s == null or not is_instance_valid(s):
			print("NOTA %s: sem módulo nativo" % f)
			continue
		if primeira:
			primeira = false
			jogador.global_position = Vector3(0.0, 1.6, -24.0)
			for i in 240:
				if jogador.is_on_floor():
					break
				await quadros(1)
			await quadros(10)
			base = jogador.global_position
			solo = c.pe()
		d = s._horizontal()
		lado = Vector3(-d.z, 0.0, d.x)
		if parte != "ar":
			for t: String in AkumaRegras.CANAL.get(f, {}):
				await testar_canal(f, t)
				if not energia:
					energia = true
					await testar_energia(f, t)
		if parte != "ar":
			for t: String in AkumaRegras.GOLPES[f]:
				if AkumaRegras.golpe(f, t).has("rajada"):
					await testar_rajada(f, t)
		if parte != "canal":
			for t: String in ["Z", "X", "C", "V"]:
				if c.mapa_de_teclas().has(t):
					await testar_no_ar(f, t)
	if parte != "canal":
		for f: String in OUTRAS:
			if so == "" or f in so.split(","):
				await testar_outra(f)
	print("test_segurar_tecla: %d verificações, %d falhas" % [total, falhas])
	quit(1 if falhas > 0 else 0)
