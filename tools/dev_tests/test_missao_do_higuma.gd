extends SceneTree
## Dawn Island, aprimoramento de 03/12/2026: o Partys Bar aberto, a Makino (bebidas + missão) e o duelo de velho oeste com o Higuma.
##   "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_missao_do_higuma.gd
## Cobre: as REGRAS do duelo (N escondido 3–10, 2 s de Z, 1,5 s de mira, 1º clique), a loja do bar, o bar sempre aberto x uma casa comum e o
## ORQUESTRADOR inteiro com um jogador de teste (vitória pelo clique no Higuma; derrota por clique errado e por Z lento, com morte instantânea
## e a missão de volta ao começo). Não cobre: sensação do duelo, câmera e efeitos na tela (precisa de playtest).
const Missoes := preload("res://src/historia/missoes/missoes.gd")
const Provisoes := preload("res://src/historia/tripulantes/provisoes.gd")
var falhas := 0


func ok(valor: bool, texto: String) -> void:
	print(("  ✅ " if valor else "  ❌ ") + texto)
	if not valor:
		falhas += 1


func _init() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	_regras()
	_loja_e_missao()
	await _bar_aberto()
	await _orquestrador()
	print("test_missao_do_higuma: %d falhas" % falhas)
	quit(falhas)


func _regras() -> void:
	print("— regras do duelo")
	var vistos := {}
	for s in 400:
		var rng := RandomNumberGenerator.new()
		rng.seed = s
		vistos[RegrasDoDueloOeste.new(rng).pedidos] = true
	var faixa := vistos.keys()
	faixa.sort()
	ok(faixa == [3, 4, 5, 6, 7, 8, 9, 10], "N sorteado cobre 3..10 e só isso: %s" % str(faixa))
	var r := RegrasDoDueloOeste.new()
	for k in r.pedidos - 1:
		r.apertar_z()
	ok(r.fase == RegrasDoDueloOeste.Fase.Z, "N−1 apertos ainda é Z")
	r.passar(1.0)
	ok(r.apertar_z() and r.fase == RegrasDoDueloOeste.Fase.MIRA, "o N-ésimo aperto (dentro de 2 s) passa para a mira")
	r.atirar(true)
	ok(r.fase == RegrasDoDueloOeste.Fase.VITORIA, "acertar o clique = vitória")
	r.atirar(false)
	ok(r.fase == RegrasDoDueloOeste.Fase.VITORIA, "cliques depois do primeiro não contam")
	r = RegrasDoDueloOeste.new()
	r.passar(4.9)
	ok(r.fase == RegrasDoDueloOeste.Fase.Z, "aos 4,9 s o Z ainda vale (prazo de 5 s)")
	r.passar(0.15)
	ok(r.fase == RegrasDoDueloOeste.Fase.DERROTA and r.motivo == "z_lento", "Z não completo em 5 s = derrota (z_lento)")
	r = RegrasDoDueloOeste.new()
	for k in r.pedidos:
		r.apertar_z()
	r.passar(1.4)
	ok(r.fase == RegrasDoDueloOeste.Fase.MIRA, "1,4 s de mira ainda vale")
	r.passar(0.2)
	ok(r.fase == RegrasDoDueloOeste.Fase.DERROTA and r.motivo == "lento", "passou de 1,5 s = o Higuma atira primeiro")
	r = RegrasDoDueloOeste.new()
	for k in r.pedidos:
		r.apertar_z()
	r.atirar(false)
	ok(r.fase == RegrasDoDueloOeste.Fase.DERROTA and r.motivo == "errou", "errar o clique = derrota")


