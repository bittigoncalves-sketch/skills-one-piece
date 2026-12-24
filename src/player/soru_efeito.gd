class_name SoruEfeito
extends RefCounted
## Cara e som do Soru (19/12/2026): pisões + "shun", corpo que some, imagens residuais no caminho, linhas de velocidade e poeira nas pontas.
## Tudo se apaga sozinho e não depende de quem chamou. Chamar `copiar_corpo` ANTES de mover o jogador.

const SONS := "res://assets/audio/soru/%s.wav"
const SUMIDO := 0.12                 # s em que o corpo não aparece
const IMAGENS := 4


## A pose de agora, em malhas soltas: [[malha, transformação no mundo]].
static func copiar_corpo(jogador: Node3D) -> Array:
	var modelo: Node3D = jogador.call("modelo_visual") if jogador.has_method("modelo_visual") else null
	var saida: Array = []
	if modelo == null:
		return saida
	for m: MeshInstance3D in modelo.find_children("*", "MeshInstance3D", true, false):
		if m.is_visible_in_tree() and m.mesh != null and m.skin == null:
			saida.append([m.mesh, m.global_transform])
	return saida


static func tocar(jogador: Node3D, corpo: Array, de: Vector3, ate: Vector3) -> void:
	var cena := jogador.get_tree().current_scene
	_som(cena, "partida", de)
	_som(cena, "chegada", ate)
	_poeira(cena, de)
	_poeira(cena, ate)
	_linhas(cena, de, ate)
	for i in IMAGENS:                 # ficam para trás no caminho, a última quase no destino
		_imagem(cena, corpo, (ate - de) * (float(i) / IMAGENS), 0.02 * i, 0.16 + 0.05 * i)
	var modelo: Node3D = jogador.call("modelo_visual") if jogador.has_method("modelo_visual") else null
	if modelo != null:
		modelo.visible = false
		jogador.get_tree().create_timer(SUMIDO, false).timeout.connect(func() -> void:
			if is_instance_valid(modelo):
				modelo.visible = true)


static func _som(cena: Node, nome: String, onde: Vector3) -> void:
	if not ResourceLoader.exists(SONS % nome):
		return
	var p := AudioStreamPlayer3D.new()
	p.name = "SomDoSoru"
	p.stream = load(SONS % nome)
	p.unit_size = 14.0
	cena.add_child(p, true)
	p.global_position = onde
	p.finished.connect(p.queue_free)
	p.play()


static func _material(cor: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = cor
	return m


static func _peca(pai: Node, malha: Mesh, mat: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = malha
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(m)
	return m


static func _imagem(cena: Node, corpo: Array, desloca: Vector3, espera: float, dura: float) -> void:
	var no := Node3D.new()
	no.name = "ImagemDoSoru"
	cena.add_child(no, true)
	var mat := _material(Color(0.12, 0.16, 0.26, 0.55))
	for par: Array in corpo:
		var m := _peca(no, par[0], mat)
		m.global_transform = (par[1] as Transform3D).translated(desloca)
	no.visible = espera <= 0.0
	var t := no.create_tween()
	if espera > 0.0:
		t.tween_interval(espera)
		t.tween_callback(no.show)
	t.tween_property(mat, "albedo_color:a", 0.0, dura)
	t.tween_callback(no.queue_free)


## Riscos claros e escuros ao longo do trajeto, que afinam e somem.
static func _linhas(cena: Node, de: Vector3, ate: Vector3) -> void:
	var rumo := ate - de
	var comprimento := rumo.length()
	if comprimento < 0.5:
		return
	var base := Basis.looking_at(rumo / comprimento, Vector3.UP if absf(rumo.y) / comprimento < 0.98 else Vector3.RIGHT)
	var sorte := RandomNumberGenerator.new()
	for i in 14:
		var caixa := BoxMesh.new()
		caixa.size = Vector3(0.035, 0.035, comprimento * sorte.randf_range(0.3, 0.8))
		var mat := _material(Color(0.95, 0.97, 1.0, 0.9) if i % 3 != 0 else Color(0.1, 0.12, 0.2, 0.8))
		var m := _peca(cena, caixa, mat)
		m.name = "RiscoDoSoru"
		var meio := de + rumo * sorte.randf_range(0.2, 0.8)
		m.global_transform = Transform3D(base, meio + base.x * sorte.randf_range(-0.6, 0.6) + base.y * sorte.randf_range(-0.8, 0.8))
		var t := m.create_tween().set_parallel()
		t.tween_property(mat, "albedo_color:a", 0.0, sorte.randf_range(0.14, 0.28))
		t.tween_property(m, "scale", Vector3(0.1, 0.1, 0.6), 0.28)
		t.chain().tween_callback(m.queue_free)


## Cubos de terra chutados do chão e um anel baixo que abre.
static func _poeira(cena: Node, centro: Vector3) -> void:
	var pes := centro + Vector3.DOWN * 0.8
	var sorte := RandomNumberGenerator.new()
	for i in 16:
		var cubo := BoxMesh.new()
		cubo.size = Vector3.ONE * sorte.randf_range(0.1, 0.24)
		var mat := _material(Color(0.62, 0.55, 0.45, 0.95).darkened(sorte.randf() * 0.3))
		var m := _peca(cena, cubo, mat)
		m.name = "PoeiraDoSoru"
		var fora := Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 16.0)
		m.global_position = pes + fora * 0.3
		var t := m.create_tween().set_parallel()
		t.tween_property(m, "global_position", pes + fora * sorte.randf_range(0.9, 1.6) + Vector3.UP * sorte.randf_range(0.1, 0.7), 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		t.tween_property(mat, "albedo_color:a", 0.0, 0.35).set_ease(Tween.EASE_IN)
		t.chain().tween_callback(m.queue_free)
	var anel := TorusMesh.new()
	anel.inner_radius = 0.42
	anel.outer_radius = 0.5
	var cor := _material(Color(0.95, 0.96, 1.0, 0.8))
	var a := _peca(cena, anel, cor)
	a.name = "AnelDoSoru"
	a.global_position = pes + Vector3.UP * 0.05
	var t := a.create_tween().set_parallel()
	t.tween_property(a, "scale", Vector3(3.2, 0.4, 3.2), 0.25)
	t.tween_property(cor, "albedo_color:a", 0.0, 0.25)
	t.chain().tween_callback(a.queue_free)
