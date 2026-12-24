extends SceneTree
## Golpes próprios das frutas (13/12/2026): os critérios de aceite do plano do Codex (docs/PLANO_MECANICAS_FRUTAS_CODEX.md), golpe a golpe.
##   godot --headless --path . --script tools/dev_tests/test_golpes_proprios.gd      (SOP_FRUTAS="aro_aro" testa só ela)
var total := 0
var falhas := 0
var jogador
var modo
var c: Node                    # ControladorFrutaDoMod
var s: Node                    # AkumaNativa
var base := Vector3.ZERO      # o jogador (centro da cápsula)
var solo := Vector3.ZERO      # o chão sob ele: alvos e paredes partem daqui
var d := Vector3.FORWARD
var lado := Vector3.RIGHT
var Golpes: GDScript           # carregados em jogo: citar pelo tipo puxa Player.gd na compilação do --script
var Base: GDScript
var fator := 1.0               # quanto o dano bruto vira no alvo (campanha ×0,5 e nível)
var alvos_criados: Array = []


class Alvo extends CharacterBody3D:
	var health := 5000.0
	var hits := 0
	var recebido := 0.0
	var parado := true
	func nome_de_exibicao() -> String:          # a barra de chefe pergunta o nome quando o teste o põe no grupo `chefes`
		return "Alvo"
	func _ready() -> void:
		add_to_group(AlvosDeGolpe.GRUPO)
		collision_layer = 1
		collision_mask = 1
		var col := CollisionShape3D.new()
		var cap := CapsuleShape3D.new()
		cap.radius = 0.4
		cap.height = 1.7
		col.shape = cap
		add_child(col)
		var hb := Node3D.new()
		hb.name = "Hurtbox"
		add_child(hb)
		var c2 := CollisionShape3D.new()
		c2.shape = cap
		hb.add_child(c2)
	func _physics_process(dt: float) -> void:
		if parado:
			return
		velocity.y -= 25.0 * dt
		velocity.x *= 0.92
		velocity.z *= 0.92
		move_and_slide()
	func vivo() -> bool:               # a barra de chefes pergunta isto a quem está no grupo "chefes"
		return true
	func take_damage(valor: float, _o: Vector3, _r: Vector3, _st: float) -> void:
		hits += 1
		recebido += valor
		health -= valor


func _init() -> void:
	rodar.call_deferred()


func ok(valor: bool, texto: String) -> void:
	total += 1
	if not valor:
		falhas += 1
	print(("PASS " if valor else "FALHA ") + texto)


func quadros(n: int) -> void:
	for i in n:
		if is_instance_valid(jogador):
			jogador.capacidades.can_use_fruit = true
			jogador.max_energy = 4000.0
			jogador.energy = maxf(jogador.energy, 2000.0)
		await physics_frame


## Espera `seg` de jogo (ticks de física).
func esperar(seg: float) -> void:
	await quadros(int(ceil(seg * Engine.physics_ticks_per_second)))


## Alvo a `frente` m à frente e `aside` m ao lado, no chão (centro 0,85 m acima dos pés).
func alvo(frente: float, aside := 0.0, altura := 0.0) -> Alvo:
	var a := Alvo.new()
	current_scene.add_child(a)
	a.global_position = solo + d * frente + lado * aside + Vector3.UP * (0.87 + altura)
	alvos_criados.append(a)
	return a


func parede(frente: float) -> StaticBody3D:
	var p := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var caixa := BoxShape3D.new()
	caixa.size = Vector3(8.0, 5.0, 0.3)
	col.shape = caixa
	p.add_child(col)
	current_scene.add_child(p)
	p.global_transform = Transform3D(Basis.looking_at(d, Vector3.UP), solo + d * frente + Vector3.UP * 2.0)
	alvos_criados.append(p)
	return p


## Quanto ao lado do corpo cai a mira (a câmera é sobre o ombro): alvo de tiro vai AQUI, não em frente ao peito.
func mira_ao_lado(frente: float) -> float:
	var p: Vector3 = s.ponto_mirado()
	var na_frente := (p - base).dot(d)
	return (p - base).dot(lado) * clampf(frente / maxf(na_frente, 1.0), 0.0, 1.0)


## Volta o jogador ao ponto de partida, sem golpe vivo, alvo ou recarga.
func preparar() -> void:
	s.cancelar()
	await quadros(3)
	ok(partes_ocultas().is_empty(), "nenhuma parte humana fica escondida depois do golpe (%s)" % str(partes_ocultas()))
	for a in alvos_criados:
		if is_instance_valid(a):
			a.queue_free()
	alvos_criados.clear()
	c._recargas.clear()
	jogador.global_position = base
	jogador.velocity = Vector3.ZERO
	await quadros(20)
	for i in 600:                                   # um golpe levado na checagem anterior atordoa: espera o corpo ficar livre
		if jogador.corpo_livre_para_golpe():
			break
		await quadros(1)
	jogador.global_position = base
	jogador.velocity = Vector3.ZERO
	await quadros(5)
	c._recargas.clear()


## Malhas do corpo humano escondidas por transformação (nome do nó do rig que as segura), sem repetir.
func partes_ocultas() -> Array:
	var nomes := []
	for m: MeshInstance3D in (jogador.get("_char_model") as Node3D).find_children("*", "MeshInstance3D", true, false):
		if not m.visible and m.has_meta("forma_zoan_oculta"):
			var nome := str(m.get_parent().name)
			if not nomes.has(nome):
				nomes.append(nome)
	return nomes


## Cada golpe zoan veste as partes da forma (nunca peças à parte) e só então esconde a parte humana correspondente.
func testar_transformacao_parcial() -> void:
	var forma: GDScript = load("res://src/minecraft/forma_zoan.gd")
	var golpe := Node3D.new()
	jogador.get_parent().add_child(golpe)
	forma.parcial(golpe, jogador, "neko_neko_leopard", ["RightArm"])
	ok(partes_ocultas().has("UpperArm_R") and partes_ocultas().has("Hand_R"), "o braço direito humano sai inteiro, até a mão")
	ok(not partes_ocultas().has("UpperArm_L") and not partes_ocultas().has("Head"), "o resto continua humano")
	var outro := Node3D.new()
	jogador.get_parent().add_child(outro)
	forma.parcial(outro, jogador, "neko_neko_leopard", ["RightArm"])
	golpe.free()
	ok(partes_ocultas().has("UpperArm_R"), "duas transformações no mesmo braço: a primeira acabar não o devolve")
	outro.free()
	ok(partes_ocultas().is_empty(), "o braço volta quando a última acaba")
	for caso: Array in [["ryu_ryu_pteranodon", ["UpperArm_R", "UpperArm_L"], ["Head", "Thigh_R"]], ["batto_batto", [], ["Head", "UpperArm_R"]],
			["ryu_ryu_pachycephalosaurus", ["Thigh_R", "Thigh_L"], ["Head", "UpperArm_R"]],
			["tori_tori_phoenix", ["Thigh_R", "Thigh_L"], ["Head", "UpperArm_R"]], ["supa_supa", ["UpperArm_R", "Thigh_L"], ["Head"]]]:
		forma.aplicar(jogador, caso[0], 1)
		var ocultas := partes_ocultas()
		ok((jogador.get("_char_model") as Node3D).visible, "%s transformado: o corpo humano continua sob a forma" % caso[0])
		for nome: String in caso[1]:
			ok(ocultas.has(nome), "%s: %s é substituído" % [caso[0], nome])
		for nome: String in caso[2]:
			ok(not ocultas.has(nome), "%s: %s continua humano" % [caso[0], nome])
		forma.aplicar(jogador, caso[0], 0)
		ok(partes_ocultas().is_empty(), "%s: voltar ao normal devolve tudo" % caso[0])


## Os dois lobos usam os quatro tipos fixos: cada tecla também veste partes da própria forma e devolve depois.
func testar_transformacao_dos_lobos() -> void:
	for lobo: String in ["inu_inu_wolf", "inu_inu_okuchi_no_makami"]:
		await equipar(lobo)
		for t: String in ["Z", "X", "C", "V"]:
			await preparar()
			ok(usar(t), "%s %s: o golpe sai" % [lobo, t])
			await quadros(5)
			var ocultas := partes_ocultas()
			ok(ocultas.has("Head") or ocultas.has("UpperArm_R"), "%s %s: a parte transformada substitui a humana (%s)" % [lobo, t, str(ocultas)])
			await esperar(2.0)
			ok(partes_ocultas().is_empty(), "%s %s: a parte humana volta" % [lobo, t])


## Um TOQUE na tecla (aperta e solta); golpes de segurar são soltos pelo próprio teste.
func usar(t: String) -> bool:
	jogador.energy = 3000.0
	var foi: bool = s.iniciar(t)
	if foi and not AkumaRegras.golpe(s.fruta_id, t).get("segurar", false):
		s.soltar(t)
	return foi


func dano(a: Alvo, bruto: float, texto: String) -> void:
	ok(absf(a.recebido - bruto * fator) < 0.6, "%s (esperado %.0f, veio %.1f em %d acertos)" % [texto, bruto * fator, a.recebido, a.hits])


func equipar(id: String) -> void:
	var prog = current_scene.get("progressao")
	prog.fruta = id
	prog.fruta_ativa = true
	prog.skills["fruta"] = maxi(1, int(prog.skills.get("fruta", 0)))
	prog.item_ativo = prog.NENHUM_ITEM
	modo.equipar_fruta(jogador, id)
	await quadros(15)
	c = jogador.get_node("FrutaMinePiece")
	s = c.akuma


