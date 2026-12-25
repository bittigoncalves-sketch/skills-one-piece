class_name MokuFumaca
extends RefCounted
## Fumaça da Moku (e a nuvem da Goro V): bolhas billboard macias (nuvens) e fiapos pequenos e rápidos (partículas).
## Cada chamada é UM `GPUParticles3D` (1 draw) com material compartilhado; nada em modo sem tela (testes).
const TEXTURA := "res://assets/moku/moku_fumaca_256.png"
const SONS := "res://assets/moku/audio/"
static var _material: StandardMaterial3D
static var _material_escuro: StandardMaterial3D
static var _quad: QuadMesh
static var _quad_escuro: QuadMesh


static func sem_tela() -> bool:
	return DisplayServer.get_name() == "headless" or OS.has_environment("SOP_SEM_FUMACA")      # SOP_SEM_FUMACA: diagnóstico (captura sem a fumaça da Moku)


static func _mat(escuro: bool) -> StandardMaterial3D:
	if escuro and _material_escuro != null:
		return _material_escuro
	if not escuro and _material != null:
		return _material
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = load(TEXTURA)
	m.albedo_color = Color(0.16, 0.18, 0.26) if escuro else Color(1.0, 1.0, 1.0)      # branco puro (pedido do dono 02/12)
	m.disable_receive_shadows = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if escuro: _material_escuro = m
	else: _material = m
	return m


static func _q(escuro: bool) -> QuadMesh:
	if escuro and _quad_escuro != null:
		return _quad_escuro
	if not escuro and _quad != null:
		return _quad
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	q.material = _mat(escuro)
	if escuro: _quad_escuro = q
	else: _quad = q
	return q


## GPUParticles3D, não CPUParticles3D: no Godot 4.6.3 a CPUParticles3D com cor de vértice sai PRETA
## (medido 02/12/2026 na RTX 3050 e no llvmpipe: bolhas viravam discos pretos). A GPU aplica rampa e curva certo.
static func _novo(arvore: SceneTree, quantos: int, vida: float, tamanho: float, escuro: bool, opac: float, alcance: float) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF      # fumaça não projeta sombra
	p.draw_pass_1 = _q(escuro)
	p.amount = maxi(quantos, 1)
	p.lifetime = vida
	p.local_coords = false
	p.visibility_aabb = AABB(-Vector3.ONE * alcance, Vector3.ONE * alcance * 2.0)
	var pm := ParticleProcessMaterial.new()
	pm.scale_min = tamanho * 0.75
	pm.scale_max = tamanho * 1.25
	var curva := Curve.new()
	curva.max_value = 1.3
	curva.add_point(Vector2(0.0, 0.55))
	curva.add_point(Vector2(0.35, 0.9))
	curva.add_point(Vector2(1.0, 1.25))
	var ct := CurveTexture.new()
	ct.curve = curva
	pm.scale_curve = ct
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.08, 0.55, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 0.0), Color(1, 1, 1, opac), Color(1, 1, 1, opac * 0.75), Color(1, 1, 1, 0.0)])
	var gt := GradientTexture1D.new()
	gt.gradient = g
	pm.color_ramp = gt
	pm.angle_min = 0.0
	pm.angle_max = 360.0
	pm.angular_velocity_min = -35.0
	pm.angular_velocity_max = 35.0
	pm.damping_min = 1.2
	pm.damping_max = 2.0
	pm.gravity = Vector3(0, 0.6, 0)
	pm.direction = Vector3.UP
	pm.spread = 180.0
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = tamanho * 0.3
	p.process_material = pm
	arvore.current_scene.add_child(p)
	return p


## Nuvem de uma vez: `quantos` bolhas de `tamanho` m, saindo com até `vel` m/s (somada a `vies`).
static func nuvem(arvore: SceneTree, ponto: Vector3, quantos: int, tamanho: float, vida: float, vel: float, vies := Vector3.ZERO, escuro := false, opac := 0.93) -> void:
	if sem_tela() or arvore == null or arvore.current_scene == null:
		return
	var p := _novo(arvore, quantos, vida, tamanho, escuro, opac, tamanho * 2.0 + (vel + vies.length()) * vida + 2.0)
	var pm := p.process_material as ParticleProcessMaterial
	p.global_position = ponto
	p.one_shot = true
	p.explosiveness = 0.9
	pm.initial_velocity_min = vel * 0.3
	pm.initial_velocity_max = vel
	if vies.length_squared() > 0.0001:
		pm.direction = vies.normalized()
		pm.spread = 60.0
		pm.initial_velocity_min += vies.length() * 0.5
		pm.initial_velocity_max += vies.length()
	p.emitting = true
	p.finished.connect(p.queue_free)


