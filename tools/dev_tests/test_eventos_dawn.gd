extends SceneTree
## EVENTOS DA DAWN ISLAND (04/12/2026, docs/DAWN_FAUNA_E_EVENTOS_PLANO.md §3): agenda pura + os três eventos na carga REAL do Modo História.
##   "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_eventos_dawn.gd
## Prova: a agenda respeita espera, hora, recarga e um-por-vez; o Javali-Rei nasce com farol e escolta, a investida que ERRA o deixa
## atordoado e a que acerta fere; vencê-lo paga o bônus; o Estouro devolve bicho com E e paga por bicho + bônus; a Matilha chama reforço
## abaixo de 50 % e some ao amanhecer; nada sobra na população depois de cada evento.
## NÃO prova: a vista (farol, uivo) nem o gosto de jogar — playtest.
const R := preload("res://src/historia/dawn/eventos/regras_dos_eventos_da_dawn.gd")
const Provisoes := preload("res://src/historia/tripulantes/provisoes.gd")
var falhas := 0
var modo: GDScript
var j: CharacterBody3D
var ev: EventosDaDawn
var prog: ProgressaoDoPersonagem


func _init() -> void:
	rodar.call_deferred()


func ok(cond: bool, texto: String) -> void:
	print(("  ✅ " if cond else "  ❌ ") + texto)
	if not cond:
		falhas += 1


func quadros(n: int) -> void:
	for i in n:
		await physics_frame


func rodar() -> void:
	seed(4122026)
	regras_puras()
	modo = load("res://src/historia/ModoHistoria.gd")
	modo.mapa_forcado = "res://tools/dev_tests/fixtures/mapa_baseplate.json"
	modo.progresso_forcado = "user://test_eventos_dawn.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(modo.progresso_forcado))
	root.get_node("GameFlow").start_story()
	await quadros(100)
	j = current_scene.jogador_local()
	ev = current_scene.get("eventos_da_dawn")
	prog = current_scene.get("progressao")
	if j == null or ev == null:
		ok(false, "Modo História oferece jogador e EventosDaDawn")
		terminar()
		return
	ok(ev.populacao != null, "EventosDaDawn ligado à população de animais")
	ev.agenda_ligada = false
	ev.ilha_de = func(_p: Vector3) -> String: return EventosDaDawn.ILHA
	await javali_rei()
	await estouro()
	await matilha()
	terminar()


func terminar() -> void:
	modo.mapa_forcado = ""
	DirAccess.remove_absolute(ProjectSettings.globalize_path(modo.progresso_forcado))
	modo.progresso_forcado = ""
	print("test_eventos_dawn: %d falhas" % falhas)
	quit(1 if falhas else 0)


