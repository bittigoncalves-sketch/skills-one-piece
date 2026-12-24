extends SceneTree
## Grama interativa (12/12/2026): plantio determinístico no mesher, 1 MultiMesh por seção, corpos que dobram a grama e vento.
##   "$(./find_godot.sh)" --headless --path . --script tools/dev_tests/test_grama_interativa.gd
var _falhas := 0


func ok(rotulo: String, cond: bool) -> void:
	print(("  ok  " if cond else "  FALHA  ") + rotulo)
	if not cond:
		_falhas += 1


func q(n: int) -> void:
	for i in n:
		await physics_frame


func _init() -> void:
	_rodar.call_deferred()


## Seção de teste: terra até y=2, grama em y=3 (topo exposto), `acima` em y=4 (0 = ar).
func _secao(acima := 0, so_terra := false) -> PackedInt32Array:
	var d := PackedInt32Array()
	d.resize(GradeVoxel.VOLUME)
	for z in GradeVoxel.LADO:
		for x in GradeVoxel.LADO:
			for y in 3:
				d[x + GradeVoxel.LADO * (y + GradeVoxel.LADO * z)] = TiposDeBloco.TERRA
			d[x + GradeVoxel.LADO * (3 + GradeVoxel.LADO * z)] = TiposDeBloco.TERRA if so_terra else TiposDeBloco.GRAMA
			if acima != 0:
				d[x + GradeVoxel.LADO * (4 + GradeVoxel.LADO * z)] = acima
	return d


func _vizinhas() -> Array[PackedInt32Array]:
	var v: Array[PackedInt32Array] = []
	for i in 6:
		v.append(PackedInt32Array())
	return v


