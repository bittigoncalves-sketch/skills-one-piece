extends SceneTree
## Paralisia na recepção de dano, NO JOGO (22/12/2026): PersonagemMinePiece, AnimalDaIlha, boneco de duelo, selvagem e besta do
## mar com o cérebro ligado: atingido, não anda nem fere; parados os golpes, volta a agir. CHEFES (Gorila-rei, Javali-Rei, humanoide
## com golpe próprio e com combo básico, Doll e Tashigi): o golpe anunciado PAUSA e depois sai. DesvioDeChefe: paralisado não teleporta.
## O golpe de prova vem sem origem e sem empurrão (o empurrão continua movendo o alvo por regra e mascararia a caminhada).
## Uso: tools/dev_tests/godot_seguro.sh -s res://tools/dev_tests/test_paralisia_npcs.gd
const PROGRESSO := "user://test_paralisia_npcs.json"
const LONGE := 7.0          # m: começa a perseguir
const GOLPE_A_CADA := 0.25  # s: menor que DUR_MIN (0,45), a paralisia não abre janela
const RAJADA := 4.0         # s

var falhas := 0
var jogador: Node3D
var centro := Vector3.ZERO
var tps := 60


func _init() -> void:
	_rodar.call_deferred()


func ok(sim: bool, msg: String) -> void:
	print(("OK " if sim else "FALHA ") + msg)
	falhas += 0 if sim else 1


func q(n: int) -> void:
	for i in n:
		await physics_frame


func _plana(v: Vector3) -> float:
	return Vector2(v.x, v.z).length()


func _rodar() -> void:
	await process_frame
	tps = Engine.physics_ticks_per_second
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", PROGRESSO)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PROGRESSO))
	var prog = load("res://src/historia/progressao.gd").carregar(PROGRESSO)
	prog.corpo = "masculino"
	prog.salvar(PROGRESSO)
	root.get_node("GameFlow").start_story()
	await q(150)
	jogador = get_first_node_in_group("player")
	if jogador == null:
		ok(false, "a cena do Modo História subiu")
		quit(1)
		return
	centro = jogador.global_position

	var so := OS.get_environment("SO")
	for nome: String in ["personagem", "animal", "boneco", "selvagem", "besta"]:
		if not so.is_empty() and not so.split(",").has(nome):
			continue
		var npc: Node3D = await _criar(nome)
		await _anda(nome, npc)
		await _ataca(nome, npc)
		npc.queue_free()
		await q(30)
	for nome: String in ["gorila", "javali", "chefe_golpe", "chefe_combo", "oficiais", "desvio", "mosquete"]:
		if not so.is_empty() and not so.split(",").has(nome):
			continue
		match nome:
			"gorila":
				await _chefe_bicho("Gorila-rei", "gorila_rei", "res://src/historia/bosses/gorila_rei/gorila_rei_da_ilha.gd", "giro", 3.0)
			"javali":
				await _chefe_bicho("Javali-Rei", "dawn_animal_javali_rei", "res://src/historia/dawn/eventos/javali_rei_da_ilha.gd", "pisada", 3.0)
			"chefe_golpe":
				await _chefe_golpe()
			"chefe_combo":
				await _chefe_combo()
			"oficiais":
				await _oficiais()
			"desvio":
				await _desvio()
			"mosquete":
				await _mosquete()
		for i in 90:
			_manter_jogador()
			await physics_frame

	DirAccess.remove_absolute(ProjectSettings.globalize_path(PROGRESSO))
	print("PARALISIA_NPCS falhas=%d" % falhas)
	quit(1 if falhas else 0)


## Distâncias (m) de partida para perseguir e para bater; a besta atira de longe.
var longe := LONGE
var perto := 1.4


func _personagem(id: String, extra: Dictionary, onde: Vector3) -> Node3D:
	var dados = load("res://src/historia/east_blue/dados_east_blue.gd")
	var ficha: Dictionary = dados.ficha(id).duplicate(true)
	ficha.merge(extra, true)
	var p = load("res://src/historia/east_blue/personagem_mine_piece.gd").new()
	p.montar(ficha, str(ficha.get("modelo", "")))
	p.position = onde
	p.ponto_de_origem = onde
	current_scene.add_child(p)
	p.max_health = 100000.0
	p.health = 100000.0
	return p


