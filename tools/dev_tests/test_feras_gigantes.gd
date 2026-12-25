extends SceneTree
## FERAS GIGANTES (23/12/2026): a luta de cada uma, golpe por golpe, no Modo História com jogador real.
##   tools/dev_tests/testar.sh test_feras_gigantes
## Prova: aviso ≥ 0,6 s que não se move; nada fere antes do contato; dentro apanha 20–36 dos 100 de vida, fora não; agarrão prende e não prende de novo em seguida;
## fúria por vida; não empurra durante o golpe; morte e renascimento; todos os clipes e juntas. NÃO prova a vista nem a sensação de jogar.
const Golpes := preload("res://src/historia/bosses/feras/golpes_de_fera.gd")
const CLASSE := "res://src/historia/bosses/feras/fera_da_ilha.gd"
const ONDE := Vector3(0, 1.0, -22)
var falhas := 0
var j: CharacterBody3D
var bib: BibliotecaDeModelos
var modo: GDScript
var boss: AnimalDaIlha
var id := ""


func _init() -> void:
	rodar.call_deferred()


func ok(cond: bool, texto: String) -> void:
	print(("  ✅ " if cond else "  ❌ FALHA ") + texto)
	if not cond:
		falhas += 1


func quadros(n: int) -> void:
	for i in n:
		await physics_frame


## SOP_FERAS=lapahn,komainu: só essas.
func rodar() -> void:
	seed(23122026)
	modo = load("res://src/historia/ModoHistoria.gd")
	modo.mapa_forcado = "res://tools/dev_tests/fixtures/mapa_baseplate.json"
	modo.progresso_forcado = "user://test_feras.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(modo.progresso_forcado))
	root.get_node("GameFlow").start_story()
	await quadros(100)
	j = current_scene.jogador_local()
	bib = MapaMontador.biblioteca_em_uso()
	if j == null:
		ok(false, "história oferece jogador real")
	else:
		for k: String in Golpes.TABELA:
			var so := OS.get_environment("SOP_FERAS")
			if so != "" and not k.trim_prefix("fera_") in so.split(","):
				continue
			id = k
			await uma_fera()
	modo.mapa_forcado = ""
	DirAccess.remove_absolute(ProjectSettings.globalize_path(modo.progresso_forcado))
	modo.progresso_forcado = ""
	print("FERAS_GIGANTES falhas=%d" % falhas)
	quit(1 if falhas else 0)


func uma_fera() -> void:
	print("=== ", id)
	var ficha := bib.ficha_de_animal(id)
	ok(bib.tem(id) and bool(ficha.get("boss", false)) and float(ficha.get("vida", 0)) >= 1000.0, "está na loja, com ficha de chefe")
	ok(PopulacaoDeAnimais.chefe_nasce({"especie": id, "ficha": ficha}), "a população deixa este chefe nascer")
	await criar()
	ok(boss.altura() >= 4.0, "é gigante: %.1f m" % boss.altura())
	var h := boss.tamanho_da_hitbox()
	ok(h.z < 9.0 and h.y >= boss.altura() * 0.95, "área de acerto do tamanho do corpo %s" % str(h))
	var ap: AnimationPlayer = boss.combate._ap
	var clipes := ["idle", "walk", "run", "damage", "death"]
	for g: Dictionary in Golpes.TABELA[id].golpes.values():
		for campo in ["clipe", "clipe_do_contato", "clipe_depois"]:
			if g.has(campo):
				clipes.append(str(g[campo]))
	ok(ap != null and clipes.all(func(c: String) -> bool: return ap.has_animation(c)), "tem os clipes %s" % str(clipes))
	var esq := boss._modelo.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var juntas := 0
	for b in esq.get_bone_count():
		var osso := esq.get_bone_name(b)
		juntas += int(osso.begins_with("junta_pata") or osso.begins_with("junta_perna"))
	var pes := 2 if esq.find_bone("perna_e") >= 0 else 4                    # ave e Lapahn: duas pernas
	if esq.find_bone("canela_fe") >= 0 or esq.find_bone("tibia_e0") >= 0:
		pes = 0                                                              # White Walkie, escorpião e louva-a-deus: o joelho já vem no modelo
	ok(juntas == pes, "%d joelhos cortados (%d)" % [pes, juntas])
	for nome: String in Golpes.TABELA[id].golpes:
		await um_golpe(nome)
	await parada_ao_apanhar()
	await compasso_ao_apanhar()
	await aviso_no_ar()
	await coluna_protege()
	await furia_e_morte()


