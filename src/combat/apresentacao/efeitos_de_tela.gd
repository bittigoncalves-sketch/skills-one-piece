extends MeshInstance3D
## EFEITOS DE TELA DOS GOLPES (23/12/2026, pedido do dono; pacotes Vefects Easy Impact Frames, Easy Zoom Blur e Render Particles).
## Só na tela de quem usou o golpe: um plano preso à câmera dele. Nada aqui toca em dano nem viaja pela rede.
##   impacto()  quadro de alto contraste no golpe forte       zoom()  borrão radial na investida
##   brilho()   faísca que aparece por cima de tudo: carga cheia
## Limites: um quadro de impacto por vez a cada `ESPERA_IMPACTO` s (clarão repetido faz mal a quem é fotossensível), opção no menu de pausa,
## nada no modo PC batata. Sem os arquivos dos pacotes (fora do git) cada função não faz nada.

const Eu := preload("res://src/combat/apresentacao/efeitos_de_tela.gd")
const IMPACTO := "res://assets/textures/terceiros/vefects_impacto/M_VFX_Impact_Frame_Advanced_01_Always.tres"
const ZOOM := "res://assets/textures/terceiros/vefects_zoom/SH_Vefects_VFX_Zoom_Blur_01_URP_Two_Sided_Mesh.gdshader"
const FAISCA := "res://assets/textures/terceiros/vefects_topo/VFX_Render_Particles_Always_On_Top_Icon_02_Once.tscn"
const DISTANCIA := 0.4               # m à frente da câmera (além do plano próximo)
const DUR_IMPACTO := 0.13
const ESPERA_IMPACTO := 1.5
const OPACIDADE_IMPACTO := 0.8
const META := "efeito_de_tela"

static var _ultimo_impacto := -100000

var _mat: ShaderMaterial
var _t := 0.0
var _dur := 0.1
var _forca := 0.0
var _e_zoom := false


static func _camera_de(quem: Node) -> Camera3D:
	if not is_instance_valid(quem) or quem.get("_is_authority") != true or not PerfilGrafico.efeitos_de_tela():
		return null
	var cam: Variant = quem.get("_cam")
	return cam as Camera3D if is_instance_valid(cam) and (cam as Camera3D).current else null


static func _novo(cam: Camera3D, dur: float) -> Eu:
	if cam.has_meta(META):                       # um por vez: dois planos somariam leituras da tela inteira
		var velho: Variant = instance_from_id(int(cam.get_meta(META)))
		if velho != null and is_instance_valid(velho):
			velho.queue_free()
	var e: Eu = Eu.new()
	e._dur = dur
	e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	e.extra_cull_margin = 100.0
	var visto := cam.get_viewport().get_visible_rect().size
	var alto := 2.0 * DISTANCIA * tan(deg_to_rad(cam.fov * 0.5))
	var largo := alto * visto.x / maxf(visto.y, 1.0)
	e.position = Vector3(0, 0, -DISTANCIA)
	e.set_meta("lado", Vector2(largo, alto).length() * 1.5)      # quadrado que cobre a tela com a borda macia do lado de fora
	cam.set_meta(META, e.get_instance_id())
	return e


static func _plano(lado: float, alfa: float) -> ArrayMesh:
	var m := lado * 0.5
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-m, m, 0), Vector3(m, m, 0), Vector3(m, -m, 0), Vector3(-m, m, 0), Vector3(m, -m, 0), Vector3(-m, -m, 0)])
	a[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)])
	a[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK])
	var tg := PackedFloat32Array()
	for i in 6:
		tg.append_array([1.0, 0.0, 0.0, 1.0])
	a[Mesh.ARRAY_TANGENT] = tg
	var c := Color(1, 1, 1, alfa)
	a[Mesh.ARRAY_COLOR] = PackedColorArray([c, c, c, c, c, c])
	var malha := ArrayMesh.new()
	malha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return malha


static func impacto(quem: Node) -> void:
	var cam := _camera_de(quem)
	var agora := Time.get_ticks_msec()
	if cam == null or agora - _ultimo_impacto < int(ESPERA_IMPACTO * 1000.0) or not ResourceLoader.exists(IMPACTO):
		return
	_ultimo_impacto = agora
	var e := _novo(cam, DUR_IMPACTO)
	e._mat = (load(IMPACTO) as ShaderMaterial).duplicate()
	e.mesh = _plano(float(e.get_meta("lado")), OPACIDADE_IMPACTO)
	cam.add_child(e)


## `forca` 0–1; o meio da tela (a mira e o alvo) fica nítido.
static func zoom(quem: Node, forca: float, dur: float) -> void:
	var cam := _camera_de(quem)
	if cam == null or not ResourceLoader.exists(ZOOM):
		return
	var e := _novo(cam, maxf(dur, 0.12))
	e._e_zoom = true
	e._forca = clampf(forca, 0.0, 1.0)
	e._mat = ShaderMaterial.new()
	e._mat.shader = load(ZOOM)
	e._mat.set_shader_parameter("samples", 8.0)
	e._mat.set_shader_parameter("centro_livre", 0.42)
	e.mesh = _plano(float(e.get_meta("lado")), 1.0)
	cam.add_child(e)


static func brilho(quem: Node, onde: Vector3) -> void:
	if _camera_de(quem) == null or not ResourceLoader.exists(FAISCA):
		return
	var f: Node3D = (load(FAISCA) as PackedScene).instantiate()
	quem.get_tree().current_scene.add_child(f)
	f.global_position = onde
	f.scale = Vector3.ONE * 2.0
	for p in f.find_children("*", "GPUParticles3D", true, false) + ([f] if f is GPUParticles3D else []):
		(p as GPUParticles3D).restart()
	quem.get_tree().create_timer(1.6, false).timeout.connect(f.queue_free)


func _ready() -> void:
	material_override = _mat
	_animar()


func _process(dt: float) -> void:
	_t += dt
	if _t >= _dur:
		queue_free()
		return
	_animar()


func _animar() -> void:
	var q := clampf(_t / _dur, 0.0, 1.0)
	if _e_zoom:
		_mat.set_shader_parameter("strength", 0.16 * _forca * sin(PI * pow(q, 0.6)))
		return
	# curvas do pacote, encurtadas: contraste e brilho sobem; na segunda metade o quadro inverte uma única vez
	_mat.set_shader_parameter("intensity", lerpf(1.0, 4.0, q))
	_mat.set_shader_parameter("contrast", lerpf(2.0, 8.0, q))
	_mat.set_shader_parameter("boost_stream", lerpf(1.0, 1.6, q))
	_mat.set_shader_parameter("noise_size", lerpf(0.3, 1.0, q))
	_mat.set_shader_parameter("desaturation", 1.0)
	_mat.set_shader_parameter("invert", 1.0 if q > 0.5 else 0.0)