func _loja_e_missao() -> void:
	print("— Makino: missão + bebidas")
	ok(Missoes.existe("o_bandido_higuma") and Missoes.dados("o_bandido_higuma")["npc"] == "npc_makino", "missão na tabela, dada pela Makino")
	ok(NpcDaIlha.FICHAS.has("npc_makino") and NpcDaIlha.FICHAS.has("npc_higuma"), "fichas da Makino e do Higuma")
	ok(BibliotecaDeModelos.padrao().comportamento_do_modelo("npc_makino") == "npc_makino", "a Makino está na loja do editor (comportamento npc_makino)")
	var prog := ProgressaoDoPersonagem.new()
	prog.ilha = "ilha_vila_comercio"
	prog.ouro = 100
	var loja = load(str(NpcDaIlha.FICHAS["npc_makino"]["loja"])).new()
	loja.set("npc", "npc_makino")
	loja.set("missao", "o_bandido_higuma")
	loja.set("progressao", prog)
	var linhas: Array = loja.linhas(prog, null)
	var ids := linhas.map(func(l: Dictionary) -> String: return str(l["id"]))
	ok(ids[0] == "o_bandido_higuma" and Provisoes.BEBIDAS_DO_BAR.all(func(b: String) -> bool: return b in ids), "janela: a missão e as 4 bebidas %s" % str(ids))
	var antes := int(Provisoes.estado(prog).estoque.get("saque", 0))
	var msg: String = loja.executar(prog, null, "comprar", "saque")
	ok(int(Provisoes.estado(prog).estoque.get("saque", 0)) == antes + 1 and prog.ouro == 100 - int(Provisoes.ITENS["saque"]["preco"]), "comprar saquê: estoque +1 e moedas −preço (%s)" % msg)
	ok(loja.executar(prog, null, "aceitar", "o_bandido_higuma").begins_with("Missão aceita"), "aceitar a missão pela mesma janela")
	ok(prog.estado_da_missao("o_bandido_higuma") == Missoes.ACEITA, "missão aceita")
	ok(ResourceLoader.exists("res://assets/models/alimentos_voxel/saque.glb"), "o saquê tem modelo voxel para a mão")


func _bar_aberto() -> void:
	print("— Partys Bar sempre aberto")
	var casas := CasasInterativas.new()
	root.add_child(casas)
	casas.jogador_de = func() -> Node3D: return null
	var bar := BibliotecaDeModelos.carregar_glb("res://mapas/modelos/dawn_partys_bar.glb")
	var casa := BibliotecaDeModelos.carregar_glb("res://mapas/modelos/dawn_casa_prefeito.glb")
	root.add_child(bar)
	root.add_child(casa)
	casa.position = Vector3(200, 0, 0)       # longe de tudo: ninguém perto
	casas.registrar_modelo(bar, true)
	var portas_bar := casas.abertas("porta") + casas.abertas("janela")
	casas.registrar_modelo(casa)
	await process_frame
	casas.assentar_agora()
	var total := 0
	for f in casas.folhas:
		total += 1
	ok(portas_bar >= 3, "o bar nasce com portas/janelas abertas: %d" % portas_bar)
	ok(casas.abertas("porta") + casas.abertas("janela") == portas_bar, "sem ninguém perto: só as do bar continuam abertas (%d de %d folhas)" % [portas_bar, total])
	# Regressão (03/12/2026): ilha descarregada = nós liberados ainda na lista; o `_process` não pode abortar e a poda tem de limpá-los.
	var antes := casas.folhas.size()
	bar.free()
	for i in 70:
		casas._process(0.016)
	ok(casas.folhas.size() < antes and casas.folhas.all(func(f: Dictionary) -> bool: return is_instance_valid(f["no"])),
		"modelo liberado: o _process segue e a poda tira as folhas mortas (%d → %d)" % [antes, casas.folhas.size()])
	casas.queue_free()
	casa.queue_free()


