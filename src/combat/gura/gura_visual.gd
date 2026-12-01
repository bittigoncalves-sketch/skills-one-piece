class_name GuraVisual
extends RefCounted
## Recursos da versão Unreal, mantidos brancos como na versão de origem.
const TEX := "res://assets/gura/texturas/"
const SONS := "res://assets/gura/audio/"

static func plano(pai: Node3D, arquivo: String, tamanho: float) -> MeshInstance3D:
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * tamanho
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_texture = load(TEX + arquivo + ".png")
	var mi := MeshInstance3D.new()
	mi.mesh = quad
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(mi)
	return mi

static func bolha(pai: Node3D, raio: float) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = raio
	mesh.height = raio * 2.0
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.9, 0.97, 1.0, 0.07)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(mi)
	return mi

static func estalo(arvore: SceneTree, ponto: Vector3, dir: Vector3, tamanho: float, vida := 0.7) -> void:
	if arvore == null or arvore.current_scene == null:
		return
	var no := Node3D.new()
	arvore.current_scene.add_child(no)
	no.global_position = ponto
	if dir.length_squared() > 0.01 and absf(dir.normalized().dot(Vector3.UP)) < 0.99:
		no.look_at(ponto + dir.normalized(), Vector3.UP)
	var vidro := plano(no, "gura_vidro_quebrado_gelo_512", tamanho)
	var anel := plano(no, "gura_anel_branco_256", tamanho)
	(vidro.material_override as StandardMaterial3D).albedo_color.a = 0.6
	(anel.material_override as StandardMaterial3D).albedo_color.a = 0.45
	anel.position.z = 0.02
	anel.scale = Vector3.ONE * 0.4
	var tw := no.create_tween().set_parallel(true)
	tw.tween_property(anel, "scale", Vector3.ONE * 1.5, vida)
	tw.tween_property(vidro.material_override, "albedo_color:a", 0.0, vida)
	tw.tween_property(anel.material_override, "albedo_color:a", 0.0, vida)
	tw.chain().tween_callback(no.queue_free)

## Onda circular vertical ao longo do soco ou horizontal no chão do terremoto.
static func onda(arvore: SceneTree, ponto: Vector3, direcao: Vector3, raio: float, vida: float, no_chao := false) -> void:
	if arvore == null or arvore.current_scene == null:
		return
	var no := Node3D.new()
	arvore.current_scene.add_child(no)
	no.global_position = ponto
	if no_chao:
		no.rotation.x = -PI / 2.0
	elif direcao.length_squared() > 0.01:
		no.look_at(ponto + direcao.normalized(), Vector3.UP)
	var aro := plano(no, "gura_anel_branco_256", 2.0)
	(aro.material_override as StandardMaterial3D).albedo_color.a = 0.32
	aro.scale = Vector3.ONE * 0.3
	var tw := no.create_tween().set_parallel(true)
	tw.tween_property(aro, "scale", Vector3.ONE * raio, vida)
	tw.tween_property(aro.material_override, "albedo_color:a", 0.0, vida)
	tw.chain().tween_callback(no.queue_free)

static func fissura(arvore: SceneTree, ponto: Vector3, tamanho: float, vida := 1.6) -> void:
	if arvore == null or arvore.current_scene == null:
		return
	var no := Node3D.new()
	arvore.current_scene.add_child(no)
	no.global_position = ponto + Vector3.UP * 0.06
	no.rotation.x = -PI / 2.0
	var mi := plano(no, "gura_fissura_gelo_512", tamanho)
	var tw := no.create_tween()
	tw.tween_interval(vida * 0.5)
	tw.tween_property(mi.material_override, "albedo_color:a", 0.0, vida * 0.5)
	tw.tween_callback(no.queue_free)

