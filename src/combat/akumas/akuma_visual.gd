class_name AkumaVisual
extends RefCounted
## Visual e som das frutas Yami/Mori/Riki (06/12/2026), em camadas pequenas (scenario-godot-vfx): disco de energia em shader HDR, modelo 3D do Blender,
## partículas CPU (baratas, funcionam em qualquer renderer) com teto de quantidade, som sintetizado (`AudioFX`). Só visual: nenhum dano aqui.

const SHADER := preload("res://src/combat/akumas/akuma_disco.gdshader")
const MODELOS := "res://assets/akumas_vfx/"
const MAX_PARTICULAS := 70
static var _sistemas_vivos := 0
const MAX_SISTEMAS := 14


## Disco plano de energia (espiral girando) deitado no chão. Devolve o MeshInstance3D; `giro` se anima por `girar(no, t)`.
static func disco(pai: Node3D, raio: float, cor: Color, cor_2: Color, energia := 2.2, bracos := 3.0, furo := 0.18) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2.ONE * raio * 2.0
	m.mesh = plano
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	mat.set_shader_parameter("cor", cor)
	mat.set_shader_parameter("cor_2", cor_2)
	mat.set_shader_parameter("energia", energia)
	mat.set_shader_parameter("bracos", bracos)
	mat.set_shader_parameter("furo", furo)
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(m)
	return m


static func girar(disco_no: MeshInstance3D, fase: float) -> void:
	if is_instance_valid(disco_no) and disco_no.material_override is ShaderMaterial:
		(disco_no.material_override as ShaderMaterial).set_shader_parameter("giro", fase)


static func alfa(disco_no: MeshInstance3D, valor: float) -> void:
	if is_instance_valid(disco_no) and disco_no.material_override is ShaderMaterial:
		(disco_no.material_override as ShaderMaterial).set_shader_parameter("alfa", valor)


## Esfera escura com brilho de borda (núcleo do buraco negro / esfera negra): preto absoluto por dentro, halo aditivo por fora.
static func esfera_negra(pai: Node3D, raio: float, halo: Color) -> Node3D:
	var raiz := Node3D.new()
	var nucleo := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = raio
	s.height = raio * 2.0
	s.radial_segments = 24
	s.rings = 12
	nucleo.mesh = s
	var preto := StandardMaterial3D.new()
	preto.albedo_color = Color.BLACK
	preto.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	nucleo.material_override = preto
	nucleo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	raiz.add_child(nucleo)
	var aura := MeshInstance3D.new()
	var s2 := SphereMesh.new()
	s2.radius = raio * 1.18
	s2.height = raio * 2.36
	s2.radial_segments = 24
	s2.rings = 12
	aura.mesh = s2
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_FRONT                       # só o "casco" de trás: vira um halo em volta do núcleo, sem cobrir o preto
	m.albedo_color = Color(halo.r, halo.g, halo.b, 0.55)
	m.emission_enabled = true
	m.emission = halo
	m.emission_energy_multiplier = 2.5
	aura.material_override = m
	aura.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	raiz.add_child(aura)
	pai.add_child(raiz)
	return raiz


## Modelo do Blender (`assets/akumas_vfx/<nome>.glb`) como nó filho; null se não existe. A cor vai por cima só se `tinta` for dada.
static func modelo(pai: Node3D, nome: String, escala := 1.0, tinta: Variant = null) -> Node3D:
	var cena := load(MODELOS + nome + ".glb") as PackedScene
	if cena == null:
		return null
	var no := cena.instantiate() as Node3D
	no.scale = Vector3.ONE * escala
	pai.add_child(no)
	if tinta is Color:
		for filho in no.find_children("*", "MeshInstance3D", true, false):
			var mat := StandardMaterial3D.new()
			mat.albedo_color = tinta
			mat.roughness = 1.0
			(filho as MeshInstance3D).material_override = mat
	return no


## Partículas CPU que NASCEM numa casca e são sugadas para o centro (buraco negro) — `para_dentro` true — ou sobem em volta (folhas/poeira) — false.
static func nuvem(pai: Node3D, raio: float, cor: Color, quantidade := 48, para_dentro := true, vida := 1.0, tam := 0.16) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = mini(quantidade, MAX_PARTICULAS)
	p.lifetime = vida
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE_SURFACE if para_dentro else CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = raio
	p.direction = Vector3.UP
	p.spread = 180.0 if para_dentro else 40.0
	p.initial_velocity_min = 0.0
	p.initial_velocity_max = 0.5 if para_dentro else 2.5
	p.gravity = Vector3.ZERO if para_dentro else Vector3(0, 1.2, 0)
	if para_dentro:
		p.radial_accel_min = -raio * 2.2 / maxf(vida, 0.2)
		p.radial_accel_max = -raio * 3.4 / maxf(vida, 0.2)
		p.tangential_accel_min = raio * 0.5
		p.tangential_accel_max = raio * 1.1
	var q := QuadMesh.new()
	q.size = Vector2.ONE * tam
	p.mesh = q
	p.material_override = _material_particula(cor)
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.4
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(p)
	p.emitting = true
	return p


