extends SceneTree
## Exercita o controlador real da história e os quatro efeitos contra alvos.
var jogador
var falhas := 0
var total := 0

class Alvo extends CharacterBody3D:
	var health := 1000.0
	var hits := 0
	var recebido := 0.0
	func _ready() -> void:
		add_to_group(AlvosDeGolpe.GRUPO)
		var hb := Node3D.new()
		hb.name = "Hurtbox"
		add_child(hb)
		var c := CollisionShape3D.new()
		var cap := CapsuleShape3D.new()
		cap.radius = 0.4
		cap.height = 1.7
		c.shape = cap
		hb.add_child(c)
	func take_damage(valor: float, _origem: Vector3, _empurrao: Vector3, _stun: float) -> void:
		hits += 1
		recebido += valor
		health -= valor

func _init() -> void:
	rodar.call_deferred()

func conferir(condicao: bool, mensagem: String) -> void:
	total += 1
	if not condicao:
		falhas += 1
	print(("PASS " if condicao else "FALHA ") + mensagem)

func quadros(n: int) -> void:
	for i in n:
		if is_instance_valid(jogador):
			jogador.capacidades.can_use_fruit = true
			jogador.max_energy = 4000.0
			jogador.energy = maxf(jogador.energy, 2000.0)
		await physics_frame
		await process_frame

func criar_alvo(p: Vector3) -> Alvo:
	var a := Alvo.new()
	current_scene.add_child(a)
	a.global_position = p
	return a

