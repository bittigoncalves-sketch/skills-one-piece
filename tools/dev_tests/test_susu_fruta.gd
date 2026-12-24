extends SceneTree
## Susu Susu (19/12): Z corvos, X lanças (segurar/soltar), C enxame (imune, some e volta), F voo (voa, sem geppo, encerra).
const PROGRESSO := "user://test_susu_fruta.json"
const B := 0.88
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
	controlador._recargas.clear()
	j.max_energy = 500.0
	j.energy = 500.0
	boneco.combate_direcional.cancelar(&"teste")
	j.global_position = Vector3(0, j.global_position.y, 0)
	j.set("velocity", Vector3.ZERO)
	j.set("_yaw", 0.0)
	j.set("_pitch", 0.0)
	boneco.global_position = Vector3(0, j.global_position.y, -dist)
	boneco.set("velocity", Vector3.ZERO)
	await quadros(15)
	await mirar()

## Põe a cruz no alvo (a câmera nasce inclinada e no ombro: sem isto a mira batia no chão a 8 m).
func mirar() -> void:
	for i in 6:
		var de: Vector3 = j._cam.global_position
		var quer: Vector3 = (boneco.global_position - de).normalized()
		var tem: Vector3 = nativa._mira()
		j.set("_pitch", float(j.get("_pitch")) + asin(quer.y) - asin(tem.y))
		j.set("_yaw", float(j.get("_yaw")) + wrapf(atan2(-quer.x, -quer.z) - atan2(-tem.x, -tem.z), -PI, PI))
		j._update_pivot()
		await quadros(3)

func _golpe(t: String) -> Node:
	var v := get_nodes_in_group("golpe_de_akuma").filter(func(g): return g.tecla == t)
	return v.front() if not v.is_empty() else null