func criar() -> void:
	if is_instance_valid(boss):
		boss.queue_free()
		await quadros(2)
	boss = load(CLASSE).new()
	boss.montar(bib, id, bib.ficha_de_animal(id), {"id": "fera_teste", "especie": id, "quantidade": 1, "centro": Vector3(0, 0, -10), "meio": Vector3(60, 30, 60),
		"base": Basis.IDENTITY, "ficha": bib.ficha_de_animal(id)})
	boss.position = ONDE
	boss.ponto_de_origem = ONDE
	current_scene.add_child(boss)
	boss._yaw = 0.0
	boss._visual.rotation.y = 0.0
	await quadros(20)


func por_jogador(p: Vector3) -> void:
	j.net_force_respawn()
	await quadros(40)
	mover(p)
	j.remove_meta("damage_immune")
	j.set_meta("is_frozen", false)
	for m in ["mc_inv_ate", "golpe_de_chefe_prende_livre_em"]:
		if j.has_meta(m):
			j.remove_meta(m)
	encher()
	await quadros(2)


func mover(p: Vector3) -> void:
	j.global_position = Vector3(p.x, 0.9, p.z)
	j.velocity = Vector3.ZERO


func encher() -> void:
	j.max_health = 1000.0
	j.health = 1000.0


## Um ponto no meio da área mostrada e outro bem fora dela, do lado oposto ao rumo.
func ponto(dentro: bool) -> Vector3:
	var c: Node = boss.combate
	if not dentro:
		return c._origem - c._direcao * 16.0
	match str(c._dados.forma):
		"disco": return c._centro + (Vector3.RIGHT * float(c._dados.raio) * 0.8 if float(c._dados.get("frente", 0.0)) == 0.0 else Vector3.ZERO)
		"anel": return c._centro + Vector3.RIGHT * (float(c._dados.interno) + float(c._dados.raio)) * 0.5
		"meia_lua": return c._origem + c._direcao * float(c._dados.raio) * 0.8
		"hexagono": return c._centro + Vector3.RIGHT * float(c._dados.raio) * 0.8
		"discos": return c._centros[1]
		"refugio": return c._centro - (c._centros[0] - c._centro).normalized() * 9.0
		"xis": return c._centro + c._direcao.rotated(Vector3.UP, PI / 4.0) * float(c._dados.comprimento) * 0.4
		"cone": return c._origem + c._direcao * float(c._dados.raio) * 0.75
	return c._origem + c._direcao * float(c._dados.comprimento) * 0.7


## Devolve o dano na escala de 100 de vida, sem o fator de nível.
func lancar(nome: String, dentro: bool, montado := false, abrigado := false) -> Dictionary:
	await criar()
	await por_jogador(boss.global_position + Vector3(0, 0, 6.0))
	var c: Node = boss.combate
	c._intervalo = 0.0
	c.iniciar(nome, j)
	c._elos = 99                                          # uma investida só; a sequência tem teste próprio (`emendadas`)
	var r := {"antes": 0.0, "dano": 0.0, "aviso": 0.0, "andou": 0.0, "prendeu": false, "contatos": 0, "avancou": 0.0, "subiu": 0.0, "altura": 0.0}
	var lugar := Transform3D.IDENTITY
	var onde := Vector3.ZERO
	var de := boss.global_position
	for i in 600:
		await physics_frame
		r.subiu = maxf(r.subiu, j.velocity.y)            # antes de `mover`, que zera a velocidade
		if c.golpe != nome:
			break
		if c.etapa == "aviso":
			if r.aviso == 0.0:
				lugar = c._aviso.global_transform
				onde = c._centros[0] if abrigado else ponto(dentro)
				if abrigado:
					r["abrigo_a"] = Vector2(onde.x - j.global_position.x, onde.z - j.global_position.z).length()
				r.altura = lugar.origin.y - boss.global_position.y
			r.aviso += 1.0 / Engine.physics_ticks_per_second
			r.andou = maxf(r.andou, lugar.origin.distance_to(c._aviso.global_transform.origin))
		if onde != Vector3.ZERO and not j.get_meta("is_frozen", false):
			mover(onde)
			if montado:
				j.global_position = boss.global_position + Vector3.UP * (boss.altura() + 0.9)
		if float(j.max_health) == 1000.0 and j.health < 1000.0:
			var d: float = (1000.0 - float(j.health)) / float(boss.get_meta("fator_dano_nivel", 1.0))
			r["antes" if c.etapa in ["mira", "aviso"] else "dano"] += d
			r.contatos += 1
		r.prendeu = r.prendeu or bool(j.get_meta("is_frozen", false))
		encher()
	r.avancou = Vector2(boss.global_position.x - de.x, boss.global_position.z - de.z).length()
	return r


