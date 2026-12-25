extends SceneTree
## EVENTOS DA 1ª E DA 2ª ILHA (04/12/2026, docs/FAUNA_ILHAS_1_E_2_PLANO.md §4, fase H5): tabelas e regras puras + cada evento forçado
## no Modo História (mapa de teste; o centro da placa é posto perto do jogador, como em test_eventos_dawn).
##   godot --headless --path . --script tools/dev_tests/test_eventos_ilhas_1_e_2.gd
const R := preload("res://src/historia/dawn/eventos/regras_dos_eventos_da_dawn.gd")
var falhas := 0
var modo: GDScript
var j: Node3D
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
	modo.progresso_forcado = "user://test_eventos_ilhas_1_e_2.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(modo.progresso_forcado))
	root.get_node("GameFlow").start_story()
	await quadros(120)
	j = current_scene.jogador_local()
	prog = current_scene.get("progressao")
	var agendas: Dictionary = current_scene.get("eventos_das_ilhas")
	ok(j != null and agendas.size() == 2, "Modo História tem as agendas da 1ª e da 2ª ilha (%d)" % agendas.size())
	if j != null and agendas.size() == 2:
		j.set_meta("damage_immune", false)
		for ilha: String in agendas:
			var ag: EventosDaDawn = agendas[ilha]
			ok(ag.populacao != null and ag.ilha == ilha, "%s: agenda ligada à população e à ilha certa" % ilha)
			ag.agenda_ligada = false
			ag.ilha_de = func(_p: Vector3) -> String: return ilha
		await debandada(agendas[EventosDasIlhas.ILHA_INICIAL])
		await harpia(agendas[EventosDasIlhas.ILHA_INICIAL])
		await ladrao(agendas[EventosDasIlhas.ILHA_MACACOS])
		await tambores(agendas[EventosDasIlhas.ILHA_MACACOS])
	modo.mapa_forcado = ""
	DirAccess.remove_absolute(ProjectSettings.globalize_path(modo.progresso_forcado))
	modo.progresso_forcado = ""
	print("test_eventos_ilhas_1_e_2: %d falhas" % falhas)
	quit(1 if falhas else 0)


func regras_puras() -> void:
	print("-- A. tabelas e regras --")
	for ilha: String in EventosDasIlhas.EVENTOS:
		ok(EventosDasIlhas.EVENTOS[ilha].keys() == EventosDasIlhas.ROTEIROS[ilha].keys(), "%s: cada evento da tabela tem roteiro" % ilha)
	var bib := BibliotecaDeModelos.padrao()
	for esp in ["fauna_bufalo", "fauna_bisao", "fauna_harpia", "fauna_macaco", "fauna_macaco_alfa"]:
		ok(not bib.ficha_de_animal(esp).is_empty(), "%s registrado com ficha" % esp)
	ok(EventosDasIlhas.roubo(5) == 0 and EventosDasIlhas.roubo(100) == 10 and EventosDasIlhas.roubo(5000) == EventosDasIlhas.ROUBO_MAXIMO,
		"roubo: nada abaixo de 10 moedas, 10 %%, teto %d" % EventosDasIlhas.ROUBO_MAXIMO)
	var r := R.new()
	r.eventos = EventosDasIlhas.EVENTOS[EventosDasIlhas.ILHA_MACACOS]
	ok(r.pronto("tambores", true) and r.pronto("tambores", false), "Tambores ('qualquer') de dia e de noite")
	ok(Array(r.candidatos(true)) == ["tambores"], "à noite, na 2ª ilha, só os Tambores (o ladrão é de dia)")
	r.passar(R.INTERVALO_DE_SORTEIO + R.ESPERA_NA_ILHA, true)
	ok(r.escolher(false, false, 0.0) == "ladrao", "de dia, sorte baixa: o 1º da tabela (Ladrão)")
	var dawn := R.new()
	ok(Array(dawn.candidatos(false)) == ["javali_rei", "estouro"], "a Dawn continua com a tabela dela por padrão")


func _centro_para(ag: EventosDaDawn, local: Vector2, frente := 12.0) -> void:
	ag.centro = Vector2(j.global_position.x, j.global_position.z) + Vector2(0, frente) - local


func bater_ate(a: AnimalDaIlha, fracao: float) -> void:
	for i in 80:
		if not is_instance_valid(a) or not a.vivo() or a.health <= a.max_health * fracao:
			return
		a.remove_meta(VidaEmBarras.META_IMUNE)
		a.take_damage(a.max_health * 0.2, a.global_position + Vector3(1, 0, 0))
		await quadros(2)


