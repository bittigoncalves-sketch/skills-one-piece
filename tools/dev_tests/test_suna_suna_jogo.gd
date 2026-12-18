extends SceneTree
## Suna Suna nova no modo história (29/11/2026): Z lâmina que ERGUE, X tornado que suga/levanta/atira, C areia movediça (puxa, lento, drena), V Ground Secco
## (seca a área). Todas SEGURAM e soltam; passiva Drenagem.
##   godot --headless --path . --script tools/dev_tests/test_suna_suna_jogo.gd
var total := 0
var falhas := 0
var jogador

## Alvo que SE MOVE (CharacterBody3D): é nele que se mede erguer, puxar e atirar.
class Alvo extends CharacterBody3D:
	var health := 1000.0
	var hits := 0
	var recebido := 0.0
	var maior_y := -999.0
	var origem_do_ultimo := Vector3.INF
	func _ready() -> void:
		add_to_group(AlvosDeGolpe.GRUPO)
		collision_layer = 4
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
		velocity.y -= 25.0 * dt
		velocity.x *= 0.92
		velocity.z *= 0.92
		move_and_slide()
		maior_y = maxf(maior_y, global_position.y)
	func take_damage(valor: float, origem: Vector3, _rec: Vector3, _stun: float) -> void:
		origem_do_ultimo = origem
		hits += 1
		recebido += valor
		health -= valor

## INIMIGO FORTE (09/12/2026): corpo LARGO (cápsula r=1,2) e uma "IA" que REESCREVE a velocidade X/Z todo quadro, fugindo do jogador — o que desfazia a sucção do X/C.
class Chefe extends Alvo:
	var fugir_de := Vector3.ZERO
	func _ready() -> void:
		super._ready()
		var grande := CapsuleShape3D.new()
		grande.radius = 1.2
		grande.height = 3.2
		for filho in get_children():
			if filho is CollisionShape3D:
				(filho as CollisionShape3D).shape = grande
			elif filho.name == "Hurtbox":
				for f2 in filho.get_children():
					if f2 is CollisionShape3D:
						(f2 as CollisionShape3D).shape = grande
	func _physics_process(dt: float) -> void:
		var fuga := global_position - fugir_de
		fuga.y = 0.0
		fuga = fuga.normalized() if fuga.length_squared() > 0.01 else Vector3.RIGHT
		velocity.x = fuga.x * 4.0                          # a IA manda: sobrescreve qualquer empurrão/sucção feito pela velocidade
		velocity.z = fuga.z * 4.0
		velocity.y -= 25.0 * dt
		move_and_slide()
		maior_y = maxf(maior_y, global_position.y)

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
		await process_frame

var alvos_criados: Array = []

func alvo_em(pos: Vector3) -> Alvo:
	var a := Alvo.new()
	current_scene.add_child(a)
	a.global_position = pos
	alvos_criados.append(a)
	return a

func limpar_alvos() -> void:
	for a in alvos_criados:
		if is_instance_valid(a):
			a.queue_free()
	alvos_criados.clear()
	await quadros(2)

func filhos_de(nome: String) -> Array:
	var s := []
	for n in current_scene.get_children():
		var sc: Script = n.get_script()
		if sc != null and sc.get_global_name() == nome:
			s.append(n)
	return s

