extends "res://tools/dev_tests/net_coop_base.gd"
## Sonda de co-op, ANFITRIÃO (dirige). SOP_CASO = reacao | ocean | chefe | corpos | feras | vila | mapa. Rodar por `run_net_coop_reacao.sh`.
var n_passo := 0
var pc: Node3D          # a cópia do convidado
var eu: Node3D


func _init() -> void:
	rodar.call_deferred()


func rodar() -> void:
	var caso := OS.get_environment("SOP_CASO")
	var cena := await abrir_sala("" if caso in ["vila", "mapa", "kaya"] else MAPA, "user://dr_host_%s.json" % caso)
	if cena == null:
		quit(1)
		return
	eu = cena.jogador_local()
	eu.set_meta("damage_immune", caso != "chefe")
	if caso == "vila":
		await vila()
	elif caso == "mapa":
		await mapa()
	elif caso == "kaya":
		await kaya()
	else:
		plataforma()
		eu.global_position = Vector3(0, CHAO + 1.0, 6)
		pc = await esperar_convidado()
		ok(pc != null, "o convidado entrou")
		if pc != null:
			await q(480)
			await call(caso)
	await passo({"fim": true}, 5.0)
	print("=== host %s: %d falhas ===" % [caso, falhas])
	quit(1 if falhas else 0)


## Manda o passo e devolve o número dele.
func mandar(d: Dictionary) -> int:
	n_passo += 1
	escrever("passo_%d" % n_passo, d)
	return n_passo


func passo(d: Dictionary, prazo := 30.0) -> Dictionary:
	var n := mandar(d)
	return await esperar("resposta_%d" % n, prazo)


func _pirata() -> Node3D:
	var p: Node3D = current_scene._raiz_do_mapa.get_node_or_null("MP_bandidos_norte_3")
	ok(p != null, "o pirata do mapa existe")
	p.cerebro.set_physics_process(false)
	p.capanga = false
	p.max_health = 1.0e6
	p.health = 1.0e6
	p.global_position = Vector3(0, CHAO + 0.05, -12)
	p.ponto_de_origem = p.global_position
	return p


# ------------------------------------------------------------------ (a) piscada e tranco

func reacao() -> void:
	var pirata := _pirata()
	var boneco: Node3D = load("res://src/combat/direcional/boneco_de_duelo.gd").new()
	boneco.vida_maxima = 1.0e6
	boneco.name = "BonecoAlvo"
	boneco.position = Vector3(5, CHAO + 1.0, -12)
	current_scene.add_child(boneco)
	var bib: BibliotecaDeModelos = MapaMontador.biblioteca_em_uso()
	var especie := "bear" if bib.tem("bear") else ""
	var bicho := AnimalDaIlha.new()
	bicho.montar(bib, especie, bib.ficha_de_animal(especie), {"centro": Vector3(-5, CHAO, -12), "meio": Vector3(1, 5, 1), "base": Basis.IDENTITY})
	bicho.name = "BichoAlvo"
	bicho.position = Vector3(-5, CHAO + 0.1, -12)
	current_scene.add_child(bicho)
	bicho.max_health = 2000.0                        # 1e6 esconderia o dano: o espelho compara com `is_equal_approx`, que é relativo
	bicho.health = 2000.0
	bicho.process_mode = Node.PROCESS_MODE_DISABLED  # sem IA: ferido, ele foge para fora do alcance da câmera do convidado
	await q(420)                                     # o retrato completo (5 s) chega
	var alvos := {"MP_bandidos_norte_3": pirata, "~BonecoAlvo": boneco, "~BichoAlvo": bicho}
	for chave: String in alvos:
		var no: Node3D = alvos[chave]
		var vistos := 0
		var trancos := 0
		var presos := 0
		var controle := await passo({"medir": chave, "por": 1.6}, 20.0)
		nota("%s SEM golpe (controle): %s" % [chave, JSON.stringify(controle)])
		for v in 5:
			var n := mandar({"medir": chave, "por": 1.6})
			await esperar("lendo_%d" % n, 10.0)
			await q(6)
			no.take_damage(5.0, no.global_position + Vector3(0, 0, 3), Vector3(0, 0, -6), 0.2)
			var aqui := 0.0
			var giro := 0.0
			for i in 70:
				await physics_frame
				aqui = maxf(aqui, piscada(no))
				giro = maxf(giro, ReacaoDeGolpe.angulo(no))
			var r := await esperar("resposta_%d" % n, 20.0)
			nota("%s golpe %d | aqui: piscada %.2f tranco %.2f rad | convidado: %s" % [chave, v + 1, aqui, giro, JSON.stringify(r)])
			vistos += int(float(r.get("piscada", 0.0)) > 0.3)
			trancos += int(float(r.get("tranco", 0.0)) > float(controle.get("tranco", 0.0)) + 0.05)
			presos += int(int(r.get("vermelhas_no_fim", 0)) > 0)
		if chave != "~BonecoAlvo":
			await _passear(chave, no)
		ok(vistos == 5, "%s: o convidado viu a piscada em %d de 5 golpes" % [chave, vistos])
		ok(trancos == 5, "%s: o convidado viu o tranco em %d de 5 golpes" % [chave, trancos])
		ok(presos == 0, "%s: o vermelho ficou preso no corpo do convidado em %d de 5 golpes" % [chave, presos])


## Para, anda (2,5 m/s), corre (4,6 m/s), para de novo e golpeia no anfitrião; o convidado conta os clipes e as juntas do corpo dele.
func _passear(chave: String, no: Node3D) -> void:
	var p := no as PersonagemMinePiece
	var golpe := ""
	if p != null:
		for c in ["punch", "right_arm_front", "sword_to_right", "attack"]:
			if golpe == "" and not p._achar_clipe(c).is_empty():
				golpe = c
	no.global_position.x -= 12.0
	no.global_position.z = -8.0
	await q(90)
	ReacaoDeGolpe.limpar(no)
	var n := mandar({"passeio": chave, "por": 8.0})
	await esperar("lendo_%d" % n, 10.0)
	var clipes := []
	var flex := 0.0
	for i in 470:
		var v := 0.0 if i < 60 else (2.5 if i < 180 else (4.6 if i < 270 else 0.0))
		if p != null:
			p.andar(Vector3(v, 0, 0))
			p.encarar(p.global_position + Vector3(2, 0, 0))
			if i == 390:
				p.tocar_clipe(golpe, 0.6)
			var agora := str(p.player_de_animacao().current_animation)
			if clipes.is_empty() or clipes[-1] != agora:
				clipes.append(agora)
		else:
			no.global_position.x += v / 60.0
		await physics_frame
		flex = maxf(flex, maior_flexao(no))
	var r := await esperar("resposta_%d" % n, 20.0)
	nota("%s PASSEIO | aqui: clipes %s, maior dobra %.2f rad, golpe pedido '%s' | convidado: %s" % [chave, clipes, flex, golpe, JSON.stringify(r)])
	ok(r.get("corpo_processa", true) == false, "%s: o corpo do fantoche segue desligado (process_mode %s, vida local mudou: %s)" % [chave, str(r.get("modo")), str(r.get("vida_local_mudou"))])
	if flex == 0.0 and float(r.get("dobra", 0.0)) == 0.0:
		nota("%s: corpo sem juntas nossas (esqueleto completo): dobra não se mede aqui" % chave)
	else:
		ok(float(r.get("dobra", 0.0)) > 0.2, "%s: juntas dobram no convidado ao andar (%.2f rad; aqui %.2f)" % [chave, float(r.get("dobra", 0.0)), flex])
	if no is AnimalDaIlha:
		ok((r.get("clipes", []) as Array).size() in range(2, 9), "%s: o clipe acompanha e não fica alternando no convidado (%d trocas em 8 s)" % [chave, (r.get("clipes", []) as Array).size() - 1])
	if p != null:
		var la: Array = r.get("clipes", [])
		var acha := func(parte: String, desde := 0) -> int:
			for i in range(desde, la.size()):
				if parte in str(la[i]):
					return i
			return -1
		var anda: int = acha.call("walk")
		var corre: int = acha.call("sprint")
		var fim: int = acha.call("idle", maxi(anda, corre) + 1)
		ok(anda > 0 and "idle" in str(la[0]) and fim > anda, "%s: clipe parado, andando e parado de novo no convidado %s" % [chave, la])
		ok(corre > 0 or p._achar_clipe("sprint").is_empty(), "%s: clipe de corrida no convidado (%s)" % [chave, "tem" if corre > 0 else "o modelo não tem sprint"])
		ok(golpe != "" and acha.call(p._achar_clipe(golpe)) >= 0, "%s: o clipe de golpe '%s' toca no convidado" % [chave, golpe])


# ------------------------------------------------------------------ (b) OCEAN MAN

func _encher(j: Node3D) -> void:
	j._vida.energia_max = 4000.0
	j._vida.energia = 4000.0
	var c = j.get_node_or_null("FrutaMinePiece")
	if c != null:
		c._recargas.clear()


