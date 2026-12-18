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
	for f in AkumaRegras.FRUTAS:
		if str(AkumaRegras.golpe(f, "Z").get("tipo", "")) != "golpe" or (so != "" and not (f in so)):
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
		var teclas: Array = AkumaRegras.GOLPES[f].keys()
		var mapa: Dictionary = c.mapa_de_teclas()
		var hud: Array = c.estado_das_tecnicas()
		ok(mapa.size() == teclas.size() and teclas.all(func(t: String) -> bool: return mapa.has(t)), "%s: só as teclas que a fruta tem (%s)" % [f, ", ".join(teclas)])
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


# ====================================================================================================== BATTO
func testar_batto_batto() -> void:
	await preparar()
	var a := alvo(1.2)
	await quadros(2)
	ok(usar("Z"), "Batto Z: dispara")
	await esperar(1.0)
	dano(a, 60.0, "Batto Z: 60 uma vez a 1,2 m")
	await preparar()
	var longe := alvo(5.0)
	await quadros(2)
	usar("Z")
	await esperar(1.0)
	ok(longe.hits == 0, "Batto Z: não alcança 5 m (o limite é o do clique, 3,5 m)")
	await preparar()
	var um := alvo(4.0)
	var dois := alvo(8.0)
	var alto := alvo(6.0, 0.0, 2.0)
	await quadros(2)
	ok(usar("X"), "Batto X: dispara")
	await esperar(1.6)
	dano(um, 90.0, "Batto X: primeiro na faixa")
	dano(dois, 90.0, "Batto X: segundo na faixa")
	ok(alto.hits == 0, "Batto X: quem está acima do plano não leva")
	await preparar()
	a = alvo(7.0, mira_ao_lado(7.0))
	await quadros(2)
	ok(usar("C"), "Batto C: dispara")
	await esperar(0.3)
	ok(usar("C"), "Batto C: segundo toque")
	await esperar(0.22)
	ok(usar("C"), "Batto C: terceiro toque")
	await esperar(1.4)
	ok(a.hits == 3, "Batto C: exatamente três balas (%d)" % a.hits)
	dano(a, 108.0, "Batto C: 3 × 36")
	await preparar()
	ok(usar("V"), "Batto V: dispara")
	await esperar(0.2)
	jogador.set_meta("damage_immune", false)
	var vida: float = jogador.health
	var p0: Vector3 = jogador.global_position
	jogador.take_damage(3.0, base + d * 2.0)
	ok(is_equal_approx(jogador.health, vida), "Batto V: o primeiro golpe é negado")
	await esperar(0.2)
	ok(jogador.global_position.distance_to(p0) > 1.2, "Batto V: o corpo desliza para o lado (%.1f m)" % jogador.global_position.distance_to(p0))
	jogador.take_damage(3.0, base + d * 2.0)
	ok(jogador.health < vida, "Batto V: o segundo golpe entra")
	jogador.health = vida
	jogador.set_meta("damage_immune", true)
	await preparar()
	ok(not usar("B"), "Batto B: sem alvo colado, recusa")
	ok(c.recarga_da_tecnica(AkumaRegras.numero("batto_batto", "B")) <= 0.0, "Batto B: recusa não gasta recarga")
	a = alvo(1.0)
	await quadros(2)
	ok(usar("B"), "Batto B: com alvo colado, sai")
	await esperar(0.5)
	dano(a, 70.0, "Batto B: mordida 70")
	ok(int(a.get_meta(Base.META_CONTROLE, 0)) > Time.get_ticks_msec(), "Batto B: o alvo dorme")
	var zzz := func() -> int: return get_nodes_in_group("golpe_de_akuma").reduce(func(n: int, g: Node) -> int: return n + g.find_children("*", "Label3D", true, false).size(), 0)
	ok(zzz.call() == 1, "Batto B: marca de sono sobre o alvo")
	a.health -= 5.0
	await quadros(3)
	ok(zzz.call() == 0, "Batto B: outro dano acorda")
	await preparar()
	a = alvo(1.0)
	a.add_to_group("chefes")
	await quadros(2)
	usar("B")
	await esperar(0.5)
	dano(a, 70.0, "Batto B: chefe toma o dano")
	ok(not a.has_meta(Base.META_CONTROLE), "Batto B: chefe não dorme")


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


func testar_imu() -> void:
	var v := await cena([sem_mira(6.0), [10.0, 1.9], [11.8, 2.25]])
	await segurar_por("Z", 1.1)
	await esperar(1.2)
	dano(v[0], 220.0, "Imu Z cheia: primeiro 220")
	dano(v[1], 220.0, "Imu Z cheia: segundo 220")
	ok(v[2].hits == 0 and v[0].hits == 1, "Imu Z: no máximo dois, e a retração não repete (%d, %d)" % [v[2].hits, v[0].hits])
	v = await cena([[8.0]])
	await segurar_por("Z", 0.05)
	await esperar(1.4)
	ok(v[0].hits == 0, "Imu Z em toque: não chega a 8 m")
	v = await cena([[8.0]])
	parede(4.0)
	await quadros(2)
	await segurar_por("Z", 1.1)
	await esperar(1.2)
	ok(v[0].hits == 0, "Imu Z: o muro interrompe a ponta")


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
	dano(v[0], 144.0, "Saber X: seis de 24")
	ok(v[0].hits == 6, "Saber X: seis acertos (%d)" % v[0].hits)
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
	dano(v[0], 210.0, "Uo V: seis tiques de 35")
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