func _tecla(k: Key, apertada: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = apertada
	Input.parse_input_event(e)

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
	prog.fruta = "susu_susu"
	prog.fruta_ativa = true
	prog.skills["fruta"] = maxi(1, int(prog.skills.get("fruta", 0)))
	prog.item_ativo = "fruta"
	prog.mudou.emit()
	modo.equipar_fruta(j, "susu_susu")
	await quadros(30)
	controlador = j.get_node("FrutaMinePiece")
	nativa = controlador.akuma
	var hud: Array = nativa.estados().map(func(e: Dictionary) -> String: return e.tecla)
	ok(hud == ["Z", "X", "C", "F"], "HUD com Z X C F (veio %s)" % str(hud))
	var modelo: Node3D = j.call("modelo_visual")

	# Z
	await preparar(9.0)
	var antes: float = boneco.health
	ok(nativa.iniciar("Z"), "Z começa")
	await quadros(360)
	var d := antes - float(boneco.health)
	ok(d >= 6 * 14.0 + 35.0 - 1.0, "Z: seis corvos e a explosão do último (dano %.0f)" % d)
	ok(int(boneco.get_meta("cego_ate", 0)) > 0, "Z: o alvo fica com a visão tapada")
	ok(_golpe("Z") == null, "Z termina")
	await preparar(40.0)
	antes = boneco.health
	nativa.iniciar("Z")
	await quadros(330)
	ok(float(boneco.health) == antes and _golpe("Z") == null, "Z sem alvo no alcance: corvos voam e somem")

	# X: segurar e soltar
	await preparar(15.0)
	antes = boneco.health
	ok(nativa.iniciar("X"), "X começa")
	await quadros(90)
	ok(float(boneco.health) == antes and nativa.segurando == "X", "X segurado não dispara")
	nativa.soltar("X")
	await quadros(120)
	d = antes - float(boneco.health)
	ok(d > 40.0 and d <= 200.0, "X: lanças ferem ao soltar (dano %.0f)" % d)
	await quadros(60)
	ok(_golpe("X") == null, "X termina")

	# C
	await preparar(8.0)
	antes = boneco.health
	var casa := j.global_position
	ok(nativa.iniciar("C"), "C começa")
	await quadros(60)
	ok(not modelo.visible, "C: o corpo desaparece")
	var vida: float = j.health
	j.take_damage(30.0)
	ok(float(j.health) == vida, "C: imune a dano")
	ok(j.global_position.distance_to(casa) < 0.5, "C: o corpo não anda")
	ok(not nativa.iniciar("Z"), "C: não dá para usar outra técnica no meio")
	await quadros(260)
	d = antes - float(boneco.health)
	ok(d >= 3 * 25.0 + 90.0 - 1.0, "C: três mergulhos e a convergência (dano %.0f)" % d)
	ok(modelo.visible and not j.has_meta("sumido"), "C: o corpo volta")
	ok(j.global_position.distance_to(boneco.global_position) < 6.0, "C: o corpo se refaz perto do alvo (%.1f m)" % j.global_position.distance_to(boneco.global_position))
	ok(not bool(j.get_meta("imune_akuma", false)), "C: a imunidade acaba")
	await preparar(40.0)
	var energia: float = j.energy
	ok(nativa.iniciar("C") and j.energy < energia, "C sem inimigo por perto lança no ponto mirado")
	await quadros(330)
	ok(modelo.visible and not bool(j.get_meta("imune_akuma", false)), "C sem alvo termina e o corpo volta")
	# o relato do dono: voar, apertar C e nada acontecer
	await preparar(8.0)
	boneco.global_position = Vector3(200, 0.8, 0)
	nativa.iniciar("F")
	await quadros(30)
	_tecla(KEY_SPACE, true)
	await quadros(90)
	_tecla(KEY_SPACE, false)
	controlador.usar_tecla("C", true)
	await quadros(30)
	ok(_golpe("C") != null and nativa.piloto == _golpe("C"), "C no meio do voo, longe de inimigos, lança")
	await quadros(330)
	ok(modelo.visible and nativa.piloto == null and float(j.health) > 0.0, "e termina com o corpo de volta")

	# F: voo
	await preparar(30.0)
	j.set("_pitch", -0.25)
	ok(nativa.iniciar("F"), "F começa")
	await quadros(40)
	ok(not modelo.visible, "F: o corpo vira corvos")
	var de := j.global_position
	energia = j.energy
	_tecla(KEY_SPACE, true)
	await quadros(60)
	_tecla(KEY_SPACE, false)
	ok(j.global_position.y > de.y + 5.0, "F: Espaço sobe (%.1f m)" % (j.global_position.y - de.y))
	ok(j.energy >= energia - 0.5, "F: subir não gasta energia de pulo aéreo")
	de = j.global_position
	_tecla(KEY_W, true)
	await quadros(60)
	_tecla(KEY_W, false)
	var andou := Vector2(j.global_position.x - de.x, j.global_position.z - de.z).length()
	ok(andou > 9.0, "F: W voa para onde a câmera olha (%.1f m em 1 s)" % andou)
	de = j.global_position
	_tecla(KEY_SHIFT, true)
	_tecla(KEY_W, true)
	await quadros(60)
	_tecla(KEY_W, false)
	_tecla(KEY_SHIFT, false)
	ok(Vector2(j.global_position.x - de.x, j.global_position.z - de.z).length() > andou + 5.0, "F: Shift acelera")
	vida = j.health
	j.take_damage(5.0)
	ok(float(j.health) < vida, "F não dá imunidade")
	nativa.iniciar("F")
	await quadros(10)
	ok(modelo.visible and nativa.piloto == null, "F de novo refaz o corpo")
	await quadros(240)
	ok(j.is_on_floor() and float(j.health) > 0.0, "F encerrado no alto: desce sem morrer")
	await preparar(8.0)
	nativa.iniciar("F")
	await quadros(60)
	nativa.iniciar("Z")
	await quadros(10)
	ok(modelo.visible and _golpe("Z") != null, "atacar encerra o voo e o ataque sai")
	print("=== susu susu: %d/%d ===" % [total - falhas, total])
	quit(1 if falhas else 0)