func _criar(nome: String) -> Node3D:
	longe = LONGE
	perto = 1.4
	var onde := centro + Vector3(LONGE, 0.5, 0)
	var npc: Node3D
	match nome:
		"personagem":
			var dados = load("res://src/historia/east_blue/dados_east_blue.gd")
			var ficha: Dictionary = dados.ficha("pirate")
			var p = load("res://src/historia/east_blue/personagem_mine_piece.gd").new()
			p.montar(ficha, str(ficha.get("modelo", "")))
			p.position = onde
			p.ponto_de_origem = onde
			current_scene.add_child(p)
			npc = p
		"animal":
			var a = load("res://src/historia/animais/animal_da_ilha.gd").new()
			current_scene.add_child(a)
			a.position = onde
			a.montar(BibliotecaDeModelos.padrao(), "bear", FichaDeAnimal.nova("predador", "quadrupede", {"nivel": 1}),
				{"centro": centro, "meio": Vector3(40, 5, 40), "base": Basis.IDENTITY})
			a.ponto_de_origem = onde
			a.alvo = jogador
			npc = a
		"boneco":
			var b := BonecoDeDuelo.new()
			b.position = onde
			current_scene.add_child(b)
			var c := CerebroDeInimigo.new()
			b.add_child(c)
			c.montar(b, func() -> Node3D: return jogador, onde, 0.0)
			npc = b
		"selvagem":
			var sv = load("res://src/historia/captura/personagem_selvagem.gd").new()
			sv.montar("dadan")
			sv.position = onde
			sv.casa = onde
			sv.jogador_de = func() -> Node3D: return jogador
			current_scene.add_child(sv)
			sv.call("_provocar")
			npc = sv
		"besta":
			var bib := BibliotecaDeModelos.padrao()
			var id := "besta_mar_bovina"
			var bt = load("res://src/historia/bestas_mar/besta_do_mar.gd").new()
			bt.montar(bib, id, {"tamanho": bib.tamanho_padrao(id), "rotacao_graus": Vector3.ZERO})
			longe = float(bt.ficha.alcance) + 8.0
			perto = minf(float(bt.ficha.alcance) * 0.6, 12.0)
			onde = centro + Vector3(longe, 0.5, 0)
			bt.position = onde
			current_scene.add_child(bt)
			bt.origem = onde
			bt.praia = onde
			bt.alvo_de = func() -> Node3D: return jogador
			bt.alvo = jogador
			bt.agressiva = true
			bt.mudar("idle")
			npc = bt
	npc.set("max_health", 100000.0)
	npc.set("health", 100000.0)
	await q(30)
	return npc


func _manter_jogador() -> void:
	jogador.global_position = Vector3(centro.x, jogador.global_position.y, centro.z)
	jogador.velocity = Vector3.ZERO
	jogador._vida.restaurar()


func _golpear(npc: Node3D) -> void:
	npc.take_damage(0.01, Vector3.ZERO)


## Metros andados no plano em `quadros`, com o jogador mantido no lugar.
func _percurso(npc: Node3D, quadros: int, golpear := false) -> float:
	var total := 0.0
	var antes := npc.global_position
	for i in quadros:
		if golpear and i % int(GOLPE_A_CADA * tps) == 0:
			_golpear(npc)
		_manter_jogador()
		await physics_frame
		total += _plana(npc.global_position - antes)
		antes = npc.global_position
	return total


func _anda(nome: String, npc: Node3D) -> void:
	# controle: espera começar a andar até o jogador
	var andando := false
	for i in 8 * tps:
		_manter_jogador()
		var antes := npc.global_position
		await physics_frame
		if _plana(npc.global_position - antes) > 0.02 and _plana(npc.global_position - jogador.global_position) > 3.0:
			andando = true
			break
	ok(andando, "%s: persegue o jogador (controle)" % nome)
	_golpear(npc)
	ok(ReacaoDeGolpe.paralisado(npc), "%s: o golpe paralisa" % nome)
	await q(2)
	var parado := await _percurso(npc, int(RAJADA * 0.5 * tps), true)
	ok(parado < 0.15, "%s: não anda enquanto apanha (%.2f m em %.1f s)" % [nome, parado, RAJADA * 0.5])
	npc.global_position = centro + Vector3(longe, 0.5, 0)
	await q(int(0.9 * tps))
	ok(not ReacaoDeGolpe.paralisado(npc), "%s: a paralisia acaba" % nome)
	var depois := await _percurso(npc, 3 * tps)
	ok(depois > 0.5, "%s: volta a andar (%.2f m)" % [nome, depois])


