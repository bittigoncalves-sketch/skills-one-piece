class_name MaguVisual
extends RefCounted
## Materiais, modelos e sons da Magu Magu nova (29/11/2026). Ativos em `assets/magu/` (GLB do Blender, texturas do Codex, sons sintéticos).

const ROCHA := preload("res://src/combat/magu/magu_rocha.gdshader")
const MONSTRO := preload("res://src/combat/magu/magu_monstro.gdshader")
const TEX := "res://assets/magu/texturas/"
const MODELOS := "res://assets/magu/modelos/"
const SONS := "res://assets/magu/audio/"
## Quantos sons simultâneos no máximo (as gotas e os meteoros dispararam dezenas).
static var _sons_vivos := 0


static func textura(nome: String) -> Texture2D:
	return load(TEX + nome + ".png") as Texture2D


## Rocha de obsidiana com fissuras brilhantes. `tipo`: "largas" (punho/braço), "finas" (cão), "pedra" (rocha escura do meteoro).
static func rocha(tipo := "largas") -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = ROCHA
	match tipo:
		"finas":
			m.set_shader_parameter("textura", textura("obsidiana_fissuras_finas_preto_64"))
			m.set_shader_parameter("escala_uv", 3.0)
			m.set_shader_parameter("contraste", 1.0)
			m.set_shader_parameter("brilho", 5.0)
		"pedra":
			m.set_shader_parameter("textura", textura("punho_obsidiana_fissuras_largas_512"))
			m.set_shader_parameter("contraste", 2.0)
			m.set_shader_parameter("brilho", 1.6)
		_:
			m.set_shader_parameter("textura", textura("punho_obsidiana_fissuras_largas_512"))
			m.set_shader_parameter("contraste", 2.0)
			m.set_shader_parameter("brilho", 5.0)
	return m


## Lava acesa (brasa): argola do ombro, juntas, pontas.
static func brasa(brilho := 6.0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = ROCHA
	m.set_shader_parameter("textura", textura("lava"))
	m.set_shader_parameter("tom", Vector3(1.0, 0.55, 0.1))
	m.set_shader_parameter("brilho", brilho)
	m.set_shader_parameter("contraste", 2.0)
	m.set_shader_parameter("escala_uv", 4.0)
	m.set_shader_parameter("base", 0.6)
	return m


static func monstro() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = MONSTRO
	return m


## Cena de um GLB de `assets/magu/modelos` (já com a frente em −Z). null se faltar.
static func modelo(nome: String) -> Node3D:
	var ps := load(MODELOS + nome + ".glb") as PackedScene
	return ps.instantiate() as Node3D if ps != null else null


static func malhas(raiz: Node) -> Array:
	return raiz.find_children("*", "MeshInstance3D", true, false)


## Põe um material por SUPERFÍCIE (a ordem é a dos materiais do Blender: Rocha, Brasa, Escura…). Quem sobra recebe o último.
static func aplicar(raiz: Node, mats: Array) -> void:
	for m: MeshInstance3D in malhas(raiz):
		for i in m.mesh.get_surface_count():
			m.set_surface_override_material(i, mats[mini(i, mats.size() - 1)])
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Modelo pronto com os materiais certos: "bracolava"/"bracogigante" (Rocha+Brasa), "punhometeoro" (Rocha+Brasa+Escura), "cabecacao".
static func peca(nome: String) -> Node3D:
	var n := modelo(nome)
	if n == null:
		return null
	match nome:
		"bracolava", "bracogigante":
			aplicar(n, [rocha("largas"), brasa(6.0)])
		"punhometeoro":
			aplicar(n, [rocha("largas"), brasa(6.0), rocha("pedra")])
		"cabecacao":
			aplicar(n, [rocha("finas"), brasa(3.2), rocha("pedra"), _cor_lisa(Color(0.9, 0.85, 0.7)), _cor_lisa(Color(0.01, 0.01, 0.01))])
		"monstrolava":
			aplicar(n, [monstro()])
	return n


static func _cor_lisa(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


## Som posicional de uma vez só (carga, chuva, corpo, disparo, explosão, meteoro). Silencioso se não houver tela/áudio ou se já há muitos.
static func som(arvore: SceneTree, nome: String, onde: Vector3, volume_db := 0.0) -> void:
	if arvore == null or _sons_vivos >= 12 or DisplayServer.get_name() == "headless":
		return
	var cena := arvore.current_scene
	var stream := load(SONS + nome + ".wav") as AudioStream
	if cena == null or stream == null:
		return
	var p := AudioStreamPlayer3D.new()
	p.stream = stream
	p.volume_db = volume_db
	p.unit_size = 12.0
	cena.add_child(p)
	p.global_position = onde
	_sons_vivos += 1
	p.finished.connect(func() -> void:
		_sons_vivos -= 1
		p.queue_free())
	p.play()
