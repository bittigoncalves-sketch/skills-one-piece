class_name KiroImpactFX
extends Node3D
## VFX voxel para as ondas físicas da Kiro Kiro. Só apresentação: nenhuma
## instância tem Area3D, collider ou referência ao sistema de dano.

const FxUtil = preload("res://src/effects/FxUtil.gd")
const SOM_Z_VENTO = preload("res://assets/audio/gomu_jet_pistol.wav")
const SOM_Z_SOCO = preload("res://assets/audio/gomu_pistol.wav")
const SOM_X_IMPACTO = preload("res://assets/audio/gomu_gear3_impact.wav")
const SOM_X_PE = preload("res://assets/audio/corpo/aterrissagem_pesada_1.wav")
const DURACAO_Z := 0.64
const DURACAO_X := 0.82
const RAIO_VISUAL_X := 4.8 # Apenas VFX; a área de acerto continua em 3,6 m.
const SEGMENTOS_ARCO := 24
const SEGMENTOS_CHOQUE := 32
static var _piramide_compartilhada: ArrayMesh

var modo := "z"
var direcao := Vector3.FORWARD
var indice_onda := 0
var distancia_visual := 24.0
var tempo := 0.0
var _origem := Vector3.ZERO
var _finalizando := false
var _proximo_terreno := 0.0
var _corpo: Node3D
var _anel: MultiMeshInstance3D
var _riscos: MultiMeshInstance3D
var _nucleo: MultiMeshInstance3D
var _centro: MeshInstance3D
var _particulas: GPUParticles3D
var _poeira: GPUParticles3D
var _fragmentos: GPUParticles3D
var _material: StandardMaterial3D
var _criador: Node
var _clarão: OmniLight3D


func configurar_onda(origem: Vector3, rumo: Vector3, camada: int, distancia: float) -> void:
	modo = "z"
	direcao = rumo.normalized() if rumo.length_squared() > 0.001 else Vector3.FORWARD
	indice_onda = clampi(camada, 0, 5)
	distancia_visual = clampf(distancia, 0.0, 24.0)
	_origem = origem


func configurar_pisao(origem: Vector3) -> void:
	modo = "x"
	_origem = origem


func configurar_acerto(posicao: Vector3, rumo: Vector3) -> void:
	modo = "hit"
	direcao = rumo.normalized() if rumo.length_squared() > 0.001 else Vector3.UP
	_origem = posicao


func _ready() -> void:
	global_position = _origem
	if modo == "z":
		_configurar_onda()
	elif modo == "x":
		_configurar_pisao()
	else:
		_configurar_acerto()


func _process(delta: float) -> void:
	tempo += delta
	if modo == "z":
		_atualizar_onda()
	elif modo == "x":
		_atualizar_pisao()
	elif modo == "hit":
		_atualizar_acerto()


