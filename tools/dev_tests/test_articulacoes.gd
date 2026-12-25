extends SceneTree
## Juntas (`src/anim/articulacoes.gd`): por família, a junta dobra em movimento, fica no limite, volta ao neutro,
## as duas metades continuam fechadas (sem fresta) e o custo com 80 criaturas é medido.
## Uso: tools/dev_tests/testar.sh test_articulacoes

const HUMANOIDES := ["pi_bandit_m1", "pi_alvida_ref", "pi_morgan_ref", "pi_koby_ref", "pi_marine_m_normal1_ref", "sop_alvida_boss", "pi_smoker_ref", "pi_crocodile_ref", "pi_mr_1_ref", "pi_bon_clay_ref", "pi_bellamy_ref", "pi_mr_5_ref", "pi_mr_9_ref", "pi_mr_3_ref", "pi_wapol_ref", "pi_dorry_ref", "pi_brogy_ref"]
const BICHOS := ["dawn_animal_lobo", "dawn_animal_vaca", "dawn_animal_galinha", "fauna_macaco", "fauna_aguia", "fauna_harpia", "dawn_animal_caranguejo", "gorila_rei"]

var falhas := 0
var total := 0


func ok(cond: bool, o_que: String) -> void:
	total += 1
	if not cond:
		falhas += 1
		print("❌ FALHA: ", o_que)


func _init() -> void:
	await process_frame
	for id in HUMANOIDES:
		_repouso_identico("res://mapas/modelos/%s.glb" % id)
	for id in BICHOS + ["dawn_animal_galinha", "pi_chouchou", "pi_suzume"]:
		_repouso_identico("res://mapas/modelos/%s.glb" % id)
	_repouso_identico("res://assets/models/pets/gaivota.glb")
	for id in HUMANOIDES:
		_humanoide(id)
	for id in BICHOS:
		_bicho(id)
	_gancho_do_jogo()
	_cao()
	_gaivota()
	_rig_do_jogador()
	_boneco_de_caixas()
	_oficiais()
	_pelicanos()
	_chefe_da_arena()
	_custo()
	print("RESULTADO: %d verificações, falhas=%d" % [total, falhas])
	quit(1 if falhas > 0 else 0)


func _nascer(id: String) -> Dictionary:
	var quem := Node3D.new()
	root.add_child(quem)
	var modelo := (load("res://mapas/modelos/%s.glb" % id) as PackedScene).instantiate() as Node3D
	quem.add_child(modelo)
	var ap := modelo.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if ap != null:
		ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	return {"quem": quem, "modelo": modelo, "ap": ap}


## Toca o clipe e devolve a maior e a menor dobra de cada junta.
func _tocar(c: Dictionary, a: Articulacoes, chaves: Array) -> Dictionary:
	var ap := c["ap"] as AnimationPlayer
	var nome := ""
	for chave in chaves:
		nome = AnimadorDeAnimal._clipe_por_chave(ap.get_animation_list(), chave)
		if not nome.is_empty():
			break
	if nome.is_empty():
		return {}
	a.repousar()
	ap.stop()
	ap.play(nome, 0.0)
	var maior := {}
	var passos := ceili(maxf(ap.get_animation(nome).length, 0.3) * 2.0 * 60.0)
	var dur := ap.get_animation(nome).length
	ap.get_animation(nome).loop_mode = Animation.LOOP_LINEAR if passos > dur * 60.0 else Animation.LOOP_NONE
	for i in passos:
		ap.advance(1.0 / 60.0)
		a.avancar(1.0 / 60.0)
		var f := a.flexoes()
		for k in f:
			var v: float = f[k]
			var antes: Vector2 = maior.get(k, Vector2.ZERO)
			maior[k] = Vector2(minf(antes.x, v), maxf(antes.y, v))
	return maior


