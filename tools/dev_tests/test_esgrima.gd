extends SceneTree
## Esgrima no jogo: lâmina animada pelos clipes, técnicas Z/X/C/V, efeitos e volta ao repouso. Save isolado.
const PROGRESSO := "user://test_esgrima.json"
var falhas := 0
var total := 0
var jogador: Node
var boneco: Node
var prog: RefCounted
var ex: Node
var tela := false
var capturas := "/tmp/sop-espada-20261006/capturas"

func _init() -> void:
	_executar.call_deferred()

func verificar(sim: bool, msg: String) -> void:
	total += 1
	print(("OK " if sim else "FALHA ") + msg)
	if not sim:
		falhas += 1

func quadros(n: int) -> void:
	for i in n:
		await physics_frame

func _executar() -> void:
	tela = OS.get_cmdline_user_args().has("--tela")
	for argumento in OS.get_cmdline_user_args():
		if argumento.begins_with("--capturas="):
			capturas = argumento.trim_prefix("--capturas=")
	await process_frame
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", PROGRESSO)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PROGRESSO))
	# Este teste começa com personagem já escolhido; seleção tem teste próprio.
	var personagem = ProgressaoDoPersonagem.carregar(PROGRESSO)
	personagem.corpo = "masculino"
	personagem.salvar(PROGRESSO)
	root.get_node("GameFlow").start_story()
	await quadros(120)
	jogador = get_first_node_in_group("player")
	if jogador == null:
		verificar(false, "jogador nasceu")
		quit(1)
		return
	prog = current_scene.progressao
	ex = jogador.combate_direcional
	var inventario: Node = current_scene._hud.inventario()
	var arma: Node = jogador.get_node("EspadaDaHistoria")
	prog.ganhar_equipamento("espada")        # o personagem novo começa só com as lâminas do Epic Fight (10/11/2026): a espada da história entra como achado
	verificar(prog.equipamentos.has("espada") and not prog.espada_equipada, "item inicial guardado")
	verificar(not prog.itens_da_barra().has("espada") and not prog.espada_equipada, "começa com mãos livres")
	inventario.mostrar_aba("armas")
	if tela:
		DirAccess.make_dir_recursive_absolute(capturas)
		await foto("antes_maos_livres")
		current_scene._hud.alternar_inventario()
		await foto("inventario_armas")
		current_scene._hud.alternar_inventario()
	var botao_equipar = inventario.find_child("EquiparEspada", true, false)
	if botao_equipar != null:
		botao_equipar.pressed.emit()
	else:
		prog.equipar_espada(true)      # o inventário estilo Minecraft não tem mais o botão "EquiparEspada": o mesmo caminho da aba ARMAS
	await quadros(5)
	verificar(prog.item_em_uso() == "espada" and prog.espada_equipada, "botão equipa e ativa")
	verificar(prog.itens_da_barra().has("espada") and jogador.capacidades.can_attack, "barra e capacidade de atacar")
	verificar(ex.estilo.id == &"esgrima" and ex.estilo.validar().is_empty(), "ficha de espada válida: " + str(ex.estilo.validar()))
	verificar(not jogador.capacidades.can_use_skills, "não libera técnicas da arena")
	if tela:
		await quadros(20)
		await foto("equipada")
	verificar(jogador.modelo_visual().find_children("EspadaInicial", "", true, false).size() == 1, "uma espada na mão")
	prog.salvar(PROGRESSO)        # o autosave é espaçado: grava na hora e confere a ida e volta
	var salvo = load("res://src/historia/progressao.gd").carregar(PROGRESSO)
	# a espada da história sem lâmina do Epic Fight não é restaurada ao carregar (serializacao_do_progresso.gd: item ativo "espada" volta a "luta"): a posse persiste, a mão não
	verificar(not salvo.espada_equipada and salvo.item_em_uso() != "espada", "carregar o save larga a espada da mão (volta às mãos livres)")
	var antigo: Dictionary = prog.para_dict()
	antigo.erase("espada_equipada")
	antigo["equipamentos"] = {}
	var migrado = load("res://src/historia/progressao.gd").de_dict(antigo)
	verificar(not migrado.espada_equipada and migrado.equipamentos.has(LaminasEpicFight.ids()[0]), "save antigo recebe as lâminas do Epic Fight e nada na mão")
	boneco = load("res://src/combat/direcional/boneco_de_duelo.gd").new()
	boneco.vida_maxima = 100000.0
	boneco.position = Vector3(0, 0.8, -5)
	current_scene.add_child(boneco)
	await quadros(20)
	if tela:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		verificar(Input.mouse_mode == Input.MOUSE_MODE_CAPTURED, "mouse capturado para clique real")
	load("res://src/historia/ModoHistoria.gd").dar_espada_de_teste(prog)
	await quadros(10)
	var id := ItensDoRemaster.ESPADA_DE_TESTE
	verificar(prog.espadas_compradas.has(id) and prog.espada_modelo == id and prog.item_em_uso() == "espada", "espada de teste entra no inventário e vai para a mão")
	var vis: Node3D = arma.visual()
	verificar(vis != null and arma.escolha == id and vis.scene_file_path.ends_with("espada_de_esgrima.glb"),
		"modelo do Codex na mão: " + (vis.scene_file_path if vis != null else "nenhum"))
	load("res://src/historia/ModoHistoria.gd").dar_espada_de_teste(prog)
	verificar(prog.espadas_compradas.count(id) == 1, "não duplica ao abrir de novo")
	for direcao in 4:
		await posicionar(1.35)
		var antes: float = boneco.health
		verificar(ex.pedir_ataque(direcao), "corte %d aceito" % direcao)
		var golpe = ex.golpe_atual
		var mais_a_frente := -9.0
		var rastro := 0
		while ex.atacando():
			await quadros(1)
			var ponta: Vector3 = arma.ponto(&"EspadaPonta")
			var rumo: Vector3 = ex.ator.base_do_corpo() * Vector3.FORWARD
			mais_a_frente = maxf(mais_a_frente, (ponta - jogador.global_position).dot(rumo))
			rastro = maxi(rastro, arma.get_node("EfeitosDeEsgrima")._amostras.size())
		await quadros(60)
		var dano := antes - float(boneco.health)
		verificar(golpe != null and golpe.clipe.contains("esgrima_") and dano > 0.0, "%s: acertou o alvo (dano %.1f)" % [golpe.nome, dano])
		verificar(mais_a_frente > 0.8, "%s: a ponta passa à frente do corpo (%.2f m)" % [golpe.nome, mais_a_frente])
		verificar(rastro > 3, "%s: rastro e arco nascem (%d amostras)" % [golpe.nome, rastro])
	await quadros(30)
	var mao: Node3D = jogador.get("_rig").item_handle
	verificar(mao.rotation.is_equal_approx(Vector3(PI, 0, 0)), "empunhadura volta ao repouso: " + str(mao.rotation))
	var tec: Node = arma.tecnicas
	verificar(tec.disponivel(), "técnicas disponíveis com a espada na mão")
	for slot in ["Z", "X", "C", "V"]:
		await posicionar(7.0 if slot == "V" else 4.0)
		jogador.energy = jogador.max_energy
		var antes: float = boneco.health
		var onde: Vector3 = jogador.global_position
		var pediu: bool = tec.usar(slot)
		if slot == "V":
			verificar(PresoNoCombo.preso(boneco) and PresoNoCombo.imune(jogador), "V: alvo preso e jogador imune durante o combo")
			await quadros(30)
			var vida_no_combo: float = jogador.health
			var lugar_do_preso: Vector3 = boneco.global_position
			jogador.take_damage(30.0, boneco.global_position)
			boneco.velocity = Vector3(8, 0, 0)
			await quadros(5)
			verificar(is_equal_approx(jogador.health, vida_no_combo), "V: golpe do inimigo não fere no meio do combo")
			verificar(boneco.global_position.distance_to(lugar_do_preso) < 0.05, "V: o alvo não se mexe")
		verificar(pediu and jogador.energy < jogador.max_energy, "%s: começou e gastou energia" % slot)
		verificar(not tec.usar(slot), "%s: não repete em recarga" % slot)
		await quadros(150)
		verificar(float(boneco.health) < antes, "%s: feriu o alvo (%.1f)" % [slot, antes - float(boneco.health)])
		if slot == "V":
			verificar(not PresoNoCombo.preso(boneco) and not PresoNoCombo.imune(jogador), "V: depois do combo os dois voltam ao normal")
			verificar(jogador.global_position.distance_to(onde) > 3.0, "V: avançou até o alvo (%.2f m)" % jogador.global_position.distance_to(onde))
	modo.set("mapa_forcado", "")
	modo.set("progresso_forcado", "")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PROGRESSO))
	print("=== esgrima: %d/%d ===" % [total - falhas, total])
	quit(1 if falhas else 0)

