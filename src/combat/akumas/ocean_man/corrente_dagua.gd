extends MeshInstance3D
## A coluna d'água que sustenta o dono no ar (F do OCEAN MAN; 23/12/2026, pedido do dono: "o rastro d'água deve sempre apontar para baixo").
## Desce do corpo na vertical e balança com o caminho feito, sem nunca virar para trás. Uma malha só, refeita por quadro (22 anéis x 8 lados). Só desenho.

const LADOS := 8
const PASSO := 0.4               # m entre anéis
const MAX := 22                  # ~8,8 m de coluna
const VIDA := 0.9                # s: solta, a água escorre e acaba
const ATRASO := 0.03             # s de atraso de cada anel: a ponta balança depois do corpo
const TORTO := 0.16              # m que um anel pode sair do de cima (~22 graus): o rumo é sempre para baixo

var _pontos: Array[Vector3] = [] # do corpo para a ponta
var _caminho: Array = []         # [posição, idade], o mais novo primeiro
var _viva := 0.0                 # 0..1: quanto da coluna existe
var _i := PackedInt32Array()


func _ready() -> void:
	name = "CorrenteDagua"
	top_level = true
	global_transform = Transform3D.IDENTITY
	mesh = ArrayMesh.new()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new()
	m.shader = load("res://src/combat/akumas/ocean_man/corrente_dagua.gdshader")
	material_override = m


func aneis() -> int:
	return _pontos.size()


## Do corpo até a ponta.
func pontos() -> Array[Vector3]:
	return _pontos


## `onde`: topo da coluna junto ao corpo. `viva`: false no pouso, a água só escorre.
func passo(onde: Vector3, dt: float, viva := true) -> void:
	for p in _caminho:
		p[1] += dt
	_caminho.push_front([onde, 0.0])
	while _caminho.size() > 1 and float(_caminho.back()[1]) > ATRASO * MAX:
		_caminho.pop_back()
	_viva = minf(1.0, _viva + dt * 4.0) if viva else maxf(0.0, _viva - dt / VIDA)
	_pontos.clear()
	var j := 0
	for i in ceili(MAX * _viva):
		while j < _caminho.size() - 1 and float(_caminho[j][1]) < i * ATRASO:
			j += 1
		var p := onde
		if i > 0:
			var fora := ((_caminho[j][0] as Vector3) - _pontos[i - 1]) * Vector3(1, 0, 1)
			p = _pontos[i - 1] + fora.limit_length(TORTO) + Vector3.DOWN * PASSO
		_pontos.append(p)
	_desenhar()


func _desenhar() -> void:
	var malha := mesh as ArrayMesh
	malha.clear_surfaces()
	var n := _pontos.size()
	if n < 3:
		return
	var v := PackedVector3Array()
	var uv := PackedVector2Array()
	var cor := PackedColorArray()
	var andou := 0.0
	var lado := Vector3.RIGHT
	for i in n:
		var p := _pontos[i]
		var rumo: Vector3 = _pontos[maxi(i - 1, 0)] - _pontos[mini(i + 1, n - 1)]
		if i > 0:
			andou += p.distance_to(_pontos[i - 1])
		rumo = rumo.normalized() if rumo.length_squared() > 0.0001 else Vector3.FORWARD
		var novo := rumo.cross(Vector3.UP)
		if novo.length_squared() > 0.01:
			lado = novo.normalized()
		var cima := lado.cross(rumo).normalized()
		var f := float(i) / (n - 1)
		var raio := lerpf(0.16, 0.62, minf(f * 2.6, 1.0)) * (1.0 - 0.45 * f * f)
		for k in LADOS + 1:
			var a := TAU * k / LADOS
			v.append(p + (lado * cos(a) + cima * sin(a)) * raio)
			uv.append(Vector2(float(k) / LADOS, andou))
			cor.append(Color(1, 1, 1, minf(1.0 - f, _viva)))
	_i.clear()
	for i in n - 1:
		for k in LADOS:
			var b := i * (LADOS + 1) + k
			_i.append_array([b, b + 1, b + LADOS + 1, b + 1, b + LADOS + 2, b + LADOS + 1])
	var dados := []
	dados.resize(Mesh.ARRAY_MAX)
	dados[Mesh.ARRAY_VERTEX] = v
	dados[Mesh.ARRAY_TEX_UV] = uv
	dados[Mesh.ARRAY_COLOR] = cor
	dados[Mesh.ARRAY_INDEX] = _i
	malha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, dados)