func _humanoide(id: String) -> void:
	var c := _nascer(id)
	var antes := _abertas(c["modelo"])
	var a := Articulacoes.instalar(c["quem"], c["modelo"])
	ok(a != null and a.juntas.size() == 4, "%s: quatro juntas (%d)" % [id, 0 if a == null else a.juntas.size()])
	if a == null:
		return
	for j in a.juntas:
		var queda: float = (j["membro"] as Node3D).global_position.y - (j["pivo"] as Node3D).global_position.y
		ok(queda > 0.1, "%s: a junta de %s fica ABAIXO do ombro/quadril (%.2f m)" % [id, (j["membro"] as Node3D).name, queda])
	ok(_abertas(c["modelo"]) <= antes, "%s: o corte não abriu buraco na malha (%d > %d arestas soltas)" % [id, _abertas(c["modelo"]), antes])
	var andar := _tocar(c, a, ["walk"])
	for k in ["right_leg", "left_leg"]:
		var v: Vector2 = andar.get(k, Vector2.ZERO)
		ok(v.y > deg_to_rad(10.0), "%s: joelho %s dobra ao andar (%.0f°)" % [id, k, rad_to_deg(v.y)])
		ok(v.x >= 0.0 and v.y <= Articulacoes.JOELHO_MAX, "%s: joelho %s no limite" % [id, k])
	for k in ["right_arm", "left_arm"]:
		var v: Vector2 = andar.get(k, Vector2.ZERO)
		ok(v.y > deg_to_rad(8.0), "%s: cotovelo %s dobra ao andar (%.0f°)" % [id, k, rad_to_deg(v.y)])
		ok(v.x >= 0.0 and v.y <= Articulacoes.COTOVELO_MAX, "%s: cotovelo %s no limite" % [id, k])
	var soco := _tocar(c, a, ["punch_right", "punch"])
	var cot: Vector2 = soco.get("right_arm", Vector2.ZERO)
	ok(cot.y > deg_to_rad(25.0), "%s: cotovelo dobra no soco (%.0f°)" % [id, rad_to_deg(cot.y)])
	var chute := _tocar(c, a, ["kick_right", "kick"])
	var joe: Vector2 = chute.get("right_leg", Vector2.ZERO)
	ok(joe.y > deg_to_rad(20.0), "%s: joelho dobra no chute (%.0f°)" % [id, rad_to_deg(joe.y)])
	print("  %s andar joelho %.0f° cotovelo %.0f° | soco cotovelo %.0f° | chute joelho %.0f°" % [id,
		rad_to_deg((andar.get("right_leg", Vector2.ZERO) as Vector2).y), rad_to_deg((andar.get("right_arm", Vector2.ZERO) as Vector2).y),
		rad_to_deg(cot.y), rad_to_deg(joe.y)])
	# O pivô de baixo se move de verdade no mundo (não é só o número).
	var pivo := a.juntas[0]["pivo"] as Node3D
	a.juntas[0]["alfa"] = INF
	a._dobrar(a.juntas[0], 1.0)
	ok(pivo.basis.get_rotation_quaternion().angle_to((a.juntas[0]["base"] as Basis).get_rotation_quaternion()) > 0.9, "%s: o pivô gira" % id)
	a.repousar()
	for k in a.flexoes():
		var neutro := 0.0
		ok(is_equal_approx(a.flexoes()[k], neutro), "%s: %s volta ao neutro" % [id, k])
	c["quem"].free()


func _bicho(id: String) -> void:
	var c := _nascer(id)
	var a := Articulacoes.instalar(c["quem"], c["modelo"])
	ok(a != null, "%s: tem junta" % id)
	if a == null:
		return
	var andar := _tocar(c, a, ["walk", "fly", "idle"])
	var texto := ""
	var moveu := 0
	for k in andar:
		var v: Vector2 = andar[k]
		var amp := maxf(absf(v.x), v.y)
		texto += " %s=%.0f°" % [k, rad_to_deg(amp)]
		if amp > deg_to_rad(4.0):
			moveu += 1
		ok(amp <= Articulacoes.JOELHO_MAX, "%s: %s no limite" % [id, k])
		if not k.begins_with("asa") and id != "dawn_animal_caranguejo":     # asa e caranguejo dobram para os dois lados
			ok(v.x >= 0.0, "%s: %s só dobra para um lado" % [id, k])
	ok(moveu >= 2, "%s: ao menos duas juntas dobram (%d)" % [id, moveu])
	print("  %s:%s" % [id, texto])
	if andar.has("asa_d"):
		var voo := _tocar(c, a, ["fly", "flapping"])
		var v: Vector2 = voo.get("asa_d", Vector2.ZERO)
		var amp := maxf(absf(v.x), v.y)
		ok(amp > deg_to_rad(5.0), "%s: a ponta da asa dobra em voo (%.0f°)" % [id, rad_to_deg(amp)])
		print("    %s voo: ponta da asa %.0f°" % [id, rad_to_deg(amp)])
	a.repousar()
	for k in a.flexoes():
		ok(a.flexoes()[k] < 0.11, "%s: %s volta ao neutro" % [id, k])
	c["quem"].free()