func debandada(ag: EventosDaDawn) -> void:
	print("-- B1. Debandada da Planície --")
	var E := preload("res://src/historia/animais/eventos_ilhas/evento_debandada.gd")
	_centro_para(ag, E.LARGADA, 4.0)
	ok(ag.forcar("debandada"), "a Debandada começa")
	var ev = ag.ativo
	if ev == null:
		return
	ok(ev.manada.size() == E.MANADA.size() and ev.lider.find_child("FarolDoEvento", false, false) != null, "manada de %d com o líder de farol" % ev.manada.size())
	var x0 := 0.0
	for a in ev.manada: x0 += a.global_position.x
	x0 /= ev.manada.size()
	# o jogador fica no caminho: a manada passa por ele
	j.global_position = ev.manada[1].global_position + Vector3(4.0, 0.5, 0)
	var vida0: float = j.get("health") if j.get("health") != null else 0.0
	var levou := false
	for i in 240:
		await physics_frame
		if j.get("health") != null and float(j.get("health")) < vida0:
			levou = true
	var x1 := 0.0
	var vivos: Array = ev.restantes()
	for a in vivos: x1 += a.global_position.x
	x1 = x1 / maxi(vivos.size(), 1)
	ok(vivos.is_empty() or x1 - x0 > 6.0, "a manada correu para o leste (%.1f m em 4 s)" % (x1 - x0))
	ok(levou, "quem fica no caminho é atropelado (vida %.0f → %s)" % [vida0, str(j.get("health"))])
	var ouro0 := prog.ouro
	if is_instance_valid(ev.lider):
		await bater_ate(ev.lider, 0.0)
	await quadros(4)
	ok(prog.ouro >= ouro0 + int(EventosDasIlhas.PREMIOS["debandada_lider"]["moedas"]), "derrubar o líder paga o bônus (%d → %d moedas)" % [ouro0, prog.ouro])
	var manada: Array = ev.manada.duplicate()
	ag._terminar()
	await quadros(4)
	ok(ag.ativo == null and manada.all(func(a) -> bool: return not is_instance_valid(a)), "encerrar tira a manada")


func harpia(ag: EventosDaDawn) -> void:
	print("-- B2. Grito da Harpia --")
	var E := preload("res://src/historia/animais/eventos_ilhas/evento_grito_da_harpia.gd")
	_centro_para(ag, E.NINHO, 20.0)
	ok(ag.forcar("harpia"), "o Grito da Harpia começa")
	var ev = ag.ativo
	if ev == null:
		return
	ok(is_instance_valid(ev.chefe) and ev.chefe.especie == "fauna_harpia" and ev.chefe.get_script() == E.ROTEIRO,
		"a harpia voxel desce com o roteiro de chefe")
	await quadros(90)
	ok(is_instance_valid(ev.chefe) and ev.chefe.vivo(), "a harpia voxel roda o roteiro de chefe 1,5 s sem cair")
	var ouro0 := prog.ouro
	await bater_ate(ev.chefe, 0.0)
	await quadros(4)
	ok(ag.ativo == null and prog.ouro >= ouro0 + int(EventosDasIlhas.PREMIOS["harpia"]["moedas"]), "vencer a harpia encerra e paga (%d → %d)" % [ouro0, prog.ouro])
	if ag.ativo != null:
		ag._terminar()


func ladrao(ag: EventosDaDawn) -> void:
	print("-- B3. Macaco Ladrão --")
	prog.ouro = 5
	ok(not ag.forcar("ladrao"), "sem moedas para roubar, o ladrão não aparece")
	prog.ouro = 400
	ok(ag.forcar("ladrao"), "com 400 moedas, o ladrão aparece")
	var ev = ag.ativo
	if ev == null:
		return
	ok(ev.roubado == 40 and prog.ouro == 360, "levou 10 %% (%d; ficou %d)" % [ev.roubado, prog.ouro])
	await quadros(30)
	var l: AnimalDaIlha = ev.ladrao
	ok(l.estado == AnimalDaIlha.Estado.FUGINDO, "o ladrão foge")
	j.global_position = l.global_position + Vector3(1.0, 0.3, 0)
	await quadros(1)
	j.global_position = l.global_position + Vector3(1.0, 0.3, 0)
	ok(ag.dica() == "E: agarrar o macaco ladrão", "encostado: dica do E (%s)" % ag.dica())
	ok(ag.interagir(), "E agarra o ladrão")
	await quadros(3)
	ok(ag.ativo == null and prog.ouro == 400 + EventosDasIlhas.BONUS_DO_LADRAO, "moedas de volta + bônus (%d)" % prog.ouro)


func tambores(ag: EventosDaDawn) -> void:
	print("-- B4. Tambores da Selva --")
	var E := preload("res://src/historia/animais/eventos_ilhas/evento_tambores_da_selva.gd")
	_centro_para(ag, E.MORRO, 16.0)
	ok(ag.forcar("tambores"), "os Tambores começam")
	var ev = ag.ativo
	if ev == null:
		return
	ok(ev.alfa.especie == "fauna_macaco_alfa" and ev.guarda.size() == E.GUARDAS, "macaco-alfa + %d guardas" % ev.guarda.size())
	var ouro0 := prog.ouro
	await bater_ate(ev.alfa, 0.0)
	await quadros(4)
	ok(ag.ativo == null and prog.ouro >= ouro0 + int(EventosDasIlhas.PREMIOS["tambores"]["moedas"]), "derrubar o alfa encerra e paga (%d → %d)" % [ouro0, prog.ouro])
	ok(ev == null or not is_instance_valid(ev) or ev.guarda.all(func(a) -> bool: return not is_instance_valid(a) or a.is_queued_for_deletion()),
		"a guarda some com o fim do evento")