## The World / Hierophant Green (SOP_STAND) em todas as teclas, pelos dois jogadores.
func stands() -> void:
	var id := OS.get_environment("SOP_STAND")
	var pirata := _pirata()
	load("res://src/ui/ToqueHud.gd").forcar = true
	await _fruta_do_anfitriao(id)
	await q(120)
	var r0 := await passo({"contar": true})
	ok(guardioes() == 2 and int(r0.get("guardioes", 0)) == 2, "%s: os dois Stands existem nos dois processos (%d, %s)" % [id, guardioes(), r0.get("guardioes")])
	var prende: Array = {"the_world": ["Z", "C", "V", "G"], "hierophant_green": ["X", "C", "V"], "magicians_red": ["X"], "silver_chariot": ["C", "V"], "star_platinum": ["Z", "X", "V"],
		"emperor": ["C"], "sex_pistols": [], "aerosmith": [], "cream": ["C"], "white_album": ["X", "C", "V"]}.get(id, [])
	for quem: String in ["convidado", "anfitriao"]:
		var u := pc if quem == "convidado" else eu
		for t: String in AkumaRegras.GOLPES[id]:
			if OS.get_environment("SOP_TECLAS") != "" and not t in OS.get_environment("SOP_TECLAS").split(","):          # depurar uma técnica só
				continue
			var dura := {"V": 6.6, "C": 4.0, "G": 3.4}.get(t, 2.2) as float
			dura = float({"magicians_red": {"Z": 3.4, "X": 4.4, "C": 5.6, "F": 11.0}, "star_platinum": {"X": 4.2}, "sex_pistols": {"Z": 4.0, "X": 4.0, "C": 5.0}, "emperor": {"Z": 5.0, "X": 4.0}, "aerosmith": {"Z": 3.6, "X": 4.0, "C": 4.6, "V": 8.0, "F": 3.2}, "cream": {"X": 4.6, "C": 3.0}, "white_album": {"C": 4.6, "V": 5.0, "F": 9.4}}.get(id, {}).get(t, dura))
			eu.global_position = Vector3(0, CHAO + 1.0, 0) if quem == "anfitriao" else Vector3(40, CHAO + 1.0, 40)
			if OS.get_environment("SOP_RASTRO") != "" and quem == "anfitriao" and t == "M1":
				_rastro(eu)
			var n := mandar({"tecnica": t, "quem": quem, "ir": [0, CHAO + 1.0, 0] if quem == "convidado" else [40, CHAO + 1.0, 40], "por": dura})
			await esperar("lendo_%d" % n, 10.0)
			await q(45)
			_encher(u)
			pirata.global_position = u.global_position * Vector3(1, 0, 1) + Vector3(0, CHAO + 0.05, -3.2)
			pirata.velocity = Vector3.ZERO
			pirata.health = 1.0e6
			ReacaoDeGolpe.limpar(pirata)
			if quem == "anfitriao":
				eu.set("_yaw", 0.0)
				eu.set("_pitch", 0.0)
			await q(30)
			escrever("ja_%d" % n, {"ja": true})
			var saiu := u.global_position
			if quem == "anfitriao":
				_acionar_ja(t)
			var d := await observar(t, u, pirata, dura, saiu)
			var r := await esperar("resposta_%d" % n, 30.0)
			nota("%s %s %s | aqui %s | la %s" % [id, quem, t, JSON.stringify(d), JSON.stringify(r)])
			ok(d.golpe > 0 and int(r.get("golpe", 0)) > 0, "%s %s %s: a técnica existe nos dois lados (%d, %d)" % [id, quem, t, d.golpe, int(r.get("golpe", 0))])
			ok(d.dano > 0.0 or t == "F", "%s %s %s: feriu (%.0f)" % [id, quem, t, d.dano])
			ok(not t in prende or (d.paral > 0 and d.aviso > 0 and int(r.get("aviso", 0)) > 0), "%s %s %s: paralisa, e o aviso aparece nos dois lados (%d, %d, %d)" % [id, quem, t, d.paral, d.aviso, int(r.get("aviso", 0))])
			ok(t == "F" and id == "the_world" or (d.stand > 0 and int(r.get("stand", 0)) > 0), "%s %s %s: Stand visível dos dois lados (%d, %d)" % [id, quem, t, d.stand, int(r.get("stand", 0))])
			ok(absf(float(d.fim_z) - float(r.get("fim_z", 0.0))) < 1.0, "%s %s %s: o corpo termina no mesmo lugar (%.2f, %.2f)" % [id, quem, t, d.fim_z, float(r.get("fim_z", 0.0))])
			ok(t != "F" or id in ["magicians_red", "white_album"] or float(d.andou) > 1.0, "%s %s F: deslocou o corpo (%.1f m)" % [id, quem, d.andou])
			var rs: Dictionary = r.get("sobras", {})
			ok(int(sobras().golpes) == 0 and int(rs.get("golpes", 9)) == 0, "%s %s %s: nada sobra (%s, %s)" % [id, quem, t, sobras().golpes, rs.get("golpes")])
	_encher(eu)
	eu.get_node("FrutaMinePiece")._pedir("tecla_v", true)
	await q(90)
	await _fruta_do_anfitriao("")
	await q(150)
	var r2 := await passo({"contar": true})
	ok(guardioes() == 1 and int(r2.get("guardioes", 9)) == 1 and int(sobras().golpes) == 0, "%s: trocar de fruta no meio do V tira o Stand dos dois lados (%d, %s)" % [id, guardioes(), r2.get("guardioes")])


func ocean() -> void:
	var pirata := _pirata()
	load("res://src/ui/ToqueHud.gd").forcar = true          # headless não captura o mouse; sem isto o clique só "recaptura"
	await _fruta_do_anfitriao("ocean_man")
	await q(120)
	ok(guardioes() == 2, "os dois Stands existem aqui (%d)" % guardioes())
	var r0 := await passo({"contar": true})
	ok(int(r0.get("guardioes", 0)) == 2, "os dois Stands existem no convidado (%s)" % JSON.stringify(r0))
	var duras := {"M1": 2.4, "X": 2.7, "Z": 2.4, "C": 3.6, "V": 4.9, "F": 12.0, "G": 13.6}       # 23/12: F virou voo, G vai até 13,2 s
	for quem: String in ["convidado", "anfitriao"]:
		var u := pc if quem == "convidado" else eu
		for t: String in ["M1", "X", "Z", "C", "V", "F", "G"]:          # o X marca: Z, C e F depois dele saem com a marca
			eu.global_position = Vector3(0, CHAO + 1.0, 0) if quem == "anfitriao" else Vector3(40, CHAO + 1.0, 40)
			var n := mandar({"tecnica": t, "quem": quem, "ir": [0, CHAO + 1.0, 0] if quem == "convidado" else [40, CHAO + 1.0, 40], "por": duras[t] + 1.5})
			await esperar("lendo_%d" % n, 10.0)
			await q(45)
			_encher(u)
			pirata.global_position = u.global_position * Vector3(1, 0, 1) + Vector3(0, CHAO + 0.05, -3.2)      # o clique alcança 3,4 m: na borda exata o arredondamento decidia
			pirata.velocity = Vector3.ZERO
			pirata.health = 1.0e6
			ReacaoDeGolpe.limpar(pirata)
			if quem == "anfitriao":
				eu.set("_yaw", 0.0)                     # antes do clique: a mira sai da câmera, que só gira no quadro seguinte
				eu.set("_pitch", 0.0)
			await q(30)                                 # o alvo chega ao convidado
			escrever("ja_%d" % n, {"ja": true})
			if quem == "anfitriao":
				eu.set("_yaw", 0.0)
				_acionar_ja(t)
			var d := await observar(t, u, pirata, duras[t] + 1.5)
			var r := await esperar("resposta_%d" % n, 30.0)
			var s := sobras()
			ok((via if quem == "anfitriao" else str(r.get("via", "?"))) == "tecla", "%s %s: a tecla de verdade solta a técnica (saiu por: %s)" % [quem, t, via if quem == "anfitriao" else str(r.get("via", "?"))])
			nota("%s %s | aqui %s | la %s | sobras aqui %s" % [quem, t, JSON.stringify(d), JSON.stringify(r), JSON.stringify(s)])
			ok(d.golpe > 0, "%s %s: a técnica saiu no servidor" % [quem, t])
			ok(d.dano > 0.0 or t == "F", "%s %s: feriu (%.0f)" % [quem, t, d.dano])
			ok(not str(d.clipe).ends_with("_Ar"), "%s %s: parado no chão sai a versão de chão (%s)" % [quem, t, d.clipe])
			ok(d.paral > 0 or t == "F", "%s %s: o alvo ficou paralisado %.2f s" % [quem, t, d.paral / 60.0])
			ok(d.stand > 0 and int(r.get("stand", 0)) > 0, "%s %s: Stand visível dos dois lados (%d e %d quadros)" % [quem, t, d.stand, int(r.get("stand", 0))])
			ok(d.sons.size() > 1 and d.sons == r.get("sons", []), "%s %s: os mesmos sons, na mesma ordem, dos dois lados (%s / %s)" % [quem, t, d.sons, r.get("sons", [])])
			ok(absf(float(d.fim_z) - float(r.get("fim_z", 0.0))) < 1.0, "%s %s: o corpo termina no mesmo lugar (z %.2f aqui, %.2f lá)" % [quem, t, d.fim_z, float(r.get("fim_z", 0.0))])
			var rs: Dictionary = r.get("sobras", {})
			ok(s.values().all(func(v): return int(v) == 0) and rs.values().all(func(v): return int(v) == 0), "%s %s: nada sobra (%s / %s)" % [quem, t, s, rs])
	# troca de fruta no meio do V do anfitrião
	_encher(eu)
	eu.get_node("FrutaMinePiece")._pedir("tecla_v", true)
	await q(60)
	var no_meio := get_nodes_in_group("golpe_de_akuma").size()
	await _fruta_do_anfitriao("")
	await q(150)
	var r2 := await passo({"contar": true})
	var s2 := sobras()
	ok(no_meio == 1 and guardioes() == 1 and s2.golpes == 0 and s2.palcos_a_mais == 0 and s2.metas == 0 and s2.poses == 0,
		"anfitrião troca de fruta no meio do V: aqui golpes antes=%d, Stands=%d, sobras=%s" % [no_meio, guardioes(), s2])
	var s3: Dictionary = r2.get("sobras", {})
	ok(int(r2.get("guardioes", 9)) == 1 and int(s3.get("golpes", 9)) == 0 and int(s3.get("palcos_a_mais", 9)) == 0,
		"anfitrião troca de fruta no meio do V: convidado %s" % JSON.stringify(r2))
	ok(int(s2.get("vozes", 9)) == 0 and int(s3.get("vozes", 9)) == 0, "troca de fruta no meio do V: nenhum som sobra (aqui %s, lá %s)" % [s2.get("vozes"), s3.get("vozes")])
	# o "ALVO PARALISADO" que sobra é o prazo do próprio alvo: tem de apagar sozinho nos dois lados
	await q(300)
	var r4 := await passo({"contar": true})
	ok(sobras().avisos == 0 and int((r4.get("sobras", {}) as Dictionary).get("avisos", 9)) == 0, "o aviso do alvo apaga sozinho depois da troca de fruta (aqui %d, lá %s)" % [sobras().avisos, (r4.get("sobras", {}) as Dictionary).get("avisos")])
	# o convidado cai no meio do G
	_encher(pc)
	pirata.global_position = pc.global_position * Vector3(1, 0, 1) + Vector3(0, CHAO + 0.05, -3.4)
	mandar({"sair_no_g": true})
	var saiu := false
	for i in 900:
		await physics_frame
		if not is_instance_valid(pc):
			saiu = true
			break
	await q(120)
	ok(saiu and guardioes() == 0 and palcos() == 0 and get_nodes_in_group("golpe_de_akuma").is_empty(),
		"convidado cai no meio do G: saiu=%s, Stands=%d, palcos=%d, golpes=%d" % [saiu, guardioes(), palcos(), get_nodes_in_group("golpe_de_akuma").size()])