static func _material_particula(cor: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.vertex_color_use_as_albedo = true
	m.albedo_color = Color(cor.r * 1.6, cor.g * 1.6, cor.b * 1.6, 0.9)       # >1: acende o glow
	return m


## Estouro único (acerto, fim de golpe): n partículas em esfera + um anel de choque que se abre. Só visual, some sozinho.
static func estouro(arvore: SceneTree, onde: Vector3, cor: Color, cor_2: Color, raio := 1.0, n := 40, vel := 6.0) -> void:
	if arvore == null or arvore.current_scene == null or _sistemas_vivos >= MAX_SISTEMAS:
		return
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.emitting = false
	p.explosiveness = 1.0
	p.amount = mini(n, MAX_PARTICULAS)
	p.lifetime = 0.8
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = vel * 0.4
	p.initial_velocity_max = vel
	p.gravity = Vector3(0, -6.0, 0)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = raio * 0.3
	var q := QuadMesh.new()
	q.size = Vector2.ONE * 0.28
	p.mesh = q
	p.material_override = _material_particula(cor)
	p.color_ramp = _rampa(cor, cor_2)
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	arvore.current_scene.add_child(p)
	p.global_position = onde
	p.emitting = true
	_sistemas_vivos += 1
	p.finished.connect(func() -> void:
		_sistemas_vivos -= 1
		p.queue_free())
	onda(arvore, onde, raio * 2.0, cor, cor_2, 0.45)


static func _rampa(cor: Color, cor_2: Color) -> Gradient:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(cor_2.r, cor_2.g, cor_2.b, 0.0))
	return g


## Anel de choque achatado que se abre até `raio_final` e some (tween). Disco do shader com o furo grande = anel.
static func onda(arvore: SceneTree, onde: Vector3, raio_final: float, cor: Color, cor_2: Color, dur := 0.5) -> void:
	if arvore == null or arvore.current_scene == null or _sistemas_vivos >= MAX_SISTEMAS:
		return
	var raiz := Node3D.new()
	arvore.current_scene.add_child(raiz)
	raiz.global_position = onde + Vector3.UP * 0.12
	var d := disco(raiz, 1.0, cor, cor_2, 2.6, 0.0, 0.62)
	raiz.scale = Vector3.ONE * 0.2 * raio_final
	var choque := _anel_de_choque(raiz, cor)
	_sistemas_vivos += 1
	var t := raiz.create_tween()
	t.tween_property(raiz, "scale", Vector3.ONE * raio_final, dur).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	t.parallel().tween_method(func(v: float) -> void: alfa(d, v), 1.0, 0.0, dur)
	if choque != null:
		t.parallel().tween_method(func(v: float) -> void:
			choque.set_shader_parameter("erosao", v * 0.9)
			choque.set_shader_parameter("opacity_multiply", 1.0 - v * v), 0.0, 1.0, dur)
	t.tween_callback(func() -> void:
		_sistemas_vivos -= 1
		raiz.queue_free())


## Frente de pressão da onda (pacote Vefects Easy Shockwaves, 23/12/2026) na cor do golpe. null sem o pacote, que fica fora do git.
static func _anel_de_choque(raiz: Node3D, cor: Color) -> ShaderMaterial:
	const PASTA := "res://assets/textures/terceiros/vefects_onda/"
	if not ResourceLoader.exists(PASTA + "M_VFX_Shockwave_Example_01.tres"):
		return null
	var m: ShaderMaterial = (load(PASTA + "M_VFX_Shockwave_Example_01.tres") as ShaderMaterial).duplicate()
	m.set_shader_parameter("tinta", cor)
	var mi := MeshInstance3D.new()
	mi.mesh = load(PASTA + "SM_VFX_Cyl_In_Out_Floor_01.tres")
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position.y = 0.05
	mi.scale = Vector3.ONE * 1.15
	raiz.add_child(mi)
	return m


## Som 3D sintetizado (`AudioFX`). Silencioso em headless (o `_play` do AudioFX cuida).
static func som(arvore: SceneTree, nome: String, onde: Vector3, tom := 1.0) -> void:
	if arvore == null or arvore.current_scene == null or DisplayServer.get_name() == "headless":
		return
	var cena := arvore.current_scene
	match nome:
		"dash": AudioFX.dash(cena, onde, tom)
		"cannon": AudioFX.cannon(cena, onde, tom)
		"snap": AudioFX.snap(cena, onde, tom)
		"impact": AudioFX.impact(cena, onde, tom)
		_: AudioFX.whoosh(cena, onde, tom)