func um_golpe(nome: String) -> void:
	var g: Dictionary = Golpes.TABELA[id].golpes[nome]
	print("— %s (%s)" % [g.nome, nome])
	var r := await lancar(nome, true)
	ok(r.aviso >= Golpes.AVISO_MINIMO - 0.02 and absf(r.aviso - float(g.aviso)) < 0.08, "o vermelho dura %.2f s (tabela %.2f)" % [r.aviso, g.aviso])
	ok(r.andou < 0.01, "a área não se move depois de aparecer (%.3f m)" % r.andou)
	ok(absf(r.altura) < 0.15, "o vermelho está no chão (%.2f m)" % r.altura)
	ok(r.antes <= 0.0, "nada fere durante o aviso (%.1f)" % r.antes)
	ok(r.dano >= 24.0 and r.dano <= 35.5 and absf(r.dano - float(g.dano)) < 1.0, "DENTRO tira %.1f dos 100 (tabela %.0f)" % [r.dano, g.dano])
	ok(r.contatos == (g.get("contatos", [0.0]) as Array).size(), "contatos que doeram: %d" % r.contatos)
	ok(r.prendeu == g.has("prende"), "prende: %s" % r.prendeu)
	if g.has("protege"):
		await casco_protege(nome, float(g.protege))
	if g.has("salta"):
		ok(Vector2(boss.global_position.x - boss.combate._centro.x, boss.global_position.z - boss.combate._centro.z).length() < float(g.get("pousa", 0.0)) + 1.2, "o salto cai sobre o vermelho (voou %.1f m)" % r.avancou)
	if g.has("sobe"):
		ok(r.subiu >= float(g.sobe) * 0.7, "joga para o alto (%.1f m/s)" % r.subiu)
	if g.has("avanca"):
		ok(absf(r.avancou - float(g.avanca)) < 1.2, "o corpo salta %.1f m (tabela %.1f)" % [r.avancou, g.avanca])
	if str(g.forma) == "xis":                                                # os quatro vãos entre os braços são seguros
		var c: Node = boss.combate
		for a in 4:
			ok(not c.dentro(c._centro + c._direcao.rotated(Vector3.UP, a * PI / 2.0) * float(g.comprimento) * 0.35), "vão %d do X é seguro" % a)
	if str(g.forma) == "meia_lua":
		var c2: Node = boss.combate
		ok(not c2.dentro(c2._origem + c2._direcao * float(g.raio) * 0.3), "colado no chefe, dentro da curva, é seguro")
	if str(g.forma) == "discos":
		var c3: Node = boss.combate
		ok(c3._centros.size() == 3 and not c3.dentro((c3._centros[0] + c3._centros[1]) * 0.5), "três quedas, com vão entre elas")
	if str(g.forma) == "refugio":
		var a := await lancar(nome, true, false, true)
		ok(a.dano <= 0.0 and a.antes <= 0.0, "no refúgio não apanha (%.1f)" % a.dano)
		ok(a.abrigo_a < 6.6, "o refúgio nasce perto do alvo (%.1f m)" % a.abrigo_a)
	var f := await lancar(nome, false)
	ok(f.dano <= 0.0 and f.antes <= 0.0, "FORA não apanha (%.1f)" % f.dano)
	if g.has("corre"):
		ok(absf(f.avancou - (float(g.comprimento) - float(g.toque))) < 1.5, "a investida percorre %.1f m" % f.avancou)
	if g.has("elos"):
		await emendadas(nome, g)
	if str(g.forma) == "disco" and not g.has("frente") and not g.has("no_alvo"):
		var m := await lancar(nome, true, true)
		ok(m.dano >= 24.0, "nas costas da fera também apanha (%.1f)" % m.dano)