func rodar() -> void:
	var t0 := Time.get_ticks_msec()
	modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://golpes_proprios_teste.json")
	root.get_node("GameFlow").start_story()
	Golpes = load("res://src/combat/akumas/golpes/registro.gd")
	Base = load("res://src/combat/akumas/golpes/golpe_base.gd")
	await quadros(200)
	jogador = get_first_node_in_group("player")
	physics_frame.connect(func() -> void:
		if is_instance_valid(jogador):
			jogador.capacidades.can_use_fruit = true)
	var avancos = McEntidade.de(jogador).conquistas_do_jogador()
	for def in McConquistas.definicoes().values():
		if def != null:
			for criterio in def.criterios:
				avancos.award(def, criterio)
	jogador.set_meta("damage_immune", true)
	DanoDaHistoria.ligar_para(true)

	await equipar("neko_neko_leopard")
	testar_transformacao_parcial()

	var so := OS.get_environment("SOP_FRUTAS")
	var primeira := true
	for f in AkumaRegras.FRUTAS + Array(load("res://src/combat/akumas/stands/guardiao_de_stand.gd").DESCANSO.keys(), TYPE_STRING, "", null):          # os Stands não são frutas do mod
		if str(AkumaRegras.golpe(f, "Z").get("tipo", "")) != "golpe" or (so != "" and not (f in so)):
			continue
		if not has_method("testar_" + f):          # frutas do Codex, Mochi, Mero e o Stand têm teste próprio em outro arquivo
			print("NOTA %s: sem bloco aqui" % f)
			continue
		await equipar(f)
		ok(s != null and s.fruta_id == f, "%s: módulo nativo" % f)
		if primeira:
			primeira = false
			jogador.global_position = Vector3(0.0, 1.6, -24.0)
			for i in 240:
				if jogador.is_on_floor():
					break
				await quadros(1)
			await quadros(10)
			base = jogador.global_position
			solo = c.pe()
		d = s._horizontal()
		lado = Vector3(-d.z, 0.0, d.x)
		var teclas: Array = AkumaRegras.GOLPES[f].keys().filter(func(k: String) -> bool: return k != "M1")          # o clique não ocupa tecla nem HUD
		var mapa: Dictionary = c.mapa_de_teclas()
		var hud: Array = c.estado_das_tecnicas()
		ok(mapa.keys().filter(func(k) -> bool: return str(k) != "M1").size() == teclas.size() and teclas.all(func(t: String) -> bool: return mapa.has(t)), "%s: só as teclas que a fruta tem (%s)" % [f, ", ".join(teclas)])
		ok(hud.size() == teclas.size(), "%s: HUD com %d golpes" % [f, teclas.size()])
		await preparar()
		var a := alvo(1.2)
		await quadros(2)
		usar("Z")
		await esperar(2.5)
		fator = 0.5
		for t: String in teclas:
			await preparar()
			ok(Golpes.call("novo", f, t) != null, "%s %s: tem classe própria" % [f, t])
		await call("testar_" + f)
		await preparar()
		ok(get_nodes_in_group("golpe_de_akuma").is_empty(), "%s: nenhum golpe sobra na cena (%d)" % [f, get_nodes_in_group("golpe_de_akuma").size()])
	# As poses saem em radianos (graus crus giravam o corpo várias voltas: achado nas fotos, 13/12).
	var poses: GDScript = load("res://src/anim/AkumaPoses.gd")
	var maior := 0.0
	for nome: String in poses.POSES:
		for v: Vector3 in poses.amostra(nome, 0.3, 0.6, 0.3).values():
			maior = maxf(maior, maxf(absf(v.x), maxf(absf(v.y), absf(v.z))))
	ok(maior > 0.5 and maior <= PI + 0.01, "poses dos golpes em radianos (maior ângulo %.2f)" % maior)
	if so == "":
		await testar_transformacao_dos_lobos()         # depois do laço: `preparar` usa a base que ele define
	print("test_golpes_proprios: %d verificações, %d falhas" % [total, falhas])
	quit(1 if falhas > 0 else 0)


# ====================================================================================================== ARO
func testar_aro_aro() -> void:
	await preparar()
	var na_mira := mira_ao_lado(6.0)
	var a := alvo(6.0, na_mira)
	var ao_lado := alvo(6.0, na_mira - 1.5)
	await quadros(2)
	ok(usar("Z"), "Aro Z: dispara")
	s.soltar("Z")                                     # toque: reta
	ok(not s.iniciar("X"), "Aro Z: a recuperação impede outra técnica")
	await esperar(1.5)
	dano(a, 100.0, "Aro Z: 1 acerto de 100 no alvo a 6 m")
	ok(a.hits == 1 and ao_lado.hits == 0, "Aro Z: um acerto só, e o alvo ao lado não leva nada (%d, %d)" % [a.hits, ao_lado.hits])
	await preparar()
	parede(4.0)
	a = alvo(9.0)
	await quadros(2)
	usar("Z")
	s.soltar("Z")
	await esperar(1.5)
	ok(a.hits == 0, "Aro Z: a parede corta o caminho (%d)" % a.hits)
	await preparar()
	a = alvo(3.5)
	await quadros(2)
	usar("X")
	await esperar(0.6)
	ok(usar("X"), "Aro X: a repetição dentro da janela é aceita")
	ok(not usar("X"), "Aro X: não há terceira seta")
	await esperar(1.2)
	dano(a, 180.0, "Aro X: 70 + 110 no cruzamento das duas setas")
	ok(a.hits == 2, "Aro X: dois acertos separados (%d)" % a.hits)
	await preparar()
	a = alvo(3.5)
	await quadros(2)
	usar("X")
	await esperar(1.6)
	dano(a, 70.0, "Aro X sem repetir: só a primeira seta")


# ====================================================================================================== SUPA
func testar_supa_supa() -> void:
	await preparar()
	var fila: Array = [alvo(4.0), alvo(7.0), alvo(10.0)]
	var quarto := alvo(12.5)
	var fora := alvo(5.0, 1.2)
	await quadros(2)
	ok(usar("Z"), "Supa Z: dispara")
	await esperar(1.4)
	for x: Alvo in fila:
		dano(x, 90.0, "Supa Z: cada um dos três em linha leva 90")
	ok(quarto.hits == 0 and fora.hits == 0, "Supa Z: o quarto e o do lado não levam (%d, %d)" % [quarto.hits, fora.hits])
	await preparar()
	parede(6.0)
	var atras := alvo(8.0)
	await quadros(2)
	usar("Z")
	await esperar(1.4)
	ok(atras.hits == 0, "Supa Z: a parede protege quem está atrás")
	await preparar()
	var no_caminho := alvo(3.0, 0.7)
	await quadros(2)
	ok(usar("X"), "Supa X: dispara no chão")
	await esperar(1.0)
	s.soltar("X")
	await esperar(0.6)
	var andou: float = (jogador.global_position - base).dot(d)
	ok(andou > 7.0 and andou < 11.0, "Supa X: patinou %.1f m" % andou)
	dano(no_caminho, 105.0, "Supa X: 105 uma vez só em quem estava no caminho")
	ok(not s.controla_movimento() and jogador.corpo_livre_para_golpe(), "Supa X: o controle volta ao jogador")
	await preparar()
	var perto := alvo(2.0)
	var longe := alvo(4.2)
	var costas := alvo(-2.0)
	await quadros(2)
	ok(usar("C"), "Supa C: dispara")
	await esperar(1.2)
	dano(perto, 150.0, "Supa C: centro do cone 150")
	dano(longe, 70.0, "Supa C: fio axial 70")
	ok(costas.hits == 0, "Supa C: nada atrás")
	await preparar()
	var centro := alvo(5.0)
	var tras := alvo(-3.0)
	var de_lado := alvo(3.0, 3.2)
	await quadros(2)
	ok(usar("V"), "Supa V: dispara")
	await esperar(0.6)
	dano(centro, 95.0, "Supa V: primeiro plano")
	await esperar(1.0)
	dano(centro, 190.0, "Supa V: segundo plano")
	ok(tras.hits == 0 and de_lado.hits == 0, "Supa V: não é área circular (%d, %d)" % [tras.hits, de_lado.hits])


# BATTO: o kit atual (Z/X/C/F do Codex, 18/12/2026) é conferido em `test_frutas_codex.gd`; o bloco do kit antigo (V e B) saiu em 23/12/2026.

# ====================================================================================================== IMU e ZOANS
## Recomeça, monta os alvos pedidos ([frente, lado, altura]) e devolve a lista.
func cena(postos: Array) -> Array:
	await preparar()
	var saida: Array = []
	for p in postos:
		saida.append(alvo(p[0], p[1] if p.size() > 1 else 0.0, p[2] if p.size() > 2 else 0.0))
	await quadros(2)
	return saida


## Aperta, segura `seg` e solta.
func segurar_por(t: String, seg: float) -> void:
	usar(t)
	await esperar(seg)
	s.soltar(t)


func sem_mira(frente: float) -> Array:
	return [frente, mira_ao_lado(frente)]


