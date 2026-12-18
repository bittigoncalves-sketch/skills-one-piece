extends SceneTree
# ============================================================================
#  META 04/12/2026 (pedido do dono), na cena REAL do Modo História:
#    1) diálogo ACELERA com o mouse segurado; clique com a linha completa passa;
#    2) 25+ moradores na Dawn: no chão, passeiam, conversam (E), podem ser roubados, mortos e capturados (pokébola → tripulação);
#    3) RECOMPENSA (crimes) × HONRA (piratas derrotados, missões) na lateral direita; o lado vem dos atos (maior vence);
#       jogador da Marinha não é alvo dos marinheiros;
#    4) raids: sem relógio nem bandeira + Z; cartazes de procurado só com 1000; rosto, número e recompensa; E no cartaz inicia a raid.
#    "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_reputacao_moradores_cartazes.gd
# ============================================================================

const ARQUIVO := "user://test_reputacao_moradores_cartazes.json"
var _o := 0
var _f := 0


func _init() -> void:
	_executar.call_deferred()


func ok(t: String, c: bool) -> void:
	print(("  ✅ " if c else "  ❌ ") + t)
	if c:
		_o += 1
	else:
		_f += 1


func q(n: int) -> void:
	for i in n:
		await physics_frame
	await process_frame


func _clique(alvo: Node, apertado: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = apertado
	alvo.call("_input", ev)


func _executar() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQUIVO))
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", ARQUIVO)
	var pe := ProgressaoDoPersonagem.carregar(ARQUIVO)
	pe.corpo = "masculino"
	pe.salvar(ARQUIVO)
	root.get_node("GameFlow").start_story()
	await q(300)
	var cena := current_scene
	var prog: ProgressaoDoPersonagem = cena.get("progressao")
	var hud: Node = cena.get("_hud")
	var j: Node3D = get_first_node_in_group("player")
	j.set_meta("damage_immune", true)

	print("\n-- 1) diálogo acelerado pelo mouse --")
	var caixa = hud.call("caixa_de_fala")
	var linhas: Array[Dictionary] = [{"falante": "Teste", "texto": "x".repeat(120)}, {"falante": "Teste", "texto": "segunda linha"}]
	caixa.tocar(linhas)
	await q(20)
	var normal := float(caixa.get("_revelado"))
	caixa.call("pular")
	await q(20)
	caixa.tocar(linhas)
	_clique(caixa, true)
	ok("segurar o mouse ACELERA (fator %.0f×)" % caixa.fator_de_tempo(), caixa.acelerando() and caixa.fator_de_tempo() > 1.0)
	ok("clique com a linha ainda escrevendo NÃO pula de linha", caixa.linha_atual().get("texto", "") == linhas[0]["texto"])
	await q(20)
	var rapido := float(caixa.get("_revelado"))
	ok("no mesmo tempo revela mais letras (%.0f contra %.0f)" % [rapido, normal], rapido > normal * 2.5)
	_clique(caixa, false)
	ok("soltar volta ao normal", not caixa.acelerando())
	for i in 400:
		if caixa.completa():
			break
		await q(1)
	_clique(caixa, true)
	_clique(caixa, false)
	await q(2)
	ok("clique com a linha completa passa para a próxima", caixa.linha_atual().get("texto", "") == "segunda linha")
	caixa.call("pular")
	await q(30)

	print("\n-- 2) moradores da Dawn --")
	cena.call("ir_a_ilha", "ilha_vila_comercio")
	await q(400)
	var povo: MoradoresDaDawn = cena.get("moradores_da_dawn")
	j.global_position = povo.ponto(Vector2(-10, 150)) + Vector3.UP * 1.2       # a chegada é na borda oeste; a vila fica a ~300 m
	j.velocity = Vector3.ZERO
	await q(120)
	ok("a Dawn tem %d moradores (≥ 25)" % (povo.vivos().size() if povo != null else -1), povo != null and povo.vivos().size() >= 25)
	print("   jogador %s na ilha %s" % [j.global_position, cena.call("Ilhas_ilha_em", j.global_position)])
	for m in povo.vivos().slice(0, 4):
		print("   %s em %s (chão %s, %.0f m)" % [m.name, m.global_position, m.is_on_floor(), m.global_position.distance_to(j.global_position)])
	var semelhantes := {}
	for m in povo.vivos():
		semelhantes[m.nome()] = true
	ok("nomes/ofícios variados (%d combinações)" % semelhantes.size(), semelhantes.size() >= 15)
	var no_chao := 0
	var perto := povo.vivos().filter(func(m: MoradorDaDawn) -> bool: return m.global_position.distance_to(j.global_position) < MoradoresDaDawn.RAIO_ATIVO)
	var antes := {}
	for m: MoradorDaDawn in perto:
		antes[m] = m.global_position
	await q(420)
	var andaram := 0
	for m: MoradorDaDawn in perto:
		if not is_instance_valid(m):
			continue
		if m.is_on_floor():
			no_chao += 1
		if m.global_position.distance_to(antes[m]) > 1.0:
			andaram += 1
	ok("moradores perto do jogador no chão (%d de %d)" % [no_chao, perto.size()], perto.size() > 0 and no_chao >= perto.size() * 0.8)
	ok("passeiam: %d de %d andaram mais de 1 m em 7 s" % [andaram, perto.size()], andaram >= perto.size() * 0.4)

	if perto.size() < 3:
		print("REPUTACAO_MORADORES_CARTAZES %d conferem | %d divergem (moradores fora de alcance: parou)" % [_o, _f + 1])
		quit(1)
		return
	var alvo: MoradorDaDawn = perto[0]
	j.global_position = alvo.global_position + alvo.global_basis.z * -1.5 + Vector3.UP * 0.9
	j.velocity = Vector3.ZERO
	await q(3)
	ok("dica do E: conversar (%s)" % hud.call("_dica_interagivel") if hud.has_method("_dica_interagivel") else "dica do E: conversar (%s)" % povo.dica(), povo.dica().begins_with("E: conversar"))
	ok("E conversa", povo.interagir())
	await q(10)
	ok("caixa de fala aberta com a fala do morador", caixa.ativa() and str(caixa.linha_atual().get("falante", "")) == alvo.nome_de_exibicao())
	ok("conversa enquadrada: jogador imortal", ConversaComNpc.protegido(j))
	caixa.call("pular")
	await q(40)
	ok("fim da fala: o E agora ROUBA (%s)" % povo.dica(), povo.dica().begins_with("E: roubar"))
	var ouro0 := prog.ouro
	var r0 := Reputacao.recompensa(prog)
	ok("E rouba", povo.interagir())
	ok("roubo: +ouro (%d → %d) e recompensa +%d" % [ouro0, prog.ouro, Reputacao.recompensa(prog) - r0], prog.ouro > ouro0 and Reputacao.recompensa(prog) - r0 == 60)
	ok("o morador roubado foge", alvo.fugindo())
	ok("não dá para roubar de novo na hora", not alvo.pode_ser_roubado())

	var vitima: MoradorDaDawn = perto[1]
	var r1 := Reputacao.recompensa(prog)
	vitima.take_damage(999.0, j.global_position)
	await q(2)
	ok("matar morador: recompensa +%d" % (Reputacao.recompensa(prog) - r1), Reputacao.recompensa(prog) - r1 == 150)

	var recrut := get_first_node_in_group("recrutamento_historia")
	var cativo: MoradorDaDawn = perto[2]
	cativo.health = cativo.max_health * 0.2
	var membros0 := (prog.dados_de("recrutas").keys().filter(func(k: String) -> bool: return k.begins_with("recruta_"))).size()
	var r2 := Reputacao.recompensa(prog)
	ok("a pokébola mira moradores", CapturaDeInimigos.e_alvo(cativo))
	var res: int = recrut.call("capturar", cativo, false)
	await q(3)
	var membros1 := (prog.dados_de("recrutas").keys().filter(func(k: String) -> bool: return k.begins_with("recruta_"))).size()
	ok("capturado (resultado %d) e entrou na tripulação (%d → %d recrutas)" % [res, membros0, membros1], res == 0 and membros1 == membros0 + 1)
	ok("capturar morador: recompensa +%d" % (Reputacao.recompensa(prog) - r2), Reputacao.recompensa(prog) - r2 == 120)
	var visual_do_cativo := cativo.visual_de_recruta() if is_instance_valid(cativo) else {}
	var recruta: Dictionary = {}
	for k in prog.dados_de("recrutas"):
		if str(k).begins_with("recruta_"):
			recruta = prog.dados_de("recrutas")[k]
	ok("o recruta guardou o visual do morador (%s)" % str(recruta.get("visual", {}).get("aparencia", {})), recruta.get("visual") is Dictionary and not (recruta["visual"] as Dictionary).is_empty())
	var a_bordo := TripulanteHumano.new()
	root.add_child(a_bordo)
	a_bordo.montar("recruta_teste", BibliotecaDeModelos.padrao(), recruta)
	var corpo_bordo := a_bordo.get_node("Corpo") as Node3D
	ok("a bordo/em terra o recruta usa o MESMO corpo em caixas (corpo %s, tom %s)" % [corpo_bordo.get_meta("corpo_historia", "?"), corpo_bordo.get_meta("tom_de_pele", "?")],
		corpo_bordo.get_meta("corpo_historia", "") == recruta["visual"]["corpo"] and corpo_bordo.get_meta("tom_de_pele", "") == recruta["visual"]["tom"]
		and corpo_bordo.find_child("Rig", false, false) != null)
	a_bordo.queue_free()
	ok("lado pelos atos: PIRATA", Reputacao.lado(prog) == Reputacao.PIRATA and Reputacao.lado_do_jogador == Reputacao.PIRATA)

	print("\n-- 3) painel na lateral direita --")
	await q(5)
	var painel := hud.get_node_or_null("PainelDeReputacao") as PainelDeReputacao
	var largura := float(root.get_visible_rect().size.x)
	ok("painel existe e está visível", painel != null and painel.is_visible_in_tree())
	if painel != null:
		var ret := painel.get_global_rect()
		ok("na metade direita da tela (x %.0f–%.0f de %.0f)" % [ret.position.x, ret.end.x, largura], ret.position.x > largura * 0.5)
		ok("mostra o lado PIRATA e a recompensa (%s)" % painel.texto_do_lado(), painel.texto_do_lado().contains("PIRATA"))
		var fome := hud.find_children("*", "Control", false, false).filter(func(c: Node) -> bool: return c != painel and c.get("progressao") != null and c.has_method("_atualizar"))
		if not fome.is_empty():
			ok("abaixo das barras de fome/sede", ret.position.y >= (fome[0] as Control).get_global_rect().end.y)

	print("\n-- honra --")
	var h0 := Reputacao.honra(prog)
	var ficha_pirata := DadosEastBlue.ficha_do_modelo("mp_pirate_pirate1")
	cena.call("registrar_ato", Reputacao.ato_de_derrota(ficha_pirata))
	ok("derrotar pirata: honra +%d" % (Reputacao.honra(prog) - h0), Reputacao.honra(prog) - h0 == 50)
	var raid_marinheiro := DadosEastBlue.ficha_do_modelo("mp_marine").duplicate()
	raid_marinheiro["faccao_original"] = "marinha"
	raid_marinheiro["faccao"] = "raid:east_blue"
	ok("marinheiro de raid conta como marinheiro (crime)", Reputacao.ato_de_derrota(raid_marinheiro) == "matar_marinheiro")
	var id_missao := ""
	for id in preload("res://src/historia/missoes/missoes.gd").TABELA:
		if prog.estado_da_missao(id) == "disponivel":
			id_missao = id
			break
	prog.missoes[id_missao] = {"estado": "aceita", "abates": int(preload("res://src/historia/missoes/missoes.gd").dados(id_missao).get("meta", 1))}
	var h1 := Reputacao.honra(prog)
	ok("entregar missão de NPC (%s): honra +%d" % [id_missao, Reputacao.honra(prog) - h1] if prog.entregar_missao(id_missao) else "entregar missão falhou", Reputacao.honra(prog) - h1 == 150)
	for i in 12:
		Reputacao.registrar(prog, "derrotar_pirata")
	ok("honra maior que a recompensa: MARINHA (%d × %d)" % [Reputacao.honra(prog), Reputacao.recompensa(prog)], Reputacao.lado(prog) == Reputacao.MARINHA)
	var marinheiro := PersonagemMinePiece.new()
	marinheiro.montar(DadosEastBlue.ficha_do_modelo("mp_marine").duplicate(true), "mp_marine")
	cena.get("_raiz_do_mapa").add_child(marinheiro)
	marinheiro.global_position = j.global_position + Vector3(30, 0, 0)
	await q(2)
	ok("jogador da Marinha: marinheiro não o ataca", not marinheiro.cerebro.call("_hostil_a", j))
	Reputacao.lado_do_jogador = Reputacao.PIRATA
	ok("jogador pirata: marinheiro ataca", marinheiro.cerebro.call("_hostil_a", j))
	Reputacao.sincronizar(prog)
	marinheiro.queue_free()

	print("\n-- 4) raids pelos cartazes --")
	var raid: Node = cena.get("raid")
	var cartazes: CartazesDeProcurado = cena.get("cartazes_de_procurado")
	ok("sem relógio de raid obrigatória nem início manual", raid.get("proxima_em") == null and raid.get("obrigatoria") == null and not raid.has_method("_entrada"))
	await q(40)
	var da_dawn := cartazes.cartazes.filter(func(c: Node3D) -> bool: return str(c.get_meta("ilha")) == "ilha_vila_comercio")
	ok("a Dawn recebeu 3 cartazes (%d)" % da_dawn.size(), da_dawn.size() == 3)
	ok("estágios 1, 2 e 3 na Dawn", da_dawn.map(func(c: Node3D) -> int: return int(c.get_meta("estagio"))) == [1, 2, 3])
	var maior := Reputacao.maior(prog)
	print("   reputação: maior = %d" % maior)
	if maior >= Reputacao.LIMITE_DAS_RAIDS:
		ok("(cenário) ainda abaixo de 1000 para ver o bloqueio — pulado", true)
	else:
		ok("abaixo de 1000 (%d): cartazes escondidos" % maior, da_dawn.all(func(c: Node3D) -> bool: return not c.visible))
	while not Reputacao.raids_liberadas(prog):
		Reputacao.registrar(prog, "derrotar_capitao_pirata")
	await q(40)
	ok("com %d: cartazes à vista" % Reputacao.maior(prog), da_dawn.all(func(c: Node3D) -> bool: return c.visible))
	var na_parede := da_dawn.filter(func(c: Node3D) -> bool: return not bool(c.get_meta("em_tabua"))).size()
	print("   %d de 3 numa parede (o resto em tábua)" % na_parede)
	ok("ao menos 2 dos 3 cartazes da Dawn presos numa parede", na_parede >= 2)
	var c1: Node3D = da_dawn[0]
	var rosto := c1.get_node("Rosto") as Sprite3D
	ok("cartaz com o ROSTO do chefe (textura 8×8 da skin)", rosto.texture != null and rosto.texture.get_width() == 8)
	ok("número (%s) e recompensa escrita (%s)" % [(c1.get_node("Numero") as Label3D).text, (c1.get_node("Recompensa") as Label3D).text],
		(c1.get_node("Numero") as Label3D).text == "RAID 1" and (c1.get_node("Recompensa") as Label3D).text.begins_with("฿ ") and (c1.get_node("Recompensa") as Label3D).text.length() > 5)
	ok("cartaz 2 marcado como bloqueado", (da_dawn[1].get_node("Estado") as Label3D).text == "bloqueada")
	j.global_position = c1.global_position + (c1.global_basis.z * 1.2) - Vector3.UP * 0.6
	j.velocity = Vector3.ZERO
	await q(3)
	ok("dica do E no cartaz (%s)" % cartazes.dica(), cartazes.dica().contains("RAID 1"))
	ok("E no cartaz inicia a raid 1", cartazes.interagir() and raid.ativa and raid.estagio == 1)
	raid.cancelar("teste")
	print("\nREPUTACAO_MORADORES_CARTAZES %d conferem | %d divergem" % [_o, _f])
	modo.set("progresso_forcado", "")
	quit(1 if _f > 0 else 0)
