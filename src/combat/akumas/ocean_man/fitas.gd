extends Node3D
## Fitas dos socos do C do OCEAN MAN (23/12/2026). Filho do golpe: cancelar ou encerrar leva as fitas junto. Um poço fixo de tiras, sem criar nó por soco.
## Texturas em `assets/textures/terceiros/pd_trail3d` (fora do git): sem elas a fita sai lisa, não quebra.

const TEXTURAS := "res://assets/textures/terceiros/pd_trail3d/%s.png"
const VAGAS := 30
const SEGMENTOS := 10
static var _malha: ArrayMesh
static var _material: ShaderMaterial

var sozinha := false      # true: anda por conta própria (Stands); o OCEAN MAN chama passo()
var acesas := 0          # quantas fitas estão visíveis (teste)
var _fitas: Array[MeshInstance3D] = []
var _vida: PackedFloat32Array = []
var _dura: PackedFloat32Array = []
var _vez := 0


static func criar(pai: Node) -> Node3D:
	var f: Node3D = load("res://src/combat/akumas/ocean_man/fitas.gd").new()
	f.name = "FitasOceanMan"
	pai.add_child(f)
	f.top_level = true
	f.global_transform = Transform3D.IDENTITY
	return f


func _ready() -> void:
	_preparar()
	for i in VAGAS:
		var m := MeshInstance3D.new()
		m.mesh = _malha
		m.material_override = _material
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.custom_aabb = AABB(Vector3(-2, -2, -1), Vector3(4, 4, 8))          # o vértice estica a tira: a caixa da malha não serve
		m.visible = false
		add_child(m)
		_fitas.append(m)
	_vida.resize(VAGAS)
	_dura.resize(VAGAS)


static func _preparar() -> void:
	if _malha != null:
		return
	var v := PackedVector3Array()
	var uv := PackedVector2Array()
	var ind := PackedInt32Array()
	for i in SEGMENTOS + 1:
		var s := float(i) / SEGMENTOS
		for lado in [-1.0, 1.0]:
			v.append(Vector3(lado, 0.0, s))
			uv.append(Vector2(1.0 - s, lado * 0.5 + 0.5))
		if i < SEGMENTOS:
			var b := i * 2
			ind.append_array([b, b + 1, b + 2, b + 1, b + 3, b + 2])
	var dados := []
	dados.resize(Mesh.ARRAY_MAX)
	dados[Mesh.ARRAY_VERTEX] = v
	dados[Mesh.ARRAY_TEX_UV] = uv
	dados[Mesh.ARRAY_INDEX] = ind
	_malha = ArrayMesh.new()
	_malha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, dados)
	_material = ShaderMaterial.new()
	_material.shader = load("res://src/combat/akumas/ocean_man/fita_de_soco.gdshader")
	for par in [["mascara", "trail_lines"], ["ruido", "trail_noise"]]:
		if ResourceLoader.exists(TEXTURAS % par[1]):
			_material.set_shader_parameter(par[0], load(TEXTURAS % par[1]))


func _process(dt: float) -> void:
	if sozinha:
		passo(dt)


func lancar(de: Vector3, ate: Vector3, largura: float, curva: Vector2, tinta: Color, dura := 0.26) -> void:
	var rumo := ate - de
	if rumo.length_squared() < 0.01:
		return
	var m := _fitas[_vez]
	_vida[_vez] = 0.0
	_dura[_vez] = dura
	_vez = (_vez + 1) % VAGAS
	var cima := Vector3.UP if absf(rumo.normalized().y) < 0.95 else Vector3.RIGHT
	m.global_transform = Transform3D(Basis.looking_at(-rumo.normalized(), cima), de)          # +Z da tira aponta para o alvo
	m.set_instance_shader_parameter("comprimento", rumo.length())
	m.set_instance_shader_parameter("largura", largura)
	m.set_instance_shader_parameter("curva", curva)
	m.set_instance_shader_parameter("tinta", tinta)
	m.set_instance_shader_parameter("idade", 0.0)
	m.visible = true


func passo(dt: float) -> void:
	acesas = 0
	for i in VAGAS:
		if not _fitas[i].visible:
			continue
		_vida[i] += dt / _dura[i]
		if _vida[i] >= 1.0:
			_fitas[i].visible = false
			continue
		acesas += 1
		_fitas[i].set_instance_shader_parameter("idade", _vida[i])
