class_name HieEstalactite
extends Node3D
## V da Hie Hie: espeto de gelo que SOBE do chão congelado (28/11/2026). Fere quem está na base quando nasce (uma vez), fica até a
## Ice Age acabar e então derrete. Sem colisão (não prende ninguém em ponta); só o dano de nascimento e o visual.

var _malha: MeshInstance3D
var altura := 2.0


## Nasce em `ponto` (o chão) com a altura dada.
static func criar(pai: Node3D, autor: Node3D, ponto: Vector3, h: float) -> HieEstalactite:
	var e := HieEstalactite.new()
	pai.add_child(e)
	e.global_position = ponto
	e.altura = h
	e._nascer(autor)
	return e


func _nascer(autor: Node3D) -> void:
	_malha = MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = 0.38
	cone.height = altura
	cone.radial_segments = 6
	_malha.mesh = cone
	_malha.position.y = altura * 0.5
	_malha.rotation.y = randf() * TAU
	_malha.rotation.x = randf_range(-0.12, 0.12)
	_malha.rotation.z = randf_range(-0.12, 0.12)
	_malha.material_override = HieVisual.material("gelo_branco" if randf() < 0.5 else "gelo_azul", Color(1.0, 1.0, 1.0, 0.92), 0.0, true)
	_malha.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_malha)
	scale = Vector3(1.0, 0.02, 1.0)
	create_tween().tween_property(self, "scale:y", 1.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for a in HieAcerto.perto(get_tree(), autor, global_position + Vector3.UP * 0.6, HieRegras.ESTALACTITE_RAIO):
		HieAcerto.ferir(autor, a, HieRegras.ESTALACTITE_DANO, 0.0, global_position, Vector3.UP * 8.0)
	HieFragmento.estilhaco(get_tree(), global_position + Vector3.UP * 0.1, Vector3.UP, 3, 0.4)


func derreter(segundos: float) -> void:
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector3(0.6, 0.02, 0.6), maxf(segundos, 0.01))
	tw.tween_callback(queue_free)