func _configurar_onda() -> void:
	var base := indice_onda == 0
	var peso := 1.0 if base else lerpf(0.64, 0.40, float(indice_onda - 1) / 4.0)
	_material = FxUtil.mesh_emissive_material(Color(0.94, 0.97, 1.0, 0.62 * peso), 1.45 if base else 1.12, false)
	# A frente de pressão fica no plano vertical do golpe (direção + altura).
	# Assim, a câmera lateral vê um arco alto, como na referência, em vez de
	# comprimir a seção transversal num conjunto de linhas horizontais.
	var alinhamento := Quaternion(Vector3.FORWARD, direcao)
	global_basis = Basis(alinhamento)
	_anel = _multimesh_arco(SEGMENTOS_ARCO, 0.035 if base else 0.022, 1.0 if base else 0.82)
	_anel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_anel.material_override = _material
	add_child(_anel)
	_riscos = _multimesh_riscos()
	_riscos.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_riscos)
	_corpo = Node3D.new()
	_corpo.name = "RastrosDePressao"
	add_child(_corpo)
	# Cubos brancos acompanham as pontas da frente de pressão. A poeira só é
	# ativada depois de confirmar uma superfície próxima ao percurso.
	_particulas = _particulas_cubicas(12, 0.36, Vector3(0.12, 0.12, 0.12), Color(0.88, 0.92, 1.0, 0.66), Vector3(0, 0.4, 0), 0.6)
	_particulas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_particulas.emitting = true
	add_child(_particulas)
	if indice_onda == 0:
		PoderVfx.tremor(_criador, 0.42)
		AudioFX._play(get_parent(), global_position, SOM_Z_VENTO, 1.0, 0.45)
		AudioFX._play(get_parent(), global_position, SOM_Z_SOCO, 1.0, 0.48)
	var espaco := get_world_3d().direct_space_state
	var chao: Dictionary = {}
	var ponto_poeira := global_position
	for distancia: float in [0.45, 1.2, 2.4]:
		if distancia > distancia_visual:
			continue
		var ponto: Vector3 = global_position + direcao * distancia
		var ray := PhysicsRayQueryParameters3D.create(ponto + Vector3.UP * 0.95, ponto - Vector3.UP * 0.45, 1)
		if is_instance_valid(_criador):
			ray.exclude = [_criador.get_rid()]
		chao = espaco.intersect_ray(ray)
		if not chao.is_empty() and absf(float(chao.position.y) - ponto.y) < 0.95:
			ponto_poeira = ponto
			break
		chao.clear()
	if not chao.is_empty():
		_poeira = _particulas_cubicas(10, 0.40, Vector3(0.12, 0.08, 0.12), Color(0.78, 0.80, 0.82, 0.36), Vector3(0, 0.4, 0), 0.9)
		_poeira.position = Vector3(ponto_poeira.x - global_position.x, float(chao.position.y) + 0.08 - global_position.y, ponto_poeira.z - global_position.z)
		_poeira.emitting = true
		add_child(_poeira)
		_fragmentos = _particulas_cubicas(6, 0.34, Vector3(0.13, 0.13, 0.13), Color(0.68, 0.70, 0.73, 0.68), Vector3(0, -4.0, 0), 2.2)
		_fragmentos.position = _poeira.position
		_fragmentos.process_material.initial_velocity_min = 1.6
		_fragmentos.process_material.initial_velocity_max = 3.6
		_fragmentos.emitting = true
		add_child(_fragmentos)


func _atualizar_onda() -> void:
	var u := clampf(tempo / DURACAO_Z, 0.0, 1.0)
	var ease := 1.0 - pow(1.0 - u, 1.7)
	if tempo <= DURACAO_Z:
		global_position += direcao * (distancia_visual / DURACAO_Z) * get_process_delta_time()
	var raio := lerpf(0.98, 2.75, ease) * (1.0 if indice_onda == 0 else 0.86)
	_anel.scale = Vector3(raio, raio, 1.0)
	var a := (1.0 - u) * (0.62 if indice_onda == 0 else 0.40)
	_material.albedo_color.a = a
	if _riscos != null:
		_riscos.scale = Vector3(1.0, 1.0, lerpf(1.0, 1.8, ease))
	if tempo >= DURACAO_Z:
		if not _finalizando:
			_finalizando = true
			_particulas = _particulas_cubicas(10, 0.28, Vector3(0.10, 0.10, 0.10), Color(0.92, 0.96, 1.0, 0.72), Vector3(0, 0.1, 0), 1.8)
			_particulas.emitting = true
			add_child(_particulas)
		elif tempo >= DURACAO_Z + 0.28:
			queue_free()