## A sequência inteira: cada investida tem aviso próprio, mira de novo no jogador, e o alvo fora do covil a encerra.
func emendadas(nome: String, g: Dictionary) -> void:
	for caso: String in ["inteira", "sai", "morre"]:
		var sair := caso != "inteira"
		await criar()
		await por_jogador(boss.global_position + Vector3(0, 0, 12.0))
		var c: Node = boss.combate
		c.iniciar(nome, j)
		var avisos: Array[float] = []
		var pior := 0.0
		var etapa := ""
		for i in 1500:
			await physics_frame
			if caso == "morre" and etapa in ["corrida", "mira"] and avisos.size() > 0:
				j.morrendo = true                                                 # como na cena de morte (`MorteDoJogador`)
			else:
				encher()
			if c.golpe != nome:
				break
			if c.etapa != etapa:
				etapa = c.etapa
				if etapa == "aviso":
					avisos.append(0.0)
					var para: Vector3 = j.global_position - boss.global_position
					pior = maxf(pior, Vector2(para.x, para.z).normalized().distance_to(Vector2(c._direcao.x, c._direcao.z)))
				elif etapa == "corrida":                       # muda de lugar: a próxima tem de mirar de novo
					mover(boss.ponto_de_origem + (Vector3(300, 0, 0) if caso == "sai" else Vector3(9.0 if avisos.size() % 2 else -9.0, 0, 6)))
			if etapa == "aviso":
				avisos[-1] += 1.0 / Engine.physics_ticks_per_second
		j.morrendo = false
		if sair:
			ok(avisos.size() == 1, "alvo que %s: a sequência para (%d)" % [caso, avisos.size()])
		else:
			ok(avisos.size() == int(g.elos) + 1 and avisos.all(func(s: float) -> bool: return s >= Golpes.AVISO_MINIMO - 0.02), "%d investidas, cada uma com aviso: %s s" % [avisos.size(), str(avisos)])
			ok(pior < 0.2, "cada uma mira de novo no jogador (erro %.2f)" % pior)


## Dano recebido com o casco fechado (aviso) e aberto (recuperação).
func casco_protege(nome: String, fracao: float) -> void:
	var perdas := []
	for quando in ["aviso", "recuperacao"]:
		await criar()
		await por_jogador(boss.global_position + Vector3(0, 0, 30.0))
		boss.combate.iniciar(nome, j)
		for i in 400:
			await physics_frame
			if boss.combate.etapa == quando:
				break
		var vida := boss.health
		boss.take_damage(40.0, boss.global_position + Vector3(0, 0, 3))
		perdas.append(vida - boss.health)
	ok(perdas[1] > 0.0 and absf(perdas[0] / perdas[1] - fracao) < 0.03, "o casco fechado protege: %.1f contra %.1f aberto" % [perdas[0], perdas[1]])


## Chefe não é empurrado no meio do golpe, e a paralisia por dano segura o relógio sem quebrar o golpe.
func parada_ao_apanhar() -> void:
	print("— apanha no meio do golpe")
	var nome: String = Golpes.TABELA[id].golpes.keys().filter(func(k: String) -> bool: return not (Golpes.TABELA[id].golpes[k].has("corre") or Golpes.TABELA[id].golpes[k].has("salta")))[0]
	await criar()
	await por_jogador(boss.global_position + Vector3(0, 0, 30.0))
	boss.combate.iniciar(nome, j)
	await quadros(30)
	var de := boss.global_position
	var vida := boss.health / boss.max_health                  # fração: o ajuste de nível pode mudar a vida máxima no meio
	boss.take_damage(20.0, boss.global_position + Vector3(0, 0, 3), Vector3(0, 0, -12), 0.3)
	for i in 420:
		await physics_frame
		if boss.combate.golpe == "":
			break
	ok(boss.health / boss.max_health < vida - 0.001, "leva o dano (%.2f%% → %.2f%%)" % [vida * 100.0, 100.0 * boss.health / boss.max_health])
	ok(de.distance_to(boss.global_position) < 0.5, "não é empurrado durante o golpe (%.2f m)" % de.distance_to(boss.global_position))
	ok(boss.combate.golpe == "", "o golpe termina")


