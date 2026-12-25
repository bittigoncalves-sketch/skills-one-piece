extends SceneTree
## A morte da Kaya no MAPA REAL (headless): quedas, abandono, túmulo, NPC ausente, vingança, partida sem navio e compra do Merry.
const Missoes := preload("res://src/historia/missoes/missoes.gd")
const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")
const R := preload("res://src/historia/consequencias/regras.gd")
const Barcos := preload("res://src/historia/npcs/loja_de_barcos.gd")
const K := "syrup_kaya"
var falhas := 0
var cena: Node
var prog: ProgressaoDoPersonagem
var j: Node3D
var arco: ArcoDoKuro


func ok(sim: bool, msg: String) -> void:
	print(("OK " if sim else "FALHA ") + msg)
	falhas += 0 if sim else 1


func _init() -> void:
	_rodar.call_deferred()


func _ir(p: Vector3, s := 0.6) -> void:
	j.global_position = p
	j.set("velocity", Vector3.ZERO)
	await create_timer(s).timeout


func _npc(tipo: String) -> bool:
	return (cena.get("_npcs") as NpcsDaIlha).npcs.any(func(n) -> bool: return is_instance_valid(n) and not n.is_queued_for_deletion() and n.tipo == tipo)


func _esperar(cond: Callable, s: float) -> bool:
	for i in int(s * 10):
		if cond.call():
			return true
		await create_timer(0.1).timeout
	return cond.call()


## Volta ao começo da crise (a mesma sessão testa mais de um jeito de perder).
func _rearmar() -> void:
	for m in ["a_ladeira", "os_gatos_de_guarda", "o_capitao_kuro"]:
		prog.missoes.erase(m)
	prog.sistemas.erase(R.CHAVE)
	ok(prog.aceitar_missao("a_ladeira") and R.estado(prog, K) == R.ARMADA, "crise armada")
	await create_timer(1.0).timeout                # aceitar põe a cena da missão numa FILA (toca instantes depois), e cena não gasta o relógio
	ok(await _esperar(func() -> bool: return not CenasDeMissao.ocupado(self) and not CenaCinematografica.alguma_rodando(self), 60.0), "a cena do aceite acabou")


## A faixa está mesmo na tela (visível de ponta a ponta), com este trecho?
func _na_tela(trecho: String, s := 14.0) -> bool:
	return await _esperar(func() -> bool:
		var a := cena.get_node_or_null("AvisoDeCrise")
		return a != null and trecho in str(a.call("na_tela")) and (a.get("_painel") as Control).is_visible_in_tree(), s)