func _configurar_pisao() -> void:
	_material = FxUtil.mesh_emissive_material(Color(0.96, 0.98, 1.0, 0.72), 1.8, false)
	# Núcleo de espículas cúbicas em várias alturas: dá volume à explosão sem
	# usar uma esfera lisa nem alterar o terreno.
	_nucleo = _multimesh_espiculas()
	_nucleo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_nucleo.material_override = _material
	add_child(_nucleo)
	_centro = MeshInstance3D.new()
	var bloco_central := BoxMesh.new()
	bloco_central.size = Vector3(0.72, 0.28, 0.72)
	_centro.mesh = bloco_central
	_centro.material_override = _material
	_centro.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_centro.position.y = 0.16
	add_child(_centro)
	_anel = _multimesh_anel_chao(SEGMENTOS_CHOQUE, 0.065, 1.0)
	_anel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_anel.material_override = _material
	_anel.position.y = 0.06
	add_child(_anel)
	_riscos = _multimesh_anel_chao(20, 0.028, 0.78)
	_riscos.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_riscos.material_override = FxUtil.mesh_emissive_material(Color(0.82, 0.89, 1.0, 0.46), 1.1, false)
	_riscos.position.y = 0.18
	add_child(_riscos)
	# Duas emissões de cubos: fragmentos balísticos e poeira rasteira. Sem
	# colisão individual, rigid bodies ou edição permanente de blocos.
	_particulas = _particulas_cubicas(30, 0.66, Vector3(0.16, 0.16, 0.16), Color(0.88, 0.91, 0.95, 0.72), Vector3(0, -5.2, 0), 1.0)
	_particulas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_particulas.process_material.direction = Vector3(0, 1, 0)
	_particulas.process_material.spread = 72.0
	_particulas.process_material.initial_velocity_min = 3.0
	_particulas.process_material.initial_velocity_max = 7.0
	_particulas.process_material.angular_velocity_min = -7.0
	_particulas.process_material.angular_velocity_max = 7.0
	_particulas.emitting = true
	add_child(_particulas)
	_poeira = _particulas_cubicas(42, 0.72, Vector3(0.12, 0.055, 0.12), Color(0.80, 0.83, 0.87, 0.34), Vector3(0, -0.4, 0), 1.0)
	_poeira.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_poeira.process_material.direction = Vector3(1, 0, 0)
	_poeira.process_material.spread = 180.0
	_poeira.process_material.initial_velocity_min = 1.2
	_poeira.process_material.initial_velocity_max = 4.0
	_poeira.process_material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	_poeira.process_material.emission_ring_radius = 0.4
	_poeira.process_material.emission_ring_height = 0.12
	_poeira.process_material.emission_ring_inner_radius = 0.0
	_poeira.emitting = true
	add_child(_poeira)
	_clarão = OmniLight3D.new()
	_clarão.light_color = Color(0.87, 0.93, 1.0)
	_clarão.light_energy = 1.8
	_clarão.omni_range = 5.0
	_clarão.position.y = 0.6
	add_child(_clarão)
	AudioFX._play(get_parent(), global_position, SOM_X_IMPACTO, 1.0, 0.55)
	AudioFX._play(get_parent(), global_position, SOM_X_PE, 1.0, 0.60)
	if is_instance_valid(_criador):
		PoderVfx.tremor(_criador, 0.85)


func _atualizar_pisao() -> void:
	var u := clampf(tempo / DURACAO_X, 0.0, 1.0)
	# A primeira frente já nasce grande no contato e percorre o restante do
	# raio em 0,82 s, evitando o quadro inicial quase invisível.
	var expansao := 0.32 + 0.68 * (1.0 - pow(1.0 - u, 2.0))
	var raio := RAIO_VISUAL_X * expansao
	_anel.scale = Vector3(raio, 1.0, raio)
	_riscos.scale = Vector3(raio * 0.78, 1.0, raio * 0.78)
	if tempo >= _proximo_terreno:
		_atualizar_altura_dos_aneis(_anel)
		_atualizar_altura_dos_aneis(_riscos)
		_proximo_terreno = tempo + 0.10
	_nucleo.scale = Vector3.ONE * lerpf(1.0, 1.45, minf(u * 4.0, 1.0))
	_nucleo.scale *= 1.0 - 0.65 * smoothstep(0.20, 0.8, u)
	_centro.scale = Vector3.ONE * lerpf(1.5, 0.85, u)
	if _clarão != null:
		_clarão.light_energy = 1.8 * (1.0 - smoothstep(0.0, 0.20, u))
	var alpha := 0.72 * (1.0 - smoothstep(0.12, 1.0, u))
	_material.albedo_color.a = alpha
	if _riscos.material_override is StandardMaterial3D:
		(_riscos.material_override as StandardMaterial3D).albedo_color.a = alpha * 0.72
	if tempo >= DURACAO_X:
		queue_free()