var via := ""


func _acionar_ja(t: String) -> void:
	via = await acionar(t, eu)
	if t == "F":
		pousar_depois(5.0)


## A fruta do anfitrião vem do progresso dele (o jogo reaplica o progresso a cada mudança).
func _fruta_do_anfitriao(id: String) -> void:
	var prog = current_scene.progressao
	prog.skills["fruta"] = maxi(1, int(prog.skills.get("fruta", 0)))
	prog.fruta = id
	prog.fruta_ativa = id != ""
	prog.item_ativo = "fruta"
	prog.mudou.emit()
	await q(30)


# ------------------------------------------------------------------ (d) inimigo que nasce em jogo: o convidado vê o mesmo corpo

func _nascido(ficha: Dictionary, modelo: String, nome: String, x: float, metas := {}) -> Node3D:
	var p := PersonagemMinePiece.new()
	for m: String in metas:
		p.set_meta(m, metas[m])
	p.montar(ficha, modelo)
	p.name = nome
	p.renasce = false
	p.position = Vector3(x, CHAO + 0.05, -8)
	p.ponto_de_origem = p.position
	current_scene.add_child(p)
	p.capanga = false
	p.cerebro.set_physics_process(false)
	return p


func corpos() -> void:
	_pirata().global_position = Vector3(80, CHAO + 0.05, 80)
	var pirata: Dictionary = DadosEastBlue.ficha("pirate")
	var chefe_f: Dictionary = DadosEastBlue.ficha_do_modelo("mp_pirate_pirate2").duplicate(true)
	chefe_f.merge({"nome": "Chefe do Bando", "chefe": true, "faccao": "pirata:teste"}, true)
	var tashigi: Dictionary = DadosEastBlue.ficha("tashigi").duplicate(true)
	tashigi["chefe"] = true
	var marinha: Dictionary = DadosEastBlue.ficha("marine")
	var doll: Dictionary = DadosEastBlue.ficha("doll")
	var nascidos := [
		_nascido(chefe_f, "mp_pirate_pirate2", "ArcoChefe", -10.0),
		_nascido(pirata, str(pirata.modelo), "ArcoSoco", -6.0, {"semente_da_variante": 9}),
		_nascido(pirata, str(pirata.modelo), "ArcoAtirador", -3.0, {"semente_da_variante": 6}),
		_nascido(marinha, str(marinha.modelo), "ArcoCapitao", 3.0, {"semente_da_variante": 4, "capitao": true}),
		_nascido(doll, str(doll.modelo), "ArcoDoll", 6.0), _nascido(tashigi, str(tashigi.modelo), "ArcoTashigi", 9.0)]
	# chefes que saíram da caixa branca em 23/12: humanoide, corpo pedido pelo arco (Mr. 3), gigante e quadrúpede
	var novos: Array[String] = []
	for d: Array in [["mp_crocodile", "mp_crocodile", 14.0], ["mp_mr_1", "pi_mr_3_ref", 18.0], ["mp_richie", "mp_richie", 23.0], ["mp_dorry", "mp_dorry", 34.0],
			["mp_smoker", "mp_smoker", -54.0], ["mp_mr_1", "mp_mr_1", -57.0], ["mp_bon_clay", "mp_bon_clay", -60.0], ["mp_bellamy_grand_line", "mp_bellamy_grand_line", -63.0],
			["mp_mr_5", "mp_mr_5", -66.0], ["mp_mr_9", "mp_mr_9", -69.0], ["mp_mr_1", "pi_wapol_ref", -72.0], ["mp_brogy", "mp_brogy", -82.0]] if OS.get_environment("SOP_LOTE") != "2" else _lote_2():
		var f: Dictionary = DadosEastBlue.ficha_do_modelo(d[0]).duplicate(true)
		ok(not f.is_empty(), "%s tem ficha" % d[0])
		f["chefe"] = true
		var no: Node3D = _nascido(f, d[1], "Novo_" + str(d[1]), d[2])
		ok(str(no.modelo_visual_id).begins_with("pi_"), "%s nasce com corpo próprio (%s)" % [no.name, no.modelo_visual_id])
		novos.append(str(no.name))
		nascidos.append(no)
	await q(420)
	for p: Node3D in nascidos:
		p.cerebro.set_physics_process(false)
		var aqui := ficha_do_corpo(p)
		var la := await passo({"corpo": "~" + str(p.name)})
		ok(JSON.stringify(aqui) == JSON.stringify(la) or _iguais(aqui, la), "%s: o convidado vê o mesmo corpo | aqui %s | lá %s" % [p.name, JSON.stringify(aqui), JSON.stringify(la)])
	await _passear("~ArcoChefe", nascidos[0])
	await _outros_corpos()
	await _laser_no_convidado(nascidos[2])
	await _pausas(nascidos[5])
	await _renasce()
	for p: Node3D in nascidos:
		p.queue_free()
	await q(240)
	for p: String in ["ArcoChefe", "ArcoSoco", "ArcoAtirador", "ArcoCapitao", "ArcoDoll", "ArcoTashigi"] + novos:
		ok((await passo({"corpo": "~" + p})).has("erro"), "%s: some do convidado quando sai do anfitrião" % p)
	var r := await passo({"atrasado": "~ArcoSoco"})
	ok(bool(r.get("sumiu_antes", false)) and not bool(r.get("voltou", true)), "pacote atrasado depois da remoção não traz o fantasma (%s)" % JSON.stringify(r))
	var de_volta := _nascido(pirata, str(pirata.modelo), "ArcoSoco", -6.0, {"semente_da_variante": 9})
	await q(60)
	var la := await passo({"corpo": "~ArcoSoco"})
	ok(_iguais(ficha_do_corpo(de_volta), la), "a mesma chave que volta de verdade aparece de novo (%s)" % JSON.stringify(la))


## SOP_LOTE=2: o segundo grupo que saiu da caixa branca em 23/12 (bando do Ruivo, raros e macaco saqueador), nos mesmos espaços do primeiro.
func _lote_2() -> Array:
	var x := [14.0, 18.0, 22.0, 26.0, 30.0, 34.0, -54.0, -57.0, -60.0, -63.0, -66.0, -69.0, -72.0, -75.0, -78.0, -81.0, -84.0, -87.0]
	var ids := ["mp_shanks", "mp_benn_beckman", "mp_yasopp", "mp_lucky_roux", "mp_lime_juice", "mp_hongo", "mp_gab", "mp_bonk_punch", "mp_monster_1", "mp_building_snake",
		"mp_mihawk", "mp_trafalgar_d_water_law_grand_line", "mp_ace_1", "mp_franky", "mp_brook", "mp_fullbody", "mp_girl_icecream", "mp_macaco_humanoide"]
	var r := []
	for i in ids.size():
		r.append([ids[i], ids[i], x[i]])
	return r


