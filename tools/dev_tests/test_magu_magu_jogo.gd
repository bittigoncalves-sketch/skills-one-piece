extends SceneTree
## Magu Magu nova no modo história (29/11/2026): Z cabeça de cão, X braço gigante que voa (o MESMO braço), C braço erguido + meteoros em arco,
## V monstro (etapa seguinte). Todas SEGURAM e soltam.
##   godot --headless --path . --script tools/dev_tests/test_magu_magu_jogo.gd
var total := 0
var falhas := 0
var jogador

class Alvo extends StaticBody3D:
	var health := 1000.0
	var hits := 0
	var recebido := 0.0
	var maior_empurrao := 0.0
	func _ready() -> void:
		add_to_group(AlvosDeGolpe.GRUPO)
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape3D.new()
		var esfera := SphereShape3D.new()
		esfera.radius = 0.6
		col.shape = esfera
		add_child(col)
		var hb := Node3D.new()
		hb.name = "Hurtbox"
		add_child(hb)
		var forma := CollisionShape3D.new()
		forma.shape = esfera
		hb.add_child(forma)
	func take_damage(valor: float, _origem: Vector3, rec: Vector3, _stun: float) -> void:
		hits += 1
		recebido += valor
		maior_empurrao = maxf(maior_empurrao, rec.length())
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
			jogador.max_energy = 2000.0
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
	modo.set("progresso_forcado", "user://magu_nova_teste.json")
	root.get_node("GameFlow").start_story()
	await quadros(200)
	jogador = get_first_node_in_group("player")
	var avancos = McEntidade.de(jogador).conquistas_do_jogador()
	for d in McConquistas.definicoes().values():
		if d != null:
			for criterio in d.criterios:
				avancos.award(d, criterio)
	var prog = current_scene.get("progressao")
	prog.fruta = "magu_magu"
	prog.fruta_ativa = true
	prog.skills["fruta"] = maxi(1, int(prog.skills.get("fruta", 0)))
	prog.item_ativo = prog.NENHUM_ITEM
	modo.equipar_fruta(jogador, "magu_magu")
	await quadros(15)
	var c = jogador.get_node("FrutaMinePiece")
	var m = c.magu
	jogador.max_energy = 2000.0
	jogador.energy = 2000.0
	jogador.set_meta("damage_immune", true)
	DanoDaHistoria.ligar_para(true)
	ok(m != null and is_instance_valid(m), "a Magu nova é o módulo da fruta")
	ok(c.paralelas == null, "sem técnicas em paralelo do mod: a Magu antiga saiu")
	var mapa: Dictionary = c.mapa_de_teclas()
	ok(mapa.get("Z", 0) == 21 and mapa.get("X", 0) == 22 and mapa.get("C", 0) == 24 and mapa.get("V", 0) == 25, "Z/X/C/V mapeadas direto")
	var est: Array = c.estado_das_tecnicas()
	ok(est.size() == 4 and est[0].nome == "Inugami Guren" and est[1].nome == "Dai Funka" and est[2].nome == "Ryusei Kazan" and est[3].nome == "Corpo de Magma", "HUD: os 4 nomes novos")

	var cam: Camera3D = jogador._cam
	var frente: Vector3 = -cam.global_basis.z
	frente.y = 0.0
	frente = frente.normalized()
	# Um ponto da linha que o retículo marca, à altura do peito (a câmera olha para baixo: um ponto longe demais ficaria debaixo do chão).
	var na_mira := func(_d: float) -> Vector3:
		var f: Vector3 = -cam.global_basis.z
		var d: float = (cam.global_position.y - 1.0) / maxf(-f.y, 0.05) if f.y < -0.05 else 12.0
		return cam.global_position + f * d
	var fator: float = DanoDaHistoria.fator             # a campanha dá a metade do dano bruto (todas as frutas)

	# ------------------------------------------------ Z: a cabeça aparece PARADA enquanto segura; soltar avança, perfura e detona
	var alvo_z := alvo_em(jogador.global_position + frente * 5.0 + Vector3.UP * 0.9)
	await quadros(3)
	var p0: Vector3 = jogador.global_position
	var energia_antes: float = jogador.energy
	ok(m.iniciar("Z"), "Z: apertar começa a SEGURAR")
	ok(is_equal_approx(jogador.energy, energia_antes), "segurando não cobra a energia ainda")
	await quadros(40)
	var cab = filhos_de("MaguCabeca")
	ok(cab.size() == 1 and cab[0].fase == 0, "a CABEÇA DE CÃO aparece e fica parada (segurando)")
	ok(m.paralisa() and jogador.global_position.distance_to(p0) < 0.3, "o jogador está PRESO no lugar enquanto segura")
	ok(alvo_z.hits == 0, "nada foi disparado: o alvo à frente está intacto")
	var antes_cab: Vector3 = cab[0].global_position
	await quadros(20)
	ok(cab[0].global_position.distance_to(antes_cab) < 0.2, "a cabeça espera parada")
	ok(m.soltar("Z"), "Z: soltar dispara")
	ok(jogador.energy < energia_antes, "soltar COBRA a energia")
	await quadros(60)
	ok(jogador.global_position.distance_to(p0) > 2.0, "o jogador avançou com a cabeça (%.1f m)" % jogador.global_position.distance_to(p0))
	ok(alvo_z.hits >= 1 and alvo_z.recebido > 0.0, "o alvo levou dano (%d acertos, %.1f)" % [alvo_z.hits, alvo_z.recebido])
	ok(alvo_z.recebido <= MaguRegras.dano_total("Z") * fator + 0.01, "e não passou da escala de dano da história (%.2f ≤ %.2f)" % [alvo_z.recebido, MaguRegras.dano_total("Z") * fator])
	await quadros(60)
	ok(filhos_de("MaguCabeca").is_empty(), "a cabeça detona e some")
	ok(not m.iniciar("Z"), "em recarga não aperta de novo")

	# ------------------------------------------------ X: braço gigante cresce no ombro; soltar faz o MESMO braço voar
	await limpar_alvos()
	var base: Vector3 = jogador.global_position
	var alvo_x := alvo_em(na_mira.call(14.0))
	await quadros(3)
	ok(m.iniciar("X"), "X: apertar começa a SEGURAR")
	await quadros(70)
	var br = filhos_de("MaguBraco")
	ok(br.size() == 1 and br[0].gigante and br[0].alfa >= 0.99, "o braço GIGANTE cresceu por inteiro no ombro")
	var ombro: Node3D = jogador._proc_anim.no_do_papel("UpperArm_R")
	ok(is_instance_valid(ombro) and not ombro.visible, "o braço de verdade do jogador SUMIU")
	ok(br[0].ponta.distance_to(br[0].global_position) > 5.0, "é GIGANTE (%.1f m do ombro à ponta)" % br[0].ponta.distance_to(br[0].global_position))
	ok(alvo_x.hits == 0, "alvo intacto enquanto segura")
	var no_antes = br[0]
	var escala_antes: Vector3 = br[0]._malha.scale
	ok(m.soltar("X"), "X: soltar dispara")
	ok(is_instance_valid(no_antes) and no_antes.fase == 1, "o MESMO braço (mesmo nó) passou a VOAR, no instante da soltura")
	ok(no_antes._malha.scale.is_equal_approx(escala_antes), "com a MESMA escala (sem salto)")
	ok(is_instance_valid(ombro) and ombro.visible, "e o braço do jogador voltou no mesmo instante")
	await quadros(140)
	ok(alvo_x.hits >= 1 and is_equal_approx(alvo_x.recebido, MaguRegras.X_DANO * fator), "o alvo levou o dano do Dai Funka (%.2f)" % alvo_x.recebido)
	ok(filhos_de("MaguBraco").is_empty(), "o braço explode e some")

	# ------------------------------------------------ C: braço erguido + meteoros SAINDO DA PONTA em arco
	await limpar_alvos()
	var alvo_c := alvo_em(na_mira.call(14.0))
	await quadros(3)
	ok(m.iniciar("C"), "C: apertar começa a SEGURAR")
	await quadros(50)
	br = filhos_de("MaguBraco")
	ok(br.size() == 1 and not br[0].gigante and br[0].alfa >= 0.99, "o braço de lava (menor) está erguido")
	ok(not ombro.visible, "braço do jogador some também no C")
	ok(filhos_de("MaguMeteoro").is_empty() and alvo_c.hits == 0, "segurando: nada cai ainda")
	ok(m.soltar("C"), "C: soltar começa a chuva")
	await quadros(25)
	var mets := filhos_de("MaguMeteoro")
	ok(mets.size() >= 1, "meteoros no ar (%d)" % mets.size())
	var perto := 99.0
	var subiu := false
	for mt in mets:
		perto = minf(perto, mt.global_position.distance_to(br[0].ponta))
		subiu = subiu or mt.vel.y > 0.0
	ok(perto < 3.5, "o meteoro mais novo está a %.1f m da PONTA do braço (saiu de lá)" % perto)
	ok(subiu, "e há meteoro SUBINDO (arco: sobe para a frente e depois cai)")
	ok(m.paralisa(), "o jogador fica preso enquanto invoca")
	await quadros(260)
	ok(alvo_c.hits >= 1 and alvo_c.recebido <= MaguRegras.C_TETO * fator + 0.01, "o alvo na mira levou dano, até o teto (%.2f ≤ %.2f)" % [alvo_c.recebido, MaguRegras.C_TETO * fator])
	ok(filhos_de("MaguMeteoro").is_empty(), "os meteoros acabaram")
	ok(ombro.visible and not m.paralisa(), "o braço do jogador voltou e o jogador foi solto")
	ok(filhos_de("MaguBraco").is_empty(), "o braço de lava recolheu")

	# ------------------------------------------------ V: segurar = o corpo vira o monstro (parado); soltar = forma de 6 s (aura, velocidade, gotas no clique)
	await limpar_alvos()
	jogador.global_position = jogador.global_position
	var colado := alvo_em(jogador.global_position + frente * 1.4 + Vector3.UP * 0.1)     # colado: queima pela aura
	await quadros(3)
	var vel_antes: float = jogador.speed_multiplier
	var p_v: Vector3 = jogador.global_position
	ok(m.iniciar("V"), "V: apertar começa a SEGURAR")
	await quadros(40)
	var mons = filhos_de("MaguMonstro")
	ok(mons.size() == 1, "o MONSTRO DE LAVA aparece enquanto segura")
	ok(not jogador._char_model.visible, "o corpo de blocos do jogador SOME (o monstro toma o lugar)")
	ok(m.paralisa() and jogador.global_position.distance_to(p_v) < 0.3 and not m.forma_ativa(), "preso no lugar e a forma ainda não começou")
	ok(colado.hits == 0, "a aura ainda não queima")
	ok(m.soltar("V"), "V: soltar inicia a forma")
	ok(m.forma_ativa() and is_equal_approx(jogador.speed_multiplier, vel_antes * MaguRegras.V_VELOCIDADE), "forma ativa e +35 %% de velocidade (%.2f)" % jogador.speed_multiplier)
	ok(not m.paralisa(), "o jogador foi SOLTO para andar como monstro")
	await quadros(60)
	ok(colado.hits >= 1 and colado.recebido <= MaguRegras.V_TETO_AURA * fator + 0.01, "a aura queimou quem encostou (%d pulsos, %.2f ≤ %.2f)" % [colado.hits, colado.recebido, MaguRegras.V_TETO_AURA * fator])
	# animação por código: andar muda a pose do monstro (o tronco/braços saem do repouso)
	var sk: Skeleton3D = mons[0]._sk
	var repouso_braco: Quaternion = sk.get_bone_pose_rotation(sk.find_bone("UpperArm_R"))
	jogador.velocity = frente * 6.0
	await quadros(20)
	jogador.velocity = Vector3.ZERO
	await limpar_alvos()
	var alvo_g := alvo_em(na_mira.call(14.0))
	await quadros(3)
	# braços: o arremesso move a mão para a frente/cima (medido no esqueleto)
	var mao_repouso: Vector3 = mons[0].mao(1)
	m.clique(true)
	ok(m._gota_espera >= 0.0, "o CLIQUE começa o arremesso (os braços recuam)")
	m.clique(false)
	await quadros(18)
	var mao_recuo: Vector3 = mons[0].mao(1)
	await quadros(14)
	var mao_solta: Vector3 = mons[0].mao(1)
	ok(mao_recuo.distance_to(mao_repouso) > 0.1 or mao_solta.distance_to(mao_repouso) > 0.3, "a ANIMAÇÃO move o braço (mão saiu %.2f m do lugar)" % maxf(mao_recuo.distance_to(mao_repouso), mao_solta.distance_to(mao_repouso)))
	var gotas := filhos_de("MaguGota")
	ok(gotas.size() == 2 * MaguRegras.GOTAS_POR_MAO or alvo_g.hits > 0, "as DUAS mãos soltam a rajada de gotas (%d no ar)" % gotas.size())
	ok(not m._tentar_gotas(), "clicar de novo no meio da rajada/recarga não faz nada")
	await quadros(120)
	ok(alvo_g.hits >= 1 and alvo_g.recebido <= MaguRegras.V_TETO_GOTAS * fator + 0.01, "o alvo levou dano das gotas (%d acertos, %.2f ≤ %.2f)" % [alvo_g.hits, alvo_g.recebido, MaguRegras.V_TETO_GOTAS * fator])
	ok(filhos_de("MaguGota").is_empty(), "as gotas acabaram")
	await quadros(300)
	ok(not m.forma_ativa() and filhos_de("MaguMonstro").is_empty(), "a forma acaba em 6 s e o monstro some")
	ok(jogador._char_model.visible and is_equal_approx(jogador.speed_multiplier, vel_antes), "o corpo e a velocidade voltam ao normal")
	ok(not m.iniciar("V"), "V em recarga")

	# ------------------------------------------------ REDE: as cópias que os OUTROS peers desenham (aplicar_remoto) são só visuais, SEM dano
	await limpar_alvos()
	var vitima := alvo_em(na_mira.call(9.0))
	await quadros(3)
	var ator_remoto = jogador
	m.aplicar_remoto("cabeca", {"mira": frente})
	var cab_r = filhos_de("MaguCabeca")
	ok(cab_r.size() == 1 and not cab_r[0].com_dano, "remoto: a cabeça aparece como cópia SEM dano")
	m.aplicar_remoto("cabeca_soltar", {"mira": frente})
	await quadros(60)
	ok(vitima.hits == 0 and filhos_de("MaguCabeca").is_empty(), "remoto: a cabeça passa e detona sem ferir ninguém")
	m.aplicar_remoto("braco", {"ligado": true, "gigante": true, "mira": frente})
	await quadros(60)
	var br_r = filhos_de("MaguBraco")
	ok(br_r.size() == 1 and br_r[0].gigante and not br_r[0].com_dano and br_r[0].alfa >= 0.99, "remoto: o braço gigante cresce no ombro da cópia")
	m.aplicar_remoto("braco_voar", {"dir": frente})
	await quadros(4)
	ok(filhos_de("MaguBraco").size() == 1 and filhos_de("MaguBraco")[0].fase == 1, "remoto: o MESMO braço voa")
	m.aplicar_remoto("braco_explodiu", {"onde": jogador.global_position + frente * 12.0})
	await quadros(3)
	ok(filhos_de("MaguBraco").is_empty() and vitima.hits == 0, "remoto: o servidor manda onde explodiu e o braço some sem dano")
	m.aplicar_remoto("braco", {"ligado": true, "gigante": false, "mira": frente})
	await quadros(50)
	m.aplicar_remoto("braco", {"ligado": false, "gigante": false, "mira": frente})
	await quadros(30)
	ok(filhos_de("MaguBraco").is_empty(), "remoto: o braço do C recolhe")
	var topo: Vector3 = jogador.global_position + Vector3.UP * 2.0
	m.aplicar_remoto("meteoro", {"origem": topo, "vel": MaguRegras.velocidade_balistica(topo, vitima.global_position, 1.8)})
	ok(filhos_de("MaguMeteoro").size() == 1 and not filhos_de("MaguMeteoro")[0].com_dano, "remoto: meteoro em arco sem dano")
	m.aplicar_remoto("gota", {"origem": topo, "vel": MaguRegras.velocidade_balistica(topo, vitima.global_position, 0.8)})
	await quadros(150)
	ok(vitima.hits == 0 and filhos_de("MaguMeteoro").is_empty() and filhos_de("MaguGota").is_empty(), "remoto: meteoro e gota caem e somem SEM ferir o alvo (dano é só do servidor)")
	m.aplicar_remoto("monstro", {"ligado": true})
	await quadros(5)
	ok(filhos_de("MaguMonstro").size() == 1 and not jogador._char_model.visible, "remoto: o monstro aparece e o corpo de blocos some")
	m.aplicar_remoto("arremesso", {})
	await quadros(60)
	m.aplicar_remoto("monstro", {"ligado": false})
	await quadros(5)
	ok(filhos_de("MaguMonstro").is_empty() and jogador._char_model.visible, "remoto: o monstro some e o corpo volta")
	m.aplicar_remoto("cancelar", {})

	print("test_magu_magu_jogo: %d verificações, %d falhas" % [total, falhas])
	quit(1 if falhas > 0 else 0)
