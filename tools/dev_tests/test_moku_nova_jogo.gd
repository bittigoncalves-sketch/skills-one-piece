extends SceneTree
## Moku Moku nova (kit canônico do Unreal, 02/12/2026): controlador real da história, as quatro técnicas contra alvos e a fumaça.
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

var manter_energia := true

func quadros(n: int) -> void:
	for i in n:
		if is_instance_valid(jogador):
			jogador.capacidades.can_use_fruit = true
			jogador.max_energy = 4000.0
			if manter_energia: jogador.energy = maxf(jogador.energy, 2000.0)
		await physics_frame
		await process_frame

func criar_alvo(p: Vector3) -> Alvo:
	var a := Alvo.new()
	current_scene.add_child(a)
	a.global_position = p
	return a

func efeitos(tecla: String) -> Array:
	return current_scene.get_children().filter(func(no): return no.get_script() != null and no.get_script().get_global_name() == "MokuEfeito" and no.tecla == tecla)

func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://moku_nova_teste.json")
	root.get_node("GameFlow").start_story()
	await quadros(200)
	jogador = get_first_node_in_group("player")
	if not is_instance_valid(jogador):
		printerr("Jogador não carregou")
		quit(1)
		return
	physics_frame.connect(func() -> void:
		if is_instance_valid(jogador): jogador.capacidades.can_use_fruit = true)
	var cat = load("res://src/combat/frutas_mine_piece/catalogo.gd")
	conferir(cat.atual("moku_moku_mine_piece") == "moku_moku", "save com a Moku antiga passa a ter a nova")
	conferir(not cat.ids().has("moku_moku_mine_piece"), "a Moku antiga saiu da loja")
	var prog = current_scene.get("progressao")
	prog.fruta = "moku_moku"
	prog.fruta_ativa = true
	prog.skills["fruta"] = maxi(1, int(prog.skills.get("fruta", 0)))
	prog.item_ativo = prog.NENHUM_ITEM
	modo.equipar_fruta(jogador, "moku_moku")
	await quadros(15)
	var c = jogador.get_node("FrutaMinePiece")
	var m = c.moku
	conferir(is_instance_valid(m), "Moku nova equipada na história")
	if not is_instance_valid(m):
		quit(1)
		return
	conferir(c.mapa_de_teclas() == MokuRegras.NUMERO, "quatro teclas diretas")
	conferir(c.estado_das_tecnicas().map(func(s): return s.nome) == ["White Blow", "White Snake", "White Launcher", "White Out", "Corpo de Fumaça"], "HUD com os quatro nomes + F")
	var inicio: Vector3 = jogador.global_position
	var dir: Vector3 = m.direcao()
	var plano := Vector3(dir.x, 0.0, dir.z).normalized()
	var lado := plano.cross(Vector3.UP).normalized()
	# Tremor de impacto (02/12): a câmera do rig sacode com ruído contínuo + coice e assenta sozinha.
	var rig = jogador._camera
	var TI = load("res://src/combat/tremor_de_impacto.gd")       # load(): citar a classe compila Player.gd antes dos autoloads
	var ME = load("res://src/combat/moku/moku_efeito.gd")
	rig.pedir_impacto(0.8, Vector2.RIGHT)
	var mexeu := 0.0
	for k in 12:
		await quadros(1)
		mexeu = maxf(mexeu, absf(jogador._cam.h_offset) + absf(jogador._cam.v_offset))
	conferir(mexeu > 0.05, "tremor: o impacto desloca a câmera (%.3f m)" % mexeu)
	await quadros(90)
	conferir(rig.trauma() == 0.0 and absf(jogador._cam.h_offset) < 0.02, "tremor: assenta sozinho em ~1 s (%.3f)" % absf(jogador._cam.h_offset))
	conferir(TI.forca_a(0.5, 0.0) > TI.forca_a(0.5, 14.0) and TI.forca_a(0.5, 30.0) == 0.0, "tremor: mais fraco longe, nada além de 28 m")
	var imp0: int = ME.impactos
	for t: String in ["Z", "X", "C", "V"]:
		jogador.global_position = inicio
		jogador.velocity = Vector3.ZERO
		jogador.energy = 3000.0
		await quadros(5)
		var alvo: Alvo = null
		if t == "Z": alvo = criar_alvo(inicio + plano * 8.0)
		elif t == "X": alvo = criar_alvo(inicio + plano * 8.0 + lado * 3.5)       # fora da linha reta: só a perseguição alcança
		elif t == "C": alvo = criar_alvo(inicio + plano * 5.0)
		var energia: float = jogador.energy
		c.usar_tecla(t, true)
		await quadros(5)
		conferir(m.segurando == t and m.paralisa(), t + ": segura (corpo preso)")
		await quadros(40)
		energia = jogador.energy
		var x0: Vector3 = jogador.global_position
		c.usar_tecla(t, false)
		conferir(is_equal_approx(jogador.energy, energia - float(MokuRegras.CUSTO[t])), t + ": paga energia ao soltar")
		await quadros(2)
		conferir(c.recarga_da_tecnica(MokuRegras.NUMERO[t]) > 0.0, t + ": entra em recarga")
		if t == "C":
			conferir(jogador.get_meta("moku_c_fumaca", false) and not jogador._char_model.visible, "C: o corpo vira fumaça no jato (modelo escondido)")
		if t == "V":
			var e = m.ultimo
			conferir(is_instance_valid(e) and e.tecla == "V", "V: a nuvem nasceu")
			if is_instance_valid(e):
				var centro: Vector3 = e.global_position
				var d := Vector3(centro.x - inicio.x, 0.0, centro.z - inicio.z).length()
				conferir(d >= MokuRegras.V_MIRA_MIN - 0.1 and d <= MokuRegras.V_MIRA_MAX + 0.1, "V: cai no chão mirado, entre 4 e 22 m (%.1f m)" % d)
				alvo = criar_alvo(centro + Vector3(3.0, 1.0, 0.0))
				var longe := criar_alvo(centro + Vector3(MokuRegras.V_RAIO + 6.0, 1.0, 0.0))
				var malha_dentro := MeshInstance3D.new()
				malha_dentro.mesh = BoxMesh.new()
				alvo.add_child(malha_dentro)
				var malha_fora := MeshInstance3D.new()
				malha_fora.mesh = BoxMesh.new()
				longe.add_child(malha_fora)
				await quadros(50)
				conferir(malha_dentro.material_overlay != null and malha_dentro.material_overlay.albedo_color.r > 0.9 and malha_dentro.material_overlay.albedo_color.b < 0.3, "V: quem está dentro fica AMARELO para o dono")
				conferir(malha_fora.material_overlay == null, "V: quem está fora não é realçado")
				var veu = load("res://src/combat/moku/moku_veu.gd").new()   # carregado em execução: citar a classe no topo compila Player.gd antes dos autoloads (FruitNet)
				root.add_child(veu)
				await quadros(1)
				var pos_antes: Vector3 = jogador.global_position
				jogador.global_position = Vector3(centro.x, jogador.global_position.y, centro.z)
				var f_dono: float = veu.alvo_da_forca()
				var dono_real = e.dono
				e.dono = null                            # como se a nuvem fosse de OUTRO jogador
				var f_cego: float = veu.alvo_da_forca()
				e.dono = dono_real
				jogador.global_position = pos_antes
				conferir(f_dono > 0.0 and f_dono <= veu.FORCA_V_DONO + 0.001, "V 2D: dentro da PRÓPRIA nuvem, véu leve (%.2f)" % f_dono)
				conferir(f_cego >= 0.8, "V 2D: dentro da nuvem de OUTRO, a tela fica quase branca (%.2f)" % f_cego)
				veu.queue_free()
				await quadros(int(MokuRegras.V_DURACAO * 60.0) + 40)
				conferir(alvo.hits > 1 and alvo.recebido <= MokuRegras.V_TETO + 0.01, "V: tiques dentro do teto (%d golpes, %.0f)" % [alvo.hits, alvo.recebido])
				conferir(longe.hits == 0, "V: quem está fora não apanha")
				conferir(efeitos("V").is_empty(), "V: a nuvem acaba em cinco segundos")
				conferir(malha_dentro.material_overlay == null, "V: o realce sai junto com a nuvem")
				longe.queue_free()
		else:
			await quadros(70)
			conferir(alvo.hits > 0, t + ": atinge alvo (%d)" % alvo.hits)
			if t == "X":
				conferir(bool(alvo.get_meta("imobilizado_mine_piece", false)) or alvo.hits > 0, "X: a serpente acertou fora da linha reta")
			if t == "C":
				var andou := Vector3(jogador.global_position.x - x0.x, 0.0, jogador.global_position.z - x0.z).length()
				conferir(andou > 5.0 and andou < 13.0, "C: o jato leva o corpo ~9 m (%.1f m)" % andou)
				conferir(not jogador.get_meta("moku_c_fumaca", false) and jogador._char_model.visible, "C: o corpo volta ao fim do jato")
		conferir(m.segurando == "" and not m.controla_movimento(), t + ": corpo livre depois")
		if is_instance_valid(alvo):
			alvo.queue_free()
		await quadros(10)
	conferir(efeitos("Z").is_empty() and efeitos("X").is_empty() and efeitos("C").is_empty(), "nenhum efeito fica para trás")
	conferir(ME.impactos - imp0 >= 4, "tremor: Z, X, C e V disparam impacto no contato (%d)" % (ME.impactos - imp0))
	# Z contra o terreno: o Z/X voa na horizontal (kit do Unreal), então o "solo" que ele encontra é parede/relevo — antes atravessava.
	var dz: Vector3 = c.moku.direcao()
	dz = Vector3(dz.x, 0, dz.z).normalized()
	var parede := StaticBody3D.new()
	parede.collision_layer = 1
	var cs := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(6, 6, 0.5)
	cs.shape = caixa
	parede.add_child(cs)
	current_scene.add_child(parede)
	parede.global_position = jogador.global_position + dz * 5.0 + Vector3.UP * 1.5
	parede.look_at(jogador.global_position + Vector3.UP * 1.5)
	await quadros(2)
	var e_solo = ME.criar(jogador, "Z", true, dz, jogador.global_position + Vector3.UP * 1.1)
	var imp1: int = ME.impactos
	await quadros(40)
	conferir(not is_instance_valid(e_solo) and ME.impactos > imp1, "Z bate no terreno (parede) em vez de atravessar e treme (impactos +%d)" % (ME.impactos - imp1))
	parede.queue_free()
	# ---- Z em 3D (09/12, relatório do dono: "Z não mira para cima e para baixo") — o punho segue a mira vertical ----
	var z_cima = ME.criar(jogador, "Z", true, (dz + Vector3.UP).normalized(), jogador.global_position + Vector3.UP * 1.1)
	conferir(is_instance_valid(z_cima) and z_cima.dir.y > 0.6, "Z 3D: mirando para cima o punho guarda a direção inclinada (dir.y %.2f)" % (z_cima.dir.y if is_instance_valid(z_cima) else 0.0))
	var z_baixo = ME.criar(jogador, "Z", true, (dz + Vector3.DOWN).normalized(), jogador.global_position + Vector3.UP * 1.1)
	conferir(is_instance_valid(z_baixo) and z_baixo.dir.y < -0.6, "Z 3D: mirando para baixo o punho guarda a direção inclinada (dir.y %.2f)" % (z_baixo.dir.y if is_instance_valid(z_baixo) else 0.0))
	var y_z0: float = z_cima.global_position.y if is_instance_valid(z_cima) else 0.0
	await quadros(8)
	conferir(is_instance_valid(z_cima) and z_cima.global_position.y > y_z0 + 1.0, "Z 3D: o punho SOBE de fato (+%.1f m)" % ((z_cima.global_position.y - y_z0) if is_instance_valid(z_cima) else 0.0))
	for ez in [z_cima, z_baixo]:
		if is_instance_valid(ez):
			ez.queue_free()
	await quadros(2)
	# ---- C em 3D (02/12, pedido do dono: luta aérea) — segue a mira em qualquer direção, sem atravessar o chão ----
	var vj := MokuRegras.velocidade_do_jato(Vector3.UP, false)
	conferir(vj.y > MokuRegras.C_VELOCIDADE - 0.1, "C 3D: no ar, mirando para cima, o jato sobe com a velocidade cheia (%.1f)" % vj.y)
	var vb := MokuRegras.velocidade_do_jato((dz + Vector3.DOWN).normalized(), true)
	conferir(vb.y >= 0.0 and Vector3(vb.x, 0, vb.z).length() > MokuRegras.C_VELOCIDADE - 0.1, "C 3D: no chão, mirando para baixo, desliza rente ao solo (y %.1f, plano %.1f)" % [vb.y, Vector3(vb.x, 0, vb.z).length()])
	conferir(MokuRegras.velocidade_do_jato(Vector3.DOWN, true) == Vector3.ZERO, "C 3D: reto para o chão, parado no chão: não afunda")
	await quadros(40)
	jogador.global_position = inicio
	jogador.velocity = Vector3.ZERO
	await quadros(10)
	var y0: float = jogador.global_position.y
	var e_cima = m._lancar("C", jogador, (dz + Vector3.UP).normalized(), jogador.global_position + Vector3.UP * 0.9, true)
	conferir(is_instance_valid(e_cima) and e_cima.dir.y > 0.6, "C 3D: o efeito guarda a direção inclinada (dir.y %.2f)" % (e_cima.dir.y if is_instance_valid(e_cima) else 0.0))
	var subiu := 0.0
	for k in 20:
		await physics_frame
		subiu = maxf(subiu, jogador.global_position.y - y0)
	conferir(subiu > 3.0, "C 3D: mirando 45° para cima o corpo sobe (%.1f m)" % subiu)
	await quadros(120)
	jogador.global_position = inicio
	jogador.velocity = Vector3.ZERO
	await quadros(10)
	y0 = jogador.global_position.y
	m._lancar("C", jogador, (dz + Vector3.DOWN * 2.0).normalized(), jogador.global_position + Vector3.UP * 0.9, true)
	var menor := 0.0
	var andou_b := 0.0
	var x_b: Vector3 = jogador.global_position
	for k in 20:
		await physics_frame
		menor = minf(menor, jogador.global_position.y - y0)
		andou_b = maxf(andou_b, Vector3(jogador.global_position.x - x_b.x, 0, jogador.global_position.z - x_b.z).length())
	conferir(menor > -0.15 and andou_b > 4.0, "C 3D: mirando para o chão não atravessa (desceu %.2f m) e desliza (%.1f m)" % [menor, andou_b])
	await quadros(60)
	# ---- F: Corpo de Fumaça (voo livre) ----
	manter_energia = false
	jogador.global_position = inicio
	jogador.energy = 3000.0
	await quadros(10)
	var e0: float = jogador.energy
	c.usar_tecla("F", true)
	await quadros(2)
	conferir(m.corpo.ativo and bool(jogador.get_meta("moku_corpo_de_fumaca", false)), "F: o corpo vira fumaça")
	conferir(e0 - jogador.energy >= MokuRegras.F_CUSTO - 1.0, "F: paga para entrar (%.1f)" % (e0 - jogador.energy))
	conferir(not jogador._char_model.visible, "F: o modelo some (só a fumaça)")
	var veu_f = load("res://src/combat/moku/moku_veu.gd").new()
	root.add_child(veu_f)
	await quadros(1)
	conferir(is_equal_approx(veu_f.alvo_da_forca(), veu_f.FORCA_F), "F 2D: véu de fumaça nas bordas da MINHA tela (%.2f)" % veu_f.alvo_da_forca())
	veu_f.queue_free()
	conferir(c.controla_movimento(), "F: a fruta controla o movimento (voo)")
	var q := MoveFrame.new()
	q.espaco_segurado = true
	var v := Vector3.ZERO
	for i in 30:
		v = m.velocidade(Vector3.ZERO, 1.0 / 60.0, q)
	conferir(v.y > 5.0, "F: Espaço sobe sem gravidade (%.1f m/s)" % v.y)
	q.espaco_segurado = false
	q.f = 1.0
	for i in 60:
		v = m.velocidade(Vector3.ZERO, 1.0 / 60.0, q)
	conferir(v.length() > MokuRegras.F_VELOCIDADE * 0.9, "F: voa para onde mira (%.1f m/s)" % v.length())
	var e1: float = jogador.energy
	await quadros(60)
	conferir(e1 - jogador.energy > MokuRegras.F_DRENO * 0.6, "F: gasta energia voando (%.1f em 1 s)" % (e1 - jogador.energy))
	var vida0: float = jogador.health
	jogador.take_damage(2.0, jogador.global_position + Vector3.FORWARD, Vector3.ZERO, 0.0)
	conferir(jogador.health < vida0, "F: sem intangibilidade — a fumaça ainda apanha")
	c.usar_tecla("Z", true)
	await quadros(3)
	conferir(not m.corpo.ativo and jogador._char_model.visible, "F: usar técnica desfaz a forma")
	c.usar_tecla("Z", false)
	await quadros(40)
	conferir(c.recarga_da_tecnica(MokuRegras.F_NUMERO) > 0.0, "F: recarga depois de sair")
	await quadros(int(MokuRegras.F_RECARGA * 60.0) + 10)
	jogador.energy = 3000.0
	c.usar_tecla("F", true)
	await quadros(2)
	c.usar_tecla("F", true)
	await quadros(2)
	conferir(not m.corpo.ativo, "F de novo: sai da forma")
	jogador.energy = 3000.0
	await quadros(int(MokuRegras.F_RECARGA * 60.0) + 10)
	c.usar_tecla("F", true)
	await quadros(2)
	jogador.energy = 1.0
	await quadros(20)
	conferir(not m.corpo.ativo, "F: sem energia, volta ao corpo")
	manter_energia = true
	await quadros(int(MokuRegras.F_RECARGA * 60.0) + 10)
	c.usar_tecla("F", true)
	await quadros(int(MokuRegras.F_DURACAO * 30.0))
	conferir(m.corpo.ativo and m.corpo.restante > 0.0, "F: no meio do tempo ainda voa (%.1f s restantes)" % m.corpo.restante)
	await quadros(int(MokuRegras.F_DURACAO * 30.0) + 20)
	conferir(not m.corpo.ativo, "F: o tempo acaba e volta ao corpo (limite de %.0f s)" % MokuRegras.F_DURACAO)
	print("RESULTADO %d/%d" % [total - falhas, total])
	quit(1 if falhas > 0 else 0)