func posicionar(distancia: float) -> void:
	ex.cancelar(&"teste")
	boneco.combate_direcional.cancelar(&"teste")
	boneco.combate_direcional.baixar_guarda()
	boneco.global_position = Vector3(0, 0.8, -5)
	jogador.global_position = Vector3(0, 0.8, 0)
	jogador.velocity = Vector3.ZERO
	jogador._yaw = 0.0
	jogador._pitch = -0.15
	jogador.modelo_visual().rotation.y = 0.0
	await quadros(10)
	boneco.parar()
	boneco.global_position = Vector3(0, jogador.global_position.y, -distancia)
	boneco.encarar_yaw(PI)
	boneco.modelo_visual().rotation.y = PI
	await quadros(15)

func foto(nome: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(capturas.path_join(nome + ".png"))
	# Vista complementar: avalia a pega/trajectória sem o corpo encobrir a lâmina.
	if nome.begins_with("golpe"):
		var camera := Camera3D.new()
		current_scene.add_child(camera)
		camera.global_position = jogador.global_position + Vector3(3, 1.0, -2.8)
		camera.look_at(jogador.global_position + Vector3(0, 0.35, -0.5))
		camera.make_current()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(capturas.path_join(nome + "_lateral.png"))
		camera.clear_current(true)
		camera.queue_free()
