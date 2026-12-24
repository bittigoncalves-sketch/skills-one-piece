extends SceneTree
## Bara Bara (19/12): clique, Z, X, C, F — acerto dentro do alcance, nada fora dele, travessia do F e as teclas de verdade.
const PROGRESSO := "user://test_bara_fruta.json"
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

## Dano que `tecla` causa num alvo a `dist` m, `espera` quadros depois.
func dano(tecla: String, dist: float, espera: int) -> float:
	await preparar(dist)
	var antes: float = boneco.health
	ok(nativa.iniciar(tecla), "%s começa (alvo a %.1f m)" % [tecla, dist])
	await quadros(espera)
	var d := antes - float(boneco.health)
	print("        dano=", snappedf(d, 0.1))
	return d

func _rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	var regras = load("res://src/combat/akumas/akuma_regras.gd")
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
	prog.fruta = "bara_bara"
	prog.fruta_ativa = true
	prog.skills["fruta"] = maxi(1, int(prog.skills.get("fruta", 0)))
	prog.item_ativo = "fruta"
	prog.mudou.emit()
	modo.equipar_fruta(j, "bara_bara")
	await quadros(30)
	controlador = j.get_node("FrutaMinePiece")
	nativa = controlador.akuma
	var hud: Array = nativa.estados().map(func(e: Dictionary) -> String: return e.tecla)
	ok(hud == ["Z", "X", "C", "F"], "HUD com Z X C F (veio %s)" % str(hud))
	for t in ["M1", "Z", "X", "C", "F"]:
		ok(ResourceLoader.exists("res://assets/animations/codex/bara_bara_%s.res" % t), "clipe " + t)

	ok(await dano("M1", 3.5, 60) > 0.0, "clique fere a 3,5 m")
	var mao: Node3D = j.call("modelo_visual").find_child("Wrist_R", true, false)
	ok(mao != null and mao.visible, "o punho voltou ao braço")
	ok(await dano("M1", 7.0, 60) == 0.0, "clique não passa de 5 blocos")

	await preparar(8.0)
	var antes: float = boneco.health
	nativa.iniciar("Z")
	await quadros(24)                                  # 0,40 s: ainda no gesto
	ok(float(boneco.health) == antes, "Z: nada fere antes do primeiro corte")
	await quadros(150)
	ok(antes - float(boneco.health) >= 9 * 14.0 - 1.0, "Z: nove cortes no alvo a 8 m (dano %.0f)" % (antes - float(boneco.health)))
	ok(await dano("Z", 3.0, 130) > 0.0, "Z fere a 3 m")
	ok(await dano("Z", 25.0, 130) == 0.0, "Z não passa de 20 blocos")
	await preparar(8.0)
	nativa.iniciar("Z")
	await quadros(60)
	var rede: Node = get_nodes_in_group("golpe_de_akuma").filter(func(g): return g.tecla == "Z").front()
	var centro: Vector3 = rede.get("_centro")
	ok(centro.distance_to(boneco.global_position) < 2.0, "Z: os cortes abrem no inimigo mais próximo, mesmo sem mirar nele (%.1f m)" % centro.distance_to(boneco.global_position))
	var cortes: Array = rede.get("_cortes")
	var primeiro: Node3D = cortes[0].no
	var onde := primeiro.global_position
	await quadros(3)
	ok(not is_instance_valid(primeiro) or primeiro.global_position == onde, "Z: o corte aberto não se move")
	await quadros(180)

	var x := await dano("X", 20.0, 130)
	ok(x > 0.0 and x < float(regras.golpe("bara_bara", "X").dano) * 1.6, "X fere a 20 m uma vez só")
	ok(boneco.get_node_or_null("MarcaBara") != null, "X deixa a marca no peito")
	await quadros(330)
	ok(boneco.get_node_or_null("MarcaBara") == null, "a marca some em 5 s")
	ok(await dano("X", 45.0, 130) > 0.0, "X alcança 45 m")
	ok(await dano("X", 58.0, 130) == 0.0, "X não passa de 60 blocos")

	ok(await dano("C", 20.0, 200) > 0.0, "C explode no alvo a 20 m")
	ok(await dano("C", 40.0, 200) > 0.0, "C: explosão no fim do alcance (35 m) pega quem está a 40 m")
	ok(await dano("C", 48.0, 200) == 0.0, "C não alcança 48 m")

	await preparar(3.0)
	boneco.global_position = Vector3(30, j.global_position.y, 0)          # fora do caminho: quem atravessa é o jogador
	ok(nativa.iniciar("F"), "F começa")
	await quadros(60)
	var golpe: Node = get_nodes_in_group("golpe_de_akuma").filter(func(g): return g.tecla == "F").front()
	var entrada: Vector3 = golpe.get("_entrada")
	var saida: Vector3 = golpe.get("_saida")
	var mirado: Vector3 = golpe.get("ponto")
	ok(entrada.distance_to(saida) <= 50.0 * B + 1.0 and saida.distance_to(mirado) < 2.0, "a saída é o ponto sob a mira (%.1f m, a %.1f do mirado)" % [entrada.distance_to(saida), saida.distance_to(mirado)])
	for i in 90:                                        # anda para dentro da ruptura
		if golpe.get("_fechado"):
			break
		j.global_position.z -= 0.08
		await physics_frame
	await quadros(20)
	ok(Vector2(j.global_position.x - saida.x, j.global_position.z - (saida.z - 2.0 * B)).length() < 1.5, "F teleporta para 2 blocos além da saída (z=%.1f)" % j.global_position.z)
	ok(get_nodes_in_group("golpe_de_akuma").filter(func(g): return g.tecla == "F" and not g.get("_fechado")).is_empty(), "as rupturas fecham após uma travessia")
	ok((j.call("modelo_visual") as Node3D).visible, "o corpo volta a aparecer")

	for caso in [["chão perto", -0.6], ["céu", 0.35]]:
		await preparar(3.0)
		boneco.global_position = Vector3(30, j.global_position.y, 0)
		j.set("_pitch", float(caso[1]))
		j._update_pivot()
		await quadros(5)
		nativa.iniciar("F")
		await quadros(60)
		var g: Node = get_nodes_in_group("golpe_de_akuma").filter(func(x): return x.tecla == "F" and not x.get("_fechado")).front()
		var dist: float = (g.get("_entrada") as Vector3).distance_to(g.get("_saida"))
		print("        saída (%s): %.1f m, altura %.1f" % [caso[0], dist, (g.get("_saida") as Vector3).y])
		ok(dist < 12.0 if caso[0] == "chão perto" else absf(dist - 50.0 * B) < 3.0, "F mirando %s" % caso[0])

	await preparar(3.0)
	ok(nativa.iniciar("F"), "F de novo, para o inimigo")
	await quadros(60)
	golpe = get_nodes_in_group("golpe_de_akuma").filter(func(g): return g.tecla == "F" and not g.get("_fechado")).front()
	saida = golpe.get("_saida")
	boneco.global_position = golpe.get("_entrada") + Vector3.UP * (j.global_position.y - (golpe.get("_entrada") as Vector3).y)
	await quadros(20)
	ok(boneco.global_position.distance_to(saida) < 4.0, "inimigo também atravessa")

	# as teclas de verdade: clique do mouse, Z e F
	await preparar(3.5)
	antes = boneco.health
	for botao in 2:                                    # o headless não captura o mouse: entra pela porta do clique, não pelo evento
		ok(j._clique_da_fruta(), "o clique vai para a fruta")
		await quadros(45)
	ok(antes - float(boneco.health) >= 27.0, "dois cliques = dois socos (dano %.0f)" % (antes - float(boneco.health)))
	ok(int(j.get_meta("bara_punho", 0)) >= 4, "os punhos se alternam")
	for tecla in [KEY_Z, KEY_F]:
		await preparar(8.0)
		var e := InputEventKey.new()
		e.keycode = tecla
		e.physical_keycode = tecla
		e.pressed = true
		root.push_input(e)
		await quadros(30)
		ok(not get_nodes_in_group("golpe_de_akuma").is_empty(), "tecla %s abre o golpe" % OS.get_keycode_string(tecla))
	print("=== bara bara: %d/%d ===" % [total - falhas, total])
	quit(1 if falhas else 0)