func testar_imu() -> void:          # 23/12/2026: kit rápido, de longe e com perseguição
	var v := await cena([sem_mira(6.0), sem_mira(20.0)])
	await segurar_por("Z", 1.1)
	await esperar(1.2)
	dano(v[0], 220.0, "Imu Z cheia: primeiro 220")
	ok(v[0].hits == 1 and v[1].hits <= 1, "Imu Z: a retração não repete (%d, %d)" % [v[0].hits, v[1].hits])
	v = await cena([[12.0, 1.0]])
	await segurar_por("Z", 0.05)
	await esperar(1.4)
	ok(v[0].hits == 1, "Imu Z em toque: mira sozinha e chega a 12 m (%d)" % v[0].hits)
	v = await cena([[8.0]])
	parede(4.0)
	await quadros(2)
	await segurar_por("Z", 1.1)
	await esperar(1.2)
	ok(v[0].hits == 0, "Imu Z: o muro interrompe a ponta")
	# X: cinco setas num alvo que corre para o lado
	v = await cena([[25.0, 0.0]])
	usar("X")
	for i in 90:
		v[0].global_position += lado * 5.0 / 60.0
		await quadros(1)
	ok(v[0].hits >= 4, "Imu X: as setas perseguem quem corre a 5 m/s, de 25 m (%d de 5)" % v[0].hits)
	# C: o círculo segue e prende
	v = await cena([[20.0, 1.0]])
	usar("C")
	for i in 40:
		v[0].global_position += lado * 5.0 / 60.0
		await quadros(1)
	await esperar(0.2)
	dano(v[0], 110.0, "Imu C: segue o alvo e as lanças sobem nele")
	ok(PresoNoCombo.preso(v[0]), "Imu C: prende")
	await esperar(1.6)
	ok(not PresoNoCombo.preso(v[0]), "Imu C: solta sozinho")
	# V: o facho caminha atrás do alvo e termina em explosão
	v = await cena([[30.0], [30.0, 20.0]])
	usar("V")
	for i in 200:
		v[0].global_position += lado * 3.0 / 60.0
		await quadros(1)
	ok(v[0].hits >= 15 and v[0].recebido > 200.0 * fator, "Imu V: o facho persegue a 30 m (%d acertos, %.0f)" % [v[0].hits, v[0].recebido])
	ok(v[1].hits == 0, "Imu V: quem está a 20 m do alvo não leva")
	# F: três sombras em três alvos; possui e drena
	v = await cena([[14.0], [14.0, 4.0], [14.0, -4.0]])
	usar("F")
	await esperar(1.3)
	var presos := 0
	for a in v:
		presos += int(PresoNoCombo.preso(a))
	ok(presos == 3, "Imu F: possui quem as sombras alcançam (%d de 3)" % presos)
	await esperar(2.8)
	dano(v[0], 65.0, "Imu F: 20 + 5 x 9")
	for a in v:
		ok(not PresoNoCombo.preso(a), "Imu F: ninguém sobra preso")
	await esperar(0.6)
	ok(get_nodes_in_group("golpe_de_akuma").is_empty(), "Imu: nenhum golpe sobra na cena")


func testar_neko_neko_leopard() -> void:
	var v := await cena([[1.5]])
	ok(usar("Z"), "Leopard Z: dispara")
	await esperar(1.8)
	dano(v[0], 86.0, "Leopard Z: 70 + 8 + 8")
	v = await cena([[5.0, 0.0, 1.0], [5.0, 1.3]])
	usar("X")
	await esperar(1.2)
	dano(v[0], 100.0, "Leopard X: crescente vertical pega alvo mais alto")
	ok(v[1].hits == 0, "Leopard X: 1,3 m ao lado não leva (%d)" % v[1].hits)
	v = await cena([[8.0], [8.0, 2.0], [8.0, -2.0], [-3.0]])
	usar("C")
	await esperar(2.0)
	for i in 3:
		dano(v[i], 160.0, "Leopard C: ave de 6 m, alvo %d com 160 uma vez" % i)
	ok(v[3].hits == 0, "Leopard C: nada atrás")
	v = await cena([[1.4]])
	await segurar_por("V", 0.05)
	await esperar(1.2)
	dano(v[0], 130.0, "Leopard V mínima: 130")
	v = await cena([[1.4]])
	await segurar_por("V", 0.8)
	await esperar(1.2)
	dano(v[0], 180.0, "Leopard V cheia: 180")
	v = await cena([[3.4]])
	await segurar_por("V", 0.8)
	await esperar(1.2)
	ok(v[0].hits == 1, "Leopard V: a 3,4 m (alcance do clique) acerta")
	v = await cena([[1.0], [5.0]])
	ok(usar("B"), "Leopard B: dispara")
	await esperar(1.8)
	dano(v[0], 260.0, "Leopard B: 260 uma vez")
	ok(v[1].hits == 0, "Leopard B: os anéis de trás não ferem (%d)" % v[1].hits)


func testar_neko_neko_sabertiger() -> void:
	var v := await cena([[1.5]])
	usar("Z")
	await esperar(1.2)
	dano(v[0], 80.0, "Saber Z: 80 uma vez")
	var recuo: float = (base - jogador.global_position).dot(d)
	ok(recuo > 0.4 and recuo < 1.3, "Saber Z: recua perto de 0,8 m (%.2f)" % recuo)
	v = await cena([[1.6]])
	await segurar_por("X", 1.3)
	await esperar(0.8)
	dano(v[0], 24.0 * v[0].hits, "Saber X: 24 por acerto")
	ok(v[0].hits >= 6, "Saber X: seis acertos ou mais, a tecla presa repete (%d)" % v[0].hits)
	v = await cena([[1.6]])
	await segurar_por("X", 0.40)
	await esperar(1.0)
	ok(v[0].hits == 2, "Saber X: soltar em 0,40 limita a dois (%d)" % v[0].hits)
	v = await cena([sem_mira(5.0), [5.0, mira_ao_lado(5.0) - 2.0]])
	usar("C")
	await esperar(1.6)
	dano(v[0], 130.0, "Saber C: 130 num evento só")
	ok(v[1].hits == 0, "Saber C: quem está ao lado não leva")
	v = await cena([[4.0], [6.0]])
	usar("V")
	await esperar(1.8)
	dano(v[0], 190.0, "Saber V: bote 190")
	ok(v[1].hits == 0, "Saber V: o primeiro encerra o bote")
	ok(not jogador.has_meta("reducao_de_golpe"), "Saber V: a resistência acaba junto")


func testar_uo_uo_seiryu() -> void:
	var v := await cena([[2.5], [-2.0]])
	usar("Z")
	await esperar(1.4)
	dano(v[0], 155.0, "Uo Z: 155 uma vez")
	ok(v[1].hits == 0, "Uo Z: atrás não leva")
	ok((jogador.global_position - base).dot(d) < 3.6, "Uo Z: avança no máximo 3 m")
	v = await cena([[5.0], [8.0], [11.0], [14.0]])
	usar("X")
	await esperar(1.9)
	for i in 3:
		dano(v[i], 135.0, "Uo X: alvo %d da linha" % i)
	ok(v[3].hits == 0, "Uo X: atravessa só três")
	v = await cena([[2.6]])
	usar("C")
	await esperar(2.6)
	ok(v[0].hits >= 1 and v[0].hits <= 3, "Uo C: de 1 a 3 lâminas no alvo próximo (%d, %.0f)" % [v[0].hits, v[0].recebido])
	v = await cena([sem_mira(5.0)])
	await segurar_por("V", 2.2)
	await esperar(0.8)
	dano(v[0], 35.0 * v[0].hits, "Uo V: 35 por tique")
	ok(v[0].hits >= 6, "Uo V: seis tiques ou mais, a tecla presa repete (%d)" % v[0].hits)
	v = await cena([sem_mira(5.0)])
	await segurar_por("V", 0.2)
	await esperar(1.8)
	dano(v[0], 35.0, "Uo V em toque: um tique")
	v = await cena([sem_mira(10.0)])
	parede(7.0)
	await quadros(2)
	await segurar_por("V", 2.2)
	await esperar(0.8)
	ok(v[0].hits == 0, "Uo V: o muro protege")
	await preparar()
	var chao_mira: Vector3 = s.ponto_mirado()
	var dist := minf((chao_mira - base).dot(d), 7.0)
	var sob := alvo(dist, mira_ao_lado(dist))
	await quadros(2)
	ok(usar("B"), "Uo B: com chão livre, sai")
	await esperar(2.2)
	ok(sob.hits == 1, "Uo B: um único dano por alvo (%d, %.0f)" % [sob.hits, sob.recebido])
	v = await cena([[8.0], [8.0, 1.8], [-3.0]])
	await segurar_por("N", 1.5)
	await esperar(2.2)
	dano(v[0], 280.0, "Uo N: 280 uma vez")
	dano(v[1], 280.0, "Uo N cheia: largura de 5 m")
	ok(v[2].hits == 0, "Uo N: nada atrás")


func testar_ryu_ryu_brachiosaurus() -> void:
	await preparar()
	var dist := clampf((s.ponto_mirado() - base).dot(d), 2.5, 6.0)
	var sob := alvo(dist, mira_ao_lado(dist))
	await quadros(2)
	ok(usar("Z"), "Braquio Z: sai com espaço")
	await esperar(0.9)                                             # o Z leva metade do tempo (17/12)
	ok(sob.hits == 1, "Braquio Z: um dano por alvo (%d, %.0f)" % [sob.hits, sob.recebido])
	var v := await cena([sem_mira(5.0), [5.0, mira_ao_lado(5.0) + 1.1]])
	usar("X")                                                      # segurar = true: fica até soltar
	await esperar(0.75)
	dano(v[0], 150.0, "Braquio X: primeiro contato 150")
	dano(v[1], 65.0, "Braquio X: vizinho 65")
	await esperar(1.0)
	ok(v[0].hits >= 4, "Braquio X: segurado, o feixe continua ferindo (%d)" % v[0].hits)
	s.soltar("X")
	await esperar(0.2)
	var depois: int = v[0].hits
	await esperar(0.8)
	ok(v[0].hits == depois, "Braquio X: soltou, parou")
	await preparar()
	var mirado: Vector3 = s.ponto_mirado() - base
	mirado.y = 0.0
	mirado = mirado.limit_length(12.0)
	var torto := alvo(mirado.dot(d), mirado.dot(lado) + 5.0)          # fora da mira: só míssil teleguiado chega
	await quadros(2)
	ok(usar("C"), "Braquio C: dispara")
	await esperar(3.5)
	ok(torto.hits >= 4, "Braquio C: os mísseis perseguem o alvo (%d de 6, %.0f)" % [torto.hits, torto.recebido])
	v = await cena([sem_mira(8.0)])
	usar("V")
	await esperar(3.0)
	ok(v[0].hits >= 5, "Braquio V: o laser gigante fere em pulsos (%d, %.0f)" % [v[0].hits, v[0].recebido])