func _atualizar_altura_dos_aneis(anel: MultiMeshInstance3D) -> void:
	if anel == null or anel.multimesh == null or get_world_3d() == null:
		return
	var espaco := get_world_3d().direct_space_state
	for i in anel.multimesh.instance_count:
		var tr := anel.multimesh.get_instance_transform(i)
		var ponto_local := anel.position + Vector3(tr.origin.x * anel.scale.x, 0.0, tr.origin.z * anel.scale.z)
		var ponto_mundo := global_position + ponto_local
		var query := PhysicsRayQueryParameters3D.create(ponto_mundo + Vector3.UP * 2.0, ponto_mundo - Vector3.UP * 4.0, 1)
		if is_instance_valid(_criador):
			query.exclude = [_criador.get_rid()]
		for _tentativa in 6:
			var hit := espaco.intersect_ray(query)
			if hit.is_empty():
				break
			var corpo: Variant = hit.get("collider")
			if corpo is CharacterBody3D:
				var excluidos: Array[RID] = query.exclude
				excluidos.append(hit.rid)
				query.exclude = excluidos
				continue
			tr.origin.y = float(hit.position.y) - global_position.y - anel.position.y
			anel.multimesh.set_instance_transform(i, tr)
			break


func _configurar_acerto() -> void:
	_material = FxUtil.mesh_emissive_material(Color(0.96, 0.98, 1.0, 0.70), 1.5, false)
	_nucleo = _multimesh_espiculas()
	_nucleo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_nucleo.material_override = _material
	add_child(_nucleo)
	_particulas = _particulas_cubicas(12, 0.25, Vector3(0.10, 0.10, 0.10), Color(0.92, 0.96, 1.0, 0.95), Vector3(0, -0.6, 0), 2.6)
	_particulas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_particulas.emitting = true
	_particulas.process_material.direction = direcao
	_particulas.process_material.spread = 60.0
	add_child(_particulas)
	PoderVfx.tremor(_criador, 0.25)


func _atualizar_acerto() -> void:
	var u := clampf(tempo / 0.24, 0.0, 1.0)
	_nucleo.scale = Vector3.ONE * lerpf(0.24, 0.72, 1.0 - pow(1.0 - u, 2.0))
	_material.albedo_color.a = 1.0 - u
	if tempo >= 0.24:
		queue_free()


func definir_criador(criador: Node) -> void:
	_criador = criador


func _multimesh_arco(quantidade: int, espessura: float, altura: float) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _cubo(Vector3(0.095, espessura, 0.09))
	mm.instance_count = quantidade
	for i in quantidade:
		var u := float(i) / float(quantidade - 1)
		# Arco aberto e segmentado; falhas assimétricas evitam o círculo perfeito.
		var ang := lerpf(0.08, PI - 0.08, u)
		var radio := 0.78 + 0.16 * sin(float(i) * 2.31)
		var p := Vector3(0.0, sin(ang) * altura, -cos(ang) * radio)
		var tangent := Vector3(0.0, cos(ang), sin(ang)).normalized()
		var xform := Transform3D(Basis(Vector3.RIGHT, atan2(tangent.z, tangent.y)), p)
		mm.set_instance_transform(i, xform)
	return _instancia(mm)


func _multimesh_riscos() -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _cubo(Vector3(0.08, 0.026, 0.48))
	mm.instance_count = 7
	for i in 7:
		var x := -0.78 + float(i) * 0.26
		var y := 0.18 + fposmod(float(i) * 0.23, 0.52)
		var z := 0.22 + fposmod(float(i) * 0.17, 0.72)
		var tr := Transform3D(Basis(Vector3(0, 0, 1), -0.15 + float(i) * 0.05), Vector3(x, y, z))
		mm.set_instance_transform(i, tr)
	var node := _instancia(mm)
	node.material_override = FxUtil.mesh_emissive_material(Color(0.92, 0.96, 1.0, 0.70), 1.1, false)
	return node


