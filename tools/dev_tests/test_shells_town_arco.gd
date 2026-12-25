extends SceneTree
# ============================================================================
#  SHELLS TOWN — O ARCO DO CAPITÃO MORGAN (fase B, 04/12/2026; docs/SHELLS_TOWN_PLANO.md), na cena REAL do Modo História:
#    o caçador preso (Coby) → os bolinhos da Rika → as espadas do Zoro (Helmeppo) → o Capitão Morgan → a despedida do Coby.
#    "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_shells_town_arco.gd
# ============================================================================
const Missoes := preload("res://src/historia/missoes/missoes.gd")
const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")
const Provisoes := preload("res://src/historia/tripulantes/provisoes.gd")
const CombateDoAliado := preload("res://src/historia/tripulantes/combate_do_aliado.gd")
const CADEIA := ["o_cacador_preso", "os_bolinhos_da_rika", "as_espadas_do_zoro", "o_capitao_morgan", "a_despedida_do_coby"]
var falhas := 0
var oks := 0
var cena
var prog: ProgressaoDoPersonagem
var j: Node3D
var arco: ArcoDoMorgan


func ok(msg: String, cond: bool) -> void:
	if cond:
		oks += 1
	else:
		falhas += 1
	print(("  ✅ " if cond else "  ❌ ") + msg)


func q(n: int) -> void:
	for i in n:
		await process_frame


func _init() -> void:
	_rodar.call_deferred()


func _ir(p: Vector3, quadros := 30) -> void:
	j.global_position = p
	j.set("velocity", Vector3.ZERO)
	await q(quadros)


func _esperar_cenas() -> void:
	for i in 400:
		if not CenaCinematografica.alguma_rodando(self):
			return
		await create_timer(0.05).timeout


func _npc(tipo: String) -> NpcDaIlha:
	for x in (cena.get("_npcs") as NpcsDaIlha).npcs:
		if is_instance_valid(x) and x.tipo == tipo:
			return x
	return null


func _chefe() -> PersonagemMinePiece:
	for p in arco.inimigos:
		if is_instance_valid(p) and bool(p.get_meta("arco_chefe", false)):
			return p
	return null


## Bate a cada 0,3 s de relógio até cair (o chefe tem pausa entre as barras de vida).
func _derrubar(alvo: Node) -> int:
	var golpes := 0
	while is_instance_valid(alvo) and not alvo.has_meta("arco_caiu") and golpes < 200:
		alvo.call("take_damage", 500.0, j.global_position)
		golpes += 1
		await create_timer(0.3).timeout
	return golpes