func testar_ryu_ryu_pachycephalosaurus() -> void:
	var v := await cena([[0.9], [2.4]])
	usar("Z")
	await esperar(1.2)
	dano(v[0], 80.0, "Pachy Z: 80 uma vez")
	ok(v[1].hits == 0, "Pachy Z: 2,4 m fica fora")
	ok(jogador.global_position.distance_to(base) < 0.2, "Pachy Z: não sai do lugar")
	await preparar()
	await segurar_por("X", 0.8)
	await esperar(1.2)
	var andou: float = (jogador.global_position - base).dot(d)
	ok(andou > 4.2 and andou < 5.8, "Pachy X cheio: cerca de 5 m (%.1f)" % andou)
	v = await cena([[3.0], [5.5]])
	await segurar_por("X", 0.8)
	await esperar(1.2)
	dano(v[0], 150.0, "Pachy X: 150 no primeiro")
	ok(v[1].hits == 0, "Pachy X: o primeiro encerra")
	await preparar()
	ok(not usar("C"), "Pachy C: sem alvo colado, recusa")
	v = await cena([[1.2]])
	ok(usar("C"), "Pachy C: agarra")
	await esperar(2.0)
	dano(v[0], 230.0, "Pachy C: uma cabeçada de 230")
	v = await cena([[1.2]])
	v[0].add_to_group("chefes")
	usar("C")
	await esperar(0.5)
	v[0].global_position += d * 4.0
	await esperar(1.5)
	ok(v[0].hits == 0, "Pachy C: chefe não fica preso e escapa")


func testar_ryu_ryu_pteranodon() -> void:
	var v := await cena([[7.5, 0.0], [7.8, 1.2], [3.0, 3.5]])
	usar("Z")
	await esperar(2.0)
	dano(v[0], 170.0, "Ptera Z: a varrida dá 170")
	dano(v[1], 170.0, "Ptera Z: o do lado do arco também")
	ok(v[2].hits == 0, "Ptera Z: passar voando ao lado não fere")
	ok(jogador.is_on_floor(), "Ptera Z: termina no chão")
	v = await cena([sem_mira(10.0)])
	await segurar_por("X", 1.4)
	await esperar(1.6)
	ok(v[0].hits >= 2 and v[0].recebido <= 192.0 * fator + 0.6, "Ptera X: cortes acertam, até 192 (%d, %.0f)" % [v[0].hits, v[0].recebido])
	for i in 120:
		if jogador.is_on_floor():
			break
		await quadros(1)
	ok(jogador.is_on_floor() and not s.controla_movimento(), "Ptera X: pousa e devolve o controle")


# ============================================================================ FRUTAS QUE ESTAVAM EM BRANCO (23/12/2026)
## Usa a técnica contra os alvos e espera: devolve-os para as contas.
func golpear(t: String, seg: float, postos: Array) -> Array:
	var v := await cena(postos)
	ok(usar(t), "%s %s: a tecla responde" % [s.fruta_id, t])
	await esperar(seg)
	return v


func bateu(a: Alvo, minimo: int, bruto: float, texto: String) -> void:
	ok(a.hits >= minimo and a.recebido >= bruto * fator - 0.5, "%s: %d acertos, %.0f de dano (esperado ≥ %d e ≥ %.0f)" % [texto, a.hits, a.recebido, minimo, bruto * fator])


func longe(a: Alvo) -> float:
	return (a.global_position - base).dot(d)


## O usuário apanhou e a cura devolve vida: mede quanto subiu.
func cura(t: String, seg: float, postos: Array) -> float:
	var v := await cena(postos)
	jogador.health = jogador.max_health * 0.4
	var antes: float = jogador.health
	usar(t)
	await esperar(seg)
	for a in v:
		ok(a.hits > 0, "%s %s: também fere (%d)" % [s.fruta_id, t, a.hits])
	var ganho: float = (jogador.health - antes) / jogador.max_health
	await preparar()                                    # a regeneração natural no mesmo tempo, sem golpe, sai da conta
	jogador.health = jogador.max_health * 0.4
	antes = jogador.health
	await esperar(seg)
	var natural: float = (jogador.health - antes) / jogador.max_health
	print("  regeneração natural em %.1f s: %.1f%%" % [seg, natural * 100.0])
	ganho -= natural
	jogador.health = jogador.max_health
	return ganho


func testar_bomu_bomu() -> void:
	var v := await golpear("Z", 1.4, [[20.0, 1.5], [20.0, 3.0]])
	bateu(v[0], 1, 95.0, "Bomu Z a 20 m")
	ok(v[1].hits == 1, "Bomu Z: a explosão pega o vizinho (%d)" % v[1].hits)
	v = await golpear("X", 1.2, [[5.0], [5.0, 8.0]])
	bateu(v[0], 1, 130.0, "Bomu X avança e detona")
	ok(v[1].hits == 0, "Bomu X: quem está a 8 m do lado escapa")
	v = await golpear("C", 1.6, [[14.0]])
	bateu(v[0], 3, 78.0, "Bomu C: metade das balas acha o alvo")
	v = await golpear("V", 2.0, [[2.0], [7.0], [12.0]])
	bateu(v[0], 2, 280.0, "Bomu V colado")
	bateu(v[1], 1, 200.0, "Bomu V a 7 m")
	ok(v[2].hits == 0, "Bomu V: a 12 m não chega")


func testar_bisu_bisu() -> void:
	var v := await golpear("Z", 1.0, [[8.0], [13.0]])
	bateu(v[0], 1, 105.0, "Bisu Z a 8 m")
	ok(v[1].hits == 0, "Bisu Z: 10 m de broca, a 13 m não chega")
	v = await golpear("X", 4.2, [[8.0, 3.0]])
	bateu(v[0], 6, 120.0, "Bisu X: os soldados cercam")
	v = await cena([[6.0]])
	usar("C")
	await esperar(0.6)
	ok(YamiImunidade.ativa(jogador), "Bisu C: imune atrás do escudo")
	await esperar(1.6)
	ok(not YamiImunidade.ativa(jogador), "Bisu C: a imunidade acaba com o escudo")
	bateu(v[0], 1, 80.0, "Bisu C: estilhaços")
	v = await golpear("V", 3.2, [[15.0]])
	bateu(v[0], 4, 180.0, "Bisu V: chuva a 15 m")


func testar_gomu_gomu() -> void:
	var v := await golpear("Z", 0.9, [[16.0, 1.0], [22.0]])
	bateu(v[0], 1, 90.0, "Gomu Z a 16 m")
	ok(v[1].hits == 0, "Gomu Z: não passa de 18 m")
	v = await cena([[5.0]])
	await segurar_por("X", 1.5)
	await esperar(0.4)
	bateu(v[0], 10, 80.0, "Gomu X segurada 1,5 s")
	var n: int = v[0].hits
	await esperar(0.8)
	ok(v[0].hits == n, "Gomu X: soltou, parou (%d)" % v[0].hits)
	v = await golpear("C", 1.0, [[5.0]])
	bateu(v[0], 1, 125.0, "Gomu C")
	ok(longe(v[0]) > 9.0, "Gomu C: empurra para longe (%.1f m)" % longe(v[0]))
	v = await golpear("V", 1.8, [[20.0], [20.0, 1.5]])
	bateu(v[0], 1, 240.0, "Gomu V a 20 m")
	ok(v[1].hits == 1, "Gomu V: o punho largo pega o vizinho")
	v = await golpear("F", 1.4, [[8.0]])
	var andou: float = (jogador.global_position - base).dot(d)
	ok(andou > 6.0, "Gomu F: o foguete leva o usuário (%.1f m)" % andou)
	ok(v[0].hits == 1, "Gomu F: atropela quem está no caminho (%d)" % v[0].hits)


func testar_hito_hito_daibutsu() -> void:
	var v := await golpear("Z", 1.4, [[8.0], [15.0]])
	bateu(v[0], 1, 115.0, "Buda Z")
	ok(v[1].hits == 1, "Buda Z: a palma atravessa")
	v = await golpear("X", 0.75, [[15.0]])
	bateu(v[0], 1, 130.0, "Buda X a 15 m")
	ok(PresoNoCombo.preso(v[0]), "Buda X: prende")
	var ganho := await cura("C", 2.0, [[3.0]])
	ok(absf(ganho - 0.18) < 0.03, "Buda C: cura 18%% da vida (%.0f%%)" % (ganho * 100.0))
	v = await golpear("V", 1.8, [[3.0], [13.0], [20.0]])
	bateu(v[0], 1, 230.0, "Buda V perto")
	bateu(v[1], 1, 230.0, "Buda V a 13 m")
	ok(v[2].hits == 0, "Buda V: para em 15 m")


func testar_horo_horo() -> void:
	var v := await golpear("Z", 1.1, [[12.0, 1.0]])
	bateu(v[0], 1, 22.0, "Horo Z")
	ok(PresoNoCombo.preso(v[0]), "Horo Z: desanima (preso)")
	v = await golpear("X", 2.2, [[12.0]])
	bateu(v[0], 4, 72.0, "Horo X: metade dos fantasminhas estala no alvo")
	v = await golpear("C", 2.4, [[15.0], [15.0, 3.0]])
	bateu(v[0], 1, 160.0, "Horo C a 15 m")
	ok(v[1].hits == 1, "Horo C: explosão de 5 m")
	v = await golpear("V", 3.8, [[5.0], [16.0]])
	bateu(v[0], 2, 48.0, "Horo V")
	ok(v[1].hits == 0, "Horo V: a 16 m não chega")


