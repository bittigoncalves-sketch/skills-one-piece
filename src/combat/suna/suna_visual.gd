class_name SunaVisual
extends RefCounted
## Texturas do Codex (`assets/suna/texturas`), sprites cruzados e partículas da areia. Tudo visual: o dano é de quem chama.

const TEX := "res://assets/suna/texturas/"
const DISCO := preload("res://src/combat/suna/suna_disco.gdshader")


static func textura(nome: String) -> Texture2D:
	return load(TEX + nome + ".png") as Texture2D


static func tem(nome: String) -> bool:
	return ResourceLoader.exists(TEX + nome + ".png")


## Material de sprite: sem luz, recorte por alfa, dos dois lados.
static func material_sprite(tex: Texture2D, cor := Color.WHITE) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_texture = tex
	m.albedo_color = cor
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return m


## Um plano vertical (quad) com o sprite; `largura` x `altura` em metros, pé na origem.
static func plano(pai: Node3D, tex: Texture2D, largura: float, altura: float, giro_graus := 0.0, cor := Color.WHITE) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = Vector2(largura, altura)
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.material_override = material_sprite(tex, cor)
	mi.position = Vector3(0.0, altura * 0.5, 0.0)
	mi.rotation_degrees = Vector3(0.0, giro_graus, 0.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(mi)
	return mi


## Disco horizontal no chão (areia movediça / deserto). `raio` em metros.
static func disco(pai: Node3D, tex: Texture2D, raio: float, ladrilho := 1.0, alfa_da_textura := false) -> MeshInstance3D:
	var p := PlaneMesh.new()
	p.size = Vector2(raio * 2.0, raio * 2.0)
	var m := ShaderMaterial.new()
	m.shader = DISCO
	m.set_shader_parameter("tex", tex)
	m.set_shader_parameter("ladrilho", ladrilho)
	m.set_shader_parameter("usar_alfa_da_textura", alfa_da_textura)
	var mi := MeshInstance3D.new()
	mi.mesh = p
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(mi)
	return mi


static func material_areia() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = textura("areia_duna_64")
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.roughness = 1.0
	return m


## Estouro único de grãos de areia num ponto (acerto, fim de golpe). Só visual; não faz nada em headless.
static func estouro(arvore: SceneTree, onde: Vector3, raio := 0.5, n := 40, vel := 5.0) -> void:
	if arvore == null or arvore.current_scene == null or DisplayServer.get_name() == "headless":
		return
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = n
	p.lifetime = 0.9
	p.direction = Vector3.UP
	p.spread = 80.0
	p.initial_velocity_min = vel * 0.5
	p.initial_velocity_max = vel
	p.gravity = Vector3(0, -9.8, 0)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = raio
	var q := QuadMesh.new()
	q.size = Vector2.ONE * 0.22
	p.mesh = q
	p.material_override = material_sprite(textura("grao_areia_32"), Color(1.0, 0.85, 0.5))
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	arvore.current_scene.add_child(p)
	p.global_position = onde
	p.emitting = true
	p.finished.connect(p.queue_free)
	SunaPoeira.criar(arvore, onde, maxf(2.2, raio * 3.2))                     # a nuvem de poeira animada (flipbook do Codex)


const SONS := "res://assets/suna/audio/"
static var _sons_vivos := 0

## Som 3D curto (sintético, ainda sem aprovação auditiva). Silencioso em --headless.
static func som(arvore: SceneTree, nome: String, onde: Vector3, volume_db := 0.0) -> void:
	if arvore == null or _sons_vivos >= 10 or DisplayServer.get_name() == "headless" or arvore.current_scene == null:
		return
	var stream := load(SONS + nome + ".wav") as AudioStream
	if stream == null:
		return
	var p := AudioStreamPlayer3D.new()
	p.stream = stream
	p.volume_db = volume_db
	p.unit_size = 12.0
	arvore.current_scene.add_child(p)
	p.global_position = onde
	_sons_vivos += 1
	p.finished.connect(func() -> void:
		_sons_vivos -= 1
		p.queue_free())
	p.play()


## Modelo 3D do Blender (`assets/suna/modelos/<nome>.glb`, frente +X) com a textura de areia do Codex por cima. O GLB sai com a frente em +X; a Godot olha para −Z,
## então o nó devolvido já vem girado 90° em Y: ao fazer `look_at(direção)` no PAI, a frente do modelo aponta para a direção. null se o modelo não existe.
static func modelo(pai: Node3D, nome: String, tex_nome := "areia_lisa_estrias_256", tinta := Color(1.0, 0.92, 0.75), alfa := 1.0) -> Node3D:
	var caminho := "res://assets/suna/modelos/%s.glb" % nome
	if not ResourceLoader.exists(caminho):
		return null
	var cena := load(caminho) as PackedScene
	if cena == null:
		return null
	var raiz := Node3D.new()
	raiz.rotation_degrees = Vector3(0.0, 90.0, 0.0)
	raiz.add_child(cena.instantiate())
	pai.add_child(raiz)
	var m := StandardMaterial3D.new()
	m.albedo_texture = textura(tex_nome)
	m.albedo_color = Color(tinta.r, tinta.g, tinta.b, alfa)
	m.roughness = 1.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if alfa < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	for n in raiz.find_children("*", "MeshInstance3D", true, false):
		(n as MeshInstance3D).material_override = m
		(n as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return raiz


## Jato de grãos de areia (cubinhos) que SAI DO CHÃO em `onde`: `n` grãos em leque para cima, com gravidade. Só visual; não faz nada em headless.
static func jato(arvore: SceneTree, onde: Vector3, n := 12, vel := 6.0, tam := 0.12, vida := 1.2, espalhar := 35.0, gravidade := 9.8) -> void:
	if arvore == null or arvore.current_scene == null or DisplayServer.get_name() == "headless":
		return
	var p := CPUParticles3D.new()
	var b := BoxMesh.new()
	b.size = Vector3.ONE * tam
	p.mesh = b
	p.material_override = material_areia()
	p.one_shot = true
	p.amount = n
	p.lifetime = vida
	p.explosiveness = 1.0
	p.direction = Vector3.UP
	p.spread = espalhar
	p.initial_velocity_min = vel * 0.5
	p.initial_velocity_max = vel
	p.gravity = Vector3(0.0, -gravidade, 0.0)
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.4
	p.angular_velocity_min = -360.0
	p.angular_velocity_max = 360.0
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	arvore.current_scene.add_child(p)
	p.global_position = onde
	p.emitting = true
	p.finished.connect(p.queue_free)
	SunaPoeira.criar(arvore, onde, maxf(1.0, tam * 14.0))