func _cao() -> void:
	var c := _nascer("pi_chouchou")
	var a := Articulacoes.instalar(c["quem"], c["modelo"])
	ok(a != null and a.juntas.size() == 4, "chouchou: quatro patas com joelho")
	if a == null:
		return
	var andar := _tocar(c, a, ["walk"])
	var moveu := 0
	for k in andar:
		if (andar[k] as Vector2).y > deg_to_rad(8.0):
			moveu += 1
	ok(moveu == 4, "chouchou: as quatro patas dobram ao andar (%d)" % moveu)
	c["quem"].free()


func _gaivota() -> void:
	var quem := Node3D.new()
	root.add_child(quem)
	var modelo := (load("res://assets/models/pets/gaivota.glb") as PackedScene).instantiate() as Node3D
	quem.add_child(modelo)
	var a := Articulacoes.instalar(quem, modelo)
	ok(a != null and a.juntas.size() == 2, "gaivota: duas pernas com junta")
	if a == null:
		return
	var an: Node3D = preload("res://src/historia/pets/animador_gaivota.gd").new()
	quem.add_child(an)
	an.call("montar", modelo)
	var maior := 0.0
	for i in 90:
		an.call("animar", 1.0 / 60.0, {}, 0.0, 0.0, 1.0)
		a.avancar(1.0 / 60.0)
		for k in a.flexoes():
			maior = maxf(maior, a.flexoes()[k])
	ok(maior > deg_to_rad(8.0), "gaivota: a perna dobra no passo (%.0f°)" % rad_to_deg(maior))
	quem.free()


## Boneco de duelo, bandido e NPCs de rig: quem anima é o `ProceduralAnimator` (juntas próprias). Aqui só se mede que dobram.
func _rig_do_jogador() -> void:
	for id in ["npc_coby", "boneco_de_duelo"]:
		var quem := Node3D.new()
		root.add_child(quem)
		var modelo := (load("res://mapas/modelos/%s.glb" % id) as PackedScene).instantiate() as Node3D
		quem.add_child(modelo)
		var pa := ProceduralAnimator.new()
		quem.add_child(pa)
		pa.setup(BodyScanner.scan(modelo))
		var juntas := {}
		for nome in ["Shin_L", "Shin_R", "ForeArm_L", "ForeArm_R"]:
			var no := modelo.find_child(nome, true, false) as Node3D
			if no != null:
				juntas[nome] = [no, no.quaternion, 0.0]
		for i in 120:
			pa.update(Vector3(0, 0, -4.0), true, false, 1.0 / 60.0, 0.0)
			for k in juntas:
				juntas[k][2] = maxf(juntas[k][2], (juntas[k][0] as Node3D).quaternion.angle_to(juntas[k][1]))
		var texto := ""
		for k in juntas:
			texto += " %s=%.0f°" % [k, rad_to_deg(juntas[k][2])]
			ok(juntas[k][2] > deg_to_rad(5.0), "%s (rig): %s dobra andando" % [id, k])
		ok(juntas.size() == 4, "%s (rig): tem as quatro juntas" % id)
		print("  %s (ProceduralAnimator):%s" % [id, texto])
		quem.free()


## O caminho do jogo: quem chama `VidaDoNpc.instalar` (inimigo, selvagem, tripulante, vendedor) ganha as juntas.
func _gancho_do_jogo() -> void:
	var c := _nascer("pi_bandit_m1")
	VidaDoNpc.instalar(c["quem"], c["modelo"])
	ok((c["quem"] as Node).has_node("Articulacoes"), "gancho: VidaDoNpc.instalar liga as juntas")
	c["quem"].free()


