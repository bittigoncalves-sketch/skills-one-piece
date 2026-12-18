extends SceneTree
## Árvores em blocos (16/12/2026): cortar o tronco derruba o que estava acima; cortar a base derruba a árvore inteira; copas que se tocam
## não derrubam o vizinho; tronco apoiado em chão não cai; toras e gravetos vão para a mochila.
##   godot --headless --path . --script tools/dev_tests/test_arvore_em_blocos.gd
var ok := 0
var falhas := 0

func _init() -> void:
	rodar.call_deferred()

func confere(c: bool, m: String) -> void:
	if c:
		ok += 1
	else:
		falhas += 1
		print("FALHOU: ", m)

func chao(g: GradeVoxel) -> void:
	for x in range(-2, 14):
		for z in range(-2, 8):
			g.definir(Vector3i(x, 0, z), TiposDeBloco.PEDRA)

func arvore(g: GradeVoxel, x: int, z: int, alt := 5) -> void:
	for y in range(1, alt + 1):
		g.definir(Vector3i(x, y, z), TiposDeBloco.TRONCO)
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for dy in range(alt - 1, alt + 2):
				var c := Vector3i(x + dx, dy + 1, z + dz)
				if g.obter(c) == TiposDeBloco.AR:
					g.definir(c, TiposDeBloco.FOLHAS)

func contar(g: GradeVoxel, tipo: int, a: Vector3i, b: Vector3i) -> int:
	var n := 0
	for x in range(a.x, b.x + 1):
		for y in range(a.y, b.y + 1):
			for z in range(a.z, b.z + 1):
				if TiposDeBloco.tipo_de(g.obter(Vector3i(x, y, z))) == tipo:
					n += 1
	return n

func rodar() -> void:
	TiposDeBloco.iniciar()
	var T := TiposDeBloco.TRONCO
	var F := TiposDeBloco.FOLHAS
	var prog := ProgressaoDoPersonagem.new()
	# 1. cortar a BASE: a árvore inteira cai
	var g := GradeVoxel.new()
	chao(g)
	arvore(g, 3, 3)
	var folhas_antes := contar(g, F, Vector3i(0, 1, 0), Vector3i(6, 12, 6))
	g.definir(Vector3i(3, 1, 3), TiposDeBloco.AR)                      # o jogador quebrou a base
	var r := RegrasDeArvore.derrubar_acima(g, Vector3i(3, 1, 3), Vector3(0, 1, 0), prog)
	confere(r.toras == 4, "base cortada: 4 toras caem (o tronco acima, %d)" % r.toras)
	confere(r.blocos == 4 + folhas_antes, "toda a copa cai junto (%d de %d blocos)" % [r.blocos, 4 + folhas_antes])
	confere(contar(g, T, Vector3i(0, 1, 0), Vector3i(6, 12, 6)) == 0 and contar(g, F, Vector3i(0, 1, 0), Vector3i(6, 12, 6)) == 0, "a árvore sumiu da grade")
	confere(prog.inventario.contar(ItensDeBloco.id_do_tipo(T)) == 4, "as toras foram para a mochila (%d)" % prog.inventario.contar(ItensDeBloco.id_do_tipo(T)))
	confere(prog.inventario.contar("minecraft:stick") == folhas_antes / RegrasDeArvore.FOLHAS_POR_GRAVETO and folhas_antes >= 6, "as folhas dão gravetos (%d)" % prog.inventario.contar("minecraft:stick"))
	confere(g.obter(Vector3i(3, 0, 3)) == TiposDeBloco.PEDRA, "o chão fica")
	# 2. cortar no MEIO: o de baixo fica, o de cima cai
	var g2 := GradeVoxel.new()
	chao(g2)
	arvore(g2, 3, 3)
	g2.definir(Vector3i(3, 3, 3), TiposDeBloco.AR)
	var r2 := RegrasDeArvore.derrubar_acima(g2, Vector3i(3, 3, 3), Vector3.ZERO, null)
	confere(r2.toras == 2, "corte no meio: caem as 2 toras de cima (%d)" % r2.toras)
	confere(TiposDeBloco.tipo_de(g2.obter(Vector3i(3, 1, 3))) == T and TiposDeBloco.tipo_de(g2.obter(Vector3i(3, 2, 3))) == T, "as 2 toras de baixo ficam em pé")
	# 3. cortar o TOPO: nada acima, nada cai
	var g3 := GradeVoxel.new()
	chao(g3)
	arvore(g3, 3, 3)
	g3.definir(Vector3i(3, 5, 3), TiposDeBloco.AR)
	var r3 := RegrasDeArvore.derrubar_acima(g3, Vector3i(3, 5, 3), Vector3.ZERO, null)
	confere(r3.blocos == 0, "cortar o topo não derruba nada")
	# 4. copas que se tocam: derrubar uma não leva o tronco da vizinha
	var g4 := GradeVoxel.new()
	chao(g4)
	arvore(g4, 3, 3)
	arvore(g4, 5, 3)                                                    # copa encostando na primeira
	g4.definir(Vector3i(3, 1, 3), TiposDeBloco.AR)
	RegrasDeArvore.derrubar_acima(g4, Vector3i(3, 1, 3), Vector3.ZERO, null)
	confere(contar(g4, T, Vector3i(5, 1, 3), Vector3i(5, 5, 3)) == 5, "a árvore vizinha continua com o tronco inteiro")
	# 5. tronco apoiado em chão firme não cai
	var g5 := GradeVoxel.new()
	chao(g5)
	for y in range(2, 6):
		g5.definir(Vector3i(3, y, 3), T)                                # tronco flutuando de y=2 a 5…
	g5.definir(Vector3i(4, 2, 3), T)                                    # …com um ramo que desce até
	g5.definir(Vector3i(4, 1, 3), T)                                    # …y=1, mas por baixo há pedra em y=0 (apoio)
	var r5 := RegrasDeArvore.derrubar_acima(g5, Vector3i(3, 1, 3), Vector3.ZERO, null)
	confere(r5.blocos == 0, "tronco com apoio em chão firme não cai (%d)" % r5.blocos)
	print("ARVORE_EM_BLOCOS ok=%d falhas=%d" % [ok, falhas])
	quit(1 if falhas > 0 else 0)
