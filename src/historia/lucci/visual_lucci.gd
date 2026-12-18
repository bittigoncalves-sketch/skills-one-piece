extends "res://src/historia/prontos/visual_do_pronto.gd"
## Shigan próprio do Lucci pronto (a locomoção e o Rankyaku vêm da base). Na forma de leopardo o clipe tem as balas;
## no corpo humano o Shigan ganha a bala de ar, o som e a tremida.
const MODELO := "res://assets/models/lucci/CH_Lucci.glb"
const SOM := "res://assets/models/lucci/shigan_tum_R.wav"
const FRUTA := "neko_neko_leopard"
const SHIGAN := 21
## Tempos do clipe `Shigan` (30 fps): mão no coldre no quadro 11, disparo no 16.
const POSE_DE_COWBOY := 11.0 / 30.0
const ATE_O_DISPARO := 5.0 / 30.0

var disparos := 0                    # quantos Shigan saíram (o teste lê)
var _carregando := false


func _init() -> void:
	caminho_do_modelo = MODELO
	fruta_do_pronto = FRUTA


func _golpes(fruta: ControladorFrutaDoMod) -> void:
	var carregando := fruta != null and fruta.fruta_id == FRUTA and fruta.segurando and fruta.selecao == SHIGAN
	if carregando and not _carregando:
		_golpe = "pronto"
		_anim.play("Shigan", 0.1)
	elif _carregando and not carregando:
		_atirar()
	_carregando = carregando
	if _golpe == "pronto" and _anim.current_animation_position >= POSE_DE_COWBOY:
		_anim.speed_scale = 0.0                      # segura a pose de cowboy até soltar
	super(fruta)


func _atirar() -> void:
	_golpe = "tiro"
	_anim.speed_scale = 1.0
	_anim.play("Shigan", 0.05)
	_anim.seek(POSE_DE_COWBOY, true)
	get_tree().create_timer(ATE_O_DISPARO, false).timeout.connect(_disparo)


func _disparo() -> void:
	if not is_instance_valid(ator) or not is_inside_tree():
		return
	disparos += 1
	var som := AudioStreamPlayer3D.new()
	som.stream = load(SOM)
	som.unit_size = 8.0
	ator.add_child(som)
	som.finished.connect(som.queue_free)
	som.play()
	PoderVfx.tremor(ator, 0.45)
	if not transformado():
		_bala_de_ar()                                # na forma humana o clipe não aparece: a bala é desenhada aqui


## Fuso branco + anel que correm à frente da mão e somem. A forma de leopardo usa as balas do próprio modelo.
func _bala_de_ar() -> void:
	var raiz := ator.get("_char_model") as Node3D
	var frente := -raiz.global_basis.z.normalized()
	var bala := Node3D.new()
	bala.name = "BalaDeAr"
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(0.92, 0.97, 1.0, 0.8)
	var fuso := SphereMesh.new()
	fuso.radius = 0.09
	fuso.height = 0.18
	var aro := TorusMesh.new()
	aro.inner_radius = 0.15
	aro.outer_radius = 0.2
	for malha: PrimitiveMesh in [fuso, aro]:
		var m := MeshInstance3D.new()
		m.mesh = malha
		m.material_override = material
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if malha == fuso:
			m.scale = Vector3(1, 3.2, 1)
		m.rotation.x = PI / 2
		bala.add_child(m)
	ator.get_parent().add_child(bala)
	bala.global_transform = Transform3D(Basis.looking_at(frente), raiz.global_position + Vector3.UP * 1.25 + frente * 0.8)
	var voo := bala.create_tween()
	voo.tween_property(bala, "global_position", bala.global_position + frente * 6.0, 0.28)
	voo.parallel().tween_property(material, "albedo_color:a", 0.0, 0.28)
	voo.tween_callback(bala.queue_free)