## Morador da Dawn, preso, jóquei e recruta civil: o boneco em caixas do `PlayerRig` (o mesmo `vestir_corpo` do jogo).
func _boneco_de_caixas() -> void:
	var quem := Node3D.new()
	root.add_child(quem)
	var rig: Node = load("res://src/historia/dawn/moradores/morador_da_dawn.gd").vestir_corpo(quem, {})
	var pa: Node = rig.call("procedural")
	var modelo: Node3D = rig.call("modelo")
	var juntas := {}
	for nome in ["Shin_L", "Shin_R", "ForeArm_L", "ForeArm_R"]:
		var no := modelo.find_child(nome, true, false) as Node3D
		if no != null:
			juntas[nome] = [no, no.quaternion, 0.0]
	ok(juntas.size() == 4, "boneco de caixas (morador): tem as quatro juntas (%d)" % juntas.size())
	for i in 120:
		pa.call("update", Vector3(0, 0, -4.0), true, false, 1.0 / 60.0, 0.0)
		for k in juntas:
			juntas[k][2] = maxf(juntas[k][2], (juntas[k][0] as Node3D).quaternion.angle_to(juntas[k][1]))
	var texto := ""
	for k in juntas:
		texto += " %s=%.0f°" % [k, rad_to_deg(juntas[k][2])]
		ok(juntas[k][2] > deg_to_rad(5.0), "boneco de caixas: %s dobra andando" % k)
	print("  boneco de caixas (morador):%s" % texto)
	quem.free()


## Doll e Tashigi (`of_*`) têm joelho e cotovelo no próprio esqueleto: mede a dobra nos clipes e confere que nada é cortado.
func _oficiais() -> void:
	for id in ["doll", "tashigi"]:
		var quem := Node3D.new()
		root.add_child(quem)
		var corpo := (load("res://assets/models/oficiais/%s.scn" % id) as PackedScene).instantiate() as Node3D
		quem.add_child(corpo)
		var ap := corpo.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		var antes := _triangulos(quem)
		var novas := Articulacoes.instalar(quem, corpo)
		# Nada instalado: a lista de triângulos tem de ser a mesma, byte a byte.
		ok(novas == null and antes == _triangulos(quem), "%s: já tem as juntas, o modelo aprovado não é tocado" % id)
		for clipe in ["walk", "run"]:
			if not ap.has_animation(clipe):
				print("  %s: sem clipe %s" % [id, clipe])
				continue
			var dobra := _dobra_dos_ossos(corpo, ap, clipe, ["Shin_L", "Shin_R", "ForeArm_L", "ForeArm_R"])
			print("  %s %s: %s" % [id, clipe, dobra])
			ok(dobra["Shin_L"] > 15 and dobra["Shin_R"] > 15, "%s %s: joelhos dobram" % [id, clipe])
			# Tashigi anda com a guarda da espada (braços parados de propósito).
			if id == "doll":
				ok(dobra["ForeArm_L"] > 5 and dobra["ForeArm_R"] > 5, "%s %s: cotovelos dobram" % [id, clipe])
		quem.free()


func _dobra_dos_ossos(corpo: Node, ap: AnimationPlayer, clipe: String, nomes: Array) -> Dictionary:
	var esq := corpo.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	ap.play(clipe)
	ap.advance(0.0)
	var inicio := {}
	var amp := {}
	for n in nomes:
		inicio[n] = esq.get_bone_pose_rotation(esq.find_bone(n))
		amp[n] = 0
	var passo := ap.get_animation(clipe).length / 24.0
	for i in 24:
		ap.advance(passo)
		for n in nomes:
			amp[n] = maxi(amp[n], int(rad_to_deg(esq.get_bone_pose_rotation(esq.find_bone(n)).angle_to(inicio[n]))))
	return amp