## As classes que não são `PersonagemMinePiece`: mesmo corpo, no mesmo lugar, virado igual, anda, e continua só imagem.
func _outros_corpos() -> void:
	var bib := MapaMontador.biblioteca_em_uso()
	var nos := {}
	for id: String in ["zoro", "dadan"]:
		var s: Node3D = load("res://src/historia/captura/personagem_selvagem.gd").new()
		s.montar(id)
		nos["Selvagem_" + id] = s
	for i in 2:
		var m := MoradorDaDawn.new()
		m.semente = 4000 + i * 37
		nos["Morador_%d" % i] = m
	for t: String in ["npc_ferreiro", "npc_pescador", "npc_dadan", "npc_barba_negra"]:
		var n := NpcDaIlha.new()
		n.tipo = t
		n.biblioteca = bib
		nos[t] = n
	nos["Boneco"] = BonecoDeDuelo.new()
	var besta: Node3D = load("res://src/historia/bestas_mar/besta_do_mar.gd").new()
	nos["Besta"] = besta
	var x := -20.0
	for nome: String in nos:
		var no: Node3D = nos[nome]
		no.name = "Outro_" + nome
		no.position = Vector3(x, CHAO + (0.8 if nome == "Boneco" else 0.0), -14.0 if nome != "Besta" else -34.0)
		no.rotation.y = 0.5
		x += 4.0
		no.set_process(false)
		no.set_physics_process(false)
		current_scene.add_child(no)
		if nome == "Besta":
			no.montar(bib, "besta_mar_bovina", {"tamanho": bib.tamanho_padrao("besta_mar_bovina"), "rotacao_graus": Vector3(0, rad_to_deg(0.5), 0)})
		no.set_process(false)                          # o `_ready` liga de novo
		no.set_physics_process(false)
	await q(150)
	for nome: String in nos:
		var no: Node3D = nos[nome]
		var chave := "~Outro_" + nome
		var aqui := ficha_do_corpo(no)
		var la := await passo({"corpo": chave})
		ok(_iguais(aqui, la, 0.12 + 0.06 * float(aqui.topo)), "%s: o convidado vê o mesmo corpo | aqui %s | lá %s" % [nome, JSON.stringify(aqui), JSON.stringify(la)])
	for nome: String in nos:
		var no: Node3D = nos[nome]
		var chave := "~Outro_" + nome
		if no.has_meta("personagem_selvagem"):
			no._corpo.rotation.y = 1.0 - no.rotation.y
		elif no is BonecoDeDuelo:
			no.modelo_visual().global_rotation.y = 1.0
		else:
			no.rotation.y = 1.0
		if nome == "Besta":
			no.animador.mudar("andando_terra")
		var de := no.global_position
		var n := mandar({"anda": chave, "por": 2.4})
		await esperar("lendo_%d" % n, 10.0)
		for i in 150:
			no.global_position.x += 2.5 / 60.0
			await physics_frame
		var d := await esperar("resposta_%d" % n, 20.0)
		no.global_position = de
		ok(float(d.get("andou", 0.0)) > 3.0 and float(d.get("giro", 0.0)) > (0.15 if nome == "Besta" else 0.25), "%s: anda no convidado mexendo o corpo (%.1f m, %.2f rad, clipes %s)" % [nome, float(d.get("andou", 0.0)), float(d.get("giro", 0.0)), d.get("clipes", [])])
		ok(absf(angle_difference(float(d.get("olha", 9.0)), 1.0)) < 0.1, "%s: olha para o mesmo lado (%.2f rad; aqui 1,00)" % [nome, float(d.get("olha", 9.0))])
		ok(d.get("processa", true) == false and int(d.get("camada", 1)) == 0 and (d.get("grupos", [1]) as Array).is_empty() and not d.get("vida_mudou", true),
			"%s: é só imagem no convidado (processa %s, camada %s, grupos %s)" % [nome, d.get("processa"), d.get("camada"), d.get("grupos")])
	var vida: Variant = (nos["Morador_0"] as Node3D).health
	(nos["Selvagem_dadan"])._tocar("punch_overhead", false)
	var nn := mandar({"anda": "~Outro_Selvagem_dadan", "por": 0.8})
	(nos["Selvagem_dadan"])._tocar("headbutt_1", false)
	var g := await esperar("resposta_%d" % nn, 20.0)
	ok("headbutt_1" in str(g.get("clipes", [])) or "punch_overhead" in str(g.get("clipes", [])), "Selvagem_dadan: o clipe de golpe toca no convidado %s" % str(g.get("clipes", [])))
	for nome: String in ["Selvagem_zoro", "Morador_1", "Boneco", "Besta"]:
		var no: Node3D = nos[nome]
		no.max_health = 2000.0                         # não pode morrer: morto, o corpo sai
		no.health = 2000.0
		await q(30)
		var m := mandar({"medir": "~Outro_" + nome, "por": 1.6})
		await esperar("lendo_%d" % m, 10.0)
		await q(6)
		no.take_damage(5.0, no.global_position + Vector3(0, 0, 3), Vector3(0, 0, -6), 0.2)
		no.set_physics_process(false)
		var r := await esperar("resposta_%d" % m, 20.0)
		ok(float(r.get("piscada", 0.0)) > 0.3 and int(r.get("vermelhas_no_fim", 9)) == 0, "%s: ferido, pisca no convidado e o vermelho sai (%s)" % [nome, JSON.stringify(r)])
	nota("maior pacote de posição com %d entidades: %d bytes (vida do morador %s)" % [get_nodes_in_group("npc").size() + get_nodes_in_group("enemy").size(), _maior_pacote(), vida])
	ok(_maior_pacote() < 1200, "o maior pacote não confiável fica abaixo de 1,2 KB")
	for nome: String in nos:
		(nos[nome] as Node3D).queue_free()
	await q(120)
	for nome: String in nos:
		ok((await passo({"corpo": "~Outro_" + nome})).has("erro"), "%s: some do convidado quando sai do anfitrião" % nome)


## Monta os lotes com a mesma regra do espelho e mede o tamanho serializado do maior (todas as entidades de uma vez, como no retrato completo).
func _maior_pacote() -> int:
	var esp: EspelhoDeEntidades = current_scene.get_node("EspelhoDeEntidades")
	var maior := 0
	var lote := [PackedStringArray(), PackedVector3Array(), PackedFloat32Array(), PackedByteArray(), PackedFloat32Array(), PackedStringArray()]
	var conta := 0
	for grupo: String in EspelhoDeEntidades.GRUPOS:
		for no in get_nodes_in_group(grupo):
			if not no is Node3D or no.is_in_group("player"):
				continue
			var chave := esp._chave_no_servidor(no)
			var visual := EspelhoDeEntidades._descrever(no)
			var b := 60 + chave.to_utf8_buffer().size() + visual.to_utf8_buffer().size()
			if lote[0].size() == EspelhoDeEntidades.LOTE or (not lote[0].is_empty() and conta + b > EspelhoDeEntidades.BYTES_DO_LOTE):
				maior = maxi(maior, var_to_bytes(lote).size())
				lote = [PackedStringArray(), PackedVector3Array(), PackedFloat32Array(), PackedByteArray(), PackedFloat32Array(), PackedStringArray()]
				conta = 0
			conta += b
			lote[0].append(chave)
			lote[1].append((no as Node3D).global_position)
			lote[2].append(0.5)
			lote[3].append(0)
			lote[4].append(50.0)
			lote[5].append(visual)
	return maxi(maior, var_to_bytes(lote).size()) + 16


## O mosquete mira no convidado: ele vê o laser antes do tiro; paralisado no meio, o laser apaga.
func _laser_no_convidado(atirador: Node3D) -> void:
	var m: AtiradorDeMosquete = atirador.get_node("AtiradorDeMosquete")
	atirador.global_position = Vector3(0, CHAO + 0.05, -10)
	atirador.encarar(pc.global_position)
	atirador.cerebro.alvo = null
	await q(60)
	for corta: bool in [false, true]:
		var n := mandar({"laser": "~ArcoAtirador", "por": 2.6, "ir": [2, CHAO + 1.0, 6]})
		await esperar("lendo_%d" % n, 10.0)
		await q(20)
		m.estado = AtiradorDeMosquete.Estado.PRONTO
		m._t = 0.0
		var antes := m.disparos
		atirador.cerebro.alvo = pc
		atirador.encarar(pc.global_position)
		if corta:
			await q(25)
			ReacaoDeGolpe.paralisar(atirador, 1.0)
			atirador.cerebro.alvo = null
		var d := await esperar("resposta_%d" % n, 20.0)
		atirador.cerebro.alvo = null
		var r := "mosquete mirando no convidado%s" % (", cortado aos 0,4 s" if corta else "")
		nota(r + " | tiros aqui %d | %s" % [m.disparos - antes, JSON.stringify(d)])
		if corta:
			ok(float(d.get("aceso_s", 0.0)) > 0.2 and float(d.get("aceso_s", 0.0)) < 0.6 and m.disparos == antes, r + ": o laser apaga junto (aceso %.2f s)" % float(d.get("aceso_s", 0.0)))
		else:
			ok(float(d.get("aceso_s", 0.0)) > 0.9 and float(d.get("perto_do_peito", 9.0)) < 0.7, r + ": vê o laser chegar nele (aceso %.2f s, a %.2f m do peito)" % [float(d.get("aceso_s", 0.0)), float(d.get("perto_do_peito", 9.0))])
			ok(m.disparos == antes + 1 and float(d.get("antes_do_dano_s", 0.0)) > 0.9, r + ": vê %.2f s antes de perder vida (%.1f)" % [float(d.get("antes_do_dano_s", 0.0)), float(d.get("vida_caiu", 0.0))])
		ok(d.get("no_fim", true) == false and int(d.get("bala_aqui", 1)) == 0, r + ": o laser não fica preso e o convidado não atira")
		ok(float(d.get("arma_longe_da_mao", 9.0)) < 0.05, r + ": o mosquete está na mão (%.2f m dela)" % float(d.get("arma_longe_da_mao", 9.0)))


## Ferir o chefe durante o aviso pausa o golpe 0,25 s aqui; o vermelho (e a onda da Tashigi) para junto no convidado.
func _pausas(tashigi: Node3D) -> void:
	var tabela: Dictionary = load("res://src/historia/east_blue/golpes_de_chefe.gd").TABELA
	eu.global_position = Vector3(9, CHAO + 1.0, -1)
	tashigi.global_position = Vector3(9, CHAO + 0.05, -9)
	var krieg := _chefe("mp_krieg", "Krieg")
	krieg.global_position = Vector3(0, CHAO + 0.05, -9)
	await q(90)
	var oficial: OficialDaMarinha = tashigi.find_children("*", "OficialDaMarinha", true, false)[0]
	var golpe_t: Dictionary = OficialDaMarinha.GOLPES["tashigi"][1]
	var golpe_k: Dictionary = (tabela["krieg"] as Array)[0]
	for caso: Array in [["Tashigi sem pausa", tashigi, oficial, golpe_t, -1.0], ["Tashigi ferida no aviso", tashigi, oficial, golpe_t, 0.2], ["Tashigi ferida com a onda no ar", tashigi, oficial, golpe_t, -2.0],
			["Krieg sem pausa", krieg, krieg.get_node("GolpesDeChefe"), golpe_k, -1.0], ["Krieg ferido no aviso", krieg, krieg.get_node("GolpesDeChefe"), golpe_k, 0.2]]:      # o soco perdeu o disco em 23/12/2026
		var p: Node3D = caso[1]
		var quem: Node = caso[2]
		p.max_health = 2000.0
		p.health = 2000.0
		p.remove_meta(ReacaoDeGolpe.META_IMUNE)
		eu.global_position = p.global_position + Vector3(0, 1.0, 8.0 if caso[1] == tashigi else 1.1)
		await q(30)
		var n := mandar({"golpe_visto": true, "por": 3.0})
		await esperar("lendo_%d" % n, 10.0)
		await q(10)
		if quem is CerebroMinePiece:
			quem.alvo = eu
			quem._melee_espera = 0.0
			quem._melee_vanilla()
			quem._relogio = 99.0                       # um soco só: não decide de novo
			ok(is_instance_valid(quem._melee_aviso), "%s: o soco começou aqui" % caso[0])
			quem.set_physics_process(true)
		else:
			quem.executar(caso[3], eu)
		var t0 := Time.get_ticks_msec()
		var aviso: Node = quem._melee_aviso if quem is CerebroMinePiece else quem._aviso
		var encheu := 0.0
		var feriu := false
		var onda := 0
		for i in 170:
			await physics_frame
			if is_instance_valid(aviso) and encheu == 0.0 and (aviso._enchimento >= 1.0 or aviso._material.get_shader_parameter("enchimento") >= 1.0):
				encheu = (Time.get_ticks_msec() - t0) / 1000.0
			if quem is CerebroMinePiece and encheu == 0.0 and quem._melee_acerta_em == INF:      # o soco apaga o disco no mesmo passo em que ele enche
				encheu = (Time.get_ticks_msec() - t0) / 1000.0
			onda += current_scene.find_children("OndaDaTashigi*", "", false, false).size()
			if not feriu and ((caso[4] >= 0.0 and (Time.get_ticks_msec() - t0) / 1000.0 >= caso[4]) or (caso[4] == -2.0 and onda > 0)):
				feriu = true
				p.take_damage(5.0, p.global_position + Vector3(0, 0, 3), Vector3.ZERO, 0.1)
		if quem is CerebroMinePiece:
			quem.set_physics_process(false)
			quem.alvo = null
		var d := await esperar("resposta_%d" % n, 20.0)
		nota("%s | vermelho cheio aqui em %.2f s, no convidado em %.2f s | %s" % [caso[0], encheu, float(d.get("encheu_em", 0.0)), JSON.stringify(d)])
		ok(encheu > 0.3 and absf(encheu - float(d.get("encheu_em", 0.0))) < 0.1, "%s: o vermelho enche no mesmo tempo (%.2f s aqui, %.2f s lá)" % [caso[0], encheu, float(d.get("encheu_em", 0.0))])
		ok(int(d.get("sobra", 1)) == 0, "%s: nada sobrou no convidado" % caso[0])
		if p == tashigi:
			ok(int(d.get("onda", 0)) > 8 and float(d.get("onda_andou", 0.0)) > 4.0, "%s: o convidado vê a onda (%d quadros, %.1f m; aqui %d quadros)" % [caso[0], int(d.get("onda", 0)), float(d.get("onda_andou", 0.0)), onda])
			if caso[4] == -2.0:
				ok(float(d.get("onda_parou_s", 0.0)) > 0.12, "%s: a onda para no ar também lá (%.2f s)" % [caso[0], float(d.get("onda_parou_s", 0.0))])
		await q(60)
	krieg.queue_free()