func testar_kage_kage() -> void:
	var v := await golpear("Z", 2.0, [[15.0, 1.0]])
	bateu(v[0], 6, 84.0, "Kage Z: o enxame acha o alvo")
	v = await golpear("X", 1.6, [[12.0, 3.0]])
	bateu(v[0], 1, 120.0, "Kage X: os chifres fazem a curva")
	v = await cena([[2.0, 1.5]])
	usar("C")
	await esperar(0.4)
	var foi: float = jogador.global_position.distance_to(base)
	ok(foi > 3.0, "Kage C: troca de lugar com a sombra (%.1f m)" % foi)
	await esperar(0.8)
	ok(v[0].hits >= 1, "Kage C: a sombra deixada estoura (%d)" % v[0].hits)
	v = await cena([[15.0], [15.0, 12.0]])
	usar("V")
	await esperar(1.0)
	ok(PresoNoCombo.preso(v[0]), "Kage V: fecha e prende")
	await esperar(2.2)
	bateu(v[0], 2, 228.0, "Kage V: aperta e esmaga")
	ok(v[1].hits == 0, "Kage V: quem está a 12 m do lado escapa")


func testar_nikyu_nikyu() -> void:
	var v := await golpear("Z", 1.2, [[15.0]])
	bateu(v[0], 1, 95.0, "Nikyu Z")
	ok(longe(v[0]) > 19.0, "Nikyu Z: repele (%.1f m)" % longe(v[0]))
	v = await cena([[10.0]])
	await segurar_por("X", 1.4)
	await esperar(0.8)
	bateu(v[0], 8, 72.0, "Nikyu X segurada 1,4 s")
	v = await cena([])
	usar("C")
	await esperar(0.5)
	var foi: float = jogador.global_position.distance_to(base)
	ok(foi > 3.0 and foi < 27.0, "Nikyu C: teletransporta (%.1f m)" % foi)
	v = await golpear("V", 3.2, [[14.0], [14.0, 6.0]])
	bateu(v[0], 1, 250.0, "Nikyu V a 14 m")
	ok(v[1].hits == 1, "Nikyu V: 9 m de estouro")


func testar_ope_ope() -> void:
	var v := await golpear("Z", 0.8, [[8.0], [16.0]])
	bateu(v[0], 1, 105.0, "Ope Z")
	ok(v[1].hits == 1, "Ope Z: atravessa até 18 m")
	v = await golpear("X", 2.2, [[16.0]])
	bateu(v[0], 4, 112.0, "Ope X: as pedras acham o alvo")
	v = await cena([[14.0]])
	var la: Vector3 = v[0].global_position
	usar("C")
	await esperar(0.5)
	ok((jogador.global_position - la).slide(Vector3.UP).length() < 1.5, "Ope C: o usuário vai para o lugar do alvo")
	ok((v[0].global_position - base).slide(Vector3.UP).length() < 1.5, "Ope C: o alvo vem para o lugar do usuário")
	v = await cena([])
	ok(not usar("C"), "Ope C: sem alvo, recusa sem gastar")
	v = await golpear("V", 1.6, [[9.0]])
	bateu(v[0], 3, 250.0, "Ope V: salta e crava")
	v = await golpear("F", 0.6, [[10.0], [10.0, 5.0], [18.0]])
	bateu(v[0], 1, 90.0, "Ope F")
	ok(PresoNoCombo.preso(v[1]), "Ope F: imobiliza quem está ao lado")
	ok(v[2].hits == 0, "Ope F: 14 m de raio")


func testar_soru_soru() -> void:
	var v := await golpear("Z", 3.4, [[14.0, 1.0]])
	bateu(v[0], 3, 111.0, "Soru Z: explode e queima")
	v = await cena([[15.0]])
	usar("X")
	for i in 110:
		v[0].global_position += lado * 3.0 / 60.0
		await quadros(1)
	bateu(v[0], 3, 102.0, "Soru X: os raios seguem quem anda")
	var ganho := await cura("C", 1.6, [[6.0], [6.0, 2.0]])
	ok(absf(ganho - 0.10) < 0.03, "Soru C: duas almas curam 10%% (%.0f%%)" % (ganho * 100.0))
	v = await golpear("V", 1.9, [[12.0], [28.0], [12.0, 8.0]])
	bateu(v[0], 1, 245.0, "Soru V a 12 m")
	bateu(v[1], 1, 245.0, "Soru V a 28 m")
	ok(v[2].hits == 0, "Soru V: corredor, não área")


func testar_tori_tori_phoenix() -> void:
	var v := await golpear("Z", 1.0, [[8.0]])
	bateu(v[0], 1, 100.0, "Fênix Z")
	ok((jogador.global_position - base).dot(d) > 5.0, "Fênix Z: avança voando")
	v = await golpear("X", 1.8, [[16.0]])
	bateu(v[0], 6, 96.0, "Fênix X: o leque fecha no alvo")
	var ganho := await cura("C", 2.8, [])
	ok(absf(ganho - 0.24) < 0.04, "Fênix C: cura 24%% (%.0f%%)" % (ganho * 100.0))
	v = await golpear("V", 2.4, [[5.0], [15.0]])
	bateu(v[0], 3, 225.0, "Fênix V: três ondas")
	ok(v[1].hits == 0, "Fênix V: 10 m de raio")


func testar_uta_uta() -> void:
	var v := await golpear("Z", 1.8, [[15.0, 1.0]])
	bateu(v[0], 4, 112.0, "Uta Z: as quatro notas")
	v = await golpear("X", 1.0, [[14.0, 2.0]])
	bateu(v[0], 1, 70.0, "Uta X")
	ok(PresoNoCombo.preso(v[0]), "Uta X: amarra")
	v = await golpear("C", 2.2, [[14.0]])
	bateu(v[0], 5, 140.0, "Uta C: as lanças no alvo")
	v = await golpear("V", 4.2, [[6.0], [16.0]])
	bateu(v[0], 6, 190.0, "Uta V: compasso e final")
	ok(v[1].hits == 0, "Uta V: 11 m de palco")


# ====================================================================================================== STANDS (23/12/2026)
func _guardiao() -> Node:
	return s.get_node_or_null("StandDaFruta")


func _paralisado(a: Node) -> bool:
	return load("res://src/combat/reacao_de_golpe.gd").paralisado(a)


func testar_the_world() -> void:
	var g: Dictionary = AkumaRegras.GOLPES["the_world"]
	ok(_guardiao() != null and _guardiao().corpo.juntas.values().all(func(j) -> bool: return j != null), "World: o Stand acompanha o dono com as 11 juntas")
	await preparar()
	var a := alvo(3.0)
	var atras := alvo(-3.0)
	await quadros(2)
	ok(usar("M1"), "World clique: sai")
	ok(_guardiao().comandado_por() != null, "World clique: quem bate é o Stand que acompanhava")
	await esperar(0.7)
	dano(a, float(g.M1.dano), "World clique: um soco")
	ok(atras.hits == 0 and _guardiao().comandado_por() == null, "World clique: nada atrás, e o Stand volta ao posto")
	await preparar()
	a = alvo(10.0)
	await quadros(2)
	usar("Z")
	await esperar(0.55)
	ok(_paralisado(a), "World Z: o alvo fica paralisado")
	await esperar(1.0)
	dano(a, float(g.Z.dano), "World Z: um soco a 10 m")
	await preparar()
	a = alvo(10.0)
	parede(5.0)
	await quadros(2)
	usar("Z")
	await esperar(1.4)
	ok(a.hits == 0, "World Z: a parede segura o Stand (%d)" % a.hits)
	await preparar()
	a = alvo(8.0)
	await quadros(2)
	usar("X")
	await esperar(1.6)
	ok(a.hits >= 6 and a.hits <= 9, "World X: as facas fecham no alvo travado a 8 m (%d de 9, %.0f)" % [a.hits, a.recebido])
	await preparar()
	a = alvo(3.0)
	await quadros(2)
	usar("C")
	await esperar(1.5)
	ok(a.hits >= 5 and _paralisado(a), "World C: a rajada bate e prende (%d)" % a.hits)
	await esperar(1.8)
	ok(a.recebido >= (float(g.C.pulso) * 10.0 + float(g.C.dano)) * fator, "World C: rajada mais o soco final (%.0f em %d)" % [a.recebido, a.hits])
	await preparar()
	a = alvo(6.0)
	var costas := alvo(-15.0)
	var longe := alvo(8.0, 26.0)
	await quadros(2)
	usar("V")
	await esperar(1.2)
	ok(_paralisado(a) and _paralisado(costas) and not _paralisado(longe), "World V: para o tempo de todos em 22 m, e só deles")
	ok(a.hits == 0, "World V: com o tempo parado as facas esperam no ar")
	ok(jogador.corpo_livre_para_golpe(), "World V: o dono continua livre")
	await esperar(2.6)
	ok(_paralisado(a), "World V: ainda parado a 3,8 s")
	await esperar(1.6)
	ok(not _paralisado(a), "World V: o tempo volta")
	dano(a, float(g.V.dano), "World V: as facas ferem na volta")
	await preparar()
	a = alvo(8.0)
	await quadros(2)
	usar("F")
	await quadros(4)
	var rel: Vector3 = jogador.global_position - a.global_position
	ok(rel.dot(d) > 0.8 and rel.length() < 3.0, "World F: aparece às costas do alvo (%.1f m além)" % rel.dot(d))
	ok(jogador.global_position.y > solo.y + 0.4, "World F: não afunda no chão")
	await preparar()
	parede(4.0)
	await quadros(2)
	usar("F")
	await quadros(4)
	ok((jogador.global_position - base).dot(d) < 4.0, "World F: não atravessa parede (%.1f)" % (jogador.global_position - base).dot(d))
	await preparar()
	a = alvo(9.0)
	longe = alvo(9.0, 9.0)
	await quadros(2)
	usar("G")
	await esperar(0.8)
	ok(a.hits == 0, "World G: o rolo ainda está no ar")
	await esperar(0.7)
	dano(a, float(g.G.dano), "World G: o rolo esmaga")
	await esperar(1.6)
	dano(a, float(g.G.dano) + float(g.G.estouro), "World G: e estoura")
	ok(longe.hits == 0, "World G: fora do raio não leva nada")


