class_name MaguExplosao
extends Node3D
## Explosão de magma (X, Z, meteoro, gota): esfera incandescente que cresce e some + flipbook do Codex + clarão. SÓ visual; o dano é de quem chama.

var raio := 2.0
var duracao := 0.55
var _t := 0.0
var _esfera: MeshInstance3D
var _mat: StandardMaterial3D
var _flip: MeshInstance3D
var _fmat: ShaderMaterial


static func criar(pai: Node, onde: Vector3, r: float) -> MaguExplosao:
	var e := MaguExplosao.new()
	e.raio = r
	e.duracao = clampf(0.35 + r * 0.05, 0.35, 0.8)
	pai.add_child(e)
	e.global_position = onde
	return e


func _ready() -> void:
	MaguChao.queimar(get_tree(), global_position, raio * 1.1)
	_mat = StandardMaterial3D.new()
	_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat.albedo_color = Color(1.0, 0.45, 0.08, 0.5)
	_mat.emission_enabled = true
	_mat.emission = Color(1.0, 0.4, 0.05)
	_mat.emission_energy_multiplier = 2.5
	var sph := SphereMesh.new()
	sph.radius = 0.5
	sph.height = 1.0
	_esfera = MeshInstance3D.new()
	_esfera.mesh = sph
	_esfera.material_override = _mat
	_esfera.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_esfera)
	var tex := MaguVisual.textura("dai_funka_explosao_flipbook_4x4")
	if tex != null:
		_fmat = ShaderMaterial.new()
		_fmat.shader = load("res://src/combat/magu/magu_flip.gdshader")
		_fmat.set_shader_parameter("tex", tex)
		var quad := QuadMesh.new()
		quad.size = Vector2.ONE * raio * 3.2
		_flip = MeshInstance3D.new()
		_flip.mesh = quad
		_flip.material_override = _fmat
		_flip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_flip)
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.5, 0.15)
	luz.light_energy = 3.0
	luz.omni_range = raio * 3.0
	luz.shadow_enabled = false
	luz.light_volumetric_fog_energy = 0.0                  # a névoa volumétrica do cenário acenderia em BLOCOS (grade de froxels) em volta da luz
	add_child(luz)


func _process(dt: float) -> void:
	_t += dt
	var k := clampf(_t / duracao, 0.0, 1.0)
	var cresce := 1.0 - (1.0 - k) * (1.0 - k)
	_esfera.scale = Vector3.ONE * raio * 2.0 * lerpf(0.2, 1.0, cresce)
	_mat.albedo_color.a = 0.5 * (1.0 - k)
	if _fmat != null:
		_fmat.set_shader_parameter("quadro", float(mini(int(k * 16.0), 15)))
		_fmat.set_shader_parameter("desbotar", 1.0 - k * k)
	if k >= 1.0:
		queue_free()
