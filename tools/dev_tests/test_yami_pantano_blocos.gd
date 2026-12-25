extends SceneTree
# Pântano Negro nos BLOCOS (09/12/2026): as colunas infectadas seguem o relevo, a água fica de fora, e a zona vale nos blocos e acima deles.
var ok_n := 0
var falhas := 0
func ok(c: bool, m: String) -> void:
	if c:
		ok_n += 1
		print("PASS ", m)
	else:
		falhas += 1
		print("FAIL ", m)

func _init() -> void:
	_rodar.call_deferred()

func _rodar() -> void:
	TiposDeBloco.iniciar()
	var raiz := Node3D.new()
	root.add_child(raiz)
	current_scene = raiz
	var g := GradeVoxel.new()
	raiz.add_child(g)
	# chão: topo em y-célula 10 para x<0 (lado A) e 13 para x>=0 (degrau de 3); água num trecho x 6..9
	for x in range(-30, 31):
		for z in range(-30, 31):
			var topo := 13 if x >= 0 else 10
			for y in range(5, topo + 1):
				g.definir(Vector3i(x, y, z), TiposDeBloco.TERRA)
			if x >= 6 and x <= 9:
				for y in range(11, topo + 1):
					g.definir(Vector3i(x, y, z), TiposDeBloco.AR)
				g.definir(Vector3i(x, 10, z), TiposDeBloco.AGUA)
	g.esperar_tudo()
	await physics_frame
	await physics_frame
	var dono := CharacterBody3D.new()
	raiz.add_child(dono)
	dono.global_position = Vector3(0.5 * GradeVoxel.BLOCO + 0.2, 14.0 * GradeVoxel.BLOCO, 0.4)
	var P = load("res://src/combat/akumas/yami_pantano.gd")
	var pn = P.criar(dono, false, 7)
	for i in 150:
		await physics_frame
	var ncol: int = pn._colunas.size()
	ok(pn._grade != null, "usa a grade de blocos")
	ok(ncol > 200, "infectou colunas de blocos (%d)" % ncol)
	var alto := 0
	var baixo := 0
	var agua := 0
	for k in pn._colunas.keys():
		var cy := int(round(float(pn._colunas[k]) / GradeVoxel.BLOCO)) - 1      # y (mundo) do chão físico -> célula do bloco
		if k.x >= 0 and cy == 13:
			alto += 1
		if k.x < 0 and cy == 10:
			baixo += 1
		if k.x >= 6 and k.x <= 9:
			agua += 1
	ok(alto > 40 and baixo > 40, "as lajes seguem o relevo: %d no alto (13), %d no baixo (10)" % [alto, baixo])
	ok(agua == 0, "a água não é infectada (%d colunas)" % agua)
	var B := GradeVoxel.BLOCO
	var no_alto := Vector3(2.0 * B, 14.0 * B + 0.3, 0.0)
	var no_baixo := Vector3(-2.0 * B, 11.0 * B + 0.3, 0.0)
	ok(pn._dentro(no_alto), "zona: em cima do bloco infectado (alto)")
	ok(pn._dentro(no_alto + Vector3(0, 12, 0)), "zona: 12 m ACIMA do bloco continua dentro (gravidade)")
	ok(pn._dentro(no_baixo), "zona: em cima do bloco infectado (baixo, 3 células mais fundo)")
	ok(not pn._dentro(no_alto + Vector3(0, 40, 0)), "zona: a 40 m acima já é fora")
	ok(not pn._dentro(Vector3(7.0 * B, 12.0 * B, 0.0)), "zona: sobre a água é fora")
	ok(not pn._dentro(Vector3(80.0, 14.0 * B, 0.0)), "zona: longe é fora")
	ok(pn._laje_mm.visible_instance_count == ncol, "uma laje por coluna infectada")
	print("YAMI_PANTANO_BLOCOS: %d verificações, %d falhas" % [ok_n, falhas])
	quit(1 if falhas > 0 else 0)