## Fiapos: partículas pequenas e rápidas que se espalham (vão junto das nuvens em TODOS os golpes).
## A ZONA SE DISPERSA (pedido do dono, 02/12/2026: "o desaparecimento das partículas quando a zona de fumaça se dispersa",
## como no fim do V): bolhas lentas e longas (2,2 s, a vida do rastro do V) espalhadas pelo VOLUME que o golpe ocupava,
## nascendo ao longo de ~0,4 s (não de uma vez), subindo devagar e crescendo enquanto somem.
const DISPERSA_VIDA := 2.2
static func dispersar(arvore: SceneTree, ponto: Vector3, tamanho: float, raio: float, quantos := 10) -> void:
	if sem_tela() or arvore == null or arvore.current_scene == null:
		return
	var p := _novo(arvore, quantos, DISPERSA_VIDA, tamanho, false, 0.85, raio + tamanho * 2.0 + 3.0)
	var pm := p.process_material as ParticleProcessMaterial
	p.global_position = ponto
	p.one_shot = true
	p.explosiveness = 0.8                       # quase juntas: a zona some como um todo, não em fila
	pm.emission_sphere_radius = raio
	pm.initial_velocity_min = 0.1
	pm.initial_velocity_max = 0.5               # a velocidade do rastro do V: deriva, não explode
	pm.gravity = Vector3(0, 0.35, 0)
	p.emitting = true
	p.get_tree().create_timer(DISPERSA_VIDA + 0.2).timeout.connect(p.queue_free)


static func fiapos(arvore: SceneTree, ponto: Vector3, quantos: int, vel: float, vies := Vector3.ZERO) -> void:
	nuvem(arvore, ponto, quantos, 0.35, 0.7, vel, vies, false, 0.95)


## Emissor contínuo preso a `pai` (rastro de um golpe que se move). Desligue com `parar`.
## A caixa de visibilidade é grande porque as bolhas ficam no mundo enquanto o emissor anda (Z voa 14 m).
static func rastro(arvore: SceneTree, pai: Node3D, por_segundo: float, tamanho: float, vida: float, vel := 0.6, escuro := false, opac := 0.93) -> GPUParticles3D:
	if sem_tela() or arvore == null or arvore.current_scene == null or not is_instance_valid(pai):
		return null
	var p := _novo(arvore, int(ceil(por_segundo * vida)), vida, tamanho, escuro, opac, 40.0)
	var pm := p.process_material as ParticleProcessMaterial
	p.reparent(pai, false)
	p.position = Vector3.ZERO
	pm.emission_sphere_radius = tamanho * 0.25
	pm.initial_velocity_min = vel * 0.3
	pm.initial_velocity_max = vel
	p.emitting = true
	return p


## Desliga um rastro e deixa as bolhas já soltas terminarem antes de liberar o nó.
static func parar(p: GPUParticles3D) -> void:
	if not is_instance_valid(p):
		return
	var vida := p.lifetime
	var raiz := p.get_tree().current_scene if p.is_inside_tree() else null
	if raiz != null:
		var pos := p.global_position
		p.reparent(raiz, false)
		p.global_position = pos
	p.emitting = false
	p.get_tree().create_timer(vida + 0.1).timeout.connect(p.queue_free)


## Som por fase do golpe: primeiro o do mod (assets locais, fora do git); sem ele, o sintético equivalente.
const SONS_DO_MOD := "res://assets/mine_piece/frutas/moku/sons/"
const RESERVA := {"moku_punho_carga": "moku_sopro", "moku_cipo_carga": "moku_sopro", "moku_lancador_carga": "moku_sopro",
	"moku_white_out_carga": "moku_sopro", "moku_fumaca": "moku_sopro", "moku_impacto": "moku_explosao", "moku_punho_soco": "moku_explosao",
	"moku_cipo_sobe": "moku_sopro", "moku_lancador_tiro": "moku_explosao", "moku_white_out_nuvem": "moku_sopro"}


static func caminho_do_som(nome: String) -> String:
	if ResourceLoader.exists(SONS_DO_MOD + nome + ".wav"):
		return SONS_DO_MOD + nome + ".wav"
	return SONS + str(RESERVA.get(nome, nome)) + ".wav"


static func som(arvore: SceneTree, nome: String, ponto: Vector3, volume_db := 0.0) -> void:
	if sem_tela() or arvore == null or arvore.current_scene == null:
		return
	var s := AudioStreamPlayer3D.new()
	s.stream = load(caminho_do_som(nome))
	if s.stream == null:
		s.queue_free()
		return
	s.volume_db = volume_db
	s.unit_size = 14.0
	arvore.current_scene.add_child(s)
	s.global_position = ponto
	s.finished.connect(s.queue_free)