## O pelicano do dono (perna em 4 ossos, já animada) e o voxel da fauna (junta nova nas duas pernas).
func _pelicanos() -> void:
	var p := (load("res://mapas/modelos/pelican_-_animated_low_poly.glb") as PackedScene).instantiate() as Node3D
	root.add_child(p)
	var ap := p.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	var clipe := ""
	for c in ap.get_animation_list():
		if String(c).ends_with("pelican_walk"):
			clipe = c
	var dobra := _dobra_dos_ossos(p, ap, clipe, ["Foot_02_L_09", "Foot_03_L_010", "Foot_02_R_013", "Foot_03_R_014"])
	print("  pelicano (ossos próprios) andar: %s" % dobra)
	for n in dobra:
		ok(dobra[n] > 20, "pelicano: %s dobra ao andar" % n)
	p.free()
	_bicho("fauna_pelicano")


## O chefe da arena (fora do Modo História) usa o `ProceduralAnimator`: joelho e cotovelo do próprio rig.
func _chefe_da_arena() -> void:
	var definicao: Resource = load("res://assets/bosses/buggy/buggy_definition.tres")
	var dados: Dictionary = definicao.visual.instantiate_visual()
	var modelo: Node3D = dados.node
	root.add_child(modelo)
	var pa: Node = ProceduralAnimator.new()
	root.add_child(pa)
	pa.setup(BodyScanner.scan(modelo))
	var esq: Skeleton3D = BodyScanner._find_skeleton(modelo)
	var juntas := {}
	for lado in ["L", "R"]:
		for papel in ["Shin_", "ForeArm_"]:
			var nome: String = definicao.visual.bone_map.get(papel + lado, papel + lado)
			var i := esq.find_bone(nome)
			ok(i >= 0, "chefe da arena: tem o osso %s" % nome)
			if i >= 0:
				juntas[papel + lado] = [i, esq.get_bone_pose_rotation(i), 0]
	for q in 120:
		pa.update(Vector3(0, 0, -4.0), true, false, 1.0 / 60.0, 0.0)
		for k in juntas:
			juntas[k][2] = maxi(juntas[k][2], int(rad_to_deg(esq.get_bone_pose_rotation(juntas[k][0]).angle_to(juntas[k][1]))))
	for k in juntas:
		print("  chefe da arena %s: %d°" % [k, juntas[k][2]])
		ok(juntas[k][2] > 5, "chefe da arena: %s dobra andando" % k)
	pa.free()
	modelo.free()


func _custo() -> void:
	var todos: Array = []
	for i in 80:
		var c := _nascer(HUMANOIDES[i % HUMANOIDES.size()])
		var t := Time.get_ticks_usec()
		var a := Articulacoes.instalar(c["quem"], c["modelo"])
		c["instalar"] = Time.get_ticks_usec() - t
		c["a"] = a
		(c["ap"] as AnimationPlayer).play("walk")
		todos.append(c)
	var soma := 0
	for c in todos:
		soma += c["instalar"]
	var gasto := 0
	var medidos := 600
	for q in medidos:
		for c in todos:
			(c["ap"] as AnimationPlayer).advance(1.0 / 60.0)      # membros andando: o caso caro
		var t0 := Time.get_ticks_usec()
		for c in todos:
			(c["a"] as Articulacoes).processar(1.0 / 60.0, q)
		gasto += Time.get_ticks_usec() - t0
	var us := float(gasto) / medidos
	print("CUSTO: 80 humanoides andando, todos perto = %.0f µs/quadro; instalar média %.2f ms (cache quente)" % [us, soma / 80.0 / 1000.0])
	# Só as juntas. O total com o animador se mede no mesmo jogo por tools/dev_tests/medir_custo_npcs.sh.
	ok(us < 1000.0, "juntas sozinhas abaixo de 1 ms (%.0f µs)" % us)
	for c in todos:
		c["quem"].free()