## Inimigo do MAPA que morre e renasce: o convidado apagou a peça dele, então a volta tem de vir com corpo.
func _renasce() -> void:
	var p: Node3D = current_scene._raiz_do_mapa.get_node_or_null("MP_bandidos_norte_3")
	PersonagemMinePiece.tempo_de_renascer = 5.0
	p.ponto_de_origem = Vector3(-12, CHAO + 0.05, -6)
	p.health = 5.0
	p.take_damage(50.0, p.global_position + Vector3(0, 0, 3), Vector3.ZERO, 0.1)
	await q(120)
	var morto := await passo({"corpo": "MP_bandidos_norte_3"})
	await q(420)
	var la := await passo({"corpo": "MP_bandidos_norte_3"})
	ok(morto.has("erro") and p.vivo() and _iguais(ficha_do_corpo(p), la), "inimigo do mapa que renasce volta com o corpo dele | lá %s" % JSON.stringify(la))


func _iguais(a: Dictionary, b: Dictionary, folga := 0.0) -> bool:             # o JSON devolve inteiro como real; `folga` (m) para pés e topo, que a respiração mexe
	for k in a:
		if k in ["pes", "topo"]:
			if absf(float(a[k]) - float(b.get(k, INF))) > folga:
				return false
		elif str(a[k]) != str(b.get(k)) and not (typeof(a[k]) in [TYPE_INT, TYPE_FLOAT] and is_equal_approx(float(a[k]), float(b.get(k, -1)))):
			return false
	return a.size() == b.size()


# ------------------------------------------------------------------ (c) golpe de chefe que prende

func _chefe(modelo: String, nome: String) -> Node3D:
	var ficha: Dictionary = DadosEastBlue.ficha_do_modelo(modelo).duplicate(true)
	ficha["nome"] = nome
	ficha["chefe"] = true
	ficha["faccao"] = "pirata:teste"
	var p := PersonagemMinePiece.new()
	p.montar(ficha, modelo)
	p.position = Vector3(0, CHAO + 0.05, -4)
	p.ponto_de_origem = p.position
	current_scene.add_child(p)
	p.max_health = 1.0e6
	p.health = 1.0e6
	p.cerebro.set_physics_process(false)
	return p


## O convidado, a 50 m, vê o nome, o projétil e os cubos do golpe que o chefe usa no anfitrião; não perde vida; o cancelado some.
func _golpe_visto(tabela: Dictionary) -> void:
	eu.set_meta("damage_immune", true)
	eu.global_position = Vector3(0, CHAO + 1.0, -11)
	var casos := [["mp_jango", "Jango", "jango", "Chakram", false], ["mp_krieg", "Krieg", "krieg", "Gás Venenoso MH5", false],
		["mp_pirate_pirate2", "Chefe do Bando", "bando_de_water7", "Strong Right", false], ["mp_pirate_pirate2", "Capitão da Base", "base_de_marineford", "Galaxy Impact", false],
		["mp_pirate_pirate2", "Capitão da Guarda", "guarda_do_ceu", "Drop Mountain", true]]
	for c: Array in casos:
		var golpe: Dictionary = (tabela[c[2]] as Array).filter(func(g): return g.nome == c[3])[0]
		var r := "%s / %s%s, visto pelo convidado" % [c[1], c[3], " CANCELADO" if c[4] else ""]
		var p := _chefe(c[0], c[1])
		ok(p.get_node_or_null("GolpesDeChefe") != null and p.get_node("GolpesDeChefe").chave == c[2], r + ": o chefe nasceu com o kit " + str(c[2]))
		await q(60)                                                     # o espelho manda o chefe ao convidado
		var n := mandar({"visual": c[3], "por": 6.0, "ir": [40, CHAO + 1.0, 40]})
		await esperar("lendo_%d" % n, 10.0)
		p.get_node("GolpesDeChefe").executar(golpe, eu)
		if c[4]:
			await q(30)
			p.get_node("GolpesDeChefe").cancelar()
		var d := await esperar("resposta_%d" % n, 20.0)
		nota(r + " | " + JSON.stringify(d))
		ok(int(d.get("nome", 0)) > 5, r + ": leu o nome (%d quadros, sobre %s)" % [int(d.get("nome", 0)), d.get("dono", "")])
		if c[4]:
			ok(int(d.get("vermelho", 999)) < 50, r + ": o vermelho sai com o cancelamento (%d quadros; cancelado aos 30)" % int(d.get("vermelho", 999)))
			ok(int(d.get("cubos", 0)) == 0 and int(d.get("nome", 0)) < 120, r + ": sem contato, e o nome saiu com o cancelamento")
		else:
			ok(int(d.get("cubos", 0)) >= 10, r + ": viu o contato (%d cubos)" % int(d.get("cubos", 0)))
			if golpe.has("voo"):
				ok(int(d.get("voo", 0)) > 3 and float(d.get("voou", 0.0)) > 2.0, r + ": viu o projétil (%d quadros, %.1f m)" % [int(d.get("voo", 0)), float(d.get("voou", 0.0))])
		ok(float(d.get("vida_caiu", 1.0)) <= 0.0, r + ": o convidado não perdeu vida")
		ok(int(d.get("sobra_nome", 1)) + int(d.get("sobra_voo", 1)) + int(d.get("sobra_cubos", 1)) == 0, r + ": nada sobrou")
		p.queue_free()
		await q(30)
	eu.set_meta("damage_immune", false)


func chefe() -> void:
	var tabela: Dictionary = load("res://src/historia/east_blue/golpes_de_chefe.gd").TABELA
	_pirata().global_position = Vector3(80, CHAO + 0.05, 80)
	await _golpe_visto(tabela)
	await _fruta_do_anfitriao("ocean_man")
	if OS.get_environment("SOP_CONTROLE") != "depois":
		await _golpe_comum()
	for dados in [["mp_jango", "Jango", "jango"], ["mp_mr_1", "Mr. 3", "mr_3"]]:
		var golpe: Dictionary = (tabela[dados[2]] as Array).filter(func(g): return g.has("prende"))[0]
		for quem: String in ["anfitriao", "convidado"]:
			var u := eu if quem == "anfitriao" else pc
			var r := "%s em %s" % [golpe.nome, quem]
			eu.global_position = Vector3(0, CHAO + 1.0, 0) if quem == "anfitriao" else Vector3(40, CHAO + 1.0, 40)
			var n := mandar({"preso": quem, "ir": [0, CHAO + 1.0, 0] if quem == "convidado" else [40, CHAO + 1.0, 40], "prende": golpe.prende})
			await esperar("lendo_%d" % n, 10.0)
			await q(60)
			u.remove_meta("golpe_de_chefe_prende_livre_em")
			u._vida.vida = u._vida.vida_max
			u.net_vida_do_servidor.rpc(u._vida.vida, 0.0)          # o convidado parte da mesma vida
			nota("%s: vida máxima %.0f, dano na escala da história: %s" % [r, u._vida.vida_max, u.has_meta("nivel_historia")])
			var c := _chefe(dados[0], dados[1])
			await q(20)
			escrever("ja_%d" % n, {"ja": true})
			var vida: float = u.health
			c.get_node("GolpesDeChefe").executar(golpe, u)
			var ate := Time.get_ticks_msec() + 5000
			while u.health >= vida and Time.get_ticks_msec() < ate:
				await physics_frame
			var feriu := vida - float(u.health)
			var congelado_logo: bool = u.get_meta("is_frozen", false)
			var medida := {}
			if quem == "anfitriao":
				medida = await andar_preso(u, golpe.prende)
			else:
				medida = (await esperar("resposta_%d" % n, 20.0))
			c.queue_free()
			await q(180)
			var congelado_3s: bool = u.get_meta("is_frozen", false)
			nota("%s | dano %.1f, is_frozen aqui: logo %s, ~3 s depois do prazo %s (pose '%s', relógio da pose %s) | quem apanhou: %s" % [r, feriu, congelado_logo, congelado_3s,
				u.get_meta("custom_pose", ""), u.get_meta("_dano_pose_t", -1.0), JSON.stringify(medida)])
			ok(feriu > 0.0, r + ": feriu (%.1f)" % feriu)
			if quem == "convidado":
				ok(int(medida.get("vermelho", 0)) > 0, r + ": viu o vermelho (%d quadros)" % int(medida.get("vermelho", 0)))
			ok(float(medida.get("andou_preso", 9.0)) < 0.5 and int(medida.get("quadros_congelado", 0)) > 20, r + ": ficou preso (andou %.2f m entre 0,5 s e o fim do prazo, com W apertado; %d quadros congelado)" % [float(medida.get("andou_preso", 9.0)), int(medida.get("quadros_congelado", 0))])
			ok(float(medida.get("andou_depois", 0.0)) > 1.0, r + ": voltou a andar (%.2f m em 1,2 s)" % float(medida.get("andou_depois", 0.0)))
			ok(not congelado_3s, r + ": a cópia do servidor se soltou")
			# o servidor aceita técnica de quem foi preso?
			_encher(u)
			var antes := await _tenta_x(u, quem)
			u.set_meta("is_frozen", false)
			u.remove_meta("_dano_paralisia")
			_encher(u)
			await q(200)
			var depois := await _tenta_x(u, quem)
			ok(antes, r + ": depois do prazo o servidor aceita a técnica X (limpando is_frozen à mão: %s)" % depois)
			await q(200)
	if OS.get_environment("SOP_CONTROLE") == "depois":
		await _golpe_comum()