func testar_hierophant_green() -> void:
	var g: Dictionary = AkumaRegras.GOLPES["hierophant_green"]
	ok(_guardiao() != null and _guardiao().corpo.juntas.values().all(func(j) -> bool: return j != null), "Hierophant: o Stand acompanha o dono com as 11 juntas")
	await preparar()
	var a := alvo(5.5)
	await quadros(2)
	usar("M1")
	await esperar(0.7)
	dano(a, float(g.M1.dano), "Hierophant clique: o chicote alcança 5,5 m")
	await preparar()
	a = alvo(6.0)
	await quadros(2)
	usar("Z")
	await esperar(1.8)
	ok(a.hits >= 4 and a.recebido <= float(g.Z.dano) * 14.0 * fator + 0.5, "Hierophant Z: esmeraldas em cone (%d de 14, %.0f)" % [a.hits, a.recebido])
	await preparar()
	a = alvo(12.0)
	await quadros(2)
	usar("X")
	await esperar(1.0)
	ok(_paralisado(a), "Hierophant X: o laço prende")
	var dist: float = ((a.global_position - jogador.global_position) * Vector3(1, 0, 1)).length()
	ok(dist > 1.2 and dist < 4.0, "Hierophant X: puxa de 12 m para perto (%.1f m)" % dist)
	dano(a, float(g.X.dano), "Hierophant X: dano do laço")
	await preparar()
	a = alvo(8.0)
	var longe := alvo(8.0, 9.0)
	await quadros(2)
	usar("C")
	await esperar(1.5)
	ok(_paralisado(a) and longe.hits == 0, "Hierophant C: o nó prende quem está na área, e só ele")
	await esperar(2.0)
	ok(a.recebido >= (float(g.C.dano) + float(g.C.pulso) * 3.0) * fator and not _paralisado(a), "Hierophant C: aperto e tiques, depois solta (%.0f em %d)" % [a.recebido, a.hits])
	await preparar()
	a = alvo(6.0)
	var costas := alvo(-9.0)
	longe = alvo(0.0, 16.0)
	await quadros(2)
	usar("V")
	await esperar(1.2)
	ok(_paralisado(a) and _paralisado(costas), "Hierophant V: a teia prende dos dois lados")
	await esperar(5.2)
	ok(a.hits >= 9 and a.hits <= 11 and costas.hits == a.hits and longe.hits == 0, "Hierophant V: esmeraldas por 5 s, só dentro da barreira (%d, %d, %d)" % [a.hits, costas.hits, longe.hits])
	await preparar()
	var antes: Vector3 = jogador.global_position
	usar("F")
	await esperar(1.3)
	ok((jogador.global_position - antes).length() > 4.0, "Hierophant F: o cipó puxa o dono (%.1f m)" % (jogador.global_position - antes).length())
	await preparar()
	parede(4.0)
	await quadros(2)
	usar("F")
	await esperar(0.8)
	ok((jogador.global_position - base).dot(d) < 4.0, "Hierophant F: para antes da parede (%.1f)" % (jogador.global_position - base).dot(d))


# ====================================================================================================== STANDS DA LISTA 5 (24/12/2026)
func _corpo_ok(nome: String) -> void:
	ok(_guardiao() != null and _guardiao().corpo.juntas.size() == 11 and _guardiao().corpo.juntas.values().all(func(j) -> bool: return j != null), "%s: o Stand acompanha o dono com as 11 juntas" % nome)


## Stand-objeto (revólver, ajudantes, avião): sem corpo humano, mas no mesmo guardião.
func _objeto_ok(nome: String, peca: String, ajudantes := 0) -> void:
	var c = _guardiao().corpo if _guardiao() != null else null
	ok(c != null and c.juntas.has(peca) and c.bichos.size() == ajudantes, "%s: o Stand acompanha o dono (peça %s, %d ajudantes)" % [nome, peca, ajudantes])


func testar_emperor() -> void:
	var g: Dictionary = AkumaRegras.GOLPES["emperor"]
	_objeto_ok("Emperor", "tambor")
	await preparar()
	var a := alvo(10.0, mira_ao_lado(10.0))
	await quadros(2)
	usar("M1")
	await esperar(0.9)
	dano(a, float(g.M1.dano), "Emperor clique: um tiro a 10 m")
	await preparar()
	a = alvo(12.0, mira_ao_lado(12.0))
	await quadros(2)
	usar("Z")
	await esperar(1.0)
	ok(a.hits >= 1, "Emperor Z: a bala guiada fere na mira (%d)" % a.hits)
	var camera: Camera3D = jogador.get("_cam")          # no teste ela não segue o `_yaw`
	var como_estava := camera.global_transform
	camera.global_basis = Basis(Vector3.UP, PI * 0.5) * camera.global_basis          # vira a câmera: a bala tem de vir atrás
	var na_cruz: Vector3 = (s.ponto_mirado() - base) * Vector3(1, 0, 1)
	na_cruz = na_cruz.normalized() * 10.0          # onde a cruz da tela aponta agora, 90° para o lado
	var lateral := alvo(na_cruz.dot(d), na_cruz.dot(lado))
	await esperar(2.2)
	camera.global_transform = como_estava
	ok(lateral.hits >= 1, "Emperor Z: a bala segue a câmera e fere quem está ao lado (%d)" % lateral.hits)
	await esperar(1.0)
	await preparar()
	a = alvo(12.0, mira_ao_lado(12.0))
	await quadros(2)
	usar("X")
	s.soltar("X")
	await esperar(2.6)
	dano(a, float(g.X.dano) * 6.0, "Emperor X: seis balas fecham no alvo")
	await preparar()
	a = alvo(12.0, mira_ao_lado(12.0))
	await quadros(2)
	usar("C")
	await esperar(0.5)
	ok(a.hits == 0, "Emperor C: a bala ainda está sumida")
	await esperar(0.5)
	ok(_paralisado(a), "Emperor C: chega pelas costas e paralisa")
	dano(a, float(g.C.dano), "Emperor C: um acerto")
	await preparar()
	a = alvo(9.0, mira_ao_lado(9.0))
	var longe := alvo(-9.0)
	await quadros(2)
	usar("V")
	await esperar(4.6)
	ok(a.hits >= 10, "Emperor V: a tempestade fere sem parar (%d)" % a.hits)
	ok(longe.hits == 0, "Emperor V: só a área")
	await preparar()
	a = alvo(6.0, mira_ao_lado(6.0))
	await quadros(2)
	usar("F")
	await esperar(0.8)
	var foi: float = (jogador.global_position - base).dot(d)
	ok(foi < -6.0, "Emperor F: o coice joga para trás (%.1f m)" % foi)
	dano(a, float(g.F.dano), "Emperor F: e o tiro acerta")


func testar_sex_pistols() -> void:
	var g: Dictionary = AkumaRegras.GOLPES["sex_pistols"]
	_objeto_ok("Pistols", "tambor", 6)
	await preparar()
	var a := alvo(9.0, mira_ao_lado(9.0))
	var b := alvo(9.0, mira_ao_lado(9.0) + 5.0)
	await quadros(2)
	usar("M1")
	await esperar(1.0)
	ok(a.hits == 1 and b.hits == 1, "Pistols clique: o passe acerta o 1º e o 2º (%d, %d)" % [a.hits, b.hits])
	await preparar()
	a = alvo(9.0, mira_ao_lado(9.0))
	b = alvo(9.0, mira_ao_lado(9.0) + 5.0)
	var e := alvo(14.0, mira_ao_lado(9.0) + 2.0)
	await quadros(2)
	usar("Z")
	await esperar(2.4)
	ok(a.hits + b.hits + e.hits == 6 and mini(a.hits, mini(b.hits, e.hits)) == 2, "Pistols Z: seis saltos, dois em cada um (%d, %d, %d)" % [a.hits, b.hits, e.hits])
	await preparar()
	a = alvo(9.0, mira_ao_lado(9.0))
	await quadros(2)
	usar("Z")
	await esperar(2.0)
	ok(a.hits == 3, "Pistols Z: sozinho leva três (%d)" % a.hits)
	await preparar()
	a = alvo(12.0, mira_ao_lado(12.0))
	await quadros(2)
	usar("X")
	await esperar(2.6)
	dano(a, float(g.X.dano) * 6.0, "Pistols X: as seis fazem a curva até o alvo")
	await preparar()
	a = alvo(10.0, mira_ao_lado(10.0))
	var perto := alvo(-2.0)
	await quadros(2)
	usar("C")
	await esperar(0.7)
	dano(a, float(g.C.dano), "Pistols C: abre com um chute")
	jogador.set_meta("damage_immune", false)
	var vida: float = jogador.health
	jogador.set_meta("autor_do_dano", a.get_instance_id())
	jogador.take_damage(20.0, a.global_position)
	await esperar(0.6)
	ok(is_equal_approx(jogador.health, vida), "Pistols C: o tiro de longe não fere (%.1f de %.1f)" % [jogador.health, vida])
	ok(a.hits == 2, "Pistols C: e volta para quem atirou (%d)" % a.hits)
	jogador.set_meta("autor_do_dano", perto.get_instance_id())
	jogador.take_damage(20.0, perto.global_position)
	ok(jogador.health < vida, "Pistols C: golpe de perto passa")
	await esperar(3.0)
	jogador.health = vida
	ok(not jogador.has_meta("esquiva_de_golpe"), "Pistols C: a guarda acaba")
	jogador.set_meta("autor_do_dano", a.get_instance_id())
	jogador.take_damage(20.0, a.global_position)
	ok(jogador.health < vida, "Pistols C: depois de acabar, o tiro fere")
	jogador.remove_meta("autor_do_dano")
	jogador.set_meta("damage_immune", true)
	jogador.health = vida
	await esperar(0.8)
	await preparar()
	a = alvo(8.0)
	b = alvo(13.0)
	await quadros(2)
	usar("V")
	await esperar(4.8)
	ok(a.hits >= 14 and b.hits == 0, "Pistols V: fere dentro de 10 m e só ali (%d, %d)" % [a.hits, b.hits])
	await preparar()
	usar("F")
	await esperar(0.8)
	var foi: float = (jogador.global_position - base).dot(d)
	ok(foi > 7.0 and foi < 13.0, "Pistols F: empurram o dono (%.1f m)" % foi)