## APARÊNCIA PROTEGIDA: em repouso, os triângulos VISÍVEIS com juntas são os de antes (posição, UV, cor, material).
func _repouso_identico(caminho: String) -> void:
	var id := caminho.get_file().get_basename()
	var quem := Node3D.new()
	root.add_child(quem)
	var modelo := (load(caminho) as PackedScene).instantiate() as Node3D
	quem.add_child(modelo)
	var antes := _triangulos(quem)
	var a := Articulacoes.instalar(quem, modelo)
	if a == null:
		ok(false, "%s: sem juntas para comparar" % id)
		quem.free()
		return
	var erro := _diferenca(antes, _triangulos(quem))
	ok(erro.is_empty(), "%s: repouso idêntico (%s)" % [id, erro])
	# Controle: dobrada, a mesma medição TEM de acusar diferença.
	for j in a.juntas:
		a._dobrar(j, 0.9)
	ok(not _diferenca(antes, _triangulos(quem)).is_empty(), "%s: a medição enxerga a junta dobrada" % id)
	a.repousar()
	erro = _diferenca(antes, _triangulos(quem))
	ok(erro.is_empty(), "%s: idêntico depois de dobrar e voltar (%s)" % [id, erro])
	print("  repouso %s: %d triângulos, %s" % [id, antes.size(), "idêntico" if erro.is_empty() else erro])
	quem.free()


