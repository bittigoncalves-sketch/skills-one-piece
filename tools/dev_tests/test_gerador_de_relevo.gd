extends SceneTree
## V2 do mundo voxel: o terreno gerado sob demanda a partir do `RelevoEmBlocos` tem a MESMA superfície do relevo atual.
## Sintético (relevo com ruído arrumado pelo `_ajustar` do próprio relevo): classificação em cubo/laje/escada/octantes,
## equivalência da colisão por raios (relevo atual × grade), cavar só suja a seção e o terreno de base não vira dado guardado.
##   godot --headless --path . --script tools/dev_tests/test_gerador_de_relevo.gd
var ok := 0
var falhas := 0

func _init() -> void:
	rodar.call_deferred()

func confere(cond: bool, msg: String) -> void:
	if cond:
		ok += 1
	else:
		falhas += 1
		print("FALHOU: ", msg)

func relevo_de(f_meios: Callable, larg: int, prof: int, origem := Vector2i.ZERO) -> RelevoEmBlocos:
	var r := RelevoEmBlocos.new()
	r.origem = origem
	r.largura = larg
	r.profundidade = prof
	var reais := PackedFloat32Array()
	reais.resize(larg * prof)
	for j in prof:
		for i in larg:
			reais[j * larg + i] = f_meios.call(i, j)
	var solo := PackedByteArray()
	solo.resize(larg * prof)
	r._paleta()
	r._ajustar(reais, solo)
	return r