## Quadros até o jogador perder vida; -1 se não perdeu em `segundos`.
func _espera_dano(npc: Node3D, segundos: float, golpear: bool) -> int:
	for i in int(segundos * tps):
		if golpear and i % int(GOLPE_A_CADA * tps) == 0:
			_golpear(npc)
		_manter_jogador()
		var vida: float = jogador.health
		await physics_frame
		if jogador.health < vida:
			return i
	return -1


func _ataca(nome: String, npc: Node3D) -> void:
	_manter_jogador()
	npc.global_position = centro + Vector3(perto, 0.3, 0)
	var t := await _espera_dano(npc, 12.0, false)
	ok(t >= 0, "%s: fere o jogador de perto (controle)" % nome)
	_golpear(npc)
	npc.global_position = centro + Vector3(perto, 0.3, 0)
	await q(2)
	t = await _espera_dano(npc, RAJADA, true)
	ok(t < 0, "%s: não fere enquanto apanha (%.1f s de rajada%s)" % [nome, RAJADA, "" if t < 0 else ", feriu aos %.2f s" % (float(t) / tps)])
	npc.global_position = centro + Vector3(perto, 0.3, 0)
	t = await _espera_dano(npc, 12.0, false)
	ok(t >= 0, "%s: volta a atacar (%.2f s após a rajada)" % [nome, float(t) / tps])


# ---------------------------------------------------------------- chefes: o golpe anunciado pausa e depois sai
## Segundos até o jogador perder vida, mantido em `onde`; -1 = não perdeu.
func _dano_em(onde: Vector3, segundos: float) -> float:
	for i in int(segundos * tps):
		jogador.global_position = onde
		jogador.velocity = Vector3.ZERO
		jogador._vida.restaurar()
		var vida: float = jogador.health
		await physics_frame
		if jogador.health < vida:
			return float(i) / tps
	return -1.0


func _espera(onde: Vector3, quadros: int) -> void:
	for i in quadros:
		jogador.global_position = onde
		jogador.velocity = Vector3.ZERO
		jogador._vida.restaurar()
		await physics_frame


## `relogio` lê o relógio do golpe; `vivo` diz se o golpe anunciado continua armado.
func _pausa_e_sai(nome: String, npc: Node3D, onde: Vector3, relogio: Callable, vivo: Callable, anim: AnimationPlayer) -> void:
	await _espera(onde, int(0.25 * tps))
	ok(vivo.call(), "%s: golpe anunciado em preparo" % nome)
	_golpear(npc)
	ok(ReacaoDeGolpe.paralisado(npc), "%s: o golpe recebido trava o chefe" % nome)
	await _espera(onde, 1)
	var antes: float = relogio.call()
	var pos := anim.current_animation_position if anim != null and anim.current_animation != "" else -1.0
	await _espera(onde, int(0.15 * tps))
	var parado: float = relogio.call() - antes
	ok(absf(parado) < 0.001 and vivo.call(), "%s: relógio do golpe PAUSA sem cancelar (andou %.3f s)" % [nome, parado])
	if pos >= 0.0 and anim.current_animation != "":
		print("NOTA %s: o clipe andou %.3f s durante a pausa" % [nome, anim.current_animation_position - pos])
	var t := await _dano_em(onde, 5.0)
	ok(t >= 0.0, "%s: o golpe sai depois da pausa (dano %.2f s depois)" % [nome, t])


func _chefe_bicho(nome: String, id: String, classe: String, golpe: String, dist: float) -> void:
	var bib: BibliotecaDeModelos = MapaMontador.biblioteca_em_uso()
	var onde := centro + Vector3(LONGE, 0.5, 0)
	var a = load(classe).new()
	a.montar(bib, id, bib.ficha_de_animal(id), {"centro": centro, "meio": Vector3(40, 5, 40), "base": Basis.IDENTITY})
	current_scene.add_child(a)
	a.position = onde
	a.ponto_de_origem = onde
	a.alvo = jogador
	a.max_health = 100000.0
	a.health = 100000.0
	var alvo_em := centro
	a.position = centro + Vector3(dist, 0.3, 0)
	await _espera(alvo_em, 30)
	a.combate.cancelar()
	await _espera(alvo_em, 1)
	a.combate.iniciar(golpe, jogador)
	var anim: AnimationPlayer = a.combate.get("_ap")
	await _pausa_e_sai(nome, a, alvo_em, func() -> float: return a.combate.t, func() -> bool: return a.combate.golpe == golpe and a.combate.etapa == "aviso", anim)
	a.queue_free()