func _multimesh_anel_chao(quantidade: int, espessura: float, raio: float) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _cubo(Vector3(0.11, espessura, 0.075))
	mm.instance_count = quantidade
	for i in quantidade:
		var ang := TAU * float(i) / float(quantidade)
		var r := raio * (0.94 + 0.07 * sin(float(i) * 1.73))
		var p := Vector3(cos(ang) * r, 0, sin(ang) * r)
		var basis := Basis(Vector3.UP, -ang) * Basis(Vector3(0, 0, 1), 0.0)
		if i % 7 == 0:
			p *= 0.74 # cortes largos deixam o contorno irregular e voxelizado
		mm.set_instance_transform(i, Transform3D(basis, p))
	return _instancia(mm)


func _multimesh_espiculas() -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	if _piramide_compartilhada == null:
		_piramide_compartilhada = _criar_piramide_voxel()
	mm.mesh = _piramide_compartilhada
	mm.instance_count = 9
	for i in 9:
		var ang := TAU * float(i) / 9.0
		var altura := 0.86 + 0.46 * float((i * 7) % 5) / 4.0
		var largura := 0.065 + 0.025 * float((i * 3) % 4) / 3.0
		var r := 1.0 + 0.22 * float(i % 3)
		var pos := Vector3(cos(ang) * r, altura * 0.40, sin(ang) * r)
		var escala := Vector3(largura, altura, largura)
		var radial := Vector3(cos(ang), 0.0, sin(ang))
		var eixo_tombamento := Vector3.UP.cross(radial).normalized()
		var b := Basis(eixo_tombamento, 0.22 + 0.10 * float(i % 3)) * Basis.from_scale(escala)
		mm.set_instance_transform(i, Transform3D(b, pos))
	return _instancia(mm)


func _criar_piramide_voxel() -> ArrayMesh:
	var superficie := SurfaceTool.new()
	superficie.begin(Mesh.PRIMITIVE_TRIANGLES)
	var a := Vector3(-0.5, 0.0, -0.5)
	var b := Vector3(0.5, 0.0, -0.5)
	var c := Vector3(0.5, 0.0, 0.5)
	var d := Vector3(-0.5, 0.0, 0.5)
	var ponta := Vector3(0.0, 1.0, 0.0)
	for triangulo in [[a, b, ponta], [b, c, ponta], [c, d, ponta], [d, a, ponta], [a, d, c], [a, c, b]]:
		for vertice: Vector3 in triangulo:
			superficie.add_vertex(vertice)
	superficie.generate_normals()
	return superficie.commit()


func _instancia(mm: MultiMesh) -> MultiMeshInstance3D:
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	return node


func _cubo(tamanho: Vector3) -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = tamanho
	return mesh


func _particulas_cubicas(qtd: int, vida: float, tamanho: Vector3, cor: Color, gravidade: Vector3, espalhamento: float) -> GPUParticles3D:
	var mesh := BoxMesh.new()
	mesh.size = tamanho
	mesh.material = FxUtil.mesh_emissive_material(cor, 1.0, false)
	var processo := ParticleProcessMaterial.new()
	processo.direction = Vector3(1, 0, 0)
	processo.spread = 180.0
	processo.gravity = gravidade
	processo.initial_velocity_min = 0.2
	processo.initial_velocity_max = maxf(espalhamento, 0.2)
	processo.scale_min = 0.55
	processo.scale_max = 1.35
	processo.angular_velocity_min = -5.0
	processo.angular_velocity_max = 5.0
	processo.color = cor
	processo.scale_curve = FxUtil.curve([[0.0, 1.0], [0.70, 0.76], [1.0, 0.0]])
	var p := FxUtil.particles(qtd, vida, true, processo, mesh, 1.0, "impacto")
	p.emitting = false
	return p