func testar_aerosmith() -> void:
	var g: Dictionary = AkumaRegras.GOLPES["aerosmith"]
	_objeto_ok("Aerosmith", "helice")
	await preparar()
	var a := alvo(12.0, mira_ao_lado(12.0))
	await quadros(2)
	usar("M1")
	await esperar(0.7)
	dano(a, float(g.M1.dano) * 3.0, "Aerosmith clique: três balas")
	await preparar()
	a = alvo(6.0)
	var b := alvo(18.0)
	var fora := alvo(10.0, 5.0)
	await quadros(2)
	usar("Z")
	await esperar(1.6)
	ok(a.hits == 1 and b.hits == 1 and fora.hits == 0, "Aerosmith Z: o rasante corta o corredor (%d, %d, fora %d)" % [a.hits, b.hits, fora.hits])
	await preparar()
	a = alvo(10.0, mira_ao_lado(10.0))
	await quadros(2)
	usar("X")
	s.soltar("X")
	await esperar(3.4)
	ok(a.hits >= 11, "Aerosmith X: rajada e foguete (%d)" % a.hits)
	await preparar()
	a = alvo(5.0)
	b = alvo(17.0)
	fora = alvo(10.0, 7.0)
	await quadros(2)
	usar("C")
	await esperar(2.4)
	ok(a.hits >= 1 and b.hits >= 1 and fora.hits == 0, "Aerosmith C: quatro bombas em linha (%d, %d, fora %d)" % [a.hits, b.hits, fora.hits])
	await preparar()
	a = alvo(12.0, mira_ao_lado(12.0))
	fora = alvo(-8.0)
	await quadros(2)
	usar("V")
	await esperar(6.4)
	ok(a.hits >= 2 and fora.hits == 0, "Aerosmith V: o bombardeio cobre a área mirada (%d, fora %d)" % [a.hits, fora.hits])
	await preparar()
	usar("F")
	await esperar(0.9)
	var foi: Vector3 = jogador.global_position - base
	ok(foi.dot(d) > 9.0 and foi.y > 2.0, "Aerosmith F: leva o dono (%.1f m, %.1f de altura)" % [foi.dot(d), foi.y])
	await esperar(1.5)


func testar_cream() -> void:
	var g: Dictionary = AkumaRegras.GOLPES["cream"]
	_corpo_ok("Cream")
	await preparar()
	var a := alvo(3.0)
	await quadros(2)
	usar("M1")
	await esperar(0.6)
	dano(a, float(g.M1.dano), "Cream clique: um talho")
	await preparar()
	a = alvo(5.0)
	var b := alvo(11.0)
	var fora := alvo(8.0, 5.0)
	await quadros(2)
	usar("Z")
	await esperar(0.5)
	ok(jogador.has_meta("esquiva_de_golpe") and not jogador.modelo_visual().visible and not _guardiao().corpo.visible, "Cream Z: dentro do vazio ninguém é visto nem atingido")
	await esperar(1.0)
	var foi: Vector3 = jogador.global_position - base
	ok(a.hits == 1 and b.hits == 1 and fora.hits == 0, "Cream Z: apaga a linha (%d, %d, fora %d)" % [a.hits, b.hits, fora.hits])
	ok(foi.dot(d) > 11.0, "Cream Z: atravessa os alvos (%.1f m)" % foi.dot(d))
	ok(not jogador.has_meta("esquiva_de_golpe") and jogador.modelo_visual().visible and _guardiao().corpo.visible, "Cream Z: volta do vazio")
	await preparar()
	a = alvo(6.0)
	await quadros(2)
	usar("X")
	await esperar(1.0)
	ok(a.hits >= 1, "Cream X: a esfera fere no caminho (%d)" % a.hits)
	var camera: Camera3D = jogador.get("_cam")          # no teste ela não segue o `_yaw`
	var como_estava := camera.global_transform
	var antes: Vector3 = jogador.global_position
	camera.global_basis = Basis(Vector3.UP, PI * 0.5) * camera.global_basis
	await esperar(1.6)
	var virou: Vector3 = jogador.global_position - antes
	ok(absf(virou.dot(lado)) > 6.0, "Cream X: a câmera guia a esfera (%.1f m para o lado)" % absf(virou.dot(lado)))
	camera.global_transform = como_estava
	await esperar(1.4)
	ok(jogador.modelo_visual().visible and not jogador.has_meta("esquiva_de_golpe"), "Cream X: volta do vazio")
	await preparar()
	a = alvo(6.0)
	fora = alvo(-5.0)
	await quadros(2)
	usar("C")
	await esperar(0.7)
	ok(ReacaoDeGolpe.paralisado(a), "Cream C: a boca paralisa")
	await esperar(1.0)
	ok(a.hits == 1 and fora.hits == 0, "Cream C: puxa e morde uma vez (%d, fora %d)" % [a.hits, fora.hits])
	await preparar()
	var meio: Vector3 = (s.ponto_mirado(float(g.V.mira_ate)) - base) * Vector3(1, 0, 1)
	a = alvo(meio.dot(d), meio.dot(lado))
	b = alvo(meio.dot(d) + 6.0, meio.dot(lado))
	fora = alvo(meio.dot(d), meio.dot(lado) + 17.0)
	await quadros(2)
	usar("V")
	await esperar(4.4)
	ok(a.hits >= 1 and b.hits >= 1 and fora.hits == 0, "Cream V: a espiral varre a área (%d, %d, fora %d)" % [a.hits, b.hits, fora.hits])
	ok(jogador.modelo_visual().visible and not jogador.has_meta("esquiva_de_golpe"), "Cream V: volta do vazio")
	await preparar()
	usar("F")
	await esperar(0.8)
	foi = jogador.global_position - base
	ok(foi.dot(d) > 8.0 and jogador.modelo_visual().visible, "Cream F: sai do outro lado (%.1f m)" % foi.dot(d))


func testar_white_album() -> void:
	var g: Dictionary = AkumaRegras.GOLPES["white_album"]
	_objeto_ok("Album", "elmo")
	var suit = _guardiao().corpo
	await quadros(3)
	var peito_do_corpo: Node3D = jogador.modelo_visual().find_child("Chest", true, false)
	ok(suit._pecas.size() == 15 and peito_do_corpo != null and (suit._pecas["Chest"] as Node3D).global_position.distance_to(peito_do_corpo.global_position) < 0.05, "Album: as 15 peças vestem o corpo (%d)" % suit._pecas.size())
	await preparar()
	var a := alvo(2.8)
	await quadros(2)
	usar("M1")
	await esperar(0.6)
	dano(a, float(g.M1.dano), "Album clique: um soco")
	await preparar()
	a = alvo(5.0)
	var b := alvo(11.0)
	var fora := alvo(8.0, 5.0)
	await quadros(2)
	usar("Z")
	await esperar(1.6)
	ok(a.hits == 1 and b.hits == 1 and fora.hits == 0, "Album Z: a patinada corta a linha (%d, %d, fora %d)" % [a.hits, b.hits, fora.hits])
	await preparar()
	a = alvo(5.0)
	b = alvo(13.0)
	fora = alvo(8.0, 5.0)
	await quadros(2)
	usar("X")
	await esperar(1.1)
	ok(ReacaoDeGolpe.paralisado(a) and ReacaoDeGolpe.paralisado(b), "Album X: prende quem o gelo alcança")
	ok(a.hits == 1 and b.hits == 1 and fora.hits == 0, "Album X: um acerto por alvo (%d, %d, fora %d)" % [a.hits, b.hits, fora.hits])
	await preparar()
	var perto := alvo(3.0)
	a = alvo(9.0, 8.0)          # fora da linha do primeiro: a bala devolvida para em quem está no caminho
	await quadros(2)
	usar("C")
	await esperar(0.5)
	ok(ReacaoDeGolpe.paralisado(perto) and a.hits == 0, "Album C: congela em volta e só em volta")
	jogador.set_meta("damage_immune", false)
	var vida: float = jogador.health
	jogador.set_meta("autor_do_dano", a.get_instance_id())
	jogador.take_damage(20.0, a.global_position)
	await esperar(0.6)
	ok(is_equal_approx(jogador.health, vida) and a.hits == 1, "Album C: o tiro de longe volta para quem atirou (%d)" % a.hits)
	await esperar(3.0)
	ok(not jogador.has_meta("esquiva_de_golpe"), "Album C: o gelo no ar acaba")
	await preparar()
	a = alvo(6.0)
	b = alvo(-9.0)
	fora = alvo(16.0)
	await quadros(2)
	usar("V")
	await esperar(1.2)
	ok(ReacaoDeGolpe.paralisado(a) and ReacaoDeGolpe.paralisado(b), "Album V: prende em volta")
	await esperar(2.4)
	ok(a.hits == 2 and b.hits == 2 and fora.hits == 0, "Album V: congela e estilhaça (%d, %d, fora %d)" % [a.hits, b.hits, fora.hits])
	await preparar()
	jogador.health = vida
	jogador.take_damage(10.0, base + d * 3.0)
	var cheio: float = vida - jogador.health
	await esperar(0.8)
	jogador.health = vida
	usar("F")
	await quadros(4)
	ok(suit._fechada and float(jogador.get_meta("akg_fator_andar", 1.0)) > 1.0, "Album F: fecha o elmo e liga os patins")
	jogador.take_damage(10.0, base + d * 3.0)
	var pouco: float = vida - jogador.health
	ok(cheio > 0.0 and absf(pouco - cheio * float(g.F.reduz)) < 0.2, "Album F: metade do dano (%.1f de %.1f)" % [pouco, cheio])
	await esperar(float(g.F.dura) + 0.4)
	ok(not suit._fechada and not jogador.has_meta("reducao_de_golpe") and not jogador.has_meta("akg_fator_andar"), "Album F: acaba sozinha")
	jogador.remove_meta("autor_do_dano")
	jogador.set_meta("damage_immune", true)
	jogador.health = vida