## Triângulos visíveis no espaço do mundo (pele: pose atual dos ossos × bind).
func _triangulos(raiz: Node3D) -> Array:
	var saida: Array = []
	for m in raiz.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		var esq := mi.get_node_or_null(mi.skeleton) as Skeleton3D
		var poses: Array[Transform3D] = []
		if esq != null and mi.skin != null:
			for b in mi.skin.get_bind_count():
				var osso := mi.skin.get_bind_bone(b) if String(mi.skin.get_bind_name(b)).is_empty() else esq.find_bone(mi.skin.get_bind_name(b))
				poses.append(_global_do_osso(esq, osso) * mi.skin.get_bind_pose(b))
		for s in mi.mesh.get_surface_count():
			var arr := mi.mesh.surface_get_arrays(s)
			var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var uv: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV] if arr[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
			var cor: PackedColorArray = arr[Mesh.ARRAY_COLOR] if arr[Mesh.ARRAY_COLOR] != null else PackedColorArray()
			var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var mat := mi.material_override if mi.material_override != null else mi.get_active_material(s)
			if mat is BaseMaterial3D:
				ok(not (mat as BaseMaterial3D).normal_enabled, "%s: material sem mapa de normal (o corte não guarda tangentes)" % mi.name)
			var total := idx.size() if not idx.is_empty() else v.size()
			for i in range(0, total, 3):
				var p: Array = []
				var t: Array = []
				var c: Array = []
				for k in 3:
					var n := idx[i + k] if not idx.is_empty() else i + k
					var ponto := v[n]
					if not poses.is_empty():
						var ossos: PackedInt32Array = arr[Mesh.ARRAY_BONES]
						var pesos: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
						var por := ossos.size() / v.size()
						var soma := Vector3.ZERO
						for w in por:
							soma += (poses[ossos[n * por + w]] * v[n]) * pesos[n * por + w]
						ponto = esq.global_transform * soma
					else:
						ponto = mi.global_transform * ponto
					p.append(ponto)
					t.append(uv[n] if not uv.is_empty() else Vector2.ZERO)
					c.append(cor[n] if not cor.is_empty() else Color.WHITE)
				if ((p[1] - p[0]) as Vector3).cross(p[2] - p[0]).length() > 1e-9:
					saida.append([mat, p, t, c])
	return saida


func _global_do_osso(esq: Skeleton3D, osso: int) -> Transform3D:
	var t := Transform3D.IDENTITY
	while osso >= 0:
		t = esq.get_bone_pose(osso) * t
		osso = esq.get_bone_parent(osso)
	return t


## "" = mesma superfície: mesma área por material e cada triângulo de depois dentro de um de antes, com o mesmo UV e cor.
func _diferenca(antes: Array, depois: Array) -> String:
	var areas := {}
	var por_mat := {}
	for lado in 2:
		for t in (antes if lado == 0 else depois):
			var p: Array = t[1]
			var area: float = ((p[1] - p[0]) as Vector3).cross(p[2] - p[0]).length() * 0.5
			areas[t[0]] = float(areas.get(t[0], 0.0)) + (area if lado == 0 else -area)
	for m in areas:
		if absf(areas[m]) > 2e-4:
			return "área mudou %.5f m²" % areas[m]
	for t in antes:
		var p: Array = t[1]
		var caixa := AABB(p[0], Vector3.ZERO).expand(p[1]).expand(p[2]).grow(0.0005)
		por_mat.get_or_add(t[0], []).append([caixa, p, t[2], t[3], ((p[1] - p[0]) as Vector3).cross(p[2] - p[0]).normalized()])
	for t in depois:
		var p: Array = t[1]
		var meio: Vector3 = (p[0] + p[1] + p[2]) / 3.0
		var normal := ((p[1] - p[0]) as Vector3).cross(p[2] - p[0]).normalized()
		var maior := maxf(p[0].distance_to(p[1]), maxf(p[1].distance_to(p[2]), p[2].distance_to(p[0])))
		if ((p[1] - p[0]) as Vector3).cross(p[2] - p[0]).length() / maior < 1e-5:
			continue                                 # lasca com menos de 0,01 mm de largura: a normal é ruído (a área dela já entrou na soma)
		var achou := false
		for o in por_mat.get(t[0], []):
			if not (o[0] as AABB).has_point(meio):
				continue
			var q: Array = o[1]
			if normal.dot(o[4]) < 0.99 or absf((meio - (q[0] as Vector3)).dot(o[4])) > 0.0005:
				continue
			var serve := true
			for k in 3:
				var b := Geometry3D.get_triangle_barycentric_coords(p[k], q[0], q[1], q[2])
				if ((b.x < -0.02 or b.y < -0.02 or b.z < -0.02) and _fora(p[k], q) > 1e-4) \
						or ((o[2][0] as Vector2) * b.x + o[2][1] * b.y + o[2][2] * b.z).distance_to(t[2][k]) > 0.002 \
						or not ((o[3][0] as Color) * b.x + o[3][1] * b.y + o[3][2] * b.z).is_equal_approx(t[3][k]):
					serve = false
					break
			if serve:
				achou = true
				break
		if not achou:
			return "triângulo fora do original em %s" % meio
	return ""


## Distância (m) de um ponto do plano à borda do triângulo. Baricêntrica sozinha mente em face de 60 cm × 0,5 mm (Kuro).
func _fora(ponto: Vector3, q: Array) -> float:
	var d := INF
	for k in 3:
		d = minf(d, Geometry3D.get_closest_point_to_segment(ponto, q[k], q[(k + 1) % 3]).distance_to(ponto))
	return d


## Arestas usadas um número ímpar de vezes (boca aberta), juntando peça e tampa de cada metade de membro.
func _abertas(modelo: Node) -> int:
	var soma := 0
	for nome in ["right_arm", "left_arm", "right_leg", "left_leg"]:
		var membro := modelo.find_child(nome, true, false) as Node3D
		if membro == null:
			continue
		var pecas: Array = membro.find_children("*", "MeshInstance3D", true, false)
		if membro is MeshInstance3D:
			pecas.append(membro)
		var grupos := {}                 # [peça original, metade] → usos de aresta
		for p in pecas:
			var mi := p as MeshInstance3D
			if mi.mesh == null or str(mi.name).begins_with("item"):
				continue
			var base := str(mi.name).replace("_tampa", "")
			var usos: Dictionary = grupos.get_or_add(base, {})
			var faces := mi.mesh.get_faces()
			for i in range(0, faces.size(), 3):
				for k in 3:
					var a := Vector3i((faces[i + k] * 1000.0).round())
					var b := Vector3i((faces[i + (k + 1) % 3] * 1000.0).round())
					var chave := [a, b] if a < b else [b, a]
					usos[chave] = int(usos.get(chave, 0)) + 1
		for base in grupos:
			for chave in grupos[base]:
				# Abaixo de 5 mm não há o que ver (lasquinhas de enfeite fundidas pelo arredondamento de 1 mm).
				if grupos[base][chave] % 2 == 1 and Vector3(chave[0] - chave[1]).length() > 5.0:
					soma += 1
					print("    aresta solta: ", base, " ", Vector3(chave[0]) / 1000.0, " ", Vector3(chave[1]) / 1000.0)
	return soma