# ------------------------------------------------------------------ agenda (lógica pura)
func regras_puras() -> void:
	# Nenhuma área de predador perigoso engole a clareira da Matilha (decisão do dono 04/12/2026: afastar os crocodilos).
	var gerador: GDScript = load("res://tools/mapa_ilha/gerar_ilha_dawn.gd")
	var clareira: Vector2 = load("res://src/historia/dawn/eventos/evento_matilha_da_lua.gd").CLAREIRA
	for area in gerador.AREAS_DE_ANIMAIS:
		if area[0] == "crocodilo":
			var caixa := Rect2(Vector2(area[1]) - Vector2(area[2]) / 2.0, Vector2(area[2]))
			var perto := Vector2(clampf(clareira.x, caixa.position.x, caixa.end.x), clampf(clareira.y, caixa.position.y, caixa.end.y))
			ok(perto.distance_to(clareira) >= 40.0, "crocodilos a %.0f m da clareira da Matilha (≥ 40)" % perto.distance_to(clareira))
	var r := R.new()
	r.passar(R.INTERVALO_DE_SORTEIO, true)
	ok(r.escolher(false, false, 0.0).is_empty(), "sem evento antes de %d s na ilha" % int(R.ESPERA_NA_ILHA))
	r.passar(R.ESPERA_NA_ILHA, true)
	ok(r.escolher(false, false, 0.0) == "javali_rei", "de dia, sorte baixa: o 1º evento de dia (Javali-Rei)")
	ok(r.escolher(false, false, 0.0).is_empty(), "sorteio só a cada %d s" % int(R.INTERVALO_DE_SORTEIO))
	r.passar(R.INTERVALO_DE_SORTEIO, true)
	ok(r.escolher(false, false, 0.99).is_empty(), "sorte acima da chance: nada")
	r.passar(R.INTERVALO_DE_SORTEIO, true)
	ok(r.escolher(false, true, 0.0).is_empty(), "com evento ativo: nada")
	r.passar(R.INTERVALO_DE_SORTEIO, true)
	ok(r.escolher(true, false, 0.0) == "matilha", "à noite só a Matilha")
	r.terminou("javali_rei")
	ok(Array(r.candidatos(false)) == ["estouro"], "Javali-Rei em recarga: de dia sobra o Estouro")
	r.passar(R.DIA_REAL, true)
	ok(r.pronto("javali_rei", false), "recarga de um dia de jogo depois volta")
	r.passar(10.0, false)
	ok(r.tempo_na_ilha == 0.0, "sair da ilha zera a estadia")
	var p := R.premio_do_estouro(6, 6)
	ok(int(p["xp"]) == 6 * R.XP_POR_BICHO + R.XP_DE_BONUS_COMPLETO and bool(p["completo"]), "Estouro completo: por bicho + bônus")
	# Destino de passeio/fuga preso à ILHA do bicho, não à origem do mundo (04/12: na Dawn todo destino virava x = 236).
	var bicho := AnimalDaIlha.new()
	bicho.area = {"caixa_da_ilha": Rect2(1994, -256, 512, 512)}
	var d: Vector3 = bicho._na_ilha(Vector3(2300, 0, 40))
	ok(d.is_equal_approx(Vector3(2300, 0, 40)), "destino dentro da Dawn fica onde está (%s)" % str(d))
	d = bicho._na_ilha(Vector3(0, 0, 400))
	ok(d.x >= 2014.0 and d.z <= 236.0, "destino fora da placa volta para dentro dela, a 20 m da borda (%s)" % str(d))
	bicho.area = {}
	ok(bicho._na_ilha(Vector3(500, 0, 0)).x == 236.0, "sem caixa: a regra antiga (ilha da origem)")
	bicho.free()
	p = R.premio_do_estouro(2, 6)
	ok(int(p["xp"]) == 200 and int(p["moedas"]) == 40 and not bool(p["completo"]), "Estouro parcial: só os devolvidos")


## Chefe tem 10 barras (`VidaEmBarras`: um golpe tira no máximo uma): bate como um jogador até a vida cair a `fracao`.
func bater_ate(a: AnimalDaIlha, fracao: float) -> void:
	for i in 60:
		if not is_instance_valid(a) or not a.vivo() or a.health <= a.max_health * fracao:
			return
		a.remove_meta(VidaEmBarras.META_IMUNE)       # a janela de imunidade entre barras é de tempo real; o teste não espera por ela
		a.take_damage(a.max_health * 0.2, a.global_position + Vector3(1, 0, 0))
		await quadros(2)


# ------------------------------------------------------------------ E1
func _centro_para(local: Vector2, frente := 12.0) -> void:
	var jp := Vector2(j.global_position.x, j.global_position.z)
	ev.centro = jp + Vector2(0, frente) - local