func _rodar() -> void:
	TiposDeBloco.iniciar()
	TexturasDeBloco.iniciar()
	var f := GramaInterativa.FLOATS_POR_TUFO

	GramaInterativa.zonas_ligadas = false          # zonas têm teste próprio (test_grama_zonas)
	print("-- plantio no mesher --")
	var a: Dictionary = GradeVoxel.malhar(_secao(), _vizinhas(), Vector3i(2, 0, 3))
	var g: PackedFloat32Array = a["grama"]
	var n := g.size() / f
	ok("há tufos (%d)" % n, n > 0)
	ok("buffer múltiplo de %d floats" % f, g.size() % f == 0)
	var esperado := 32.0 * 32.0 * GramaInterativa.DENSIDADE
	ok("densidade perto de %.0f (±12%%): %d" % [esperado, n], absf(float(n) - esperado) < esperado * 0.12)
	var longe: PackedFloat32Array = a["grama_longe"]
	var nl := longe.size() / f
	var esp_l := 32.0 * 32.0 * GramaInterativa.CARTOES
	ok("cartões distantes: %d (esperado ~%.0f ±15%%), múltiplo de %d" % [nl, esp_l, f], longe.size() % f == 0 and absf(float(nl) - esp_l) < esp_l * 0.15)
	ok("a grama distante usa bem menos memória que os tufos (%.0f%%)" % (100.0 * longe.size() / g.size()), longe.size() < g.size() / 2)
	var topo := float(8) * GradeVoxel.BLOCO * 0.5
	var dentro := true
	var no_topo := true
	for i in n:
		var ox := g[i * f + 3]
		var oy := g[i * f + 7]
		var oz := g[i * f + 11]
		if ox < 0.0 or ox > GradeVoxel.LADO * GradeVoxel.BLOCO or oz < 0.0 or oz > GradeVoxel.LADO * GradeVoxel.BLOCO:
			dentro = false
		if absf(oy - 4.0 * GradeVoxel.BLOCO) > 0.001:
			no_topo = false
	ok("todos dentro da seção", dentro)
	ok("todos no topo da grama (y = 4 blocos = %.2f m)" % (4.0 * GradeVoxel.BLOCO), no_topo)
	var b: Dictionary = GradeVoxel.malhar(_secao(), _vizinhas(), Vector3i(2, 0, 3))
	ok("determinístico: refazer a seção devolve a MESMA grama", (b["grama"] as PackedFloat32Array) == g)
	var c: Dictionary = GradeVoxel.malhar(_secao(), _vizinhas(), Vector3i(3, 0, 3))
	ok("seção vizinha tem outro padrão", (c["grama"] as PackedFloat32Array) != g)
	var so_terra: Dictionary = GradeVoxel.malhar(_secao(0, true), _vizinhas(), Vector3i(2, 0, 3))
	ok("terra sem grama não ganha tufo", (so_terra["grama"] as PackedFloat32Array).is_empty())
	var agua: Dictionary = GradeVoxel.malhar(_secao(TiposDeBloco.AGUA), _vizinhas(), Vector3i(2, 0, 3))
	ok("debaixo d'água não nasce grama", (agua["grama"] as PackedFloat32Array).is_empty())
	var coberta: Dictionary = GradeVoxel.malhar(_secao(TiposDeBloco.PEDRA), _vizinhas(), Vector3i(2, 0, 3))
	ok("grama coberta por bloco sólido não nasce", (coberta["grama"] as PackedFloat32Array).is_empty())
	GramaInterativa.ligada = false
	var desl: Dictionary = GradeVoxel.malhar(_secao(), _vizinhas(), Vector3i(2, 0, 3))
	GramaInterativa.ligada = true
	ok("GRAMA=0 (ligada=false) não planta", (desl["grama"] as PackedFloat32Array).is_empty())
	ok("a malha dos blocos é a mesma com ou sem grama", (desl["vertices"] as PackedVector3Array).size() == (a["vertices"] as PackedVector3Array).size())

	print("-- custo do plantio no mesher --")
	var t0 := Time.get_ticks_usec()
	for i in 20:
		GradeVoxel.malhar(_secao(), _vizinhas(), Vector3i(i, 0, 0))
	var com := (Time.get_ticks_usec() - t0) / 20000.0
	GramaInterativa.ligada = false
	t0 = Time.get_ticks_usec()
	for i in 20:
		GradeVoxel.malhar(_secao(), _vizinhas(), Vector3i(i, 0, 0))
	var sem := (Time.get_ticks_usec() - t0) / 20000.0
	GramaInterativa.ligada = true
	print("  malhar de uma seção: %.2f ms com grama, %.2f ms sem (+%.2f ms, em thread)" % [com, sem, com - sem])
	ok("o plantio custa menos de 6 ms por seção cheia de grama", com - sem < 6.0)

	print("-- a malha do tufo --")
	var m := GramaInterativa.malha()
	var arr := m.surface_get_arrays(0)
	ok("tufo: %d vértices, %d triângulos" % [(arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size(), (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3],
		(arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() <= 40 and (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3 <= 20)
	ok("shader carregou", GramaInterativa.material().shader != null)

	print("-- na árvore: 1 MultiMesh por seção, refeito ao editar --")
	var grade := GradeVoxel.new()
	root.add_child(grade)
	await q(3)
	grade.preencher(Vector3i(0, 0, 0), Vector3i(15, 2, 15), TiposDeBloco.TERRA)
	grade.preencher(Vector3i(0, 3, 0), Vector3i(15, 3, 15), TiposDeBloco.GRAMA)
	grade.esperar_tudo()
	await q(2)
	var no := grade.no_da_secao(Vector3i(0, 0, 0))
	var gr: MultiMeshInstance3D = no.get_node_or_null("Malha/Grama") as MultiMeshInstance3D if no != null else null
	ok("a seção tem o nó Grama (filho da malha)", gr != null)
	if gr != null:
		var antes := gr.multimesh.instance_count
		ok("instâncias = tufos do mesher (%d)" % antes, antes > 500 and antes == (GradeVoxel.malhar(grade._secoes[Vector3i(0, 0, 0)], _vizinhas(), Vector3i(0, 0, 0))["grama"] as PackedFloat32Array).size() / f)
		var lg := no.get_node_or_null("Malha/GramaLonge") as MultiMeshInstance3D
		ok("a seção tem o nó GramaLonge com mais alcance que os tufos", lg != null and lg.visibility_range_end > gr.visibility_range_end + 40.0)
		ok("sem sombra projetada", gr.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		ok("sai do desenho a %.0f m" % gr.visibility_range_end, gr.visibility_range_end > 30.0)
		grade.preencher(Vector3i(0, 4, 0), Vector3i(7, 4, 15), TiposDeBloco.PEDRA)       # cobre metade
		grade.esperar_tudo()
		await q(2)
		var depois := (grade.no_da_secao(Vector3i(0, 0, 0)).get_node("Malha/Grama") as MultiMeshInstance3D).multimesh.instance_count
		ok("cobrir metade tira os tufos de baixo (%d → %d)" % [antes, depois], depois < antes * 0.65 and depois > antes * 0.35)
		grade.preencher(Vector3i(0, 3, 0), Vector3i(15, 3, 15), TiposDeBloco.TERRA)
		grade.preencher(Vector3i(0, 4, 0), Vector3i(7, 4, 15), TiposDeBloco.AR)
		grade.esperar_tudo()
		await q(2)
		ok("trocar a grama por terra tira o nó Grama", grade.no_da_secao(Vector3i(0, 0, 0)).get_node_or_null("Malha/Grama") == null)

	print("-- corpos dobram a grama --")
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.global_position = Vector3(0, 3, 6)
	cam.current = true
	var corpo := Node3D.new()
	corpo.add_to_group("player")
	root.add_child(corpo)
	corpo.global_position = Vector3(1, 0, 1)
	await q(30)
	var mgr := root.get_node_or_null("GramaInterativa")
	ok("o gerenciador existe (um só)", mgr != null)
	var cp: PackedVector4Array = GramaInterativa.material().get_shader_parameter("corpos")
	ok("corpo 0 = o jogador (%.1f, %.1f) raio %.1f" % [cp[0].x, cp[0].z, cp[0].w], absf(cp[0].x - 1.0) < 0.01 and absf(cp[0].z - 1.0) < 0.01 and cp[0].w > 0.0)
	for k in 12:                                             # anda: deixa trilha
		corpo.global_position += Vector3(0.6, 0, 0)
		await q(4)
	cp = GramaInterativa.material().get_shader_parameter("corpos")
	var trilha := 0
	for i in range(1, GramaInterativa.N_CORPOS):
		if cp[i].w > 0.0:
			trilha += 1
	ok("andando deixa trilha (%d pontos)" % trilha, trilha >= 3)
	await q(160)                                             # parado: a trilha some
	cp = GramaInterativa.material().get_shader_parameter("corpos")
	var restou := 0
	for i in range(1, GramaInterativa.N_CORPOS):
		if cp[i].w > 0.0:
			restou += 1
	ok("parado, a grama volta de pé (trilha restante: %d)" % restou, restou == 0)
	corpo.global_position = Vector3(500, 0, 500)
	await q(20)
	cp = GramaInterativa.material().get_shader_parameter("corpos")
	ok("corpo longe da câmera não entra", cp[0].w == 0.0)

	print("-- vento --")
	VentoDaGrama.definir(PI * 0.5, 0.6, 2.0, false)
	var vv := VentoDaGrama.vetor(3.0)
	ok("direção do vento (+z) e força", absf(vv.x) < 0.001 and absf(vv.y - 1.0) < 0.001 and absf(vv.z - 0.6) < 0.001)
	await q(10)
	var mv: Vector4 = GramaInterativa.material().get_shader_parameter("vento")
	ok("o material recebe o vento do mundo (%.2f, %.2f, força %.2f)" % [mv.x, mv.y, mv.z], absf(mv.y - 1.0) < 0.001 and absf(mv.z - 0.6) < 0.001)
	var fase0 := mv.w
	await q(30)
	mv = GramaInterativa.material().get_shader_parameter("vento")
	ok("a fase da rajada anda (%.2f → %.2f)" % [fase0, mv.w], mv.w > fase0 + 0.5)
	VentoDaGrama.definir(0.0, 5.0, 1.0, false)
	ok("a força é limitada a 1", VentoDaGrama.vetor(0.0).z == 1.0)
	VentoDaGrama.padrao()
	var minimo := 9.0
	var maximo := 0.0
	for k in 400:
		var w := VentoDaGrama.vetor(float(k) * 0.9)
		minimo = minf(minimo, w.z)
		maximo = maxf(maximo, w.z)
		if absf(Vector2(w.x, w.y).length() - 1.0) > 0.001:
			ok("direção sempre unitária", false)
	ok("a brisa varia sem passar do padrão (%.2f..%.2f)" % [minimo, maximo], minimo >= VentoDaGrama.FORCA_PADRAO * 0.59 and maximo <= VentoDaGrama.FORCA_PADRAO * 1.01 and maximo - minimo > 0.03)

	print("\nGRAMA_INTERATIVA %s" % ("TUDO OK" if _falhas == 0 else "%d FALHAS" % _falhas))
	quit(0 if _falhas == 0 else 1)
