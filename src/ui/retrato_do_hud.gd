extends SubViewport
## Retrato redondo do HUD: uma CÓPIA do modelo do personagem num mundo só dela, fotografada UMA vez por mudança de visual
## (UPDATE_ONCE): não desenha o mundo de novo a cada quadro.

var _marca := 0
var _copia: Node3D
var _camera: Camera3D


func _init() -> void:
	size = Vector2i(128, 128)
	own_world_3d = true
	transparent_bg = true
	render_target_update_mode = SubViewport.UPDATE_DISABLED


func _ready() -> void:
	_camera = Camera3D.new()
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	add_child(_camera)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-30, 25, 0)
	add_child(luz)
	var ambiente := WorldEnvironment.new()
	ambiente.environment = Environment.new()
	ambiente.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.environment.ambient_light_color = Color.WHITE
	ambiente.environment.ambient_light_energy = 0.55
	add_child(ambiente)


func conferir(jogador: Node) -> void:
	if DisplayServer.get_name() == "headless" or _camera == null:
		return
	var modelo: Variant = jogador.call("modelo_visual") if jogador.has_method("modelo_visual") else jogador.get("_modelo")
	if not (modelo is Node3D) or not (modelo as Node3D).is_visible_in_tree():
		return                                                   # transformado em roda etc.: fica a última foto
	var marca := 0
	for mi: MeshInstance3D in (modelo as Node3D).find_children("*", "MeshInstance3D", true, false):
		if mi.visible and mi.mesh != null:
			marca = hash([marca, mi.mesh.get_rid(), mi.get_active_material(0)])
	if marca == _marca:
		return
	_marca = marca
	if is_instance_valid(_copia):
		_copia.queue_free()
	_copia = (modelo as Node3D).duplicate(0) as Node3D
	add_child(_copia)
	_copia.global_transform = Transform3D((modelo as Node3D).global_basis, Vector3.ZERO)
	var caixa := AABB()
	var achou := false
	for mi: MeshInstance3D in _copia.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null or not mi.visible:
			continue
		mi.material_overlay = null
		var parte: AABB = mi.global_transform * mi.get_aabb()
		caixa = caixa.merge(parte) if achou else parte
		achou = true
	if not achou:
		return
	var alto := caixa.size.y
	var alvo := Vector3(caixa.get_center().x, caixa.end.y - alto * 0.17, caixa.get_center().z)
	var frente: Vector3 = -(jogador as Node3D).global_basis.z
	var yaw: Variant = jogador.get("_yaw")
	if yaw != null:
		frente = Vector3(-sin(float(yaw)), 0, -cos(float(yaw)))
	_camera.size = alto * 0.38
	_camera.position = alvo + frente * (alto * 2.0)
	_camera.look_at(alvo)
	render_target_update_mode = SubViewport.UPDATE_ONCE