func _orquestrador() -> void:
	print("— orquestrador (cena + duelo) com jogador de teste")
	var mundo := Node3D.new()
	mundo.name = "Mundo"
	root.add_child(mundo)
	var chao := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(200, 1, 200)
	forma.shape = caixa
	chao.add_child(forma)
	chao.position = Vector3(0, -0.5, 0)
	mundo.add_child(chao)
	var npcs := NpcsDaIlha.new()
	mundo.add_child(npcs)
	var makino := NpcDaIlha.new()
	makino.tipo = "npc_makino"
	makino.rotation.y = deg_to_rad(-90.0)           # olha para +X (como no mapa)
	mundo.add_child(makino)
	npcs.npcs.append(makino)
	var j := _JogadorDeTeste.new()
	mundo.add_child(j)
	var cam := Camera3D.new()
	mundo.add_child(cam)
	cam.current = true
	var prog := ProgressaoDoPersonagem.new()
	prog.ilha = "ilha_vila_comercio"
	var m := MissaoDoHiguma.new()
	m.progressao = prog
	m.npcs = npcs
	m.jogador_de = func() -> Node3D: return j
	m.escala_de_tempo = 0.02
	mundo.add_child(m)
	await physics_frame
	await physics_frame
	var g := m.geometria()
	ok(not g.is_empty() and (g["centro"] as Vector3).distance_to(Vector3(15, 0, 0)) < 0.2, "ponto do duelo 15 m à frente da Makino, na rua: %s" % str(g.get("centro")))

	# 1) vitória
	prog.aceitar_missao("o_bandido_higuma")
	j.global_position = g["centro"]
	await _ate(func() -> bool: return m.regras != null, 6.0)
	ok(m.regras != null and m.etapa == MissaoDoHiguma.Etapa.DUELO, "chegar ao ponto com a missão aceita dispara a cena e o Z aparece")
	ok(is_instance_valid(m.higuma) and m.higuma.global_position.distance_to(g["higuma"]) < 1.0, "o Higuma está no lugar dele, a 12 m do jogador")
	ok(bool(j.get_meta("is_frozen", false)) and bool(j.get_meta("damage_immune", false)), "jogador travado e imune durante a cena")
	for k in m.regras.pedidos:
		m._ao_apertar_z()
	ok(m.regras.fase == RegrasDoDueloOeste.Fase.MIRA and is_equal_approx(Engine.time_scale, MissaoDoHiguma.CAMERA_LENTA), "Z completo → mira em câmera lenta (×%.1f)" % Engine.time_scale)
	var cam_d := root.get_camera_3d()
	var alvo := cam_d.unproject_position(m.higuma.global_position + Vector3.UP * 0.9)
	ok(m.clique_acerta(alvo) and not m.clique_acerta(alvo + Vector2(300, 0)), "o clique no corpo acerta; 300 px ao lado, não")
	m._ao_clicar(alvo)
	ok(m.resultado == "vitoria" and prog.estado_da_missao("o_bandido_higuma") == Missoes.PRONTA, "vitória: missão pronta para entregar à Makino")
	ok(is_instance_valid(m.bala) and is_equal_approx(Engine.time_scale, MissaoDoHiguma.BALA_LENTA), "o tiro: a bala voa em câmera lenta (×%.2f)" % Engine.time_scale)
	await process_frame
	await process_frame
	var cam_b := root.get_camera_3d()
	ok(is_instance_valid(m.bala) and cam_b.global_position.distance_to(m.bala.global_position) < 1.2,
		"a câmera segue a bala (%.2f m dela)" % (cam_b.global_position.distance_to(m.bala.global_position) if is_instance_valid(m.bala) else -1.0))
	var h_vivo := m.higuma
	await _ate(func() -> bool: return not is_instance_valid(m.bala), 3.0)
	ok(is_equal_approx(Engine.time_scale, 1.0), "impacto: o tempo voltou ao normal")
	await process_frame
	var cam_m := root.get_camera_3d()
	var na_tela := is_instance_valid(h_vivo) and not cam_m.is_position_behind(h_vivo.global_position) \
		and Rect2(Vector2.ZERO, root.get_visible_rect().size).has_point(cam_m.unproject_position(h_vivo.global_position + Vector3.UP * 0.8)) \
		and cam_m.global_position.distance_to(h_vivo.global_position) < 6.0
	ok(na_tela, "a câmera foca o Higuma caindo (no quadro, a menos de 6 m)")
	await _ate(func() -> bool: return is_instance_valid(h_vivo) and absf(h_vivo.rotation.x) > deg_to_rad(80.0), 3.0)
	ok(is_instance_valid(h_vivo) and absf(h_vivo.rotation.x) > deg_to_rad(80.0), "o Higuma cai de costas (%.0f°)" % (rad_to_deg(h_vivo.rotation.x) if is_instance_valid(h_vivo) else 0.0))
	await _ate(func() -> bool: return m.etapa == MissaoDoHiguma.Etapa.OCIOSO, 4.0)
	ok(not bool(j.get_meta("is_frozen", false)) and not j.has_meta("damage_immune"), "fim: jogador destravado e sem imunidade")
	ok(j.mortes == 0, "ninguém morreu na vitória")

	# 2) derrota por clique errado
	prog.missoes.erase("o_bandido_higuma")
	prog.aceitar_missao("o_bandido_higuma")
	j.global_position = g["centro"]
	await _ate(func() -> bool: return m.regras != null, 6.0)
	for k in m.regras.pedidos:
		m._ao_apertar_z()
	m._ao_clicar(Vector2(2, 2))
	ok(m.resultado == "derrota" and j.mortes == 1, "clique errado: derrota e morte")
	ok(j.ao_morrer_na_morte == Callable(MorteDoJogador, "iniciar"), "morte instantânea: a reanimação do coração foi pulada")
	ok(j.ao_morrer == j.gancho_original, "o gancho de morte do jogador foi devolvido")
	ok(prog.estado_da_missao("o_bandido_higuma") == Missoes.DISPONIVEL, "a missão voltou ao começo (a Makino oferece de novo)")
	ok(is_equal_approx(Engine.time_scale, 1.0) and is_equal_approx(AudioServer.playback_speed_scale, 1.0), "tempo e áudio normais depois da derrota")

	# 3) derrota por Z lento
	j.morrendo = false
	prog.aceitar_missao("o_bandido_higuma")
	await _ate(func() -> bool: return m.regras != null, 6.0)
	await create_timer(0.3, true, false, true).timeout     # o cartão some com um fade de 0,2 s
	ok(is_instance_valid(m.tela) and m.tela._dica.visible and m.tela._dica.text.contains("Z") and m.tela._barra_fundo.visible
		and not m.tela._cartao.visible, "durante o Z: a ordem \"%s\" e a barra de tempo aparecem; o cartão já saiu" % (m.tela._dica.text if is_instance_valid(m.tela) else "?"))
	await _ate(func() -> bool: return m.resultado == "derrota", RegrasDoDueloOeste.TEMPO_DO_Z + 2.0)   # o prazo do Z é em tempo REAL
	ok(m.resultado == "derrota" and j.mortes == 2, "sem apertar Z por %d s: derrota e morte" % int(RegrasDoDueloOeste.TEMPO_DO_Z))
	ok(not bool(j.get_meta("is_frozen", false)), "jogador destravado depois do Z lento")

	# 4) cena abortada não deixa resto
	j.morrendo = false
	prog.aceitar_missao("o_bandido_higuma")
	await _ate(func() -> bool: return m.etapa != MissaoDoHiguma.Etapa.OCIOSO, 3.0)
	var h := m.higuma
	m.abortar()
	await process_frame
	ok(m.etapa == MissaoDoHiguma.Etapa.OCIOSO and not is_instance_valid(h) and not bool(j.get_meta("is_frozen", false)), "abortar: sem Higuma, jogador solto")
	ok(prog.estado_da_missao("o_bandido_higuma") == Missoes.ACEITA, "abortar não dá prêmio nem castigo")
	mundo.queue_free()


func _ate(condicao: Callable, limite: float) -> void:
	var fim := Time.get_ticks_msec() + int(limite * 1000.0)
	while not condicao.call() and Time.get_ticks_msec() < fim:
		await process_frame


## O mínimo do Player que a missão usa: posição, morte (`die_and_respawn` + `ao_morrer`), `morrendo`.
class _JogadorDeTeste extends CharacterBody3D:
	var morrendo := false
	var mortes := 0
	var gancho_original := Callable(self, "_nada")
	var ao_morrer := gancho_original
	var ao_morrer_na_morte := Callable()

	func _ready() -> void:
		add_to_group("player")

	func _nada(_q: Node3D, _c := false) -> void:
		pass

	func die_and_respawn() -> void:
		mortes += 1
		morrendo = true
		ao_morrer_na_morte = ao_morrer