## Controle: um golpe comum, sem prisão. O tempo que o convidado leva para voltar a andar aqui NÃO é da prisão.
func _golpe_comum() -> void:
	for empurra: float in [0.0, 4.0]:
		eu.global_position = Vector3(40, CHAO + 1.0, 40)
		var n0 := mandar({"preso": "convidado", "ir": [0, CHAO + 1.0, 0], "prende": 1.2})
		await esperar("lendo_%d" % n0, 10.0)
		await q(80)
		escrever("ja_%d" % n0, {"ja": true})
		await q(20)
		pc.take_damage(5.0, pc.global_position + Vector3(0, 0, -3), Vector3(0, 0, empurra), 0.2)
		nota("CONTROLE golpe comum no convidado, empurrão %.0f, sem prisão | %s" % [empurra, JSON.stringify(await esperar("resposta_%d" % n0, 20.0))])
		await q(120)


func _tenta_x(u: Node3D, quem: String) -> bool:
	if quem == "anfitriao":
		u.get_node("FrutaMinePiece")._pedir("tecla_x", true)
	else:
		mandar({"pedir_x": true})
	for i in 90:
		await physics_frame
		for g in get_nodes_in_group("golpe_de_akuma"):
			if g.dono == u:
				return true
	return false


## Quem apanhou aperta W: metros andados entre 0,4 s e o fim da prisão, e nos 0,8 s seguintes a ela.
func andar_preso(j: Node3D, prende: float) -> Dictionary:
	return await medir_prisao(self, j, prende)


## Linha do tempo a partir do golpe, uma amostra a cada 0,1 s: metros andados, congelado, pose e estado.
static func medir_prisao(s, j: Node3D, prende: float) -> Dictionary:
	s.apertar("W", true)
	var linha := []
	var d := {"andou_preso": 0.0, "andou_depois": 0.0, "quadros_congelado": 0}
	var antes := j.global_position
	for k in int((prende + 1.4) * 10.0):
		var gelo := 0
		for i in 6:
			await s.physics_frame
			gelo += int(bool(j.get_meta("is_frozen", false)))
		var passo := Vector2(j.global_position.x - antes.x, j.global_position.z - antes.z).length()
		antes = j.global_position
		var t := (k + 1) * 0.1
		if t > 0.45 and t <= prende - 0.05:
			d.andou_preso += passo
		elif t > prende + 0.2:
			d.andou_depois += passo
		d.quadros_congelado += gelo
		if k == 6:                                  # por que está parado? retrato do corpo a 0,7 s
			var m := {}
			for nome in j.get_meta_list():
				var v = j.get_meta(nome)
				if v is bool or v is int or v is float or v is String or v is Vector3:
					m[str(nome)] = str(v)
			m["_velocity"] = str(j.velocity)
			m["_W"] = Input.is_physical_key_pressed(KEY_W)
			m["_no_chao"] = j.is_on_floor()
			m["_carregando"] = j.get("_charging")
			m["_parede"] = j.is_on_wall()
			m["_lento"] = Lentidao.fator(j)
			m["_tempo"] = TempoLocal.fator_de(j)
			m["_preso_combo"] = PresoNoCombo.preso(j)
			m["_dir"] = str(j.get("_quadro").dir) if j.get("_quadro") != null else "-"
			m["_fisica"] = j.is_physics_processing()
			var cd = j.get("combate_direcional")
			var fr = j.get_node_or_null("FrutaMinePiece")
			m["_partes"] = str({"speed_multiplier": j.get("speed_multiplier"), "velocidade_mod": j.get("velocidade_mod"), "fator_da_agua": j.get("fator_da_agua"),
				"combate": cd.fator_de_movimento() if cd != null else 1.0, "fruta_controla": fr.controla_movimento() if fr != null and fr.has_method("controla_movimento") else false,
				"parkour": j.get("_parkour").assumiu(), "pos": j.global_position, "agua": j.get("modo_na_agua"), "invuln": j.get("knockback_minecraft").invulneravel() if j.get("knockback_minecraft") != null else null})
			d["metas_07"] = m
		var fsm = j.get("_fsm")
		linha.append("%.1fs %.2fm%s %s %s" % [t, passo, " GELO" if gelo > 0 else "", j.get_meta("custom_pose", ""), fsm.state.name if fsm != null and fsm.state != null else "-"])
	s.apertar("W", false)
	d.andou_preso = snappedf(d.andou_preso, 0.01)
	d.andou_depois = snappedf(d.andou_depois, 0.01)
	d["linha"] = linha
	return d


# ------------------------------------------------------------------ (d2) a Kaya morreu (consequências): antes ou durante a visita

func kaya() -> void:
	var R: GDScript = load("res://src/historia/consequencias/regras.gd")
	var prog: ProgressaoDoPersonagem = current_scene.progressao
	for m in ["o_mentiroso", "o_plano_do_mordomo"]:
		prog.missoes[m] = {"estado": "entregue", "abates": 1}
	prog.aceitar_missao("a_ladeira")
	current_scene.ir_a_ilha("ilha_syrup")
	await q(900)
	var vigia: Node = current_scene.get_node("VigiaDeCrises")
	var antes := OS.get_environment("SOP_QUANDO") != "durante"
	var perder := func() -> void:
		R.perder(prog, "syrup_kaya", "tempo")
		vigia.perdida.emit()
	if antes:
		perder.call()
	else:
		var c: Dictionary = prog.sistemas[R.CHAVE]["crises"]["syrup_kaya"]
		c["segundos"] = 700.0
		c["quedas"] = 2
	pc = await esperar_convidado()
	ok(pc != null, "o convidado entrou")
	var ir := [eu.global_position.x + 2.0, eu.global_position.y + 1.0, eu.global_position.z]
	var r := await passo({"ir": ir, "kaya": not antes}, 120.0)
	nota("convidado: %s" % JSON.stringify(r))
	if not antes:
		ok(int(r.get("kaya", -1)) == 1 and int(r.get("tumulos", -1)) == 0, "antes da perda o convidado vê a Kaya")
		ok("caiu 2 de 3" in str(r.get("aviso", "")) and not "20 min" in str(r.get("aviso", "")), "o convidado que entra lê a crise em curso: %s" % str(r.get("aviso", "")))
		var crise: Dictionary = prog.sistemas[R.CHAVE]["crises"]["syrup_kaya"]
		var volta: Vector3 = eu.global_position
		eu.global_position = volta + Vector3(0, 60, 1500)      # o anfitrião sai; o convidado segue na ilha
		eu.set_physics_process(false)
		await q(240)
		ok(float(crise["fora"]) == 0.0 and R.estado(prog, "syrup_kaya") == R.ARMADA, "com o convidado na ilha, ela não conta como abandonada (fora %.1f s)" % float(crise["fora"]))
		eu.global_position = volta
		eu.set_physics_process(true)
		await q(60)
		prog.sistemas[R.CHAVE]["crises"]["syrup_kaya"]["segundos"] = 1199.5      # perde pelo relógio de verdade, com o aviso
		await q(300)
		r = await passo({"kaya": false}, 60.0)
		nota("convidado: %s" % JSON.stringify(r))
	ok(int(r.get("kaya", -1)) == 0, "o convidado não vê mais a Kaya")
	if not antes:
		ok("Tarde demais" in str(r.get("aviso", "")), "o convidado lê o que houve: %s" % str(r.get("aviso", "")))
	ok(int(r.get("tumulos", -1)) == 1 and int(r.get("merry", -1)) == 1, "o convidado vê o túmulo, e o Merry continua lá")


# ------------------------------------------------------------------ (d) vila destruída

func contar_vila(raiz: Node3D, particao: Array) -> Dictionary:
	var V: GDScript = load("res://src/historia/vila_destruida.gd")
	var d := {"construcoes": 0, "natureza": 0}
	for p: Dictionary in particao:
		if raiz.has_node(NodePath(str(p.id))):
			d["natureza" if V.sobrevive(p) else "construcoes"] += 1
	return d


