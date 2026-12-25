extends MeshInstance3D
## Um tentáculo do HIEROPHANT GREEN entre dois pontos do mundo (`tentaculo.gdshader`). A malha e o material são um só para todos; cada um muda só os seus
## números por instância. O ruído da superfície e os sons vêm do pacote baixado pelo dono (Vefects, fora do git); sem ele o tentáculo sai liso.

const PACOTE := "res://assets/textures/terceiros/vefects_tentaculos/"
const ANEIS := 40
const LADOS := 8
static var _malha: ArrayMesh
static var _mat: ShaderMaterial

var base := Vector3.ZERO
var ponta := Vector3.ZERO
var arco := Vector3.UP * 0.8          # para onde o meio da curva se afasta da reta


static func criar(pai: Node, grossura := 0.09, onda := 0.25) -> MeshInstance3D:
	var m: MeshInstance3D = load("res://src/combat/akumas/stands/tentaculo.gd").new()
	m.mesh = _tubo()
	m.material_override = material()
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(m)
	m.top_level = true
	m.set_instance_shader_parameter("grossura", grossura)
	m.set_instance_shader_parameter("onda", onda)
	m.esticar(0.0)
	return m


static func material() -> ShaderMaterial:
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = load("res://src/combat/akumas/stands/tentaculo.gdshader")
		if ResourceLoader.exists(PACOTE + "T_VFX_Noise_04.tga"):
			_mat.set_shader_parameter("ruido", load(PACOTE + "T_VFX_Noise_04.tga"))
	return _mat


static func _tubo() -> ArrayMesh:
	if _malha != null:
		return _malha
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in ANEIS + 1:
		for k in LADOS + 1:
			var a := TAU * k / LADOS
			st.set_normal(Vector3(cos(a), sin(a), 0.0))
			st.set_uv(Vector2(float(k) / LADOS, float(i) / ANEIS))
			st.add_vertex(Vector3(cos(a), sin(a), -float(i) / ANEIS))
	for i in ANEIS:
		for k in LADOS:
			var p := i * (LADOS + 1) + k
			for v in [p, p + LADOS + 1, p + 1, p + 1, p + LADOS + 1, p + LADOS + 2]:
				st.add_index(v)
	_malha = st.commit()
	return _malha


func ligar(de: Vector3, ate: Vector3) -> void:
	base = de
	ponta = ate
	global_transform = Transform3D(Basis.IDENTITY, de)
	var d := ate - de
	set_instance_shader_parameter("b", d * 0.33 + arco)
	set_instance_shader_parameter("c", d * 0.70 + arco * 0.6)
	set_instance_shader_parameter("d", d)
	custom_aabb = AABB(Vector3.ZERO, Vector3.ZERO).expand(d).expand(d * 0.5 + arco).grow(1.2)


func esticar(q: float) -> void:
	set_instance_shader_parameter("cresce", clampf(q, 0.001, 1.0))
	visible = q > 0.01


## Braço do pacote, em pé no chão. O crescimento é o "collapse" do próprio shader dele. null = pacote ausente.
static func braco_do_pacote(pai: Node, onde: Vector3, altura: float, giro: float) -> MeshInstance3D:
	var malha := PACOTE + "SM_VFX_Arm_03_Static.tres"
	var mat := PACOTE + "M_VFX_URP_Goo_Tentacle_Arm_01_Mesh.tres"
	if not ResourceLoader.exists(malha) or not ResourceLoader.exists(mat):
		return null
	var m := MeshInstance3D.new()
	m.mesh = load(malha)
	var tinta: ShaderMaterial = (load(mat) as ShaderMaterial).duplicate()
	for par: Array in [["color01", Color("1f9a4f")], ["color02", Color("0d4f28")], ["color03", Color("a9f0b4")], ["color_fresnel", Color("6dffa4")], ["hue_shift", 0.0], ["emission", 0.7], ["wpo_collapse_lerp", 0.0]]:
		tinta.set_shader_parameter(par[0], par[1])
	m.material_override = tinta
	pai.add_child(m)
	m.top_level = true
	# No pacote o braço aponta para -X, com 1,96 m: aqui fica em pé e um pouco inclinado para fora.
	m.global_transform = Transform3D(Basis(Vector3.UP, giro) * Basis(Vector3.BACK, -PI * 0.5 + 0.28) * Basis.from_scale(Vector3(altura / 1.96, 4.4, 4.4)), onde)
	m.custom_aabb = AABB(Vector3(-2.6, -0.6, -0.6), Vector3(3.0, 1.2, 1.2))
	return m