## Apanhar no aviso para vermelho e gesto juntos; ao retomar, o gesto chega ao contato no quadro certo (validador, 24/12/2026).
func compasso_ao_apanhar() -> void:
	for nome: String in Golpes.TABELA[id].golpes:
		var g: Dictionary = Golpes.TABELA[id].golpes[nome]
		await criar()
		await por_jogador(boss.global_position + Vector3(0, 0, 30.0))
		var c: Node = boss.combate
		c._elos = 99
		c.iniciar(nome, j)
		c._elos = 99
		var pos := -1.0
		var parou := false
		for i in 600:
			await physics_frame
			if c.etapa == "aviso":
				if c.t > 0.15 and not parou:
					parou = true
					boss.take_damage(20.0, boss.global_position + Vector3(0, 0, 3))
				pos = c._ap.current_animation_position
			elif pos >= 0.0:
				break
		ok(parou and absf(pos - float(g.impacto)) < 0.07, "%s: depois de apanhar, o gesto chega junto (%.2f s; contato em %.2f)" % [nome, pos, g.impacto])


## Começa o golpe ainda no ar (descendo um degrau): o vermelho nasce no chão.
func aviso_no_ar() -> void:
	await criar()
	await por_jogador(boss.global_position + Vector3(0, 0, 9.0))
	var chao := boss.global_position.y
	boss.combate.iniciar(Golpes.TABELA[id].golpes.keys()[0], j)
	for i in 120:
		if boss.combate.etapa == "mira":
			boss.global_position.y = chao + 2.5
			boss.velocity = Vector3.ZERO
		await physics_frame
		if boss.combate.etapa == "aviso":
			break
	var no_ar := boss.global_position.y - chao
	var y: float = boss.combate._aviso.global_position.y - chao
	ok(no_ar > 1.0 and absf(y) < 0.15, "a %.1f m do chão, o vermelho nasce no chão (%.2f m)" % [no_ar, y])


## Salto com uma coluna no caminho: quem está atrás dela não apanha; sem a coluna, apanha.
func coluna_protege() -> void:
	for nome: String in Golpes.TABELA[id].golpes:
		if not Golpes.TABELA[id].golpes[nome].has("salta"):
			continue
		var danos := []
		for com_coluna in [false, true]:
			await criar()
			var alvo := boss.global_position + Vector3(0, 0, 10.0)
			await por_jogador(alvo)
			var parede := StaticBody3D.new()
			var forma := CollisionShape3D.new()
			forma.shape = BoxShape3D.new()
			forma.shape.size = Vector3(14, 10, 1)
			parede.add_child(forma)
			if com_coluna:
				current_scene.add_child(parede)
				parede.global_position = alvo + Vector3(0, 4, -2.0)
				await quadros(3)
			boss.combate.iniciar(nome, j)
			var dano := 0.0
			for i in 400:
				await physics_frame
				mover(alvo)
				dano += 1000.0 - float(j.health) if float(j.max_health) == 1000.0 else 0.0
				encher()
				if boss.combate.etapa == "recuperacao":
					break
			danos.append(dano)
			parede.free()
		ok(danos[0] > 0.0 and danos[1] <= 0.0, "%s: a coluna protege do salto (%.1f sem ela, %.1f com ela)" % [nome, danos[0], danos[1]])


func furia_e_morte() -> void:
	print("— fúria, morte e volta")
	await criar()
	await por_jogador(boss.global_position + Vector3(0, 0, 8.0))
	var t: Dictionary = Golpes.TABELA[id]
	boss.combate.atualizar(0.016)
	ok(not boss.combate.furioso, "com a vida cheia não há fúria")
	if t.has("furia"):
		boss.health = boss.max_health * (float(t.furia.abaixo) - 0.02)
		boss.combate.atualizar(0.016)
		boss.combate.escolher(j, 8.0)
		ok(boss.combate.furioso and boss.combate.golpe == str(t.furia.golpe), "abaixo de %d%% entra em fúria com %s" % [int(float(t.furia.abaixo) * 100), boss.combate.golpe])
		for nome: String in t.golpes:
			ok(Golpes.aviso_de(id, nome, true) >= Golpes.AVISO_MINIMO, "aviso de %s na fúria: %.2f s" % [nome, Golpes.aviso_de(id, nome, true)])
	boss.set_meta(VidaEmBarras.META_MORTE_ABSOLUTA, true)      # pula a janela de 1 s (relógio real) entre barras
	boss.take_damage(boss.max_health * 6.0, j.global_position)
	await quadros(5)
	ok(not boss.vivo() and not boss.combate._aviso.visible, "morre e o vermelho some")
	boss.reviver(ONDE)
	ok(boss.vivo() and not boss.combate.furioso and boss.combate.golpe == "", "volta calmo")
