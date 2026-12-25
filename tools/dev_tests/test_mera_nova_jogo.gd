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
	modo.set("progresso_forcado", "user://mera_nova_teste.json")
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
	prog.fruta = "mera_mera"
	prog.fruta_ativa = true
	prog.skills["fruta"] = maxi(1, int(prog.skills.get("fruta", 0)))
	prog.item_ativo = prog.NENHUM_ITEM
	modo.equipar_fruta(jogador, "mera_mera")
	await quadros(15)
	var c = jogador.get_node("FrutaMinePiece")
	var m = c.mera
	conferir(is_instance_valid(m), "Mera nova equipada na história")
	if not is_instance_valid(m):
		quit(1)
		return
	conferir(c.mapa_de_teclas() == MeraRegras.NUMERO, "quatro teclas: Z (mod) + X/C/V")
	var nomes: Array = c.estado_das_tecnicas().map(func(s): return s.nome)
	conferir(nomes.size() == 4 and nomes.slice(1) == ["Hiken", "Enjōmō", "Dai Enkai: Entei"], "HUD: Z do mod + os três autorais (%s)" % str(nomes))
	var inicio: Vector3 = jogador.global_position
	var dir: Vector3 = m.direcao()
	var horiz := Vector3(dir.x, 0.0, dir.z).normalized()
	# Z continua do mod: apertar não liga o componente autoral
	jogador.energy = 3000.0
	c.usar_tecla("Z", true)
	await quadros(3)
	conferir(m.segurando == "", "Z segue o fluxo do mod (Mera autoral não segura)")
	c.usar_tecla("Z", false)
	await quadros(30)
	var arvore_falsa: StaticBody3D
	var rocha: StaticBody3D
	var grade_fogo: GradeVoxel
	var cy_fogo := 0
	var mi: MeshInstance3D
	for t: String in ["X", "C", "V"]:
		jogador.global_position = inicio
		jogador.velocity = Vector3.ZERO
		jogador.energy = 3000.0
		var distancia := 9.0 if t == "X" else (8.0 if t == "C" else 14.0)
		var alvo := criar_alvo(inicio + horiz * distancia)
		if t == "C":
			alvo.global_position = inicio + horiz * 8.0 + horiz * MeraRegras.C_RAIO
		# Peças do mapa postas ANTES do golpe (o incêndio lê o mapa quando o muro nasce).
		if t == "C":
			# Grade de blocos (09/12/2026): o fogo vira BLOCOS de verdade sobre o chão.
			grade_fogo = GradeVoxel.new()
			current_scene.add_child(grade_fogo)
			var cc := GradeVoxel.celula_em(inicio + horiz * 8.0)
			cy_fogo = GradeVoxel.celula_em(inicio).y - 1
			grade_fogo.preencher(Vector3i(cc.x - 22, cy_fogo, cc.z - 22), Vector3i(cc.x + 22, cy_fogo, cc.z + 22), GradeVoxel.GRAMA)
			arvore_falsa = StaticBody3D.new()
			arvore_falsa.add_to_group("assets_transformaveis")
			arvore_falsa.name = "arvore_teste"
			current_scene.add_child(arvore_falsa)
			arvore_falsa.global_position = inicio + horiz * 8.0 + horiz.rotated(Vector3.UP, 1.0) * 3.0
			var mod := Node3D.new()
			mod.name = "Modelo"
			mod.set_meta("modelo_id", "floresta_tree_oak_large_green")
			mi = MeshInstance3D.new()
			var caixa := BoxMesh.new()
			caixa.size = Vector3(1.0, 4.0, 1.0)
			mi.mesh = caixa
			mi.position.y = 2.0
			mod.add_child(mi)
			arvore_falsa.add_child(mod)
			rocha = StaticBody3D.new()
			rocha.add_to_group("assets_transformaveis")
			current_scene.add_child(rocha)
			rocha.global_position = arvore_falsa.global_position + horiz * 0.5
			var mod2 := Node3D.new()
			mod2.name = "Modelo"
			mod2.set_meta("modelo_id", "floresta_rock_06")
			var mi2 := MeshInstance3D.new()
			mi2.mesh = BoxMesh.new()
			mod2.add_child(mi2)
			rocha.add_child(mod2)

		await quadros(5)
		var energia: float = jogador.energy
		c.usar_tecla(t, true)
		await quadros(5)
		conferir(m.segurando == t and m.paralisa() and is_instance_valid(m.efeito) and alvo.hits == 0, t + ": segura sem ferir")
		conferir(jogador.get_meta("custom_pose", "") == m.POSE_CARGA[t], t + ": pose de carga própria")
		await quadros(200 if t == "V" else 40)
		energia = jogador.energy
		var e = m.efeito
		c.usar_tecla(t, false)
		conferir(is_equal_approx(jogador.energy, energia - float(MeraRegras.CUSTO[t])), t + ": paga energia ao soltar")
		conferir(jogador.get_meta("custom_pose", "") == m.POSE_GOLPE[t], t + ": pose do golpe própria")
		if t == "X":
			await quadros(4)
			conferir(is_instance_valid(e) and e.ativo and not e.nasceu, "X: punho ainda não nasceu antes do quadro de impacto (0,12 s)")
			await quadros(10)
			conferir(not is_instance_valid(e) or e.nasceu, "X: punho nasce junto com o quadro de impacto")
		await quadros(140)
		conferir(m.segurando == "" and c.recarga_da_tecnica(MeraRegras.NUMERO[t]) > 0.0, t + ": solta e entra em recarga")
		conferir(alvo.hits > 0, t + ": atinge alvo (%d, dano %.0f)" % [alvo.hits, alvo.recebido])
		if t == "X":
			conferir(alvo.recebido >= MeraRegras.X_DANO_PUNHO, "X: dano do punho + explosão (%.0f)" % alvo.recebido)
		if t == "V":
			conferir(alvo.recebido >= MeraRegras.V_DANO_MIN * 0.5, "V carregado: explosão pesada (%.0f)" % alvo.recebido)
		if t == "C":
			# Dano CONSTANTE e fogo no mapa (02/12/2026): peça inflamável dentro do círculo acende; o alvo paga dps*tempo, sem teto.
			var incendios := current_scene.get_children().filter(func(no): return no.get_script() != null and no.get_script().get_global_name() == "MeraIncendio")
			conferir(incendios.size() == 1, "C: o muro cria um incêndio no mapa")
			var fogo_id := BlocosExtras.id_de("fogo_vivo")
			var n_fogo: int = incendios[0].blocos_de_fogo() if incendios.size() == 1 else 0
			conferir(fogo_id != 0 and n_fogo > 40, "C: o fogo vira BLOCOS na grade voxel (%d blocos de fogo)" % n_fogo)
			var no_ar := 0
			for cel in incendios[0].get("_fogo").celulas():
				if grade_fogo.obter(cel) == fogo_id and grade_fogo.obter(Vector3i(cel.x, cel.y - 1, cel.z)) == GradeVoxel.GRAMA:
					no_ar += 1
			conferir(no_ar >= n_fogo - 2 and n_fogo > 0, "C: cada bloco de fogo está SOBRE o chão de grama (%d de %d)" % [no_ar, n_fogo])
			var cel_f: Vector3i = incendios[0].get("_fogo").celulas()[0]
			var no_bloco := criar_alvo((Vector3(cel_f) + Vector3(0.5, 0.0, 0.5)) * GradeVoxel.BLOCO)
			no_bloco.global_position.y = (float(cel_f.y) + 0.1) * GradeVoxel.BLOCO
			await quadros(50)
			conferir(no_bloco.recebido >= MeraRegras.C_DPS_BLOCO * 0.4, "C: quem encosta num bloco de fogo é ferido (%.1f)" % no_bloco.recebido)
			no_bloco.queue_free()
			await quadros(5)
			var r1 := alvo.recebido
			await quadros(60)
			var r2 := alvo.recebido
			conferir(r2 - r1 >= MeraRegras.C_DPS_CHAO * 0.6 and r2 - r1 <= MeraRegras.C_DPS_MURO * 1.6, "C: dano constante por segundo (%.1f em ~1 s)" % (r2 - r1))
			await quadros(120)
			var r3 := alvo.recebido
			await quadros(60)
			conferir(alvo.recebido - r3 >= MeraRegras.C_DPS_CHAO * 0.6, "C: continua ferindo a cada segundo (sem teto): %.0f no total" % alvo.recebido)
			conferir(alvo.recebido > 63.0, "C: sem teto por alvo (%.0f > 63)" % alvo.recebido)
			if not incendios.is_empty():
				conferir(incendios[0].acesas() == 1, "C: a árvore entra em chamas e a rocha não (%d acesa(s))" % incendios[0].acesas())
			var fogo_perto := criar_alvo(arvore_falsa.global_position + Vector3(0.6, 0.0, 0.0))
			await quadros(60)
			conferir(fogo_perto.recebido > 0.0, "C: ficar junto da árvore em chamas fere (%.1f)" % fogo_perto.recebido)
			fogo_perto.queue_free()
			await quadros(500)
			var restos := current_scene.get_children().filter(func(no): return (no.get_script() != null and no.get_script().get_global_name() == "MeraEfeito" and no.tecla == "C") or (no.get_script() != null and no.get_script().get_global_name() == "MeraIncendio"))
			conferir(restos.is_empty(), "C: muro e incêndio somem no fim (nada preso no mapa)")
			var sobrou := 0
			for cx in range(-22, 23):
				for cz in range(-22, 23):
					for dy in [1, 2]:
						var cl := Vector3i(GradeVoxel.celula_em(inicio + horiz * 8.0).x + cx, cy_fogo + dy, GradeVoxel.celula_em(inicio + horiz * 8.0).z + cz)
						if grade_fogo.obter(cl) == fogo_id:
							sobrou += 1
			conferir(sobrou == 0, "C: os blocos de fogo se APAGAM e o ar volta (sobraram %d)" % sobrou)
			grade_fogo.queue_free()
			conferir(mi.material_overlay == null, "C: o mapa volta ao normal (sem carbonização presa)")
			arvore_falsa.queue_free()
			rocha.queue_free()
		conferir(jogador.get_meta("custom_pose", "") == "", t + ": corpo devolvido à locomoção ao fim da pose")
		alvo.queue_free()
		await quadros(3)
	# V com pouca carga fere menos que V carregado
	conferir(MeraRegras.dano_v(0.0) < MeraRegras.dano_v(1.0) and MeraRegras.raio_sol(0.0) < MeraRegras.raio_sol(1.0), "V: carga aumenta dano e tamanho do sol")
	jogador.energy = 3000.0
	c._recargas[MeraRegras.NUMERO["X"]] = 0.0
	conferir(m.iniciar("X"), "carga pode ser reiniciada")
	var carga = m.efeito
	m.cancelar()
	await quadros(2)
	conferir(m.segurando == "" and not is_instance_valid(carga), "cancelamento remove a carga e libera o corpo")
	for nome in ["mera_carga", "mera_hiken", "mera_enjomo", "mera_entei", "mera_explosao"]:
		conferir(ResourceLoader.exists(MeraVisual.SONS + nome + ".wav"), "som existe: " + nome)
	for nome in ["mera_chama_flipbook_4x4_1024", "mera_punho_fogo_512", "mera_anel_fogo_512", "mera_muro_chama_512", "mera_sol_disco_1024", "mera_marca_chao_512", "mera_brasa_128"]:
		conferir(ResourceLoader.exists(MeraVisual.TEX + nome + ".png"), "textura existe: " + nome)
	for nome in ["mera_punho", "mera_lingua", "mera_sol_nucleo", "mera_muro_segmento"]:
		conferir(MeraVisual.malha(nome) != null, "modelo do Blender carrega: " + nome)
	for pose in MeraPoses.GOLPES:
		conferir(MeraPoses.e_golpe(pose) and MeraPoses.toma_o_corpo(pose), "pose registrada: " + pose)
	print("RESULTADO: %d/%d" % [total - falhas, total])
	quit(1 if falhas > 0 else 0)