func rodar() -> void:
	TiposDeBloco.iniciar()
	var G := TiposDeBloco.GRAMA

	# 1. classificação das células por forma
	var plano := relevo_de(func(_i, _j): return 6.0, 32, 32)             # 6 meios = 3 blocos
	var gp := GeradorDeRelevo.new(plano)
	confere(gp.valor_em(Vector3i(3, 2, 3)) == G and gp.valor_em(Vector3i(3, 1, 3)) == TiposDeBloco.TERRA and gp.valor_em(Vector3i(3, 0, 3)) == TiposDeBloco.TERRA, "3 blocos de altura: grama no topo, terra embaixo")
	var fundo := relevo_de(func(_i, _j): return 20.0, 32, 32)             # 10 blocos
	var gf := GeradorDeRelevo.new(fundo)
	confere(gf.valor_em(Vector3i(3, 9, 3)) == G and gf.valor_em(Vector3i(3, 6, 3)) == TiposDeBloco.TERRA and gf.valor_em(Vector3i(3, 5, 3)) == TiposDeBloco.PEDRA, "10 blocos: grama, 3 de terra, pedra no resto")
	confere(gp.valor_em(Vector3i(3, 3, 3)) == TiposDeBloco.AR, "acima do topo é ar")
	var meio := relevo_de(func(_i, _j): return 5.0, 32, 32)              # 5 meios = 2 blocos + meio
	var gm := GeradorDeRelevo.new(meio)
	confere(gm.valor_em(Vector3i(3, 2, 3)) == TiposDeBloco.valor(TiposDeBloco.LAJE_BASE + G, 0), "meio bloco no topo é laje embaixo")
	var degrau := relevo_de(func(i, _j): return 5.0 if i % 2 == 0 else 6.0, 32, 32)   # 1 2 / 1 2 em meios (−x baixo, +x alto)
	var gd := GeradorDeRelevo.new(degrau)
	var v_deg := gd.valor_em(Vector3i(3, 2, 3))
	confere(TiposDeBloco.forma_de(v_deg) == TiposDeBloco.Forma.ESCADA, "degrau (meio bloco + lado alto) é escada (forma %d)" % TiposDeBloco.forma_de(v_deg))
	var lateral := relevo_de(func(i, _j): return 6.0 if i % 2 == 1 else NAN, 32, 32)  # 0 2 / 0 2
	var gl := GeradorDeRelevo.new(lateral)
	confere(gl.valor_em(Vector3i(3, 1, 3)) == TiposDeBloco.AR or TiposDeBloco.forma_de(gl.valor_em(Vector3i(3, 1, 3))) == TiposDeBloco.Forma.OCTANTES, "lateral vira bloco de octantes")

	# 2. a seção gerada concorda célula a célula com a consulta pontual
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var ruido := FastNoiseLite.new()
	ruido.frequency = 0.04
	var rel := relevo_de(func(i, j): return 4.0 + (ruido.get_noise_2d(i, j) + 1.0) * 14.0, 96, 96, Vector2i(-20, 8))
	var g := GeradorDeRelevo.new(rel)
	var diverge := 0
	for sc in [Vector3i(0, 0, 0), Vector3i(0, 1, 0), Vector3i(1, 0, 1), Vector3i(-1, 0, 0)]:
		var dados := g.gerar(sc)
		for k in 200:
			var l := Vector3i(rng.randi() % 16, rng.randi() % 16, rng.randi() % 16)
			var esperado := g.valor_em(sc * 16 + l)
			var obtido := 0 if dados.is_empty() else dados[l.x + 16 * (l.y + 16 * l.z)]
			if esperado != obtido:
				diverge += 1
	confere(diverge == 0, "gerar(seção) = valor_em(célula) em 800 células (%d divergem)" % diverge)

	# 3. equivalência da superfície: o relevo atual (malha+colisão) × a grade, por raios
	var corpo := StaticBody3D.new()
	corpo.collision_layer = 2
	var forma := CollisionShape3D.new()
	forma.shape = rel.forma(rel.triangulos())
	corpo.add_child(forma)
	root.add_child(corpo)
	var gv := GradeVoxel.new()
	gv.gerador = g
	root.add_child(gv)
	gv.carregar_caixa(g.caixa_min, g.caixa_max)
	var t0 := Time.get_ticks_msec()
	gv.esperar_tudo()
	print("   (grade da ilha sintética: %d seções, %d triângulos, %d ms)" % [gv.secoes_com_malha(), gv.triangulos(), Time.get_ticks_msec() - t0])
	await physics_frame
	await physics_frame
	var espaco := root.get_world_3d().direct_space_state
	var difere := 0
	var testados := 0
	var maior := 0.0
	for k in 400:
		var x := rng.randf_range(-18.0, 50.0) * RelevoEmBlocos.MEIO + 0.01
		var z := rng.randf_range(10.0, 100.0) * RelevoEmBlocos.MEIO + 0.01
		var q_velho := PhysicsRayQueryParameters3D.create(Vector3(x, 60, z), Vector3(x, -30, z), 2)
		var q_novo := PhysicsRayQueryParameters3D.create(Vector3(x, 60, z), Vector3(x, -30, z), 1)
		var a := espaco.intersect_ray(q_velho)
		var b := espaco.intersect_ray(q_novo)
		if a.is_empty() and b.is_empty():
			continue
		testados += 1
		if a.is_empty() != b.is_empty():
			difere += 1
			continue
		var d := absf(a.position.y - b.position.y)
		maior = maxf(maior, d)
		if d > 0.02:
			difere += 1
	confere(testados > 200, "raios que acertam o terreno (%d)" % testados)
	confere(difere == 0, "topo do terreno igual ao relevo atual em %d raios (%d divergem, maior diferença %.4f m)" % [testados, difere, maior])
	print("   (raios: %d testados, maior diferença %.5f m)" % [testados, maior])

	# 4. cavar: guarda só a seção editada, refaz só ela (e a vizinha na borda)
	var antes := gv.reconstrucoes
	var p := Vector3i(8, 8, 8)
	var topo_y := p.y
	while gv.obter(Vector3i(8, topo_y + 1, 8)) != TiposDeBloco.AR:
		topo_y += 1
	confere(gv.secoes_com_blocos() == 0, "terreno intocado não fica guardado")
	gv.definir(Vector3i(8, topo_y, 8), TiposDeBloco.AR)
	gv.esperar_tudo()
	confere(gv.secoes_com_blocos() == 1, "uma edição guarda 1 seção (%d)" % gv.secoes_com_blocos())
	confere(gv.reconstrucoes - antes <= 2, "uma edição refaz ≤ 2 seções (%d)" % (gv.reconstrucoes - antes))
	confere(gv.obter(Vector3i(8, topo_y, 8)) == TiposDeBloco.AR, "o bloco cavado é ar")
	# descarregar e carregar de novo mantém a edição
	gv.descarregar(GradeVoxel.secao_de(Vector3i(8, topo_y, 8)))
	gv.carregar(GradeVoxel.secao_de(Vector3i(8, topo_y, 8)))
	gv.esperar_tudo()
	confere(gv.obter(Vector3i(8, topo_y, 8)) == TiposDeBloco.AR, "a edição sobrevive a descarregar/carregar")

	# 6. ilha funda: pedra grossa e minério de ferro (16/12/2026) + caminho rápido do mesher
	var alto := relevo_de(func(_i, _j): return 40.0, 64, 64)            # 40 meios = 20 blocos de terreno
	var ga6 := GeradorDeRelevo.new(alto)
	var id_ferro := BlocosExtras.id_de("minerio_de_ferro")
	confere(id_ferro > 0, "o minério de ferro existe no registro (id %d)" % id_ferro)
	confere(alto.fundo <= int(-14.0 / RelevoEmBlocos.MEIO) + 1, "o fundo da ilha vai até ~−14 m (fundo = %d meios)" % alto.fundo)
	var pedras := 0
	var minerios := 0
	var raso_com_minerio := 0
	var diverge6 := 0
	for cz in range(8, 40):
		for cx in range(8, 40):
			for cy in range(-10, 18):
				var c := Vector3i(cx, cy, cz)
				var v := ga6.valor_em(c)
				var sc := GradeVoxel.secao_de(c)
				var arr := ga6.gerar(sc)
				var l := c - sc * GradeVoxel.LADO
				if (arr.is_empty() and v != TiposDeBloco.AR) or (not arr.is_empty() and arr[l.x + GradeVoxel.LADO * (l.y + GradeVoxel.LADO * l.z)] != v):
					diverge6 += 1
				if v == TiposDeBloco.PEDRA:
					pedras += 1
				elif v == id_ferro:
					minerios += 1
					if (alto.f[0] / 2) - cy < GeradorDeRelevo.PROFUNDIDADE_DO_MINERIO:
						raso_com_minerio += 1
	confere(pedras > 1000, "a camada de pedra é grossa (%d blocos de pedra)" % pedras)
	confere(minerios > 20, "há veios de minério de ferro (%d)" % minerios)
	confere(minerios < pedras / 4, "o minério é raro (%d de %d)" % [minerios, pedras])
	confere(raso_com_minerio == 0, "nenhum minério perto da superfície (%d)" % raso_com_minerio)
	confere(diverge6 == 0, "gerar(seção) e valor_em(célula) concordam com o minério (%d divergências)" % diverge6)
	# caminho rápido: seção macica cercada por macicas não tem malha; com uma vizinha de ar, tem
	var macica := PackedInt32Array()
	macica.resize(GradeVoxel.VOLUME)
	macica.fill(TiposDeBloco.PEDRA)
	var cheias: Array[PackedInt32Array] = [macica, macica, macica, macica, macica, macica]
	var m1 := GradeVoxel.malhar(macica, cheias)
	confere((m1["vertices"] as PackedVector3Array).is_empty() and (m1["colisao"] as PackedVector3Array).is_empty(), "seção macica cercada: malha vazia")
	var com_ar: Array[PackedInt32Array] = [macica, macica, macica, PackedInt32Array(), macica, macica]
	var m2 := GradeVoxel.malhar(macica, com_ar)
	confere(not (m2["vertices"] as PackedVector3Array).is_empty(), "seção macica com vizinha de ar: tem a face de contato")

	# 7. árvores em blocos (16/12/2026)
	var chao := relevo_de(func(_i, _j): return 10.0, 96, 96)            # 10 meios = 5 blocos, plano
	var gt := GeradorDeRelevo.new(chao)
	var pecas_arv := [
		{"id": "a1", "modelo": "floresta_tree_oak_large_green", "posicao": Vector3(16.0, 4.4, 16.0), "tamanho": Vector3(5.0, 8.0, 5.0)},
		{"id": "a2", "modelo": "pine_tree_01", "posicao": Vector3(30.0, 4.4, 16.0), "tamanho": Vector3(4.0, 9.0, 4.0)},
		{"id": "a3", "modelo": "palm_tree_02", "posicao": Vector3(16.0, 4.4, 30.0), "tamanho": Vector3(5.0, 9.0, 5.0)},
	]
	var sems: Array = []
	for pa in pecas_arv:
		var sm := ArvoresEmBlocos.semente_da_peca(pa, chao.altura(pa["posicao"].x, pa["posicao"].z))
		confere(sm != null, "semente criada para %s" % pa["id"])
		if sm != null:
			sems.append(sm)
	confere(sems.size() == 3 and sems[0].forma == ArvoresEmBlocos.Forma.CARVALHO and sems[1].forma == ArvoresEmBlocos.Forma.PINHEIRO and sems[2].forma == ArvoresEmBlocos.Forma.PALMEIRA,
		"a forma sai do nome do modelo (carvalho, pinheiro, palmeira)")
	gt.definir_arvores(sems)
	for sm: ArvoresEmBlocos.Semente in sems:
		var base := Vector3i(sm.cx, sm.cy0, sm.cz)
		confere(gt.valor_em(base) == TiposDeBloco.TRONCO, "%s: o tronco começa na célula da base (%s)" % [sm.id, str(base)])
		confere(gt.valor_em(base + Vector3i(0, -1, 0)) != TiposDeBloco.AR and gt.valor_em(base + Vector3i(0, -1, 0)) != TiposDeBloco.TRONCO, "%s: a base está EM CIMA do terreno (a célula de baixo é chão)" % sm.id)
		var troncos := 0
		var folhas := 0
		var cx: Array[Vector3i] = ArvoresEmBlocos.caixa(sm)
		for z in range(cx[0].z, cx[1].z + 1):
			for y in range(cx[0].y, cx[1].y + 1):
				for x in range(cx[0].x, cx[1].x + 1):
					var t := gt.valor_em(Vector3i(x, y, z))
					if t == TiposDeBloco.TRONCO:
						troncos += 1
					elif t == TiposDeBloco.FOLHAS:
						folhas += 1
		confere(troncos >= 3 and folhas >= 5, "%s: tem tronco (%d) e folhas (%d)" % [sm.id, troncos, folhas])
	var div7 := 0
	for z in range(8, 40):
		for x in range(8, 40):
			for y in range(0, 16):
				var c := Vector3i(x, y, z)
				var sc7 := GradeVoxel.secao_de(c)
				var arr7 := gt.gerar(sc7)
				var l7 := c - sc7 * GradeVoxel.LADO
				var v7 := gt.valor_em(c)
				if (arr7.is_empty() and v7 != TiposDeBloco.AR) or (not arr7.is_empty() and arr7[l7.x + GradeVoxel.LADO * (l7.y + GradeVoxel.LADO * l7.z)] != v7):
					div7 += 1
	confere(div7 == 0, "com árvores, gerar(seção) e valor_em(célula) concordam (%d divergências)" % div7)
	confere(gt.valor_em(Vector3i(sems[0].cx, sems[0].cy0 - 3, sems[0].cz)) != TiposDeBloco.TRONCO, "a árvore não escreve dentro do terreno")
	print("GERADOR_DE_RELEVO ok=%d falhas=%d" % [ok, falhas])
	quit(1 if falhas > 0 else 0)
