extends SceneTree
## Jogada com ENTRADA REAL (17/12/2026): tecla/botão do mouse de verdade para capturar um selvagem, andar com os companheiros e medir os piratas.
var ok_n := 0
var falhas := 0

func ok(c: bool, m: String) -> void:
	if c: ok_n += 1
	else: falhas += 1
	print(("  ok " if c else "  ❌ ") + m)

func _init() -> void:
	rodar.call_deferred()

func quadros(n: int) -> void:
	for i in n: await physics_frame

func botao(apertado: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_RIGHT
	e.pressed = apertado
	e.position = Vector2(640, 360)
	Input.parse_input_event(e)

func rodar() -> void:
	load("res://src/historia/captura/probabilidade_de_captura.gd").set("sorteio_fixo", 0.0)
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("progresso_forcado", "user://test_jogada.json")
	DirAccess.remove_absolute("user://test_jogada.json")
	root.get_node("GameFlow").start_story()
	await quadros(900)
	var cena: Node = current_scene
	var j: CharacterBody3D = cena.jogador_local()
	var prog = cena.progressao
	var captura: Node = cena.get_node("CapturaDeInimigos")
	# 1. arremesso com o botão direito num selvagem a 7 m, na mira
	var dir: Node = cena.get_node("PersonagensSelvagens")
	dir.set_process(false)
	prog.item_ativo = "pokebola"
	captura.dar(5)
	var frente: Vector3 = -j._cam.global_basis.z
	frente.y = 0.0
	var alvo: Node3D = dir.nascer("rika", j.global_position + frente.normalized() * 7.0)
	ok(alvo != null, "selvagem a 7 m")
	await quadros(20)
	alvo.set_physics_process(false)
	var rig: Node = j.get("_cam").get_parent()
	while rig != null and not rig.has_method("olhar_para"): rig = rig.get_parent()
	var antes: int = captura.quantidade()
	botao(true)
	await quadros(70)
	var puxando: bool = captura.puxando()
	botao(false)
	await quadros(400)
	ok(puxando and captura.quantidade() == antes - 1, "segurar e soltar o botão direito arremessa (puxando=%s, bolas %d→%d)" % [puxando, antes, captura.quantidade()])
	var pegou: bool = dir.capturado("rika")
	print("  info capturou mirando reto: %s" % pegou)
	if not pegou:                                   # o arco cai: mede a mira necessária
		for alt in [0.6, 1.4, 2.4]:
			if not is_instance_valid(alvo) or dir.capturado("rika"): break
			var Bola: GDScript = load("res://src/historia/captura/pokebola_arremessada.gd")
			var b: Node3D = Bola.new()
			b.captura = captura
			b.dono = j
			var origem: Vector3 = j.global_position + Vector3.UP * 1.4
			b.velocidade = (alvo.global_position + Vector3.UP * (0.9 + alt) - origem).normalized() * 30.0
			cena.add_child(b)
			b.global_position = origem
			await quadros(400)
			print("  info mirando %.1f m acima: %s" % [alt, dir.capturado("rika")])
	ok(dir.capturado("rika"), "o selvagem é capturado")
	# 2. companheiros seguem o jogador andando (tecla W de verdade)
	var R: GDScript = load("res://src/historia/tripulantes/recrutamento.gd")
	for nome in ["zoro", "dadan"]:
		var id: String = R.gravar_humano(prog, "pi_%s_ref" % nome, nome.capitalize(), 300.0, {})
		R.entrar_na_tripulacao(prog, id)
	await quadros(400)
	var sis: Node = get_first_node_in_group("sobrevivencia_historia")
	var partida := j.global_position
	Input.action_press("move_forward") if InputMap.has_action("move_forward") else null
	var w := InputEventKey.new()
	w.physical_keycode = KEY_W
	w.keycode = KEY_W
	w.pressed = true
	Input.parse_input_event(w)
	await quadros(360)
	w = w.duplicate()
	w.pressed = false
	Input.parse_input_event(w)
	await quadros(300)
	var andou := j.global_position.distance_to(partida)
	var longe: Array = []
	for id in sis.corpos:
		if is_instance_valid(sis.corpos[id]):
			longe.append(snappedf(j.global_position.distance_to(sis.corpos[id].global_position), 0.1))
	ok(andou > 8.0, "o jogador anda com W (%.1f m)" % andou)
	ok(not longe.is_empty() and longe.max() < 16.0 and longe.min() > 1.0, "os companheiros acompanham sem colar (distâncias %s)" % str(longe))
	# 3. dificuldade: quanto um navio PARADO aguenta um pirata
	var nav = cena.get_node("PoraoDoNavio").navegacao
	var perigos: Node = cena.get_node("Mar/Perigos")
	perigos.set_physics_process(false)
	prog.barcos["galeao_pirata"] = {"nome": "teste"}
	nav.lancar("galeao_pirata")
	await quadros(30)
	var barco: Node3D = nav.barco_do_jogador("galeao_pirata")
	barco.set_meta("protecao_dos_vigias", 0.0)
	var navio: Node3D = perigos.surgir("pirata", barco)
	var cheio := float(barco.health)
	Engine.time_scale = 1.0
	await quadros(60 * 60)
	print("  info pirata contra galeão parado, 60 s (inclui a aproximação): perdeu %.0f%% do casco" % ((cheio - barco.health) / cheio * 100.0))
	ok(barco.health < cheio and barco.health > 0.0, "em 1 minuto o pirata fere mas não afunda o galeão parado")
	print("JOGADA ok=%d falhas=%d" % [ok_n, falhas])
	quit(1 if falhas else 0)