func javali_rei() -> void:
	var E1 := preload("res://src/historia/dawn/eventos/evento_javali_rei.gd")
	_centro_para(E1.CLAREIRA, 14.0)
	var antes := ev.populacao.animais.size()
	ok(ev.forcar("javali_rei"), "Javali-Rei: o evento começa")
	ok(not ev.forcar("estouro"), "um evento por vez")
	await quadros(10)
	var e1: Node = ev.ativo
	var chefe: AnimalDaIlha = e1.get("chefe")
	ok(is_instance_valid(chefe) and chefe.boss() and chefe.get("combate") != null, "Javali-Rei nasceu como chefe com golpes próprios")
	ok(chefe.find_child("FarolDoEvento", false, false) != null, "farol sobre ele")
	ok((e1.get("escolta") as Array).size() == 2, "2 javalis de escolta")
	ok(ev.populacao.animais.size() == antes + 3, "3 bichos de evento na população")
	var c: Node = chefe.combate
	# Investida que ERRA: jogador longe, de lado.
	chefe.estado = AnimalDaIlha.Estado.PASSEANDO
	j.global_position = chefe.global_position + Vector3(25, 0.5, 0)
	await quadros(5)
	var alvo := Node3D.new()
	current_scene.add_child(alvo)
	alvo.global_position = chefe.global_position + Vector3(0, 0, 12)
	# Vida alta só no teste: o que se mede é ferir/não ferir, não matar (a morte abre a tela de renascer e pausa o resto).
	j.set("max_health", 5000.0)
	j.set("health", 5000.0)
	var vida0 := float(j.get("health"))
	c.iniciar("investida", alvo)
	var viu_atordoado := false
	for i in 150:
		await physics_frame
		if c.etapa == "recuperacao" and c.ficou_atordoado:
			viu_atordoado = true
			break
	ok(viu_atordoado, "investida que erra: ATORDOADO (janela de contra-ataque)")
	ok(is_equal_approx(float(j.get("health")), vida0), "investida que erra não fere ninguém")
	for i in 120:
		await physics_frame
		if not c.ativo():
			break
	# Investida que ACERTA: jogador na faixa.
	await quadros(30)
	j.global_position = chefe.global_position + c._frente() * 7.0 + Vector3.UP * 0.5
	alvo.global_position = j.global_position
	await quadros(3)
	vida0 = float(j.get("health"))
	c._intervalo = 0.0
	c._recargas.clear()
	c.iniciar("investida", alvo)
	var acertou := false
	for i in 150:
		await physics_frame
		if c.etapa == "recuperacao":
			acertou = not c.ficou_atordoado
			break
	ok(acertou and float(j.get("health")) < vida0, "investida que acerta fere o jogador (%.1f → %.1f)" % [vida0, float(j.get("health"))])
	alvo.queue_free()
	j.set("health", j.get("max_health"))
	# Vitória.
	var ouro0 := prog.ouro
	var carne0 := int(Provisoes.estado(prog).estoque.get("carne_assada", 0))
	await bater_ate(chefe, 0.0)
	await quadros(20)
	ok(ev.ativo == null, "derrotado: o evento acaba")
	ok(prog.ouro >= ouro0 + int(R.PREMIO_DOS_CHEFES["javali_rei"]["moedas"]), "bônus de moedas pago (%d → %d)" % [ouro0, prog.ouro])
	ok(int(Provisoes.estado(prog).estoque.get("carne_assada", 0)) == carne0 + 4, "4 carnes assadas no estoque")
	ok(ev.regras.pronto("javali_rei", false) == false, "Javali-Rei entra em recarga")
	await quadros(200)
	ok(ev.populacao.animais.size() == antes, "nada do evento sobra na população (%d)" % ev.populacao.animais.size())