func vila() -> void:
	var V: GDScript = load("res://src/historia/vila_destruida.gd")
	var antes := OS.get_environment("SOP_QUANDO") != "durante"
	await q(300)
	var pecas_da_vila: Array = (current_scene._streaming.particao["ilha_inicial"] as Array).filter(func(p): return not V.sobrevive(p))
	nota("vila de pé aqui: %s" % contar_vila(current_scene._raiz_do_mapa, pecas_da_vila))
	if antes:
		current_scene.vila.destruir()
		await q(600)
	pc = await esperar_convidado()
	ok(pc != null, "o convidado entrou")
	await q(600)
	if not antes:
		current_scene.vila.destruir()
		await q(900)
	ok(V.esta(current_scene.progressao), "a vila está destruída no save do anfitrião")
	var aqui := contar_vila(current_scene._raiz_do_mapa, pecas_da_vila)
	var r := await passo({"vila": true}, 60.0)
	nota("destruída %s de o convidado entrar | aqui %s | convidado %s" % ["antes" if antes else "depois", aqui, JSON.stringify(r)])
	ok(aqui.construcoes == 0, "aqui não sobrou construção (%d)" % aqui.construcoes)
	ok(int(r.get("construcoes", -1)) == 0, "o convidado também não vê a vila (%s construções montadas)" % str(r.get("construcoes")))
	# corpo: o que segura o convidado e não existe no servidor
	var bate: Array = r.get("paredes", [])
	var so_la := 0
	var espaco := (current_scene as Node3D).get_world_3d().direct_space_state
	for p in bate:
		var a := Vector3(p[0], p[1], p[2])
		if espaco.intersect_ray(PhysicsRayQueryParameters3D.create(a + Vector3(0, 30, 0), a + Vector3(0, 0.3, 0), 1)).is_empty():
			so_la += 1
	nota("telhados/paredes com colisão no convidado e nada no servidor: %d de %d amostrados" % [so_la, bate.size()])


# ------------------------------------------------------------------ (e) censo no mapa real: quem o convidado ainda vê como cápsula

func mapa() -> void:
	pc = await esperar_convidado()
	ok(pc != null, "o convidado entrou")
	var Moradores: GDScript = load("res://src/historia/dawn/moradores/moradores_da_dawn.gd")
	var centro: Vector2 = Moradores.CENTRO
	for lugar: Array in [["Vila Inicial", eu.global_position], ["Vila Foosha (Dawn)", Vector3(centro.x, 40.0, centro.y + 165.0)]]:
		var onde: Vector3 = lugar[1]
		if lugar[0] != "Vila Inicial":
			await current_scene.garantir_ilha(str(Moradores.ILHA))
			var h := (current_scene as Node3D).get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(onde.x, 300.0, onde.z), Vector3(onde.x, -20.0, onde.z), 1))
			if not h.is_empty():
				onde = (h.position as Vector3) + Vector3.UP * 1.2
			eu.global_position = onde
		mandar({"parado": true, "ir": [onde.x + 2.0, onde.y + 0.5, onde.z]})
		await q(1500)                                                     # as ilhas montam nos dois lados e passam dois retratos completos
		var r := await passo({"censo": true}, 60.0)
		var classes := {}
		for chave: String in r.get("capsulas", {}):
			var no: Node = current_scene.get_node_or_null(NodePath(chave.substr(1))) if chave.begins_with("~") else current_scene._raiz_do_mapa.get_node_or_null(NodePath(chave))
			var c: String = "já saiu" if no == null else ((no.get_script() as Script).resource_path.get_file() if no.get_script() != null else no.get_class())
			classes[c] = int(classes.get(c, 0)) + 1
		nota("%s | %d entidades conhecidas do convidado, %d cápsulas %s | corpos: %s" % [lugar[0], int(r.get("entidades", 0)), (r.get("capsulas", {}) as Dictionary).size(), JSON.stringify(classes), JSON.stringify(r.get("corpos", {}))])
		nota("%s | estático no lugar de NPC/besta: %d | quadro do convidado: mediana %.1f ms, pior %.1f ms" % [lugar[0], int(r.get("estaticas", 0)), float(r.get("mediana", 0)), float(r.get("pior", 0))])
		ok((r.get("capsulas", {"x": 1}) as Dictionary).is_empty(), "%s: nenhuma cápsula no convidado (%d)" % [lugar[0], (r.get("capsulas", {}) as Dictionary).size()])
		ok(int(r.get("estaticas", 1)) == 0, "%s: nenhuma peça parada onde devia haver NPC (%d)" % [lugar[0], int(r.get("estaticas", 0))])


# ------------------------------------------------------------------ (f) o vermelho das feras e do canhão no convidado (23/12/2026)

func _fera(especie: String, roteiro: String) -> Node3D:
	var bib: BibliotecaDeModelos = MapaMontador.biblioteca_em_uso()
	ok(bib.tem(especie), "o modelo %s existe" % especie)
	var f: Node3D = load(roteiro).new()
	f.montar(bib, especie, bib.ficha_de_animal(especie), {"centro": Vector3(0, CHAO, 0), "meio": Vector3(90, 30, 90), "base": Basis.IDENTITY})
	f.name = "Fera_" + especie
	f.position = Vector3(-40, CHAO + 0.1, -40)
	current_scene.add_child(f)
	return f


## Um golpe de `f` no convidado. modo: fica | foge | segue | cancela | pausa | morre | some. Confere o que ele viu contra o que o anfitrião mostrou.
func _golpe_de_fera(f: Node3D, golpe: String, modo_do_golpe: String, longe: float, por := 4.0) -> void:
	var c = f.combate
	var r := "%s / %s / %s" % [str(f.name).trim_prefix("Fera_"), golpe, modo_do_golpe]
	var n := mandar({"aviso": modo_do_golpe, "ir": [0, CHAO + 1.0, 0], "por": por, "lado": 5.0 if modo_do_golpe == "segue" else 0.0})
	await esperar("lendo_%d" % n, 10.0)
	f.global_position = Vector3(0, CHAO + 0.05, -longe)
	f.velocity = Vector3.ZERO
	f._yaw = 0.0
	f.health = f.max_health
	ReacaoDeGolpe.limpar(f)
	c._recargas.clear()
	pc._vida.vida = pc._vida.vida_max
	pc.net_vida_do_servidor.rpc(pc._vida.vida, 0.0)
	f.oponente = pc
	f.estado = AnimalDaIlha.Estado.PARADO
	f._relogio = 999.0
	c._intervalo = 999.0
	await q(60)
	f.global_position = Vector3(0, CHAO + 0.05, -longe)
	escrever("ja_%d" % n, {"ja": true})
	await q(12)
	if golpe == "furia":
		c._comecar_furia()
	else:
		c.iniciar(golpe, pc)
		if c.get("_elos") != null:
			c._elos = 99                                                     # investidas emendadas: aqui só a 1ª; as outras saem pela mesma chamada
	c.terminou.connect(func(_g): c._intervalo = 999.0, CONNECT_ONE_SHOT) if c.has_signal("terminou") else null
	_mexer(f, modo_do_golpe)
	var esp = current_scene.get_node("EspelhoDeEntidades")
	var aqui: Dictionary = await filmar_aviso(por - 0.6, func() -> Array: return ([c._aviso] + (c._extras if "_extras" in c else [])).filter(func(a): return a.visible) if is_instance_valid(c) else [], null)
	if is_instance_valid(f):
		f.alvo = null
		f.oponente = null
		f.estado = AnimalDaIlha.Estado.MORTO if modo_do_golpe == "morre" else AnimalDaIlha.Estado.PARADO
		c.cancelar()
	_areas_do_golpe = {"discos": 3, "refugio": 2}.get(str(c._dados.get("forma", "")) if is_instance_valid(c) and "_dados" in c else "", 1)
	_conferir_aviso(r, modo_do_golpe, aqui, await esperar("resposta_%d" % n, 20.0))


var _areas_do_golpe := 1
func _mexer(f: Node3D, modo_do_golpe: String) -> void:
	if modo_do_golpe in ["cancela", "pausa", "morre", "some"]:
		await q(24)
		if modo_do_golpe == "morre":
			f._morrer()
			return
		if modo_do_golpe == "some":                                      # capturado, ilha descarregada
			f.queue_free()
			return
		if modo_do_golpe == "cancela":
			f.combate.cancelar()
			f.combate._intervalo = 999.0
		else:
			f.take_damage(1.0, Vector3.ZERO, Vector3.ZERO, 0.0)      # chefe ferido para 0,25 s e o golpe retoma


func _conferir_aviso(r: String, modo_do_golpe: String, aqui: Dictionary, la: Dictionary) -> void:
	nota("%s\n   aqui      %s\n   convidado %s" % [r, JSON.stringify(aqui), JSON.stringify(la)])
	ok(bool(la.get("viu", false)), r + ": o convidado viu o vermelho")
	ok(int(aqui.junto) == _areas_do_golpe and int(la.get("junto", 0)) == _areas_do_golpe, r + ": %d área(s) em cada tela (" % _areas_do_golpe + "%d aqui, %d lá)" % [int(aqui.junto), int(la.get("junto", 0))])
	var aa: Array = aqui.get("areas", [])
	var al: Array = la.get("areas", [])
	var iguais := aa.size() == al.size()
	for i in mini(aa.size(), al.size()):
		for k in 5:
			iguais = iguais and absf(float(aa[i][k]) - float(al[i][k])) <= (0.0 if k < 2 else 0.15)
	ok(iguais, r + ": mesma cor, símbolo e lugar em cada área (%s e %s)" % [str(aa), str(al)])
	var ga: Array = aqui.geo
	var gl: Array = la.get("geo", [])
	var pior := 99.0
	if ga.size() == gl.size() and not ga.is_empty():
		pior = 0.0
		for i in ga.size():
			pior = maxf(pior, absf(float(ga[i]) - float(gl[i])))
	ok(int(aqui.forma) == int(la.get("forma", -1)) and pior <= 0.1, r + ": mesma forma, lugar e tamanho (forma %d, diferença %.2f m)" % [int(aqui.forma), pior])
	if not modo_do_golpe in ["cancela", "morre", "some"]:
		ok(absf(float(aqui.encheu_s) - float(la.get("encheu_s", 9.0))) <= 0.15 and float(aqui.encheu_s) > 0.0, r + ": enche no mesmo tempo (%.2f s aqui, %.2f lá)" % [float(aqui.encheu_s), float(la.get("encheu_s", 0.0))])
	var a_mais := float(la.get("saiu_s", 9.0)) - float(aqui.saiu_s)      # lá ele sempre se apaga em 0,3 s DEPOIS do contato; o canhão e a pedra daqui somem secos no contato
	ok(a_mais >= -0.25 and a_mais <= (0.25 if modo_do_golpe in ["cancela", "morre", "some"] else 0.4), r + ": some junto (%.2f s aqui, %.2f lá)" % [float(aqui.saiu_s), float(la.get("saiu_s", 0.0))])
	ok(int(la.get("no_fim", 1)) == 0, r + ": nada sobrou no chão")
	var caiu := float(la.get("vida_caiu", 0.0))
	if modo_do_golpe in ["foge", "cancela", "morre", "some"]:
		ok(caiu == 0.0, r + ": sem dano (caiu %.1f)" % caiu)
	elif modo_do_golpe in ["fica", "pausa"]:
		ok(caiu > 0.0, r + ": quem fica dentro leva o dano (%.1f, %.2f s depois do aviso)" % [caiu, float(la.get("dano_s", 0.0))])