func testar_magicians_red() -> void:
	var g: Dictionary = AkumaRegras.GOLPES["magicians_red"]
	_corpo_ok("Red")
	await preparar()
	var a := alvo(3.0)
	var atras := alvo(-3.0)
	await quadros(2)
	usar("M1")
	await esperar(0.8)
	dano(a, float(g.M1.dano), "Red clique: uma garra")
	ok(atras.hits == 0, "Red clique: nada atrás")
	await preparar()
	a = alvo(12.0)
	var longe := alvo(12.0, 6.0)
	await quadros(2)
	usar("Z")
	await esperar(1.6)
	dano(a, float(g.Z.dano), "Red Z: o ankh estoura no alvo a 12 m")
	ok(longe.hits == 0, "Red Z: quem está a 6 m do estouro escapa")
	await preparar()
	a = alvo(10.0)
	await quadros(2)
	usar("X")
	await esperar(0.6)
	ok(_paralisado(a), "Red X: a corda de fogo prende")
	await esperar(2.6)
	ok(a.hits >= 4 and a.hits <= 6 and not _paralisado(a), "Red X: queima enquanto prende e depois solta (%d, %.0f)" % [a.hits, a.recebido])
	await preparar()
	a = alvo(12.0)
	longe = alvo(-8.0)
	await quadros(2)
	usar("C")
	await esperar(3.0)
	ok(a.hits >= 5 and a.hits <= 6 and longe.hits == 0, "Red C: os ankhs contornam e fecham no alvo (%d de 6)" % a.hits)
	await preparar()
	a = alvo(6.0)
	atras = alvo(-6.0)
	longe = alvo(14.0)
	await quadros(2)
	usar("V")
	await esperar(5.2)
	ok(a.hits >= 7 and a.hits <= 9 and atras.hits == a.hits and longe.hits == 0, "Red V: o inferno queima só quem está dentro (%d, %d, %d)" % [a.hits, atras.hits, longe.hits])
	await preparar()
	a = alvo(20.0)
	await quadros(2)
	usar("F")
	await esperar(0.6)
	var det := get_nodes_in_group("golpe_de_akuma").filter(func(n) -> bool: return n.get("_marcas_de_vida") != null)
	ok(det.size() == 1 and det[0]._marcas_de_vida.has(a) and a.hits == 0, "Red F: a chama marca o vivo a 20 m, sem ferir")
	await esperar(0.6)
	ok(_guardiao().comandado_por() == null and usar("Z"), "Red F: outras técnicas saem com o detector ligado")


func testar_silver_chariot() -> void:
	var g: Dictionary = AkumaRegras.GOLPES["silver_chariot"]
	_corpo_ok("Chariot")
	await preparar()
	var a := alvo(4.0)
	var ao_lado := alvo(3.0, 3.0)
	await quadros(2)
	usar("M1")
	await esperar(0.5)
	dano(a, float(g.M1.dano), "Chariot clique: uma estocada a 4 m")
	ok(ao_lado.hits == 0, "Chariot clique: a estocada é reta")
	await preparar()
	a = alvo(5.0)
	var b := alvo(8.0)
	await quadros(2)
	var antes: Vector3 = jogador.global_position
	usar("Z")
	await esperar(1.2)
	dano(a, float(g.Z.dano), "Chariot Z: corta o primeiro")
	dano(b, float(g.Z.dano), "Chariot Z: e o segundo na linha")
	ok((jogador.global_position - antes).dot(d) > 8.0, "Chariot Z: o dono atravessa (%.1f m)" % (jogador.global_position - antes).dot(d))
	await preparar()
	parede(6.0)
	antes = jogador.global_position
	await quadros(2)
	usar("Z")
	await esperar(1.0)
	ok((jogador.global_position - antes).dot(d) < 6.0, "Chariot Z: para antes da parede (%.1f)" % (jogador.global_position - antes).dot(d))
	await preparar()
	a = alvo(12.0)
	await quadros(2)
	usar("X")
	await esperar(0.5)
	var e: Node3D = _guardiao().corpo.find_child("espada", true, false)
	ok(e != null, "Chariot X: a lâmina é peça separada")
	await esperar(1.8)
	dano(a, float(g.X.dano), "Chariot X: a lâmina acerta a 12 m")
	ok(e != null and e.visible, "Chariot X: a lâmina volta para a mão")
	await preparar()
	a = alvo(4.0)
	await quadros(2)
	usar("C")
	await esperar(1.5)
	ok(a.hits >= 9 and _paralisado(a), "Chariot C: estocadas rápidas que prendem (%d)" % a.hits)
	await esperar(1.8)
	ok(a.hits >= 16, "Chariot C: até a final (%d, %.0f)" % [a.hits, a.recebido])
	await preparar()
	a = alvo(5.0)
	b = alvo(-5.0)
	var longe := alvo(13.0)
	await quadros(2)
	usar("V")
	await esperar(3.8)
	ok(a.hits >= 9 and a.hits <= 12 and b.hits == a.hits and longe.hits == 0, "Chariot V: as imagens cortam em volta (%d, %d, %d)" % [a.hits, b.hits, longe.hits])
	await preparar()
	antes = jogador.global_position
	usar("F")
	await esperar(0.7)
	ok((jogador.global_position - antes).length() > 6.0, "Chariot F: o passo leva o dono (%.1f m)" % (jogador.global_position - antes).length())


func testar_star_platinum() -> void:
	var g: Dictionary = AkumaRegras.GOLPES["star_platinum"]
	_corpo_ok("Star")
	await preparar()
	var a := alvo(3.0)
	await quadros(2)
	usar("M1")
	await esperar(0.7)
	dano(a, float(g.M1.dano), "Star clique: um soco")
	await preparar()
	var mx := mira_ao_lado(12.0)
	print("  mira a 12 m cai %.2f m ao lado" % mx)
	a = alvo(12.0, mx)
	var ao_lado := alvo(12.0, mx + 3.0)
	await quadros(2)
	usar("Z")
	await esperar(0.5)
	ok(_paralisado(a), "Star Z: o dedo paralisa")
	await esperar(0.6)
	dano(a, float(g.Z.dano), "Star Z: fura a 12 m")
	ok(ao_lado.hits == 0, "Star Z: só a linha")
	await preparar()
	a = alvo(8.0)
	parede(5.0)
	await quadros(2)
	usar("Z")
	await esperar(1.0)
	ok(a.hits == 0, "Star Z: a parede segura o dedo")
	await preparar()
	a = alvo(3.0)
	await quadros(2)
	usar("X")
	await esperar(3.4)
	ok(a.hits >= 12, "Star X: a rajada completa (%d, %.0f)" % [a.hits, a.recebido])
	await preparar()
	a = alvo(10.0)
	var atras := alvo(-6.0)
	await quadros(2)
	usar("C")
	await esperar(1.15)
	var perto: float = (a.global_position - jogador.global_position).length()
	ok(perto < 6.0, "Star C: a inalação puxa de 10 m para %.1f m" % perto)
	await esperar(1.0)
	dano(a, float(g.C.dano), "Star C: o soco acerta quem foi puxado")
	ok(atras.hits == 0, "Star C: nada atrás")
	await preparar()
	a = alvo(6.0)
	atras = alvo(-10.0)
	var longe := alvo(24.0)
	await quadros(2)
	usar("V")
	await esperar(1.2)
	ok(_paralisado(a) and _paralisado(atras) and a.hits == 0, "Star V: o tempo para para todos no raio, sem ferir ainda")
	await esperar(2.6)
	dano(a, float(g.V.dano), "Star V: os socos caem quando o tempo volta")
	ok(atras.hits == 1 and longe.hits == 0, "Star V: só quem estava dentro (%d, %d)" % [atras.hits, longe.hits])
	await preparar()
	var antes: Vector3 = jogador.global_position
	usar("F")
	var alto := 0.0
	for i in 60:
		await quadros(1)
		alto = maxf(alto, jogador.global_position.y - antes.y)
	await esperar(1.5)
	ok(alto > 2.0 and (jogador.global_position - antes).length() > 4.0, "Star F: salta alto e longe (%.1f m, %.1f m)" % [alto, (jogador.global_position - antes).length()])
