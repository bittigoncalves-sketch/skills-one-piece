# Toda prisão do jogo contra um inimigo de verdade (19/12/2026): não anda, não age, não fere; soltar antes da hora devolve.
extends SceneTree
## Mochi Mochi (19/12): combo do clique, Z longo, X prende, C rola e esmaga, V acumula e fecha o casulo, F roda (anda, fere e desfaz).
const PROGRESSO := "user://test_mochi_fruta.json"
var falhas := 0
var total := 0
var j: Node3D
var boneco: Node3D
var nativa: Node
var controlador: Node

func _init() -> void:
	_rodar.call_deferred()

func ok(c: bool, m: String) -> void:
	total += 1
	print("  ", "ok    " if c else "FALHA ", m)
	if not c:
		falhas += 1

func quadros(n: int) -> void:
	for i in n:
		await physics_frame

func preparar(dist: float) -> void:
	for g in get_nodes_in_group("golpe_de_akuma"):
		g.cancelar()
	nativa.cancelar()
	controlador._recargas.clear()
	j.max_energy = 500.0
	j.energy = 500.0
	boneco.combate_direcional.cancelar(&"teste")
	boneco.remove_meta("akuma_controle_ate")
	j.global_position = Vector3(0, j.global_position.y, 0)
	j.set("velocity", Vector3.ZERO)
	j.set("_yaw", 0.0)
	j.set("_pitch", 0.0)
	boneco.global_position = Vector3(0, j.global_position.y, -dist)
	boneco.set("velocity", Vector3.ZERO)
	await quadros(30)
	await mirar()

## Põe a cruz no alvo (a câmera nasce inclinada e no ombro).
func mirar() -> void:
	for i in 6:
		var de: Vector3 = j._cam.global_position
		var quer: Vector3 = (boneco.global_position - de).normalized()
		var tem: Vector3 = nativa._mira()
		j.set("_pitch", float(j.get("_pitch")) + asin(quer.y) - asin(tem.y))
		j.set("_yaw", float(j.get("_yaw")) + wrapf(atan2(-quer.x, -quer.z) - atan2(-tem.x, -tem.z), -PI, PI))
		j._update_pivot()
		await quadros(3)

func _inimigo_real(onde: Vector3) -> Node3D:
	var ficha: Dictionary = DadosEastBlue.ficha_do_modelo("mp_pirate_pirate1").duplicate()
	ficha["vida"] = 4000.0
	ficha["alcance_de_perseguicao"] = 70.0
	var p := PersonagemMinePiece.new()
	p.montar(ficha, "mp_pirate_pirate1")
	p.renasce = false
	p.position = onde
	p.ponto_de_origem = onde
	current_scene.add_child(p)
	return p

