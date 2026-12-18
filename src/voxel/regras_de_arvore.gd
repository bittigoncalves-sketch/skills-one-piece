class_name RegrasDeArvore
extends RefCounted
# ============================================================================
#  CORTAR E DERRUBAR ÁRVORES EM BLOCOS (16/12/2026, pedido do dono: "se a base da árvore é cortada ela cai").
#
#  Quando o jogador quebra um bloco de TRONCO, a parte da árvore que estava ACIMA do corte perde o apoio e cai: o tronco acima mais as folhas
#  presas a ele saem da grade de uma vez, viram toras (`bloco:tronco`, uma por bloco de tronco) e gravetos (`minecraft:stick`, ~1 a cada 6
#  folhas), e uma imagem da árvore tomba para longe do jogador (só visual; a árvore já saiu dos dados — nada de física de queda).
#  Cortar no MEIO derruba só o que está acima, como no mundo real; cortar a base derruba a árvore inteira.
#
#  Quem fica ligado a quem: do tronco pode-se ir a tronco acima/ao lado e às folhas; da folha só a folha vizinha (nunca a outro tronco — senão
#  as copas que se tocam derrubariam a árvore do vizinho). Uma árvore cujo tronco ainda pisa em chão firme NÃO cai (ex.: ramo apoiado).
#  Limite: `MAX_BLOCOS` por queda (uma copa gigante não trava o quadro). GATILHO: queda com física/dano ao que estiver embaixo → pedido do dono.
# ============================================================================

const MAX_BLOCOS := 700
const FOLHAS_POR_GRAVETO := 6
const DURACAO_DA_QUEDA := 1.1
const VIZINHOS: Array[Vector3i] = [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]


static func _tipo(g: GradeVoxel, c: Vector3i) -> int:
	return TiposDeBloco.tipo_de(g.obter(c))


## Chamar DEPOIS de quebrar o tronco em `c`. Devolve `{toras, gravetos, blocos}` (0 se nada caiu). `de_onde`: posição do jogador (a árvore cai para
## longe dele). Com `prog`, entrega os itens na mochila.
static func derrubar_acima(g: GradeVoxel, c: Vector3i, de_onde: Vector3, prog: ProgressaoDoPersonagem = null) -> Dictionary:
	var vazio := {"toras": 0, "gravetos": 0, "blocos": 0}
	var inicio := c + Vector3i(0, 1, 0)
	if _tipo(g, inicio) != TiposDeBloco.TRONCO:
		return vazio
	var tronco: Array[Vector3i] = []
	var folhas: Array[Vector3i] = []
	var visto := {inicio: true}
	var fila: Array[Vector3i] = [inicio]
	while not fila.is_empty() and visto.size() < MAX_BLOCOS:
		var a: Vector3i = fila.pop_back()
		var ta := _tipo(g, a)
		(tronco if ta == TiposDeBloco.TRONCO else folhas).append(a)
		for d in VIZINHOS:
			var b := a + d
			if visto.has(b):
				continue
			var tb := _tipo(g, b)
			var vai := tb == TiposDeBloco.FOLHAS or (tb == TiposDeBloco.TRONCO and ta == TiposDeBloco.TRONCO)
			if vai:
				visto[b] = true
				fila.append(b)
	# Apoio: algum tronco do grupo pisa em chão firme (célula de baixo é sólida e não faz parte da árvore)?
	for t in tronco:
		var abaixo := t + Vector3i(0, -1, 0)
		if not visto.has(abaixo) and TiposDeBloco.cubo_opaco[_tipo(g, abaixo)] == 1 and _tipo(g, abaixo) != TiposDeBloco.TRONCO:
			return vazio
	var base := tronco[0]
	for t in tronco:
		if t.y < base.y:
			base = t
	var pontos: Array = []                                    # [Vector3i, tipo] para o desenho da queda
	for t in tronco:
		pontos.append([t, TiposDeBloco.TRONCO])
		g.definir(t, TiposDeBloco.AR)
	for f in folhas:
		pontos.append([f, TiposDeBloco.FOLHAS])
		g.definir(f, TiposDeBloco.AR)
	var toras := tronco.size()
	var gravetos := folhas.size() / FOLHAS_POR_GRAVETO
	if prog != null:
		if toras > 0:
			prog.inventario.inserir(ItensDeBloco.nova_pilha(TiposDeBloco.TRONCO, toras))
		if gravetos > 0:
			prog.inventario.inserir(InventarioMinecraft.nova("minecraft:stick", gravetos))
	if g.is_inside_tree():
		_tombar(g, pontos, base, de_onde)
	return {"toras": toras, "gravetos": gravetos, "blocos": pontos.size()}


## A imagem da árvore caindo: um MultiMesh de cubos pivotando na base do tronco, para o lado oposto ao jogador, que some ao encostar no chão.
static func _tombar(g: GradeVoxel, pontos: Array, base: Vector3i, de_onde: Vector3) -> void:
	var pivo := Node3D.new()
	pivo.name = "ArvoreCaindo"
	var chao := g.to_global((Vector3(base) + Vector3(0.5, 0.0, 0.5)) * GradeVoxel.BLOCO)
	var pai: Node = g.get_tree().current_scene
	(pai if pai != null else g.get_parent()).add_child(pivo)
	pivo.global_position = chao
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var caixa := BoxMesh.new()
	caixa.size = Vector3.ONE * GradeVoxel.BLOCO
	mm.mesh = caixa
	mm.instance_count = pontos.size()
	TiposDeBloco.iniciar()
	for i in pontos.size():
		var cel: Vector3i = pontos[i][0]
		var local := (Vector3(cel - base) + Vector3(0.0, 0.5, 0.0)) * GradeVoxel.BLOCO
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, local))
		mm.set_instance_color(i, TiposDeBloco.cor[int(pontos[i][1])].linear_to_srgb())
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 1.0
	mmi.material_override = mat
	pivo.add_child(mmi)
	var rumo := Vector3(chao.x - de_onde.x, 0.0, chao.z - de_onde.z)
	rumo = rumo.normalized() if rumo.length_squared() > 0.0001 else Vector3.FORWARD
	var eixo := Vector3.UP.cross(rumo).normalized()          # girar em torno dele deita a árvore para `rumo`
	var tw := pivo.create_tween()
	tw.tween_method(func(a: float) -> void: pivo.basis = Basis(eixo, a), 0.0, PI * 0.5, DURACAO_DA_QUEDA).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(pivo, "scale", Vector3.ZERO, 0.35)
	tw.tween_callback(pivo.queue_free)
