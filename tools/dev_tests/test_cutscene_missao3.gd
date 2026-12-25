extends SceneTree
## Cutscene da missão 3 NO MOTOR (03/12/2026; eram vídeos do Unity): o gatilho no `ResgateDoBau` e os dois atos da `CenaDoResgateDoBau`
## num mundinho com o Barba Negra de verdade (NpcDaIlha) e um jogador. Roda com --headless (acelera o relógio com Engine.time_scale).
var falhas := 0
var total := 0
var fins: Array = []


func _init() -> void:
	rodar.call_deferred()


func ok(c: bool, t: String) -> void:
	total += 1
	if not c:
		falhas += 1
	print(("  ✅ " if c else "  ❌ ") + t)


func quadros(n: int) -> void:
	for i in n:
		await process_frame


func ate(cond: Callable, limite_s: float) -> bool:
	var fim := Time.get_ticks_msec() + int(limite_s * 1000.0)
	while not cond.call() and Time.get_ticks_msec() < fim:
		await process_frame
	return cond.call()


func rodar() -> void:
	# --- arquivos (som, trilha, arte do Codex) ---
	for nome in ["bau_pousa", "bau_abertura", "moedas", "fruta_surge"]:
		ok(ResourceLoader.exists("res://assets/audio/missoes/%s.ogg" % nome), "áudio existe: " + nome)
	for nome in ["faixa_titulo", "cartao_recompensa", "icone_xp", "icone_moedas"]:
		ok(PainelDeMissao.textura(nome) != null, "arte do Codex carrega: " + nome)
	ok(not ResourceLoader.exists("res://assets/cutscenes/missao3_oferta.ogv"), "o vídeo antigo saiu do jogo")

	# --- gatilho no ResgateDoBau (o tocador só grava) ---
	var prog := ProgressaoDoPersonagem.new()
	var gravado: Array[String] = []
	var no := ResgateDoBau.new()
	no.progressao = prog
	no.tocador = func(a: String) -> bool:
		gravado.append(a)
		return true
	root.add_child(no)
	no.set_process(false)
	no._observar_cutscenes()
	ok(gravado.is_empty(), "primeira leitura só grava a linha de base: nada toca")
	prog.missoes["resgate_do_bau"] = {"estado": "aceita", "abates": 0}
	RegrasDoResgateDoBau.comecar(prog)
	no._observar_cutscenes()
	ok(gravado == ["oferta"], "missão começou ao vivo: pede a OFERTA (%s)" % str(gravado))
	no._observar_cutscenes()
	ok(gravado.size() == 1, "não repete a oferta")
	prog.missoes["resgate_do_bau"] = {"estado": "entregue", "abates": 1}
	no._observar_cutscenes()
	ok(gravado == ["oferta", "entrega"], "missão entregue ao vivo: pede a ENTREGA (%s)" % str(gravado))
	no._observar_cutscenes()
	ok(gravado.size() == 2, "não repete a entrega")
	var gravado2: Array[String] = []
	var no2 := ResgateDoBau.new()
	no2.progressao = prog
	no2.tocador = func(a: String) -> bool:
		gravado2.append(a)
		return true
	root.add_child(no2)
	no2.set_process(false)
	no2._observar_cutscenes()
	no2._observar_cutscenes()
	ok(gravado2.is_empty(), "carregar um save com a missão já entregue NÃO toca cutscene")
	var prog3 := ProgressaoDoPersonagem.new()
	var gravado3: Array[String] = []
	var no3 := ResgateDoBau.new()
	no3.progressao = prog3
	no3.cutscenes_ligadas = false
	no3.tocador = func(a: String) -> bool:
		gravado3.append(a)
		return true
	root.add_child(no3)
	no3.set_process(false)
	no3._observar_cutscenes()
	prog3.missoes["resgate_do_bau"] = {"estado": "entregue", "abates": 1}
	no3._observar_cutscenes()
	ok(gravado3.is_empty(), "com `cutscenes_ligadas = false` nada toca")
	for n in [no, no2, no3]:
		n.queue_free()

	# --- mundinho: chão, câmera do jogo, Barba Negra e jogador ---
	var mundo := Node3D.new()
	mundo.name = "Mundo"
	root.add_child(mundo)
	var chao := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(80, 1, 80)
	forma.shape = caixa
	chao.add_child(forma)
	chao.position.y = -0.5
	mundo.add_child(chao)
	var cam_do_jogo := Camera3D.new()
	cam_do_jogo.name = "CameraDoJogo"
	mundo.add_child(cam_do_jogo)
	cam_do_jogo.current = true
	var cena := CenaDoResgateDoBau.new()
	mundo.add_child(cena)
	var j := CharacterBody3D.new()
	j.name = "Jogador"
	mundo.add_child(j)
	j.global_position = Vector3(2.0, 0, 1.0)
	cena.jogador_de = func() -> Node3D: return j
	cena.acabou.connect(func(m: String, a: String, p: bool) -> void: if m == "resgate_do_bau": fins.append([a, p]))
	ok(not cena.tocar(CenaDoResgateDoBau.OFERTA), "sem o Barba Negra no mapa a cena não começa")
	var bn := NpcDaIlha.new()
	bn.tipo = "npc_barba_negra"
	mundo.add_child(bn)
	bn.global_position = Vector3.ZERO
	await quadros(3)

	# --- OFERTA: começa, trava, pula, devolve ---
	ok(cena.tocar(CenaDoResgateDoBau.OFERTA), "OFERTA começa com o Barba Negra e o jogador")
	ok(not cena.tocar(CenaDoResgateDoBau.ENTREGA), "não começa outra por cima")
	await quadros(4)
	ok(cena.rodando() and root.get_viewport().get_camera_3d() != cam_do_jogo, "câmera da cena assume")
	ok(bool(j.get_meta("is_frozen", false)) and bool(j.get_meta("em_cena", false)) and bool(j.get_meta("damage_immune", false)), "jogador travado, em cena e imune")
	ok(absf(Vector2(j.global_position.x, j.global_position.z).length() - CenaDoResgateDoBau.DISTANCIA) < 0.05, "jogador a %.1f m do Barba Negra" % CenaDoResgateDoBau.DISTANCIA)
	var corpo_bn: Node3D = bn.get("_corpo")
	ok(corpo_bn.has_meta("pose_de_skill") and j.has_meta("pose_de_skill"), "os dois têm pose de corpo (gesto)")
	ok(cena.painel != null and cena.painel.tem_titulo(), "a faixa de título aparece")
	cena.pular()
	await quadros(3)
	ok(not cena.rodando() and root.get_viewport().get_camera_3d() == cam_do_jogo, "pular: a câmera do jogo volta")
	ok(not bool(j.get_meta("is_frozen", false)) and not j.has_meta("damage_immune") and not j.has_meta("pose_de_skill"), "pular: jogador destravado, sem imunidade e sem pose")
	ok(not corpo_bn.has_meta("pose_de_skill") and cena.painel == null, "pular: Barba Negra sem pose e painel liberado")
	ok(fins == [["oferta", true]], "avisa acabou(oferta, pulou=true) (%s)" % str(fins))

	# --- OFERTA inteira (relógio ×6): ele vira e aponta para o mímico ---
	Engine.time_scale = 6.0
	ok(cena.tocar(CenaDoResgateDoBau.OFERTA), "OFERTA de novo, até o fim")
	var g := cena.geometria()
	var yaw_m := CenaDoResgateDoBau._yaw_para(g["m"])
	# o Barba Negra não sai do quadro no plano em que aponta (o alvo do olhar desliza até o fundo)
	var fora := 0
	var amostras := 0
	while cena.rodando() and cena._t < 16.6:
		await process_frame
		if cena.cena._i == 4:
			amostras += 1
			if not root.get_viewport().get_camera_3d().is_position_in_frustum(bn.global_position + Vector3.UP * 1.2):
				fora += 1
	ok(amostras > 5 and fora == 0, "no plano do apontar ele fica no quadro (%d de %d quadros fora)" % [fora, amostras])
	ok(absf(angle_difference(bn.global_rotation.y, yaw_m)) < 0.15, "no último plano ele está virado para o mímico (Δ %.2f rad)" % absf(angle_difference(bn.global_rotation.y, yaw_m)))
	await ate(func() -> bool: return not cena.rodando(), 8.0)
	ok(fins.size() == 2 and fins[1] == ["oferta", false], "terminou sozinha: acabou(oferta, false)")
	ok(absf(angle_difference(bn.global_rotation.y, CenaDoResgateDoBau._yaw_para(g["f"]))) < 0.05, "ao fim o Barba Negra volta a olhar o jogador")

	# --- ENTREGA inteira: pousa, abre, moedas, fruta, cartões ---
	ok(cena.tocar(CenaDoResgateDoBau.ENTREGA), "ENTREGA começa")
	await quadros(2)
	ok(is_instance_valid(cena.bau) and cena.tampa.rotation.x == 0.0, "o baú está nos braços, fechado")
	await ate(func() -> bool: return cena._t > 10.2, 8.0)
	ok(cena.tampa.rotation.x < -1.6, "a tampa ABRIU (%.2f rad)" % cena.tampa.rotation.x)
	ok(cena.moedas.size() == CenaDoResgateDoBau.MOEDAS, "%d moedas saltaram" % cena.moedas.size())
	var bp: Vector3 = cena._g["bau"]
	ok(Vector2(cena.bau.global_position.x - bp.x, cena.bau.global_position.z - bp.z).length() < 0.05 and absf(cena.bau.global_position.y - bp.y) < 0.05, "o baú está pousado no chão entre os dois")
	ok(cena.painel != null and cena.painel.tem_titulo(), "\"MISSÃO CUMPRIDA\" na tela")
	await ate(func() -> bool: return cena._t > 14.2, 8.0)
	ok(is_instance_valid(cena.fruta) and cena.fruta.global_position.y > bp.y + 1.0, "a Ushi Ushi no Mi subiu do baú")
	ok(cena.fruta != null and cena.fruta.find_children("*", "MeshInstance3D", true, false).size() > 0, "a fruta tem modelo")
	ok(cena.painel.quantos_cartoes() == 3, "três cartões: XP, moedas e a fruta (%d)" % cena.painel.quantos_cartoes())
	var no_chao := 0
	for mo in cena.moedas:
		if absf(mo.global_position.y - (bp.y + 0.01)) < 0.02:
			no_chao += 1
	ok(no_chao == CenaDoResgateDoBau.MOEDAS, "as moedas caíram e deitaram no chão (%d)" % no_chao)
	await ate(func() -> bool: return not cena.rodando(), 10.0)
	Engine.time_scale = 1.0
	await quadros(3)
	ok(fins.size() == 3 and fins[2] == ["entrega", false], "terminou: acabou(entrega, false) (%s)" % str(fins.back()))
	ok(cena.bau == null and cena.fruta == null and cena.moedas.is_empty(), "objetos da cena liberados")
	ok(root.find_children("MoedaDaCena*", "", true, false).is_empty() and root.find_children("BauDaCena*", "", true, false).is_empty(), "nada da cena sobrou na árvore")
	ok(not bool(j.get_meta("is_frozen", false)) and root.get_viewport().get_camera_3d() == cam_do_jogo, "jogador livre e câmera do jogo de volta")

	# a recompensa continua vindo da tabela do jogo, intacta
	var d := preload("res://src/historia/missoes/missoes.gd").dados("resgate_do_bau")
	ok(int(d["xp"]) == preload("res://src/historia/curva_de_xp.gd").de_missao(1, 3) and int(d["ouro"]) == 20 and str(d["fruta"]) == "ushi_ushi_giraffe", "recompensa do jogo: 3 níveis (ilha inicial), 20 moedas, Ushi Ushi (Girafa)")

	print("\n%d/%d" % [total - falhas, total])
	quit(1 if falhas > 0 else 0)