func _tecla(k: Key, apertada: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = apertada
	Input.parse_input_event(e)

func _golpe(t: String) -> Node:
	var v := get_nodes_in_group("golpe_de_akuma").filter(func(g): return g.tecla == t)
	return v.front() if not v.is_empty() else null

func _rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", PROGRESSO)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PROGRESSO))
	var per = load("res://src/historia/progressao.gd").carregar(PROGRESSO)
	per.corpo = "masculino"
	per.salvar(PROGRESSO)
	root.get_node("GameFlow").start_story()
	await quadros(120)
	j = get_first_node_in_group("player")
	boneco = load("res://src/combat/direcional/boneco_de_duelo.gd").new()
	boneco.vida_maxima = 100000.0
	boneco.position = Vector3(0, 0.8, -3)
	current_scene.add_child(boneco)
	await quadros(30)
	var prog = current_scene.get("progressao")
	prog.fruta = "mochi_mochi"
	prog.fruta_ativa = true
	prog.skills["fruta"] = maxi(1, int(prog.skills.get("fruta", 0)))
	prog.item_ativo = "fruta"
	prog.mudou.emit()
	modo.equipar_fruta(j, "mochi_mochi")
	await quadros(30)
	controlador = j.get_node("FrutaMinePiece")
	nativa = controlador.akuma
	var hud: Array = nativa.estados().map(func(e: Dictionary) -> String: return e.tecla)
	ok(hud == ["Z", "X", "C", "V", "F"], "HUD com Z X C V F (veio %s)" % str(hud))
	var modelo: Node3D = j.call("modelo_visual")

	# Toda prisão do jogo contra um inimigo DE VERDADE colado no jogador: sem prisão ele bate (controle); preso, não anda nem fere.
	var casos := {
		"controle (sem prisão)": Callable(),
		"prender dos golpes": func(a: Node3D) -> void: PresoNoCombo.prender(a, 4.0),
		"imobilização (fumaça, Gura, Luta)": func(a: Node3D) -> void: ImobilizacaoMinePiece.aplicar(a, 4.0),
		"gelo": func(a: Node3D) -> void: IceFX.congelar(a, 4.0),
	}
	for nome in casos:
		await preparar(30.0)
		boneco.global_position = Vector3(200, boneco.global_position.y, 0)
		var real := _inimigo_real(Vector3(0, j.global_position.y, j.global_position.z - 1.4))
		await quadros(5)
		if casos[nome].is_valid():
			casos[nome].call(real)
		j.health = j.max_health
		var vida: float = j.health
		var onde: Vector3 = real.global_position
		await quadros(220)
		var andou := Vector2(real.global_position.x - onde.x, real.global_position.z - onde.z).length()
		if casos[nome].is_valid():
			ok(float(j.health) >= vida and andou < 0.2, "%s: não anda nem fere (andou %.2f m, dano %.0f)" % [nome, andou, vida - float(j.health)])
		else:
			ok(float(j.health) < vida, "%s: o inimigo bate (dano %.0f)" % [nome, vida - float(j.health)])
		real.free()
	await preparar(30.0)
	var solto := _inimigo_real(Vector3(0, j.global_position.y, -8.0))
	await quadros(5)
	PresoNoCombo.prender(solto, 5.0)
	PresoNoCombo.liberar(solto)
	await quadros(3)
	ok(not PresoNoCombo.preso(solto) and not solto.interrompido(), "soltar antes da hora devolve o inimigo")
	solto.free()                                                   # senão a mira do V vai nele
	# A Doll (MINI-chefe, grupo `chefes`): X e V da Mochi a prendem do acerto ao fim do golpe.
	for par in [["X", 90, 1.0], ["V", 90, 3.0]]:
		await preparar(30.0)
		boneco.global_position = Vector3(200, boneco.global_position.y, 0)
		var doll := PersonagemMinePiece.new()
		var ficha := DadosEastBlue.ficha("doll").duplicate()
		ficha["vida"] = 4000.0
		doll.montar(ficha, str(ficha.modelo))
		doll.renasce = false
		doll.position = Vector3(0, j.global_position.y, -8.0)
		doll.ponto_de_origem = doll.position
		current_scene.add_child(doll)
		await quadros(10)
		doll.global_position = Vector3(0, doll.global_position.y, -8.0)
		# O combo dela a teleporta para as costas do jogador ANTES de o golpe chegar (esquiva válida): aqui ela só age depois de presa.
		var oficial: Node = null
		for filho in doll.get_children():
			if filho is OficialDaMarinha:
				oficial = filho
		oficial.cancelar()
		oficial._livre_em = Time.get_ticks_msec() + 600000
		nativa.iniciar(par[0])
		await quadros(par[1])
		ok(doll.is_in_group("chefes") and PresoNoCombo.preso(doll), "%s: a Doll fica presa" % par[0])
		oficial._livre_em = 0
		var onde: Vector3 = doll.global_position
		var vida: float = j.health
		var pior := 0.0
		for q in int(float(par[2]) * 60.0):
			await physics_frame
			pior = maxf(pior, Vector2(doll.global_position.x - onde.x, doll.global_position.z - onde.z).length())
		ok(pior < 0.2 and float(j.health) >= vida and PresoNoCombo.preso(doll), "%s: parada e sem ferir até o fim (%.2f m, jogador %.0f→%.0f, presa=%s)" % [par[0], pior, vida, j.health, PresoNoCombo.preso(doll)])
		await quadros(420)
		doll.free()

	print("=== imobilização: %d falha(s) ===" % falhas)
	quit(1 if falhas else 0)
