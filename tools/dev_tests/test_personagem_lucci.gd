extends SceneTree
# Personagem pronto Rob Lucci no Modo História. Rodar com saves isolados:
#   XDG_DATA_HOME=/tmp/lucci_teste godot --headless --path . --script tools/dev_tests/test_personagem_lucci.gd
var _falhas := 0


func _ok(cond: bool, texto: String) -> void:
	print(("  ok   " if cond else "  FALHA ") + texto)
	if not cond:
		_falhas += 1


func _quadros(n: int) -> void:
	for i in n:
		await process_frame


func _init() -> void:
	await process_frame
	var modo: GDScript = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("exigir_escolha_de_corpo", true)
	var padrao: String = modo.get("PROGRESSO_PADRAO")
	get_root().get_node("GameFlow").start_story()
	var botao: Button = null
	for i in 900:
		await process_frame
		botao = get_root().find_child("PersonagemPronto", true, false) as Button
		if botao != null:
			break
	_ok(botao != null, "botão do personagem pronto na entrada")
	if botao == null:
		quit(1)
		return
	botao.pressed.emit()
	var jogador: Node3D = null
	for i in 900:
		await process_frame
		if current_scene != null and current_scene.has_method("jogador_local"):
			jogador = current_scene.call("jogador_local")
		if i > 60 and jogador != null and jogador.has_node("FrutaMinePiece"):
			break
	await _quadros(60)
	_ok(jogador != null, "jogador nasceu")
	if jogador == null:
		quit(1)
		return
	var cena := current_scene
	var prog = cena.get("progressao")
	var rep = load("res://src/historia/reputacao/reputacao.gd")
	_ok(str(modo.call("caminho_do_progresso")).ends_with("progresso_lucci.json"), "usa o save próprio")
	_ok(not FileAccess.file_exists(padrao), "o save do personagem comum não foi criado nem tocado")
	_ok(prog.fruta == "neko_neko_leopard" and str(jogador.get("current_fruit_id")) == "neko_neko_leopard", "começa com a Neko Neko Leopardo")
	_ok(rep.lado(prog) == "marinha", "começa na Marinha")
	rep.registrar(prog, "matar_marinheiro", 50)
	_ok(rep.recompensa(prog) > 0 and rep.lado(prog) == "marinha", "continua na Marinha depois de matar 50 marinheiros")
	prog.salvar(str(modo.call("caminho_do_progresso")))
	var relido = load("res://src/historia/progressao.gd").carregar(str(modo.call("caminho_do_progresso")))
	_ok(rep.lado(relido) == "marinha" and relido.fruta == "neko_neko_leopard", "save relido mantém lado e fruta")
	var visual = jogador.get_node_or_null("VisualLucci")
	_ok(visual != null, "visual do Lucci no jogador")
	var fruta = jogador.get_node_or_null("FrutaMinePiece")
	if visual == null or fruta == null:
		quit(1)
		return
	var anim: AnimationPlayer = visual.get("_anim")
	for nome in ["Idle", "Walk", "Run", "Jump", "Fall", "Land", "Shigan", "Rankyaku"]:
		_ok(anim.has_animation(nome), "clipe " + nome)
	# Shigan na forma humana
	var energia: float = jogador.get("energy")
	fruta.usar_tecla("Z", true)
	await _quadros(20)
	_ok(visual.get("_golpe") == "pronto", "segurar Z arma o Shigan")
	fruta.usar_tecla("Z", false)
	await create_timer(0.35).timeout
	_ok(visual.get("disparos") == 1, "soltar Z dispara (humano)")
	await create_timer(4.0).timeout
	# forma de leopardo
	fruta.transformar()
	await _quadros(30)
	var modelo: Node3D = visual.get("_modelo")
	_ok(fruta.forma_atual() > 0 and modelo.visible, "J transforma no modelo do Blender")
	_ok(not (jogador.get("_char_model") as Node3D).visible, "corpo humano escondido")
	_ok(jogador.get_node_or_null("FormaZoan") == null or jogador.get_node("FormaZoan").is_queued_for_deletion(), "sem o modelo antigo por cima")
	_ok(anim.assigned_animation == "Idle", "parado toca Idle (%s)" % anim.assigned_animation)
	Input.action_press("ui_up")
	var w := InputEventKey.new()
	w.keycode = KEY_W
	w.physical_keycode = KEY_W
	w.pressed = true
	Input.parse_input_event(w)
	await _quadros(60)
	_ok(anim.assigned_animation in ["Walk", "Run"], "andando toca Walk/Run (%s)" % anim.assigned_animation)
	w = w.duplicate()
	w.pressed = false
	Input.parse_input_event(w)
	Input.action_release("ui_up")
	await create_timer(2.0).timeout
	fruta.usar_tecla("Z", true)
	await create_timer(0.8).timeout
	_ok(anim.assigned_animation == "Shigan" and anim.current_animation_position < 0.45, "pose de cowboy segura enquanto Z está apertado (%.2f s)" % anim.current_animation_position)
	fruta.usar_tecla("Z", false)
	await create_timer(0.3).timeout
	_ok(visual.get("disparos") == 2 and anim.current_animation_position > 0.5, "dispara na forma leopardo")
	var esqueleto := modelo.find_child("Skeleton3D", true, false) as Skeleton3D
	var osso := esqueleto.find_bone("Bullet_01_2")      # o import renomeia: a malha já se chama Bullet_01
	_ok(osso >= 0 and esqueleto.get_bone_pose_scale(osso).x > 0.5, "bala do modelo visível no disparo")
	var corpo_visual := jogador.get("_char_model") as Node3D
	var bala_no_mundo: Vector3 = esqueleto.global_transform * esqueleto.get_bone_global_pose(osso).origin
	var adiante := (bala_no_mundo - corpo_visual.global_position).dot(-corpo_visual.global_basis.z.normalized())
	_ok(adiante > 0.5, "bala sai para a FRENTE do jogador (%.2f m, altura %.2f)" % [adiante, bala_no_mundo.y - corpo_visual.global_position.y])
	var topo := 0.0
	for m in modelo.find_children("*", "MeshInstance3D", true, false):
		if not str(m.name).begins_with("Bullet") and not str(m.name).begins_with("Face"):
			var caixa: AABB = m.global_transform * m.get_aabb()
			topo = maxf(topo, caixa.end.y - (jogador.get("_char_model") as Node3D).global_position.y)
	print("  altura do modelo no jogo: %.2f m" % topo)
	print("  energia %.1f -> %.1f" % [energia, float(jogador.get("energy"))])
	await create_timer(2.0).timeout
	fruta.transformar(true)
	await _quadros(30)
	_ok(fruta.forma_atual() == 0 and not modelo.visible and (jogador.get("_char_model") as Node3D).visible, "volta a humano")
	modo.set("exigir_escolha_de_corpo", false)
	modo.set("mapa_forcado", "")
	print("\nRESULTADO: %d falha(s)" % _falhas)
	quit(1 if _falhas > 0 else 0)