func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://gura_unreal_teste.json")
	root.get_node("GameFlow").start_story()
	await quadros(200)
	jogador = get_first_node_in_group("player")
	if not is_instance_valid(jogador):
		printerr("Jogador não carregou")
		quit(1)
		return
	physics_frame.connect(func() -> void:
		if is_instance_valid(jogador): jogador.capacidades.can_use_fruit = true)
	var prog = current_scene.get("progressao")
	prog.fruta = "gura_gura"
	prog.fruta_ativa = true
	prog.skills["fruta"] = maxi(1, int(prog.skills.get("fruta", 0)))
	prog.item_ativo = prog.NENHUM_ITEM
	modo.equipar_fruta(jogador, "gura_gura")
	await quadros(15)
	var c = jogador.get_node("FrutaMinePiece")
	var g = c.gura
	conferir(is_instance_valid(g), "Gura nova equipada na história")
	if not is_instance_valid(g):
		quit(1)
		return
	conferir(c.mapa_de_teclas() == GuraRegras.NUMERO, "quatro teclas diretas")
	conferir(c.estado_das_tecnicas().map(func(s): return s.nome) == ["Hakua", "Kaishin", "Shingen no Ichigeki", "Shima Yurashi"], "HUD com os quatro nomes")
	conferir(jogador.scale.is_equal_approx(Vector3.ONE), "corpo normal como no Unreal")
	var inicio: Vector3 = jogador.global_position
	var dir: Vector3 = g.direcao()
	for t: String in ["Z", "X", "C", "V"]:
		jogador.global_position = inicio
		jogador.velocity = Vector3.ZERO
		jogador.energy = 3000.0
		var grade: Node = null
		var c0 := Vector3i.ZERO
		if t == "V":
			grade = load("res://src/voxel/grade_voxel.gd").new()
			current_scene.add_child(grade)
			c0 = grade.celula_em(inicio)
			c0.y -= 1
			grade.preencher(c0 + Vector3i(-19, 0, -19), c0 + Vector3i(19, 0, 19), grade.PEDRA)
		var distancia := 9.0 if t == "Z" or t == "X" else 3.8
		var alvo := criar_alvo(inicio + dir * distancia)
		await quadros(5)
		var energia: float = jogador.energy
		c.usar_tecla(t, true)
		await quadros(5)
		conferir(g.segurando == t and g.paralisa() and is_instance_valid(g.efeito) and alvo.hits == 0, t + ": segura sem ferir")
		conferir(jogador.energy + 0.001 >= energia, t + ": não cobra na carga (regeneração pode aumentar)")
		await quadros(65)
		energia = jogador.energy
		c.usar_tecla(t, false)
		conferir(is_equal_approx(jogador.energy, energia - float(GuraRegras.CUSTO[t])), t + ": paga energia ao soltar")
		await quadros(100)
		conferir(g.segurando == "" and c.recarga_da_tecnica(GuraRegras.NUMERO[t]) > 0.0, t + ": solta e entra em recarga")
		conferir(alvo.hits > 0, t + ": atinge alvo (%d)" % alvo.hits)
		if t == "V":
			await quadros(450)
			conferir(alvo.recebido <= GuraRegras.V_TETO + 0.01 and alvo.hits > 1, "V: tiques e teto de dano respeitados")
			var restos := current_scene.get_children().filter(func(no): return no.get_script() != null and no.get_script().get_global_name() == "GuraEfeito" and no.tecla == "V")
			conferir(restos.is_empty(), "V: efeito termina após cinco segundos")
			var quebrados := 0
			for x in range(-19, 20):
				for z in range(-19, 20):
					if grade.obter(c0 + Vector3i(x, 0, z)) == grade.AR:
						quebrados += 1
			conferir(quebrados > 0 and quebrados <= GuraRegras.V_BLOCOS, "V: quebra blocos do chão com teto 24 (%d)" % quebrados)
			grade.queue_free()
		alvo.queue_free()
		await quadros(3)
	conferir(GuraRegras.no_leque(dir * 14.0, dir) and not GuraRegras.no_leque(-dir * 2.0, dir) and not GuraRegras.no_leque(dir * 16.0, dir), "leque frontal limitado a 15 m")
	c._recargas[GuraRegras.NUMERO["Z"]] = 0.0
	conferir(g.iniciar("Z"), "carga pode ser reiniciada")
	var carga = g.efeito
	g.cancelar()
	await quadros(2)
	conferir(g.segurando == "" and not is_instance_valid(carga), "cancelamento remove a carga e libera o corpo")
	# Efeitos de sensação (01/12/2026): só a lógica sem tela; o visual real é conferido em captura renderizada.
	conferir(ResourceLoader.exists(GuraTrinca.TEXTURA), "textura da trinca de tela existe")
	conferir(GuraTrinca.lancar(self, 1.0) == null, "trinca de tela não cria nada sem display (headless)")
	load("res://src/combat/gura/gura_tremor.gd").perto(self, Vector3.ZERO, 30.0, 0.1, 0.3)   # por load: referência estática compilaria o Player antes dos autoloads
	conferir(true, "tremor por proximidade é inócuo sem display")
	conferir(GuraVisual.centro_da_celula(Vector3i(2, 3, 4)).is_equal_approx(Vector3(2.5, 3.5, 4.5) * GradeVoxel.BLOCO), "centro da célula do bloco quebrado")
	var cor_areia := GuraVisual.cor_do_bloco(TiposDeBloco.valor(GradeVoxel.AREIA))
	var cor_pedra := GuraVisual.cor_do_bloco(TiposDeBloco.valor(GradeVoxel.PEDRA))
	conferir(not cor_areia.is_equal_approx(cor_pedra), "detrito herda a cor do tipo de bloco")
	for nome in ["gura_vidro", "gura_hakua", "gura_kaishin", "gura_shingen", "gura_shima", "gura_carga"]:
		conferir(ResourceLoader.exists(GuraVisual.SONS + nome + ".wav"), "som existe: " + nome)
	var script_gura = load("res://src/combat/gura/gura_gura.gd")   # por load: referência estática compilaria o Player antes dos autoloads
	var cargas: Dictionary = script_gura.POSE_CARGA
	var golpes: Dictionary = script_gura.POSE_GOLPE
	for t: String in ["Z", "X", "C", "V"]:
		conferir(GuraPoses.e_golpe(cargas[t]) and GuraPoses.e_golpe(golpes[t]), t + ": poses de carga e de golpe são desenhadas pelo animador")
	conferir(cargas["Z"] != cargas["X"] and cargas["X"] != cargas["C"], "Z, X e C têm poses de carga próprias")
	print("test_gura_unreal_jogo: %d verificações, %d falhas" % [total, falhas])
	quit(1 if falhas else 0)