func rodar() -> void:
	var modo = load("res://src/historia/ModoHistoria.gd")
	modo.set("mapa_forcado", "res://tools/dev_tests/fixtures/mapa_baseplate.json")
	modo.set("progresso_forcado", "user://suna_nova_teste.json")
	root.get_node("GameFlow").start_story()
	await quadros(200)
	jogador = get_first_node_in_group("player")
	# O "ciclo de sobrevivência" do jogo reaplica as capacidades (sem item de fruta na barra: can_use_fruit = false) por um quadro; religa ANTES de cada tick de física.
	physics_frame.connect(func() -> void:
		if is_instance_valid(jogador):
			jogador.capacidades.can_use_fruit = true)
	var avancos = McEntidade.de(jogador).conquistas_do_jogador()
	for d in McConquistas.definicoes().values():
		if d != null:
			for criterio in d.criterios:
				avancos.award(d, criterio)
	var prog = current_scene.get("progressao")
	prog.fruta = "suna_suna"
	prog.fruta_ativa = true
	prog.skills["fruta"] = maxi(1, int(prog.skills.get("fruta", 0)))
	prog.item_ativo = prog.NENHUM_ITEM
	modo.equipar_fruta(jogador, "suna_suna")
	await quadros(15)
	var c = jogador.get_node("FrutaMinePiece")
	var s = c.suna_nova
	jogador.max_energy = 4000.0
	jogador.energy = 3000.0
	jogador.set_meta("damage_immune", true)
	DanoDaHistoria.ligar_para(true)
	var fator: float = DanoDaHistoria.fator
	ok(s != null and is_instance_valid(s), "a Suna nova é o módulo da fruta")
	ok(c.paralelas == null, "sem técnicas em paralelo do mod: a Suna antiga do fluxo saiu")
	var mapa: Dictionary = c.mapa_de_teclas()
	ok(mapa.get("Z", 0) == 21 and mapa.get("X", 0) == 22 and mapa.get("C", 0) == 24 and mapa.get("V", 0) == 25, "Z/X/C/V mapeadas direto")
	var est: Array = c.estado_das_tecnicas()
	ok(est.size() == 4 and est[0].nome == "Desert Spada" and est[1].nome == "Sables" and est[2].nome == "Desert Girasole" and est[3].nome == "Ground Secco", "HUD: os 4 nomes aprovados")

	var p0: Vector3 = jogador.global_position
	var h: Vector3 = s._horizontal()
	# Grade de blocos de teste: um chão de GRAMA logo abaixo dos pés (para o corte da lâmina e o V virar areia)
	var grade := GradeVoxel.new()
	current_scene.add_child(grade)
	var c0 := GradeVoxel.celula_em(p0)
	var cy := c0.y - 1
	grade.preencher(Vector3i(c0.x - 10, cy, c0.z - 10), Vector3i(c0.x + 10, cy, c0.z + 10), GradeVoxel.GRAMA)

	# ------------------------------------------------ Z: a lâmina aparece PARADA segurando; soltar corre e ERGUE
	var alvo_z := alvo_em(p0 + h * 9.0)
	var cel_cortar := GradeVoxel.celula_em(p0 + h * 5.0)
	cel_cortar.y = cy + 1
	grade.definir(cel_cortar, GradeVoxel.PEDRA)                       # um BLOCO no caminho da lâmina
	ok(grade.obter(cel_cortar) == GradeVoxel.PEDRA, "o bloco foi colocado no caminho")
	await quadros(30)
	jogador.health = jogador.max_health * 0.5
	var vida0: float = jogador.health
	var energia0: float = jogador.energy
	ok(s.iniciar("Z"), "Z: apertar começa a SEGURAR")
	ok(is_equal_approx(jogador.energy, energia0), "segurando não cobra a energia")
	await quadros(45)
	var lam = filhos_de("SunaLamina")
	ok(lam.size() == 1 and not lam[0].ativo, "a lâmina de areia aparece e fica PARADA (segurando)")
	ok(s.paralisa() and jogador.global_position.distance_to(p0) < 0.3, "o jogador está PRESO no lugar")
	ok(jogador.get_meta("custom_pose", "") == "suna_z", "e faz a pose da Desert Spada")
	ok(alvo_z.hits == 0, "nada foi disparado: o alvo à frente está intacto")
	ok(s.soltar("Z"), "Z: soltar dispara")
	ok(jogador.energy < energia0, "soltar COBRA a energia")
	ok(not s.iniciar("Z"), "em recarga")
	await quadros(90)
	ok(alvo_z.hits >= 1 and alvo_z.recebido <= SunaRegras.Z_DANO * fator + 0.01, "a lâmina acertou o alvo no caminho, dano único (%d acertos, %.2f)" % [alvo_z.hits, alvo_z.recebido])
	ok(alvo_z.maior_y > p0.y + 0.3 or alvo_z.velocity.y > 0.0, "a lâmina ERGUEU o alvo (altura máxima %.2f m)" % alvo_z.maior_y)
	ok(jogador.health > vida0, "passiva Drenagem: a vida do jogador subiu (%.1f → %.1f)" % [vida0, jogador.health])
	await quadros(60)
	ok(filhos_de("SunaLamina").is_empty(), "a lâmina some no fim do caminho")
	ok(grade.obter(cel_cortar) == GradeVoxel.AR, "a lâmina CORTOU o bloco que estava à frente")
	ok(grade.obter(Vector3i(cel_cortar.x, cy, cel_cortar.z)) == GradeVoxel.GRAMA, "e deixou o chão (o bloco debaixo) intacto")

	# ------------------------------------------------ Z no AR: bala de areia supercomprimida
	await limpar_alvos()
	jogador.global_position = p0
	jogador.velocity = Vector3.ZERO
	await quadros(30)
	var alvo_b := alvo_em(p0 + h * 10.0)
	await quadros(int(SunaRegras.RECARGA["Z"] * 60.0) + 60)                    # espera a RECARGA do Z (o corte de antes)
	jogador.velocity.y = 14.0                                               # pula
	await quadros(6)
	ok(not jogador.is_on_floor(), "o jogador está NO AR")
	jogador.energy = 3000.0
	ok(s.iniciar("Z") and s._bala != null and s._lamina == null, "no ar o Z vira BALA (não lâmina)")
	await quadros(8)
	if s._bala == null:
		print("test_suna_suna_jogo: sem bala, abortando"); quit(1); return
	ok(not s._bala.ativo and alvo_b.hits == 0, "a bala fica parada enquanto segura")
	var bala: SunaBala = s._bala
	var rumo := (alvo_b.global_position + Vector3.UP * 0.9 - bala.global_position).normalized()
	bala.soltar(rumo)
	s._bala = null
	s.cancelar()                                                              # solta o corpo (a bala já foi)
	await quadros(60)
	ok(not is_instance_valid(bala), "a bala EXPLODIU (e se liberou)")
	ok(alvo_b.hits >= 1 and alvo_b.recebido <= SunaRegras.Z_BALA_DANO * fator + 0.01, "e feriu quem estava perto (%d acertos, %.2f)" % [alvo_b.hits, alvo_b.recebido])
	await quadros(60)

	# ------------------------------------------------ X: tornado cresce parado; soltar suga, levanta, fere e atira
	await limpar_alvos()
	jogador.global_position = p0
	jogador.velocity = Vector3.ZERO
	await quadros(30)
	var ponto: Vector3 = s.ponto_mirado()
	var alvo_x := alvo_em(ponto + Vector3(1.4, 0.9, 0.0))
	await quadros(30)
	ok(s.iniciar("X"), "X: apertar começa a SEGURAR")
	await quadros(60)
	var tor = filhos_de("SunaTornado")
	ok(tor.size() == 1 and not tor[0].ativo, "o tornado nasce no ponto mirado e fica parado")
	ok(alvo_x.hits == 0 and s.paralisa(), "segurando: não fere e o corpo está preso")
	var y_antes: float = alvo_x.global_position.y
	ok(s.soltar("X"), "X: soltar dispara")
	await quadros(70)
	ok(alvo_x.hits >= 2 and alvo_x.recebido <= SunaRegras.X_TETO * fator + 0.01, "dá dano em tiques, até o teto (%d acertos, %.2f ≤ %.2f)" % [alvo_x.hits, alvo_x.recebido, SunaRegras.X_TETO * fator])
	ok(alvo_x.maior_y > y_antes + 1.0, "o tornado LEVANTOU o alvo (%.2f m acima)" % (alvo_x.maior_y - y_antes))
	ok(tor.size() == 1 and is_instance_valid(tor[0]) and tor[0].presos.has(alvo_x), "e o mantém preso na sucção")
	ok(tor.size() == 1 and is_instance_valid(tor[0]) and Vector2(alvo_x.global_position.x - tor[0].global_position.x, alvo_x.global_position.z - tor[0].global_position.z).length() < 2.2, "o preso é CARREGADO junto: segue o tornado que andou (%.1f m do eixo)" % (Vector2(alvo_x.global_position.x - tor[0].global_position.x, alvo_x.global_position.z - tor[0].global_position.z).length() if tor.size() == 1 and is_instance_valid(tor[0]) else -1.0))
	ok(alvo_x.origem_do_ultimo == Vector3.ZERO, "o dano de tique do X chega SEM origem")
	await quadros(190)
	ok(filhos_de("SunaTornado").is_empty(), "o tornado acaba")
	var d_x := alvo_x.global_position - ponto
	d_x.y = 0.0
	ok(d_x.length() > 1.0 or Vector2(alvo_x.velocity.x, alvo_x.velocity.z).length() > 0.5, "o alvo foi atirado para fora")

	# ------------------------------------------------ C: areia movediça puxa, deixa lento, drena
	await limpar_alvos()
	jogador.global_position = p0
	jogador.velocity = Vector3.ZERO
	await quadros(30)
	ponto = s.ponto_mirado()
	var alvo_c := alvo_em(ponto + Vector3(2.2, 0.9, 0.0))
	await quadros(30)
	var xz_c := Vector2(alvo_c.global_position.x, alvo_c.global_position.z)
	ok(s.iniciar("C"), "C: apertar começa a SEGURAR")
	await quadros(50)
	ok(filhos_de("SunaGirasole").size() == 1 and not alvo_c.has_meta("suna_afundado") and alvo_c.hits == 0, "segurando: só o anel gira, ninguém é afetado")
	ok(s.soltar("C"), "C: soltar abre a areia movediça")
	await quadros(110)
	ok(alvo_c.has_meta("suna_afundado"), "quem está dentro AFUNDA (preso na areia)")
	var girasole := filhos_de("SunaGirasole")
	var centro_c: Vector3 = girasole[0].global_position if girasole.size() == 1 else ponto
	var d_c := Vector2(alvo_c.global_position.x - centro_c.x, alvo_c.global_position.z - centro_c.z)
	ok(d_c.length() < 0.9, "o C SUGOU o alvo para o centro (começou a 2,2 m; agora %.2f m) e o dano de tique não o empurrou para fora" % d_c.length())
	ok(alvo_c.origem_do_ultimo == Vector3.ZERO, "o dano de tique do C chega SEM origem (nada de empurrão do Minecraft para fora)")
	ok(alvo_c.hits >= 1 and alvo_c.recebido <= SunaRegras.C_TETO * fator + 0.01, "dano em tiques até o teto (%d acertos, %.2f)" % [alvo_c.hits, alvo_c.recebido])
	await quadros(int(SunaRegras.C_DURACAO * 60.0) + 60)
	ok(filhos_de("SunaGirasole").is_empty(), "a areia movediça acaba")
	await quadros(60)
	ok(not alvo_c.has_meta("suna_afundado"), "no fim a areia solta o alvo")

	# ------------------------------------------------ V: Ground Secco
	await limpar_alvos()
	jogador.global_position = p0
	jogador.velocity = Vector3.ZERO
	await quadros(30)
	var perto := alvo_em(p0 + Vector3(5.0, 0.9, 0.0))
	var meio := alvo_em(p0 + Vector3(0.0, 0.9, -16.0))
	var longe := alvo_em(p0 + Vector3(0.0, 0.9, -32.0))
	await quadros(30)
	ok(s.iniciar("V"), "V: apertar começa a SEGURAR")
	await quadros(45)
	ok(jogador.get_meta("custom_pose", "") == "suna_v", "o jogador se AJOELHA (pose)")
	ok(not perto.has_meta("suna_seco"), "segurando: ainda não secou ninguém")
	ok(s.soltar("V"), "V: soltar dispara a onda")
	await quadros(6)
	ok(s.tremor_amp >= SunaRegras.V_TREMOR and s.tremor_resta > 0.0, "o jogo TREME quando o V dispara")
	await quadros(94)
	var cel_perto := SunaAcerto.topo(grade, p0 + Vector3(5.0, 0.0, 0.0))
	ok(grade.obter(cel_perto) == GradeVoxel.AREIA, "o BLOCO do ambiente sob o alvo virou AREIA")
	ok(perto.has_meta("suna_seco") and meio.has_meta("suna_seco"), "a onda SECA quem está até 20 m")
	ok(not longe.has_meta("suna_seco"), "e não quem está longe")
	ok(perto.has_meta(Lentidao.META), "seco = lento")
	ok(perto.hits >= 1 and perto.recebido <= SunaRegras.V_TETO * fator + 0.01, "dano contínuo, até o teto (%d acertos, %.2f)" % [perto.hits, perto.recebido])
	await quadros(int(SunaRegras.V_DURACAO * 60.0) + 120)
	ok(not perto.has_meta("suna_seco") and not meio.has_meta("suna_seco") and filhos_de("SunaSecco").is_empty(), "tudo volta ao normal no fim")
	var orig := {cel_perto: GradeVoxel.GRAMA}                                    # a volta ao tipo original (a espera real é de 40 s: testa a função direto)
	SunaSecco._restaurar(grade, orig)
	ok(grade.obter(cel_perto) == GradeVoxel.GRAMA and orig.is_empty(), "os blocos VOLTAM ao tipo original")

	# ------------------------------------------------ segurança e cópias remotas
	await limpar_alvos()
	var vitima := alvo_em(p0 + h * 7.0)
	await quadros(30)
	s.aplicar_remoto("lamina", {"dir": h})
	var lr = filhos_de("SunaLamina")
	ok(lr.size() == 1 and not lr[0].com_dano, "remoto: a lâmina aparece como cópia SEM dano")
	s.aplicar_remoto("lamina_soltar", {"dir": h})
	s.aplicar_remoto("tornado", {"ponto": p0 + h * 7.0})
	s.aplicar_remoto("tornado_soltar", {})
	s.aplicar_remoto("girasole", {"ponto": p0 + h * 7.0})
	s.aplicar_remoto("girasole_soltar", {})
	s.aplicar_remoto("secco", {})
	s.aplicar_remoto("secco_soltar", {})
	await quadros(200)
	ok(vitima.hits == 0 and not vitima.has_meta("suna_seco") and not vitima.has_meta(Lentidao.META), "remoto: as quatro cópias passam por cima do alvo SEM ferir, secar nem retardar")
	# ------------------------------------------------ INIMIGO FORTE (09/12/2026): Z acerta o corpo largo; C e X puxam mesmo com a IA fugindo
	await limpar_alvos()
	jogador.global_position = p0
	jogador.velocity = Vector3.ZERO
	jogador.energy = 3000.0
	await quadros(420)                                               # recargas
	var direita := h.cross(Vector3.UP).normalized()
	var chefe_z := Chefe.new()
	current_scene.add_child(chefe_z)
	chefe_z.global_position = p0 + h * 9.0 + direita * 1.9              # 1,9 m ao lado: fora do raio da lâmina pela ORIGEM (1,25), dentro pelo CORPO (1,9 − 1,2)
	chefe_z.fugir_de = p0 - h * 20.0
	alvos_criados.append(chefe_z)
	await quadros(20)
	ok(s.iniciar("Z"), "forte: Z começa")
	await quadros(30)
	ok(s.soltar("Z"), "forte: Z dispara")
	await quadros(100)
	ok(chefe_z.hits >= 1, "o Z ACERTA o inimigo largo que passa rente à lâmina (acertos %d; antes media a origem e errava)" % chefe_z.hits)
	await limpar_alvos()
	jogador.global_position = p0
	jogador.velocity = Vector3.ZERO
	await quadros(420)
	jogador.energy = 3000.0
	ponto = s.ponto_mirado()
	var chefe_c := Chefe.new()
	current_scene.add_child(chefe_c)
	chefe_c.global_position = ponto + Vector3(4.0, 0.9, 0.0)
	chefe_c.fugir_de = ponto
	alvos_criados.append(chefe_c)
	await quadros(20)
	ok(s.iniciar("C"), "forte: C começa")
	await quadros(40)
	ok(s.soltar("C"), "forte: C abre a areia")
	await quadros(30)
	var gc := filhos_de("SunaGirasole")
	var centro_forte: Vector3 = gc[0].global_position if gc.size() == 1 else ponto
	var d0 := Vector2(chefe_c.global_position.x - centro_forte.x, chefe_c.global_position.z - centro_forte.z).length()
	await quadros(150)
	var d1 := Vector2(chefe_c.global_position.x - centro_forte.x, chefe_c.global_position.z - centro_forte.z).length()
	ok(d1 < 1.6 and d1 < d0 + 0.01, "o C PUXA o inimigo que foge (a IA reescreve a velocidade): distância %.2f → %.2f m" % [d0, d1])
	await quadros(int(SunaRegras.C_DURACAO * 60.0) + 60)
	await limpar_alvos()
	jogador.global_position = p0
	jogador.velocity = Vector3.ZERO
	await quadros(780)                                               # recarga do X (12 s)
	jogador.energy = 3000.0
	ponto = s.ponto_mirado()
	var chefe_x := Chefe.new()
	current_scene.add_child(chefe_x)
	chefe_x.global_position = p0 + h * 4.0
	chefe_x.fugir_de = p0
	alvos_criados.append(chefe_x)
	await quadros(20)
	ok(s.iniciar("X"), "forte: X começa")
	await quadros(60)
	ok(s.soltar("X"), "forte: X solta o tornado")
	await quadros(120)
	var tor_f = filhos_de("SunaTornado")
	var d_x_f := 99.0
	if tor_f.size() == 1:
		d_x_f = Vector2(chefe_x.global_position.x - tor_f[0].global_position.x, chefe_x.global_position.z - tor_f[0].global_position.z).length()
	ok(chefe_x.maior_y > p0.y + 1.2, "o X LEVANTA o inimigo forte (altura máxima %.2f m acima do chão)" % (chefe_x.maior_y - p0.y))
	ok(tor_f.size() == 1 and d_x_f < 4.0, "e o CARREGA junto do tornado, mesmo com a IA fugindo (a %.2f m do eixo)" % d_x_f)
	await limpar_alvos()

	s.aplicar_remoto("cancelar", {})
	await quadros(400)
	ok(filhos_de("SunaLamina").is_empty() and filhos_de("SunaTornado").is_empty() and filhos_de("SunaGirasole").is_empty() and filhos_de("SunaSecco").is_empty(), "remoto: as cópias acabam sozinhas")
	await quadros(780)                                               # recarga do X usado no bloco do inimigo forte
	jogador.energy = 3000.0
	ok(s.iniciar("X"), "(segurança) X de novo")
	await quadros(int((SunaRegras.SEGURAR_MAXIMO + 1.0) * 60.0))
	ok(s.segurando == "", "segurou mais de 10 s: a técnica saiu sozinha")

	print("test_suna_suna_jogo: %d verificações, %d falhas" % [total, falhas])
	quit(1 if falhas > 0 else 0)