func _rodar() -> void:
	var arq := "user://test_consequencias_kaya.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arq))
	load("res://src/historia/ModoHistoria.gd").set("progresso_forcado", arq)
	var pe := ProgressaoDoPersonagem.carregar(arq)
	pe.corpo = "masculino"
	pe.salvar(arq)
	root.get_node("GameFlow").start_story()
	await _esperar(func() -> bool: return get_first_node_in_group("player") != null and current_scene != null and current_scene.has_method("ir_a_ilha") and current_scene.get("_hud") != null, 150.0)
	await create_timer(4.0).timeout
	cena = current_scene
	prog = cena.get("progressao")
	j = get_first_node_in_group("player")
	arco = cena.get("arco_do_kuro")
	for m in ["o_mentiroso", "o_plano_do_mordomo"]:
		prog.missoes[m] = {"estado": Missoes.ENTREGUE, "abates": 1}
	cena.call("ir_a_ilha", Ilhas.SEXTA)
	await create_timer(12.0).timeout
	var vila := Vector3(4420, 12, -970)
	await _ir(vila, 3.0)
	ok(await _esperar(_npc.bind("npc_kaya"), 20.0), "a Kaya está na ilha")

	print("-- salvar, depois de cruzar a borda da ilha --")
	await _rearmar()
	var borda: Rect2 = cena.get("_ilhas").caixas[Ilhas.SEXTA]
	for i in 3:
		await _ir(Vector3(4420, 30, borda.end.y + 215.0), 0.3)
		await _ir(vila, 0.3)
	ok(R.alvo_abatido(prog, "kuro") and R.estado(prog, K) == R.SALVA, "o Kuro caiu: crise salva")
	ok(await _na_tela("a salvo", 2.0), "a faixa diz que a Kaya está a salvo")
	ok(not await _na_tela("abandonando", 9.0), "nenhum aviso atrasado de abandono depois de salva")

	# A conversa com a Kaya leva o jogador ao jardim: a cena pode começar assim que ele renasce. Anota quando ela tocou.
	var tocou: Array[float] = []
	var vigiar := func() -> void:
		if arco.cena.rodando() and R.estado(prog, K) == R.PERDIDA and tocou.is_empty():
			tocou.append(Time.get_ticks_msec() / 1000.0)
			var morte := cena.get_node_or_null("MorteDoJogador")
			print("CENA DA PERDA começou; jogador a %.0f m do túmulo; morrendo=%s, sequência de morte=%s" % [j.global_position.distance_to((arco.get("_tumulo") as Node3D).global_position), j.get("morrendo"), morte != null])
			ok(j.get("morrendo") != true and morte == null, "a cena espera a morte acabar")
	process_frame.connect(vigiar)
	print("-- 3 quedas --")
	await _rearmar()
	var rastreador := cena.get("_hud").get("_rastreador") as Label
	await create_timer(1.5).timeout
	var antes := R.restam(prog, K)
	await create_timer(3.0).timeout
	ok(absf(antes - R.restam(prog, K) - 3.0) < 0.6, "o relógio anda 3 s em 3 s (%.2f)" % (antes - R.restam(prog, K)))
	ok("Salve a Kaya" in rastreador.text, "a tela mostra a crise: %s" % rastreador.text.get_slice("\n", 0))
	ok("180 a 230" in R.Crises.resumo(K), "o risco diz o nível da ilha: %s" % R.Crises.resumo(K))
	var hud = cena.get("_hud")
	hud.toggle_main_menu()
	await create_timer(0.3).timeout
	antes = R.restam(prog, K)
	await create_timer(3.0).timeout
	ok(hud.pausa_aberta() and is_equal_approx(antes, R.restam(prog, K)), "menu de pausa: o relógio para (gastou %.2f s)" % (antes - R.restam(prog, K)))
	hud.toggle_main_menu()
	await create_timer(0.5).timeout
	ok(not hud.pausa_aberta(), "o menu fechou")
	for n in [1, 2, 3]:
		if n == 3:
			hud.abrir_loja((cena.get("_npcs") as NpcsDaIlha).npcs.filter(func(x) -> bool: return is_instance_valid(x) and x.tipo == "npc_kaya")[0])
			ok(hud.loja_aberta(), "janela da Kaya aberta na hora da perda")
		j.call("die_and_respawn")
		ok(await _na_tela("terceira" if n == 3 else "queda %d de 3" % n), "faixa na tela na queda %d" % n)
		ok(await _esperar(func() -> bool: return j.get("morrendo") == false, 20.0), "queda %d: renasceu" % n)
		await create_timer(0.5).timeout
		ok(R.estado(prog, K) == (R.PERDIDA if n == 3 else R.ARMADA), "depois da queda %d: %s" % [n, R.estado(prog, K)])
	ok(not hud.loja_aberta(), "a janela dela fechou")
	ok(prog.estado_da_missao("o_capitao_kuro") == Missoes.FALHOU, "a missão do Kuro se perdeu")
	ok(await _esperar(func() -> bool: return not _npc("npc_kaya"), 3.0), "a Kaya não está mais na ilha")
	await _ir(arco.ponto("jardim") + Vector3(6, 2, 8), 1.0)
	ok(await _esperar(func() -> bool: return not R.falta_contar(prog, K), 10.0) and not tocou.is_empty(), "a cena da perda toca (ainda rodando: %s)" % arco.cena.rodando())
	process_frame.disconnect(vigiar)
	arco.cena.pular()
	await create_timer(1.0).timeout
	var tumulo: Node3D = arco.get("_tumulo")
	ok(tumulo != null, "o túmulo existe")
	if tumulo != null:
		var de := tumulo.global_position + Vector3(0, 3, 1.6)
		var q := PhysicsRayQueryParameters3D.create(de, de + Vector3.DOWN * 8.0, 1)
		q.exclude = [tumulo.get_rid(), (j as CollisionObject3D).get_rid()]
		var hit := j.get_world_3d().direct_space_state.intersect_ray(q)
		ok(not hit.is_empty() and absf(hit["position"].y - tumulo.global_position.y) < 0.6, "o túmulo está no chão (%.2f x %s)" % [tumulo.global_position.y, str(hit.get("position", "nada"))])

	print("-- depois da perda --")
	j.set_meta("damage_immune", true)
	for m in ["a_ladeira", "os_gatos_de_guarda"]:
		prog.missoes[m] = {"estado": Missoes.ENTREGUE, "abates": 1}
	ok(Missoes.atual_do_npc("npc_merry", prog) == "a_vinganca_de_merry" and prog.aceitar_missao("a_vinganca_de_merry"), "o Merry pede a vingança")
	await _ir(arco.ponto("jardim") + Vector3(4, 1.5, 14), 1.0)
	ok(await _esperar(func() -> bool: return not arco.inimigos.is_empty(), 10.0), "o Kuro está no jardim")
	if not arco.inimigos.is_empty():
		var kuro: Node = arco.inimigos[0]
		ok(float(kuro.ficha["vida"]) > ArcoDeIlha.vida_de_chefe("", 180.0 * ArcoDoKuro.VIDA_KURO), "mais forte: vida %.0f" % float(kuro.ficha["vida"]))
		for i in 60:
			if not is_instance_valid(kuro) or kuro.has_meta("arco_caiu"):
				break
			kuro.call("take_damage", 500.0, j.global_position)
			await create_timer(0.3).timeout
	ok(prog.estado_da_missao("a_vinganca_de_merry") == Missoes.PRONTA and prog.entregar_missao("a_vinganca_de_merry"), "vingança cumprida")
	ok(prog.aceitar_missao("o_going_merry"), "a partida abre")
	await _ir(arco.ponto("pier") + Vector3(0, 1.0, 0), 1.0)
	ok("despedir-se" in arco.dica() and arco.interagir() and arco.cena.rodando(), "píer: %s" % arco.dica())
	arco.cena.pular()
	await create_timer(0.5).timeout
	ok(prog.entregar_missao("o_going_merry") and not prog.barcos.has("navio_going_merry") and prog.desbloqueios["ilha_setima"], "a rota abre, sem o navio")
	prog.ouro = 6000
	var loja := Barcos.new()
	var bib: BibliotecaDeModelos = arco.biblioteca
	ok(loja.linhas(prog, bib).any(func(l: Dictionary) -> bool: return l["id"] == "navio_going_merry"), "o vendedor tem o Merry")
	loja.executar(prog, bib, "comprar", "navio_going_merry")
	ok(prog.barcos.has("navio_going_merry") and prog.ouro == 1000, "comprado por 5000")

	print("-- abandono --")
	prog.missoes.erase("a_vinganca_de_merry")
	await _rearmar()
	# Logo além do limite de abandono: aqui a ilha ainda está "perto" para o arco, e a cena da perda chegou a tocar em alto-mar.
	var caixa: Rect2 = cena.get("_ilhas").caixas[Ilhas.SEXTA]
	await _ir(Vector3(4420, 30, caixa.end.y + 215.0), 1.0)
	j.set_physics_process(false)
	ok(await _na_tela("abandonando a ilha"), "faixa na tela ao sair da ilha")
	ok("VOLTE À ILHA" in R.linha_de_tela(prog), "avisa que saiu")
	prog.sistemas[R.CHAVE]["crises"][K]["fora"] = 58.5
	ok(await _esperar(func() -> bool: return R.estado(prog, K) == R.PERDIDA, 6.0), "não voltou: perdeu (%s)" % str(prog.sistemas[R.CHAVE]["crises"][K]["por"]))
	ok(await _na_tela("Você deixou a ilha"), "faixa na tela na perda por abandono")
	ok(R.falta_contar(prog, K) and not arco.cena.rodando(), "a cena não toca em alto-mar")
	j.set_physics_process(true)
	await _ir(arco.ponto("jardim") + Vector3(6, 2, 8), 1.0)
	ok(await _esperar(func() -> bool: return arco.cena.rodando(), 10.0), "de volta ao jardim, a cena conta o que houve")
	arco.cena.pular()
	prog.salvar(arq)
	ok(R.npc_ausente(ProgressaoDoPersonagem.carregar(arq), "npc_kaya"), "a perda está no save")
	print("KAYA_NO_MAPA falhas=%d" % falhas)
	quit(1 if falhas else 0)