static func cacos(arvore: SceneTree, ponto: Vector3, quantidade: int) -> void:
	if DisplayServer.get_name() == "headless" or arvore == null or arvore.current_scene == null:
		return
	var p := CPUParticles3D.new()
	var cubo := BoxMesh.new()
	cubo.size = Vector3(0.08, 0.18, 0.12)
	p.mesh = cubo
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.85, 0.94, 1.0)
	p.material_override = mat
	p.amount = quantidade
	p.one_shot = true
	p.explosiveness = 1.0
	p.lifetime = 0.9
	p.direction = Vector3.UP
	p.spread = 80.0
	p.initial_velocity_min = 3.0
	p.initial_velocity_max = 9.0
	p.gravity = Vector3(0, -12, 0)
	p.angular_velocity_min = -180.0
	p.angular_velocity_max = 180.0
	arvore.current_scene.add_child(p)
	p.global_position = ponto
	p.emitting = true
	p.finished.connect(p.queue_free)

static func som(arvore: SceneTree, nome: String, ponto: Vector3, pitch := 1.0, volume_db := 0.0) -> void:
	if DisplayServer.get_name() == "headless" or arvore == null or arvore.current_scene == null:
		return
	var som3d := AudioStreamPlayer3D.new()
	som3d.stream = load(SONS + nome + ".wav")
	if som3d.stream == null:
		som3d.queue_free()
		return
	som3d.pitch_scale = pitch
	som3d.volume_db = volume_db
	som3d.unit_size = 14.0
	arvore.current_scene.add_child(som3d)
	som3d.global_position = ponto
	som3d.finished.connect(som3d.queue_free)
	som3d.play()

## Cor (sRGB) do bloco na célula, para os detritos terem a cor do que quebrou. Branco-acinzentado se não souber.
static func cor_do_bloco(valor: int) -> Color:
	TiposDeBloco.iniciar()
	var tipo := TiposDeBloco.tipo_de(valor)
	if tipo > 0 and tipo < TiposDeBloco.cor.size():
		return TiposDeBloco.cor[tipo].linear_to_srgb().lerp(Color(0.92, 0.96, 1.0), 0.25)
	return Color(0.85, 0.9, 0.95)

## Bloco que se quebra: pedras cúbicas da cor do bloco saltam e caem, com poeira de cacos e estalo (Unreal: blocos viram PEDRAS).
static func pedras(arvore: SceneTree, ponto: Vector3, cor: Color, quantidade := 7) -> void:
	if DisplayServer.get_name() == "headless" or arvore == null or arvore.current_scene == null:
		return
	var p := CPUParticles3D.new()
	var cubo := BoxMesh.new()
	cubo.size = Vector3.ONE * 0.34
	p.mesh = cubo
	var mat := StandardMaterial3D.new()
	mat.albedo_color = cor
	mat.roughness = 0.9
	p.material_override = mat
	p.amount = quantidade
	p.one_shot = true
	p.explosiveness = 1.0
	p.lifetime = 1.1
	p.direction = Vector3.UP
	p.spread = 55.0
	p.initial_velocity_min = 4.0
	p.initial_velocity_max = 8.5
	p.gravity = Vector3(0, -18, 0)
	p.angular_velocity_min = -360.0
	p.angular_velocity_max = 360.0
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.2
	arvore.current_scene.add_child(p)
	p.global_position = ponto + Vector3.UP * 0.4
	p.emitting = true
	p.finished.connect(p.queue_free)
	cacos(arvore, ponto + Vector3.UP * 0.5, 6)
	som(arvore, "gura_vidro", ponto, randf_range(1.5, 2.1), -14.0)

## Detritos do chão sob `ponto` sem remover o bloco (impactos do X e do C): pedras da cor do terreno.
static func pedras_do_chao(arvore: SceneTree, ponto: Vector3, quantidade := 10) -> void:
	var grade := SunaAcerto.grade(arvore, ponto)
	var cor := Color(0.85, 0.9, 0.95)
	if grade != null:
		var cel := SunaAcerto.topo(grade, ponto)
		if cel.y != SunaAcerto.SEM_BLOCO:
			cor = cor_do_bloco(grade.obter(cel))
	pedras(arvore, ponto, cor, quantidade)

static func centro_da_celula(cel: Vector3i) -> Vector3:
	return (Vector3(cel) + Vector3.ONE * 0.5) * GradeVoxel.BLOCO