# ------------------------------------------------------------------ E2
func estouro() -> void:
	var E2 := preload("res://src/historia/dawn/eventos/evento_estouro_da_fazenda.gd")
	_centro_para(E2.VILA, 10.0)
	var antes := ev.populacao.animais.size()
	ok(ev.forcar("estouro"), "Estouro: o evento começa")
	await quadros(10)
	var e2: Node = ev.ativo
	var fug: Array = e2.get("fugitivos")
	ok(fug.size() == E2.BICHOS.size(), "%d bichos fugidos" % fug.size())
	ok(fug.all(func(a: AnimalDaIlha) -> bool: return str(a.ficha.get("comportamento")) == "presa" and not FichaDeAnimal.hostil(a.ficha)),
		"fugitivos correm do jogador (presa) e não atacam")
	j.global_position = (fug[0] as AnimalDaIlha).global_position + Vector3(1.0, 0.5, 0)
	(fug[0] as AnimalDaIlha).set_physics_process(false)
	await quadros(2)
	ok(not ev.dica().is_empty(), "perto de um fugitivo, a dica do E aparece: \"%s\"" % ev.dica())
	ok(ev.interagir() and int(e2.get("devolvidos")) == 1, "E devolve o bicho ao curral")
	ok(not (e2.restantes() as Array).has(fug[0]), "o bicho devolvido não conta de novo enquanto encolhe")
	j.global_position += Vector3(200, 0, 0)
	await quadros(60)
	ok(ev.ativo == e2 and (e2.restantes() as Array).size() == E2.BICHOS.size() - 1, "afastar-se 200 m não encerra o evento")
	if ev.ativo != e2:
		return
	ok(not ev.interagir(), "longe de todos, E não pega nada (o HUD segue para a mochila)")
	var ouro0 := prog.ouro
	for a: AnimalDaIlha in e2.restantes():
		e2.devolver(a)
	await quadros(30)
	ok(ev.ativo == null, "todos devolvidos: o evento acaba")
	ok(prog.ouro == ouro0 + 6 * R.MOEDAS_POR_BICHO, "pago por bicho (%d moedas)" % (prog.ouro - ouro0))
	await quadros(30)
	ok(ev.populacao.animais.size() == antes, "nada do evento sobra na população")


# ------------------------------------------------------------------ E3
func matilha() -> void:
	var E3 := preload("res://src/historia/dawn/eventos/evento_matilha_da_lua.gd")
	_centro_para(E3.CLAREIRA, 30.0)
	var antes := ev.populacao.animais.size()
	ev.noite_forcada = 0
	ev.regras.recargas.clear()
	ok(not ev.regras.pronto("matilha", false), "de dia a Matilha não está pronta")
	ev.noite_forcada = 1
	ok(ev.forcar("matilha"), "à noite: a Matilha começa")
	await quadros(10)
	var e3: Node = ev.ativo
	var alfa: AnimalDaIlha = e3.get("alfa")
	ok(is_instance_valid(alfa) and alfa.boss(), "Lobo-Alfa nasceu como chefe")
	ok((e3.get("lobos") as Array).size() == 4, "4 lobos com ele")
	var aps := alfa.find_children("*", "AnimationPlayer", true, false)
	ok(not aps.is_empty() and (aps[0] as AnimationPlayer).current_animation == "howl", "o alfa uiva ao aparecer (clipe howl)")
	# Sons (04/12/2026): arquivos vanilla extraídos localmente (fora do git). Sem eles o jogo fica mudo — o teste avisa, não falha.
	if FileAccess.file_exists(McVisual.PASTA + "sons/mc_mob_wolf_howl1.ogg"):
		ok(McVisual._stream("mc_mob_wolf_howl1") != null and McVisual._stream("mc_mob_hoglin_angry1") != null, "uivo e rugido carregam (ogg local)")
		var tocando := root.find_children("*", "AudioStreamPlayer3D", true, false).filter(func(n: Node) -> bool:
			return (n as AudioStreamPlayer3D).stream == McVisual._stream("mc_mob_wolf_howl1") or (n as AudioStreamPlayer3D).stream == McVisual._stream("mc_mob_wolf_howl2"))
		ok(not tocando.is_empty() or not McVisual.SONS_DO_MOD, "(sons do mod desligados pelo dono em 19/12: mudo é o esperado) o uivo do alfa SOA junto do clipe (%d emissor)" % tocando.size())
		ok(EventosDaDawn.som(alfa, "entity.hoglin.angry", 0.6), "o rugido do Javali-Rei toca pelo mesmo caminho")
	else:
		print("  (aviso) sons vanilla não extraídos: rodar tools/mine_piece/extrair_sons_minecraft.py")
	await bater_ate(alfa, 0.45)
	await quadros(5)
	ok(bool(e3.get("chamou_reforco")) and (e3.get("lobos") as Array).size() == 6, "abaixo de 50 %: uiva e chegam 2 lobos")
	ev.noite_forcada = 0
	await quadros(10)
	ok(ev.ativo == null, "amanheceu: a matilha some")
	await quadros(10)
	ok(ev.populacao.animais.size() == antes, "nada do evento sobra na população (%d → %d)" % [antes, ev.populacao.animais.size()])