func _chefe_golpe() -> void:
	var p := _personagem("alvida", {}, centro + Vector3(2.0, 0.3, 0))
	await _espera(centro, 40)
	var ex: Node = p.get_node_or_null("GolpesDeChefe")
	ok(ex != null and ReacaoDeGolpe.e_chefe(p), "Alvida: é chefe e tem golpes próprios")
	if ex == null:
		return
	p.cerebro.set_physics_process(false)
	ex.cancelar()
	var golpe: Dictionary = {}
	for g: Dictionary in ex.golpes_de(ex.chave):
		if str(g.get("onde", "")) == "si":
			golpe = g
	ex.executar(golpe, jogador)
	var clipes: Array = p.find_children("*", "AnimationPlayer", true, false)
	await _pausa_e_sai("Alvida (%s)" % golpe.nome, p, centro, func() -> float: return ex._t, func() -> bool: return ex.ocupado(),
		clipes[0] if not clipes.is_empty() else null)
	p.queue_free()


## Doll e Tashigi têm executor próprio (`OficialDaMarinha`): cada golpe com aviso pausa no preparo e depois sai.
func _oficiais() -> void:
	for id: String in ["doll", "tashigi"]:
		# a ficha da Tashigi é comum; quem a faz chefe é o arco (`arco_de_loguetown.gd:131`)
		var p := _personagem(id, {"chefe": true} if id == "tashigi" else {}, centro + Vector3(2.0, 0.3, 0))
		await _espera(centro, 40)
		var of: Node = p.get_node_or_null("Oficial")
		ok(of != null and ReacaoDeGolpe.e_chefe(p), "%s: é chefe e tem golpes próprios" % id)
		if of == null:
			continue
		p.cerebro.set_physics_process(false)
		for golpe: Dictionary in of.GOLPES[id]:
			if (golpe.contatos as Array).is_empty():
				continue                  # avanço: sem aviso nem dano
			of.cancelar()
			ReacaoDeGolpe.limpar(p)
			p.global_position = centro + Vector3(2.0 if golpe.tipo == "corpo" else 7.0, 0.3, 0)
			await _espera(centro, 30)
			of.executar(golpe, jogador)
			await _pausa_e_sai("%s %s" % [id, golpe.clipe], p, centro, func() -> float: return of._t, func() -> bool: return of.ocupado(), p.player_de_animacao())
			for i in 6 * tps:
				if not of.ocupado():
					break
				await _espera(centro, 1)
			ok(not of.ocupado() and not is_instance_valid(of._aviso) and p.player_de_animacao().speed_scale > 0.0, "%s %s: termina, limpa o vermelho e a animação volta" % [id, golpe.clipe])
		p.queue_free()


func _chefe_combo() -> void:
	var p := _personagem("pirate", {"chefe": true}, centro + Vector3(1.4, 0.3, 0))
	var atirador: Node = p.get_node_or_null("AtiradorDeMosquete")      # um em cada três nasce atirador: aqui é o de soco
	if atirador != null:
		p.remove_child(atirador)
		atirador.queue_free()
		p.lutador = true
	var c: Node = p.cerebro
	var armado := false
	for i in 10 * tps:
		_manter_jogador()
		await physics_frame
		if c._melee_acerta_em != INF and c._melee_acerta_em - c._tempo > 0.2:
			armado = true
			break
	ok(armado, "chefe sem golpe próprio: armou o combo básico (controle)")
	if not armado:
		print("  diag: dist=%.1f lutador=%s ficha_dano=%s alvo=%s aviso_s=%s" % [_plana(p.global_position - jogador.global_position), p.lutador, p.ficha.get("dano_corpo"), c.alvo,
			AvisosDeTecnica.segundos_de_aviso(c.MELEE_CARGA, maxf(float(p.ficha.get("dano_corpo", 1.0)), c.piso_de_dano()))])
	if armado:
		var restava: float = c._melee_acerta_em - c._tempo
		_golpear(p)
		await _espera(centro, 1)
		var antes: float = c._tempo
		await _espera(centro, int(0.15 * tps))
		ok(absf(c._tempo - antes) < 0.001 and c._melee_acerta_em != INF, "combo do chefe: PAUSA sem cancelar (restavam %.2f s)" % restava)
		var t := await _dano_em(centro, 5.0)
		ok(t >= 0.0, "combo do chefe: sai depois da pausa (dano %.2f s depois)" % t)
	p.queue_free()