func feras() -> void:
	_pirata().global_position = Vector3(80, CHAO + 0.05, 80)
	eu.global_position = Vector3(-60, CHAO + 1.0, 60)
	if OS.get_environment("SOP_LOTE") == "2":
		await _feras_gigantes()
		return
	var g := _fera("gorila_rei", "res://src/historia/bosses/gorila_rei/gorila_rei_da_ilha.gd")
	await q(330)                                                        # o retrato completo (5 s) leva o corpo ao convidado
	for c: Array in [["soco_chao", 4.0], ["giro", 4.0], ["pulo_esmagar", 12.0], ["investida", 9.0], ["arremesso", 16.0], ["furia", 5.0]]:
		await _golpe_de_fera(g, c[0], "fica", c[1])
		await _golpe_de_fera(g, c[0], "foge", c[1])
	await _golpe_de_fera(g, "pulo_esmagar", "segue", 12.0)
	await _golpe_de_fera(g, "investida", "segue", 9.0)
	await _golpe_de_fera(g, "pulo_esmagar", "cancela", 12.0)
	await _golpe_de_fera(g, "soco_chao", "pausa", 4.0)
	await _custo_do_aviso(g)
	await _golpe_de_fera(g, "pulo_esmagar", "some", 12.0)
	var j := _fera("dawn_animal_javali_rei", "res://src/historia/dawn/eventos/javali_rei_da_ilha.gd")
	await q(330)
	for c: Array in [["pisada", 3.0], ["investida", 9.0]]:
		await _golpe_de_fera(j, c[0], "fica", c[1], 4.5)
		await _golpe_de_fera(j, c[0], "foge", c[1], 4.5)
	await _golpe_de_fera(j, "investida", "cancela", 9.0, 4.5)
	await _golpe_de_fera(j, "pisada", "pausa", 3.0, 4.5)
	await _golpe_de_fera(j, "investida", "morre", 9.0, 4.5)
	j.queue_free()
	await _canhao_do_buggy()
	await _vento_da_harpia()


## Feras gigantes (`SOP_LOTE=2`, com `SOP_FERAS=komainu,leao_gordo` só essas): cada golpe da tabela, dentro e fora, e um golpe pausado, cancelado e interrompido pela morte.
func _feras_gigantes() -> void:
	var tabela: Dictionary = load("res://src/historia/bosses/feras/golpes_de_fera.gd").TABELA
	var so := OS.get_environment("SOP_FERAS").split(",", false)              # o convidado tem 400 s: cabem umas seis feras por vez
	for especie: String in tabela:
		if not so.is_empty() and not especie.trim_prefix("fera_") in so:
			continue
		var f := _fera(especie, "res://src/historia/bosses/feras/fera_da_ilha.gd")
		await q(330)
		var golpes: Dictionary = tabela[especie].golpes
		for nome: String in golpes:
			var g: Dictionary = golpes[nome]
			var longe := 11.0 if g.has("corre") else (float(g.get("frente", 0.0)) if g.has("frente") else minf(6.5, float(g.ate) * 0.8))
			await _golpe_de_fera(f, nome, "fica", longe, 5.0)
			await _golpe_de_fera(f, nome, "foge", longe, 5.0)
		var ultimo: String = golpes.keys()[-1]
		for modo_do_golpe: String in ["pausa", "cancela", "morre"]:
			await _golpe_de_fera(f, ultimo, modo_do_golpe, 6.5, 5.0)
		f.queue_free()
		await q(30)


## Custo de avisar: a chamada por quadro enquanto a mira segue (com e sem convidado no aviso) e o aviso inteiro.
func _custo_do_aviso(g: Node3D) -> void:
	var aviso: Node3D = g.combate._aviso
	var us := {}
	for caso: String in ["sem aviso no ar (jogo solo)", "com convidado"]:
		if caso == "com convidado":
			aviso.disco(g.global_position, 4.0)
			EspelhoDeEntidades.difundir_desenho(aviso, 5.0)
		var t := Time.get_ticks_usec()
		for i in 20000:
			EspelhoDeEntidades.acompanhar_aviso(aviso)
		us[caso] = snappedf((Time.get_ticks_usec() - t) / 20000.0, 0.001)
	var t2 := Time.get_ticks_usec()
	for i in 50:
		EspelhoDeEntidades.acompanhar_aviso(aviso, true)
	us["mandar uma correção"] = snappedf((Time.get_ticks_usec() - t2) / 50.0, 0.1)
	aviso.esconder()
	nota("CUSTO em µs por chamada no anfitrião: %s" % JSON.stringify(us))
	ok(float(us["com convidado"]) < 5.0, "a chamada por quadro custa menos de 5 µs")
	await q(30)


func _canhao_do_buggy() -> void:
	var arco = load("res://src/historia/orange_town/arco_do_buggy.gd").new()
	arco.jogador_de = func() -> Node3D: return eu
	current_scene.add_child(arco)
	for m: String in ["fica", "foge"]:
		var n := mandar({"aviso": m, "ir": [0, CHAO + 1.0, 0], "por": 3.5})
		await esperar("lendo_%d" % n, 10.0)
		pc._vida.vida = pc._vida.vida_max
		pc.net_vida_do_servidor.rpc(pc._vida.vida, 0.0)
		await q(60)
		escrever("ja_%d" % n, {"ja": true})
		await q(12)
		arco.disparar(pc.global_position)
		var aqui: Dictionary = await filmar_aviso(3.0, func() -> Array:
			return arco.get_children().filter(func(x): return x is MeshInstance3D and "_enchimento" in x and not x.is_queued_for_deletion()), null)
		_conferir_aviso("canhão do Buggy / %s" % m, m, aqui, await esperar("resposta_%d" % n, 20.0))
		ok(absf(float(aqui.geo[1]) - CHAO) < 0.1, "canhão do Buggy / %s: o vermelho está no chão, não na cabeça do alvo (%.2f m acima)" % [m, float(aqui.geo[1]) - CHAO])
	arco.queue_free()


## A Harpia avisa com VENTO, não com vermelho: o preparo em volta dela e o tornado. O convidado tem de ver os dois.
func _vento_da_harpia() -> void:
	var h := _fera("fauna_harpia", "res://src/historia/bosses/harpia/harpia_da_ilha.gd")
	await q(330)
	for c: Array in [["investida", "fica", 4.0], ["investida", "cancela", 4.0], ["vendaval", "fica", 8.0]]:
		var r := "harpia / %s / %s" % [c[0], c[1]]
		var n := mandar({"aviso": c[1], "ir": [0, CHAO + 1.0, 0], "por": c[2]})
		await esperar("lendo_%d" % n, 10.0)
		h.combate.reiniciar()
		h.global_position = Vector3(0, CHAO + 3.0, -14)
		pc._vida.vida = pc._vida.vida_max
		pc.net_vida_do_servidor.rpc(pc._vida.vida, 0.0)
		await q(5)
		h.set_physics_process(false)
		await q(55)
		h.global_position = Vector3(0, CHAO + 3.0, -14)
		escrever("ja_%d" % n, {"ja": true})
		await q(12)
		ok(h.combate.iniciar_investida(pc) if c[0] == "investida" else h.combate.iniciar_vendaval(pc), r + ": o golpe começou")
		h.set_physics_process(true)
		if c[1] == "cancela":
			(func() -> void:
				await q(24)
				h.combate.cancelar()).call()
		var aqui: Dictionary = await filmar_aviso(float(c[2]) - 0.6, func() -> Array:
			return ([h.combate._vento] if h.combate.fase.begins_with("preparar") else []) + ([h.combate.tornado] if is_instance_valid(h.combate.tornado) else []), null)
		h.set_physics_process(false)
		h.combate.reiniciar()
		var la := await esperar("resposta_%d" % n, 20.0)
		nota("%s\n   aqui      %s\n   convidado %s" % [r, JSON.stringify(aqui), JSON.stringify(la)])
		ok(bool(la.get("viu", false)), r + ": o convidado viu o vento")
		ok(absf(float(aqui.saiu_s) - float(la.get("saiu_s", 9.0))) <= 0.3, r + ": dura o mesmo (%.2f s aqui, %.2f lá)" % [float(aqui.saiu_s), float(la.get("saiu_s", 0.0))])
		if c[0] == "vendaval":
			ok(absf(float(aqui.andou) - float(la.get("andou", 0.0))) <= 6.0 and float(aqui.andou) > 20.0, r + ": o tornado anda igual (%.1f m aqui, %.1f lá)" % [float(aqui.andou), float(la.get("andou", 0.0))])
		ok(int(la.get("no_fim", 1)) == 0, r + ": nada sobrou")
	h.queue_free()


## Depuração (`SOP_RASTRO=1`): por onde o corpo anda e por quê.
func _rastro(j: Node3D) -> void:
	for i in 60:
		var toca := []
		for k in j.get_slide_collision_count():
			toca.append(str((j.get_slide_collision(k).get_collider() as Node).name))
		var outros := get_nodes_in_group("player").filter(func(n): return n != j).map(func(n): return n.global_position)
		print("RASTRO %d pos=%s toca=%s plataforma=%s outros=%s proc=%s" % [i, j.global_position, toca, j.get_platform_velocity(), outros, j.is_physics_processing()])
		await physics_frame