func _rodar() -> void:
	var arq := "user://test_shells_town_arco.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arq))
	load("res://src/historia/ModoHistoria.gd").set("progresso_forcado", arq)
	var pe := ProgressaoDoPersonagem.carregar(arq)
	pe.corpo = "masculino"
	pe.salvar(arq)
	root.get_node("GameFlow").start_story()
	for i in 3000:
		await create_timer(0.05).timeout
		if get_first_node_in_group("player") != null and current_scene != null and current_scene.has_method("ir_a_ilha") and current_scene.get("_hud") != null:
			break
	await create_timer(4.0).timeout
	cena = current_scene
	prog = cena.get("progressao")
	j = get_first_node_in_group("player")
	j.set_meta("damage_immune", true)
	arco = cena.get("arco_do_morgan")
	prog.missoes["a_partida"] = {"estado": Missoes.ENTREGUE, "abates": 1}
	prog.ilhas_visitadas.append(Ilhas.COMERCIO)

	print("\n-- a tabela e a ilha --")
	var anterior := "a_partida"
	var em_ordem := true
	for m in CADEIA:
		em_ordem = em_ordem and Missoes.existe(m) and Missoes.dados(m)["depois_de"] == anterior and Missoes.dados(m)["ilha"] == Ilhas.QUARTA
		anterior = m
	ok("5 missões em cadeia depois da partida, todas em Shells Town", em_ordem)
	ok("a 4ª ilha é Shells Town", Ilhas.QUARTA == "ilha_marinha_153" and Ilhas.nome(Ilhas.QUARTA) == "Shells Town")
	ok("a ordem só vale dentro do mesmo NPC (dono, 19/12): Morgan (Coby) não espera a mãe da Rika", not Missoes.falta_a_anterior("o_capitao_morgan", prog))
	cena.call("ir_a_ilha", Ilhas.QUARTA)
	await create_timer(12.0).timeout
	for t in ["npc_coby", "npc_rika", "npc_mae_da_rika"]:
		var n := _npc(t)
		ok("%s no mapa e dá missão" % t, n != null and n.loja() != null)
	ok("o Coby oferece o caçador preso", _npc("npc_coby").missao(prog) == "o_cacador_preso")

	print("\n-- 1. o caçador preso --")
	ok("aceita (Coby)", prog.aceitar_missao("o_cacador_preso"))
	await _ir(arco.cruz.global_position + Vector3(0, 20, 30), 120)
	ok("perto, o chão do pátio foi medido (y %.1f)" % arco.cruz.global_position.y, bool(arco.cruz.get_meta("chao_medido")) and arco.cruz.global_position.y > 4.0)
	ok("a cruz tem marcador", arco.cruz.is_in_group("objetivo_de_missao"))
	print("\n-- o bar e a prisão do Zoro (09/12/2026) --")
	ok("o bar st_bar está no mapa (%s)" % str(arco.bar), arco.bar != Vector3.ZERO)
	var bar_porta: Vector3 = arco.bar + ArcoDoMorgan.PORTA_DO_BAR
	await _ir(Vector3(bar_porta.x, arco.bar.y + 12.0, bar_porta.z), 120)
	ok("dica na porta do bar: \"%s\"" % arco.dica(), arco.dica().contains("bar") or arco.bar_visto)
	var rodou: bool = arco.bar_visto or arco.interagir()
	ok("E na porta → a cutscene da prisão toca e deixa Zoro/Helmeppo/marinheiros em cena (%d)" % arco._objetos.size(), rodou and (arco.cena.rodando() or arco.bar_visto))
	arco.cena.pular()
	await q(5)
	ok("a cena limpou os objetos e só toca uma vez", arco._objetos.is_empty() and arco.ao_alcance().get("missao", "") != "bar")
	await _ir(arco.cruz.global_position + Vector3(1.0, 1.0, 1.0), 20)
	ok("o Zoro está amarrado na cruz", arco._zoro != null and arco._zoro.global_position.distance_to(arco.cruz.global_position) < 1.0)
	ok("dica: \"%s\"" % arco.dica(), arco.dica().contains("amarrado"))
	ok("E → conta e a cena toca", arco.interagir() and arco.cena.rodando())
	arco.cena.pular()
	await q(5)
	ok("pronta e entregue ao Coby", prog.estado_da_missao("o_cacador_preso") == Missoes.PRONTA and prog.entregar_missao("o_cacador_preso"))

	print("\n-- 2. os bolinhos da Rika --")
	ok("a vez é da Rika (o Coby espera)", _npc("npc_rika").missao(prog) == "os_bolinhos_da_rika" and prog.aceitar_missao("os_bolinhos_da_rika"))
	await _esperar_cenas()
	await _ir(arco.cruz.global_position + Vector3(1.0, 1.0, 1.0), 20)
	ok("dica: \"%s\"" % arco.dica(), arco.dica().contains("bolinhos"))
	ok("E → os bolinhos, o Helmeppo na cena (%d objetos)" % arco._objetos.size(), arco.interagir() and arco._objetos.size() >= 3)
	arco.cena.pular()
	await q(5)
	ok("a cena limpou os objetos; pronta e entregue", arco._objetos.is_empty() and prog.entregar_missao("os_bolinhos_da_rika"))

	print("\n-- 3. as espadas do Zoro --")
	ok("aceita (mãe da Rika)", prog.aceitar_missao("as_espadas_do_zoro"))
	await _esperar_cenas()
	var base := ArcoDoMorgan.CENTRO + Vector3(ArcoDoMorgan.BASE.x, 30, ArcoDoMorgan.BASE.y)
	await _ir(base + Vector3(0, 0, 120), 60)
	ok("longe da base ninguém nasce", arco.inimigos.is_empty())
	await _ir(base + Vector3(0, 0, 25), 60)
	var helmeppo := _chefe()
	ok("chegando, nascem o Helmeppo e %d marinheiros" % (arco.inimigos.size() - 1), helmeppo != null and arco.inimigos.size() == ArcoDoMorgan.MARINHEIROS_M3 + 1)
	ok("o Helmeppo é chefe, hostil e marcado", helmeppo != null and bool(helmeppo.ficha.get("chefe")) and str(helmeppo.ficha["faccao"]).begins_with("raid:")
		and helmeppo.is_in_group("objetivo_de_missao") and str(helmeppo.ficha["nome"]) == "Helmeppo")
	ok("o Helmeppo tem 4× a vida do mod no nível %d (%.0f)" % [prog.nivel, float(helmeppo.ficha["vida"]) if helmeppo else 0.0],
		helmeppo != null and is_equal_approx(float(helmeppo.ficha["vida"]), ArcoDeIlha.vida_de_chefe("", 20.0 * ArcoDoMorgan.VIDA_HELMEPPO)))
	ok("a estátua do Morgan está de pé diante do quartel", arco.estatua != null and not arco.estatua_caida)
	await _ir(base + Vector3(0, 0, 200), 60)
	ok("indo embora, eles somem", arco.inimigos.is_empty())
	await _ir(base + Vector3(0, 0, 25), 60)
	helmeppo = _chefe()
	var marinheiro: PersonagemMinePiece = null
	for p in arco.inimigos:
		if p != helmeppo:
			marinheiro = p
	await _derrubar(marinheiro)
	await q(5)
	ok("um marinheiro caído NÃO conta", prog.abates_da_missao("as_espadas_do_zoro") == 0)
	var golpes := await _derrubar(helmeppo)
	await q(5)
	ok("o Helmeppo caiu (%d golpes) → pronta; os outros largam as armas" % golpes,
		prog.estado_da_missao("as_espadas_do_zoro") == Missoes.PRONTA and arco.inimigos.is_empty())
	ok("entregue à mãe da Rika", prog.entregar_missao("as_espadas_do_zoro"))

	print("\n-- 4. o Capitão Morgan --")
	ok("aceita (Coby)", prog.aceitar_missao("o_capitao_morgan"))
	await _esperar_cenas()
	await _ir(base + Vector3(0, 0, 25), 60)
	ok("sem soltar o Zoro, o Morgan não aparece", arco.inimigos.is_empty())
	await _ir(arco.cruz.global_position + Vector3(1.0, 1.0, 1.0), 20)
	ok("dica: \"%s\"" % arco.dica(), arco.dica().contains("soltar"))
	ok("E → o Zoro solto, de pé ao lado da cruz", arco.interagir() and arco.zoro_solto)
	arco.cena.pular()
	await q(10)
	ok("o Zoro saiu da cruz", arco._zoro.global_position.distance_to(arco.cruz.global_position) > 1.2)
	await _ir(base + Vector3(0, 0, 25), 60)
	var morgan := _chefe()
	ok("o Capitão Morgan nasce com %d marinheiros" % (arco.inimigos.size() - 1), morgan != null and str(morgan.ficha["nome"]).begins_with("Capitão Morgan")
		and arco.inimigos.size() == ArcoDoMorgan.MARINHEIROS_M4 + 1)
	ok("o Morgan tem 4,5× a vida do mod × o nível (%.0f)" % float(morgan.ficha["vida"]), morgan != null
		and is_equal_approx(float(morgan.ficha["vida"]), ArcoDeIlha.vida_de_chefe("", 80.0 * ArcoDoMorgan.VIDA_MORGAN)))
	var xp0 := prog.xp + prog.nivel * 1000000
	golpes = await _derrubar(morgan)
	await q(5)
	ok("o Morgan caiu (%d golpes) → pronta, e deu XP" % golpes, prog.estado_da_missao("o_capitao_morgan") == Missoes.PRONTA
		and prog.xp + prog.nivel * 1000000 > xp0)
	ok("entregue ao Coby", prog.entregar_missao("o_capitao_morgan"))
	await create_timer(1.6).timeout
	ok("a estátua caiu junto com o Morgan", arco.estatua_caida and absf((arco.estatua.find_child("Corpo", true, false) as Node3D).rotation.x) > 1.4)

	print("\n-- 4b. o Zoro entra na tripulação (05/12/2026) --")
	var id_zoro := Tripulacao.id_do_humano(VisualDoZoro.CHAVE)
	var gravado: Dictionary = prog.dados_de("recrutas").get(VisualDoZoro.CHAVE, {})
	ok("entregue a missão 4, o Zoro foi gravado como recruta (%s)" % str(gravado.keys()), not gravado.is_empty() and gravado.get("visual") is Dictionary
		and str(gravado.get("perfil", "")) == "zoro" and not bool(gravado.get("pendente", true)))
	ok("e está entre os membros da tripulação", Provisoes.estado(prog).membros.has(id_zoro))
	ok("aparece entre os aliados do barco", Tripulacao.disponiveis(prog).any(func(a: Dictionary) -> bool: return str(a.id) == id_zoro))
	var ficha_z := Tripulacao.ficha_recrutada(prog, VisualDoZoro.CHAVE)
	ok("a ficha lida do save leva o visual e o perfil (antes eram descartados)", ficha_z.get("visual") is Dictionary and ficha_z.get("perfil") == "zoro")
	ok("saiu da cruz (agora anda com o jogador)", arco._zoro == null)
	var a_bordo_z := TripulanteHumano.new()
	root.add_child(a_bordo_z)
	a_bordo_z.montar(VisualDoZoro.CHAVE, null, ficha_z)
	await q(2)
	ok("o tripulante tem o corpo em caixas com a bandana", a_bordo_z.find_child("Rig", true, false) != null
		and str(a_bordo_z.get_node("Corpo").get_meta("corpo_historia", "")) == "masculino")
	a_bordo_z.queue_free()
	var pz := CombateDoAliado.perfil_de_ficha("zoro")
	var pm := CombateDoAliado.perfil_de_ficha("marine")
	ok("perfil de espadachim: mais dano e golpe mais rápido que o marinheiro (%.0f/%.1fs)" % [pz.dano, pz.recarga], pz.dano > pm.dano and pz.recarga < pm.recarga)
	# tripulação cheia: fica pendente e entra quando abre vaga; depois de entrar, tirar não o traz de volta
	var cheio := ProgressaoDoPersonagem.new()
	var est := Provisoes.estado(cheio)
	for k in Provisoes.MAX_MEMBROS:
		est.membros["fantasma_%d" % k] = {"vida": 100.0, "vida_max": 100.0, "morto": false}
	ok("tripulação cheia → pendente", VisualDoZoro.recrutar(cheio) == VisualDoZoro.Entrada.PENDENTE and not VisualDoZoro.na_tripulacao(cheio))
	est.membros.erase("fantasma_0")
	ok("abriu vaga → entrou", VisualDoZoro.recrutar(cheio) == VisualDoZoro.Entrada.ENTROU and est.membros.has(id_zoro))
	est.membros.erase(id_zoro)
	ok("tirado pelo jogador, não volta sozinho", VisualDoZoro.recrutar(cheio) == VisualDoZoro.Entrada.JA_ESTAVA and not est.membros.has(id_zoro))
	# o morador capturado (modelo + visual) também mantém o visual na ficha lida
	cheio.sistemas["recrutas"] = {"recruta_1": {"modelo": "mp_pirate", "nome": "Morador", "vida": 80.0, "visual": {"corpo": "feminino", "tom": "claro"}}}
	ok("morador capturado: a ficha lida mantém o visual", Tripulacao.ficha_recrutada(cheio, "recruta_1").get("visual", {}).get("corpo") == "feminino")
	ok("vida-base de chefe de arco presa em 120–700 (23/12/2026)", ArcoDeIlha.vida_de_chefe("mp_x", 60.0) == 120.0 and ArcoDeIlha.vida_de_chefe("mp_crocodile", 1350.0) == 700.0
		and ArcoDeIlha.vida_de_chefe("mp_kuro", 576.0) == 576.0 and ArcoDeIlha.vida_de_chefe("mp_smoker", 2000.0) == 2000.0)

	print("\n-- 5. a despedida do Coby --")
	ok("aceita (mãe da Rika)", prog.aceitar_missao("a_despedida_do_coby"))
	await _esperar_cenas()
	await _ir(arco.ponta_do_pier + Vector3(0, 1.0, -1.0), 30)
	ok("na ponta do píer (%s): \"%s\"" % [arco.ponta_do_pier, arco.dica()], arco.dica().contains("Coby"))
	ok("E → a despedida, com o Coby e os marinheiros na cena", arco.interagir() and arco._objetos.size() >= 5)
	arco.cena.pular()
	await q(5)
	ok("pronta e entregue: o arco termina", prog.entregar_missao("a_despedida_do_coby") and arco.ao_alcance().is_empty())

	print("\nSHELLS_TOWN_ARCO %d/%d" % [oks, oks + falhas])
	quit(1 if falhas > 0 else 0)