func _projetil(chefe: Node3D) -> void:
	var z := DamageZone.new()
	current_scene.add_child(z)
	z.setup(1.0, 1.0, Vector3(0, 0, -40.0), 3.0, jogador, 0.4)
	z.global_position = chefe.global_position + Vector3(0, 0.9, 12.0)


func _desvio() -> void:
	var p := _personagem("alvida", {}, centro + Vector3(8.0, 0.3, 0))
	await _espera(centro, 40)
	var d: Node = p.get_node_or_null("DesvioDeChefe")
	ok(d != null, "chefe tem DesvioDeChefe")
	if d == null:
		return
	p.cerebro.set_physics_process(false)
	p.get_node("GolpesDeChefe").cancelar()
	p.cerebro.alvo = jogador
	ReacaoDeGolpe.paralisar(p, 1.0)
	var de := p.global_position
	_projetil(p)
	await _espera(centro, 20)
	ok(d.desvios == 0 and _plana(p.global_position - de) < 1.0, "paralisado NÃO teleporta (desvios %d)" % d.desvios)
	await _espera(centro, 90)
	ReacaoDeGolpe.limpar(p)
	p.cerebro.alvo = jogador
	_projetil(p)
	await _espera(centro, 20)
	ok(d.desvios == 1, "controle: solto, teleporta do mesmo projétil (desvios %d)" % d.desvios)
	p.queue_free()


# ---------------------------------------------------------------- uso de item: o mosquete (o único item que um inimigo usa)
func _ate_estado(at: AtiradorDeMosquete, estado: int, segundos: float) -> bool:
	for i in int(segundos * tps):
		_manter_jogador()
		if at.estado == estado:
			return true
		await physics_frame
	return at.estado == estado


## Apanha por `segundos`: maior avanço do relógio do item no mesmo estado, tiros dados e estados vistos.
func _apanha_com_item(p: Node3D, at: AtiradorDeMosquete, segundos: float) -> Dictionary:
	_golpear(p)
	await q(2)
	var tiros := at.disparos
	var estados := {}
	for i in int(segundos * tps):
		if i % int(GOLPE_A_CADA * tps) == 0:
			_golpear(p)
		_manter_jogador()
		await physics_frame
		estados[at.estado] = true
	return {"tiros": at.disparos - tiros, "estados": estados.keys()}


func _mosquete() -> void:
	var p := _personagem("pirate", {"modelo": "bandit_m3"}, centro + Vector3(15.0, 0.5, 0))
	await q(5)
	var at := p.get_node_or_null("AtiradorDeMosquete") as AtiradorDeMosquete
	if at == null:
		at = AtiradorDeMosquete.new()
		at.name = "AtiradorDeMosquete"
		p.add_child(at)
	ok(await _ate_estado(at, AtiradorDeMosquete.Estado.RECARREGANDO, 20.0) and at.disparos >= 1, "mosquete: mira e atira (controle, %d tiro)" % at.disparos)
	# 1) recarga: apanhando, não termina
	var sem_golpe := AtiradorDeMosquete.RECARGA_S
	var na_recarga := await _apanha_com_item(p, at, sem_golpe + 1.5)
	ok(na_recarga.tiros == 0 and not na_recarga.estados.has(AtiradorDeMosquete.Estado.MIRANDO), "mosquete: não recarrega nem mira apanhando por %.1f s (%s)" % [sem_golpe + 1.5, str(na_recarga)])
	# 2) mira: o golpe derruba a mira e nenhum tiro sai
	ok(await _ate_estado(at, AtiradorDeMosquete.Estado.MIRANDO, 20.0), "mosquete: volta a mirar depois da rajada")
	var na_mira := await _apanha_com_item(p, at, AtiradorDeMosquete.MIRAR_S + 1.5)
	ok(na_mira.tiros == 0, "mosquete: não atira apanhando (%s)" % str(na_mira))
	var antes := at.disparos
	ok(await _ate_estado(at, AtiradorDeMosquete.Estado.RECARREGANDO, 20.0) and at.disparos > antes, "mosquete: volta a atirar quando a paralisia acaba")
	p.queue_free()
