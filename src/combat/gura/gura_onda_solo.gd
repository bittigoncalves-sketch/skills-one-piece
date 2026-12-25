class_name GuraOndaSolo
extends Node3D
## Onda do V que ACOMPANHA O RELEVO (01/12/2026, pedido do dono: "V deve estar sempre em contato com o solo"): uma faixa em anel que se
## expande a partir do centro e, a cada quadro, reamostra a altura do chão sob cada ponto (raio vertical). Um disco chato flutuava ou afundava
## no terreno irregular. Só visual.
const SEGMENTOS := 36
const SUBIDA := 0.08            # a faixa fica 8 cm acima do chão para não brigar com a superfície (z-fighting)
var centro := Vector3.ZERO
var raio_max := 15.0
var vida := 0.8
var largura := 2.2
var excluir: Array = []
var _t := 0.0
var _malha := ImmediateMesh.new()

static func lancar(arvore: SceneTree, centro_: Vector3, raio: float, vida_: float, excluir_: Array = []) -> GuraOndaSolo:
	if DisplayServer.get_name() == "headless" or arvore == null or arvore.current_scene == null:
		return null
	var o := GuraOndaSolo.new()
	o.centro = centro_
	o.raio_max = raio
	o.vida = vida_
	o.excluir = excluir_
	arvore.current_scene.add_child(o)
	return o

func _ready() -> void:
	top_level = true
	global_transform = Transform3D.IDENTITY             # os vértices são escritos em coordenadas do MUNDO
	var mi := MeshInstance3D.new()
	mi.mesh = _malha
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = mat
	add_child(mi)

func _process(dt: float) -> void:
	_t += dt
	if _t >= vida:
		queue_free()
		return
	var k := clampf(_t / vida, 0.0, 1.0)
	var raio := raio_max * (1.0 - pow(1.0 - k, 2.0))       # sai rápido e desacelera
	var alfa := 0.85 * (1.0 - k)
	# Pontos de cada coluna (borda de dentro, meio e borda de fora), todos na altura do chão sob o MEIO da faixa.
	var dentro: Array[Vector3] = []
	var meio: Array[Vector3] = []
	var fora: Array[Vector3] = []
	for i in SEGMENTOS:
		var ang := TAU * float(i) / float(SEGMENTOS)
		var d := Vector3(cos(ang), 0.0, sin(ang))
		var m := centro + d * raio
		var solo := GuraVisual.chao(get_tree(), m, excluir, 3.0, 8.0)
		var y: float = (solo.y if solo != Vector3.INF else centro.y) + SUBIDA
		var a := centro + d * maxf(raio - largura * 0.5, 0.0)
		var f := centro + d * (raio + largura * 0.5)
		dentro.append(Vector3(a.x, y, a.z))
		meio.append(Vector3(m.x, y, m.z))
		fora.append(Vector3(f.x, y, f.z))
	var cor_borda := Color(1, 1, 1, 0.0)
	var cor_meio := Color(0.92, 0.97, 1.0, alfa)
	_malha.clear_surfaces()
	_malha.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in SEGMENTOS:
		var j := (i + 1) % SEGMENTOS
		# banda de dentro: borda (transparente) → meio; banda de fora: meio → borda.
		_quad(dentro[i], meio[i], meio[j], dentro[j], cor_borda, cor_meio, cor_meio, cor_borda)
		_quad(meio[i], fora[i], fora[j], meio[j], cor_meio, cor_borda, cor_borda, cor_meio)
	_malha.surface_end()

func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, ca: Color, cb: Color, cc: Color, cd: Color) -> void:
	for par in [[a, ca], [b, cb], [c, cc], [a, ca], [c, cc], [d, cd]]:
		_malha.surface_set_color(par[1])
		_malha.surface_add_vertex(par[0])
