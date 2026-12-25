class_name MeraVisual
extends RefCounted
## Peças visuais da Mera: texturas (Codex), modelos (Blender), brasas e sons. Nada aqui causa dano.
const TEX := "res://assets/mera/texturas/"
const MODELOS := "res://assets/mera/modelos/"
const SONS := "res://assets/mera/audio/"
const GEO := preload("res://src/effects/MeraGeometry.gd")
static var _malhas := {}

static func headless() -> bool:
	return DisplayServer.get_name() == "headless"

## Primeira malha de um GLB do Blender (cacheada). null se faltar/for headless.
static func malha(nome: String) -> Mesh:
	if _malhas.has(nome):
		return _malhas[nome]
	var cena := load(MODELOS + nome + ".glb") as PackedScene
	var m: Mesh = null
	if cena != null:
		var raiz := cena.instantiate()
		var achado := _achar_malha(raiz)
		if achado != null:
			m = achado.mesh
		raiz.free()
	_malhas[nome] = m
	return m

static func _achar_malha(no: Node) -> MeshInstance3D:
	if no is MeshInstance3D:
		return no
	for f in no.get_children():
		var r := _achar_malha(f)
		if r != null:
			return r
	return null

## Material aditivo e sem sombra com uma textura da Mera (billboard opcional, flipbook por `quadros` x `quadros`).
static func material_textura(arquivo: String, cor := Color.WHITE, billboard := true, quadros := 1) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.no_depth_test = false
	mat.albedo_texture = load(TEX + arquivo + ".png")
	mat.albedo_color = cor
	if billboard:
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	if quadros > 1:
		mat.uv1_scale = Vector3(1.0 / quadros, 1.0 / quadros, 1.0)
	return mat

static func plano(pai: Node3D, arquivo: String, tamanho: Vector2, cor := Color.WHITE, billboard := true, quadros := 1) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = tamanho
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.material_override = material_textura(arquivo, cor, billboard, quadros)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(mi)
	return mi

## Avança o flipbook (grade `n` x `n`) para o quadro `i`.
static func quadro(mi: MeshInstance3D, i: int, n := 4) -> void:
	var mat := mi.material_override as StandardMaterial3D
	if mat != null:
		var k := posmod(i, n * n)
		mat.uv1_offset = Vector3(float(k % n) / n, float(k / n) / n, 0.0)

## Marca no chão (textura de chão queimado), deitada em `ponto`, que esmaece em `vida` s.
static func marca(arvore: SceneTree, ponto: Vector3, raio: float, vida := 6.0) -> void:
	if headless() or arvore == null or arvore.current_scene == null:
		return
	var q := PlaneMesh.new()
	q.size = Vector2.ONE * raio * 2.0
	var mi := MeshInstance3D.new()
	mi.mesh = q
	var mat := material_textura("mera_marca_chao_512", Color(1, 1, 1, 0.95), false)
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_MIX
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	arvore.current_scene.add_child(mi)
	mi.global_position = ponto + Vector3.UP * 0.04
	mi.rotation.y = randf() * TAU
	var tw := mi.create_tween()
	tw.tween_interval(vida * 0.45)
	tw.tween_property(mat, "albedo_color:a", 0.0, vida * 0.55)
	tw.tween_callback(mi.queue_free)

## Brasas. `puxar` > 0 faz as fagulhas serem SUGADAS para o centro (carga); < 0 as faz estourar para fora.
static func brasas(pai: Node3D, quantidade: int, raio: float, vida: float, subir := 1.2, puxar := 0.0, tamanho := 0.14, unica := false) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	var q := QuadMesh.new()
	q.size = Vector2.ONE * tamanho
	p.mesh = q
	p.material_override = material_textura("mera_brasa_128", Color(1, 0.7, 0.35, 1), true)
	p.amount = quantidade
	p.lifetime = vida
	p.one_shot = unica
	p.explosiveness = 0.9 if unica else 0.0
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = raio
	p.direction = Vector3.UP
	p.spread = 180.0 if unica else 35.0
	p.initial_velocity_min = subir * 0.6
	p.initial_velocity_max = subir * 1.6
	p.gravity = Vector3(0, 0.6 if not unica else -3.0, 0)
	p.radial_accel_min = -puxar * 0.8
	p.radial_accel_max = -puxar * 1.3
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.5
	var g := Gradient.new()
	g.add_point(0.0, Color(1, 1, 0.8, 1))
	g.set_color(0, Color(1, 0.95, 0.7, 1))
	g.add_point(0.6, Color(1, 0.45, 0.1, 0.9))
	g.set_color(1, Color(1, 0.45, 0.1, 0.9))
	g.add_point(1.0, Color(0.6, 0.05, 0.0, 0.0))
	g.set_color(2, Color(0.6, 0.05, 0.0, 0.0))
	p.color_ramp = g
	pai.add_child(p)
	p.emitting = true
	return p

## Explosão de brasas avulsa no mundo (some sozinha).
static func estouro(arvore: SceneTree, ponto: Vector3, quantidade: int, raio: float, forca: float) -> void:
	if headless() or arvore == null or arvore.current_scene == null:
		return
	var no := Node3D.new()
	arvore.current_scene.add_child(no)
	no.global_position = ponto
	var p := brasas(no, quantidade, raio * 0.3, 1.1, forca, 0.0, 0.2, true)
	p.initial_velocity_min = forca * 0.5
	p.initial_velocity_max = forca
	arvore.create_timer(2.0).timeout.connect(no.queue_free)

## Onda de choque em anel que cresce e some (plano XZ em `ponto`).
static func onda(arvore: SceneTree, ponto: Vector3, raio: float, vida := 0.6) -> void:
	if headless() or arvore == null or arvore.current_scene == null:
		return
	var mi := plano(arvore.current_scene, "mera_anel_fogo_512", Vector2.ONE * 2.0, Color(1, 1, 1, 0.9), false)
	mi.global_position = ponto + Vector3.UP * 0.1
	mi.rotation.x = -PI / 2.0
	mi.scale = Vector3.ONE * 0.2
	var mat := mi.material_override as StandardMaterial3D
	var tw := mi.create_tween().set_parallel(true)
	tw.tween_property(mi, "scale", Vector3.ONE * raio, vida).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(mat, "albedo_color:a", 0.0, vida)
	tw.chain().tween_callback(mi.queue_free)

## Altura do solo sob `ponto` (reaproveita o raio da Gura). `Vector3.INF` se não há.
static func chao(arvore: SceneTree, ponto: Vector3, excluir: Array = []) -> Vector3:
	return GuraVisual.chao(arvore, ponto, excluir, 4.0, 14.0)

static func som(arvore: SceneTree, nome: String, ponto: Vector3, pitch := 1.0, volume_db := 0.0) -> void:
	if headless() or arvore == null or arvore.current_scene == null:
		return
	var s := load(SONS + nome + ".wav") as AudioStream
	if s == null:
		return
	var p := AudioStreamPlayer3D.new()
	p.stream = s
	p.pitch_scale = pitch
	p.volume_db = volume_db
	p.unit_size = 14.0
	arvore.current_scene.add_child(p)
	p.global_position = ponto
	p.finished.connect(p.queue_free)
	p.play()
