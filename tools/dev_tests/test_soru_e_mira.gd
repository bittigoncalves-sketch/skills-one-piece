extends SceneTree
## Soru (R) e Mira (Tab), 19/12/2026: compra por 1 moeda, teleporte onde a cruz aponta, mira no mais próximo que puxa a câmera,
## Soru nas costas do alvo com paralisia de 0,5 s, mira sai quando o alvo morre; teclas de verdade. Save isolado.
const P := "user://test_soru_e_mira.json"
var falhas := 0
var total := 0

func _init() -> void:
	_rodar.call_deferred()

func ok(c: bool, m: String) -> void:
	total += 1
	if not c:
		falhas += 1
		print("  FALHA ", m)

func q(n: int) -> void:
	for i in n:
		await physics_frame
	await process_frame

func tecla(codigo: int, shift := false) -> void:
	var e := InputEventKey.new()
	e.keycode = codigo
	e.physical_keycode = codigo
	e.shift_pressed = shift
	e.pressed = true
	root.push_input(e)

func boneco(pos: Vector3) -> CharacterBody3D:
	var b = load("res://src/combat/direcional/boneco_de_duelo.gd").new()
	b.vida_maxima = 500.0
	b.position = pos
	current_scene.add_child(b)
	return b

func _rodar() -> void:
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", P)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(P))
	var per = load("res://src/historia/progressao.gd").carregar(P)
	per.corpo = "masculino"
	per.salvar(P)
	root.get_node("GameFlow").start_story()
	await q(120)
	var j: CharacterBody3D = get_first_node_in_group("player")
	var prog = current_scene.get("progressao")
	var loja = load("res://src/historia/npcs/loja_do_barba_negra.gd").new()
	prog.ouro = 2
	var ids: Array = loja.linhas(prog, null).map(func(l): return l.id)
	ok("soru" in ids and "mira" in ids, "o Barba Negra vende Soru e Mira")
	await q(10)
	var escondido: Control = current_scene.find_child("SoruHud", true, false)
	ok(escondido != null and not escondido.visible, "sem comprar, sem ícone")
	j.global_position = Vector3(0, j.global_position.y, 0)
	var antes := j.global_position
	tecla(KEY_R)
	await q(5)
	ok(j.global_position.distance_to(antes) < 0.5, "sem comprar, R não teleporta")
	loja.executar(prog, null, "comprar", "soru")
	loja.executar(prog, null, "comprar", "mira")
	ok(prog.desbloqueios.soru and prog.desbloqueios.mira and prog.ouro == 0, "cada um custa 1 moeda")
	ProgressaoDoPersonagem.carregar(P)
	ok(ProgressaoDoPersonagem.carregar(P).desbloqueios.soru, "o Soru fica no save")

	# Soru sem mira: onde a cruz aponta (o chão à frente)
	j.energy = 100.0
	j.set("_yaw", 0.0)
	j.set("_pitch", -0.3)
	j.call("_update_pivot")
	await q(5)
	antes = j.global_position
	tecla(KEY_R)
	await q(10)
	var andou := antes.z - j.global_position.z
	print("soru livre: andou %.1f m, y %.2f -> %.2f, energia %.0f" % [andou, antes.y, j.global_position.y, j.energy])
	ok(andou > 2.0 and andou < 25.5 and absf(j.global_position.y - antes.y) < 0.5, "Soru vai para onde a cruz aponta, no chão")
	ok(j.energy < 100.0, "gasta energia")
	var icone: Control = current_scene.find_child("SoruHud", true, false)
	ok(icone != null and icone.visible and str(icone.get("_tempo").text) != "", "ícone do Soru mostra a recarga")
	await q(150)
	ok(str(icone.get("_tempo").text) == "", "pronto: sem contagem")
	await q(60)
	ok(j.call("modelo_visual").visible, "o corpo volta a aparecer")
	ok(current_scene.get_children().all(func(n): return not ["ImagemDoSoru", "RiscoDoSoru", "PoeiraDoSoru", "AnelDoSoru", "SomDoSoru"].any(func(p): return str(n.name).contains(p))), "o efeito não deixa sobra")
	j.energy = 100.0
	tecla(KEY_R)          # usa de novo para começar outra recarga
	await q(3)
	antes = j.global_position
	tecla(KEY_R)
	await q(5)
	ok(j.global_position.distance_to(antes) < 0.5, "em recarga não repete")
	await q(150)
	j.energy = 100.0
	antes = j.global_position
	tecla(KEY_R, true)    # correndo (Shift segurado)
	await q(5)
	ok(j.global_position.distance_to(antes) > 1.0, "Shift+R também é Soru")
	await q(150)
	j.energy = 0.0
	tecla(KEY_R)
	await q(3)
	ok(icone.get("_motivo").visible and str(icone.get("_motivo").text) != "", "recusa aparece no ícone")
	j.energy = 100.0

	# Mira: o mais próximo; puxa a câmera
	j.global_position = Vector3(0, j.global_position.y, 0)
	j.set("_pitch", -0.2)
	var perto := boneco(Vector3(6, j.global_position.y, -6))
	var longe := boneco(Vector3(-14, j.global_position.y, -14))
	await q(30)
	tecla(KEY_TAB)
	await q(90)
	var mira: Node = load("res://src/player/mira_e_soru.gd").de(j)
	ok(mira.alvo == perto, "Tab trava no inimigo mais próximo")
	var cam: Camera3D = j.get("_cam")
	var erro := rad_to_deg((-cam.global_basis.z).angle_to(perto.global_position + Vector3.UP * 0.0 - cam.global_position))
	ok(erro < 2.0, "a cruz vai para o alvo (%.1f°)" % erro)

	# Soru com mira: nas costas, paralisado
	await q(120)
	j.energy = 100.0
	var jz := j.global_position
	tecla(KEY_R)
	await q(2)
	var dist_ao_jogador_antes := perto.global_position.distance_to(jz)
	ok(j.global_position.distance_to(perto.global_position) < 2.2 and j.global_position.distance_to(jz) > dist_ao_jogador_antes, "Soru para as costas do alvo")
	ok(load("res://src/combat/preso_no_combo.gd").preso(perto), "alvo paralisado")
	await q(50)
	ok(not load("res://src/combat/preso_no_combo.gd").preso(perto), "solta depois de 0,5 s")
	await q(60)
	erro = rad_to_deg((-cam.global_basis.z).angle_to(perto.global_position + Vector3.UP * 0.0 - cam.global_position))
	ok(erro < 4.0, "depois do Soru a câmera encara o alvo (%.1f°)" % erro)

	# morte do alvo solta; Tab alterna
	perto.queue_free()
	await q(5)
	ok(mira.alvo == null, "alvo morto desliga a mira")
	tecla(KEY_TAB)
	await q(2)
	ok(mira.alvo == longe, "Tab trava no que sobrou")
	tecla(KEY_TAB)
	await q(2)
	ok(mira.alvo == null, "Tab de novo desliga")
	print("=== soru e mira: %d/%d ===" % [total - falhas, total])
	quit(1 if falhas else 0)
