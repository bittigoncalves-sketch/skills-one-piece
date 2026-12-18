class_name GravidadeDeSkill
extends RefCounted
## GRAVIDADE DO BUILDER (06/12/2026, Yami Yami): o que uma hitbox pode fazer além de ferir — PUXAR corpos para o centro (mola, não empurrão) e ABSORVER blocos do
## mundo (somem da grade e voam como cubos até o centro, onde somem). Só o servidor puxa e remove blocos; o desenho dos cubos é local (barato: no máximo
## `MAX_CUBOS` vivos). Campos do contrato: `hitboxes.puxar` (m/s) e `hitboxes.absorver_blocos` (total por bloco de hitbox).
const MAX_CUBOS := 48
const TIPOS_QUE_FICAM := [TiposDeBloco.BASALTO]        # base do mapa: nunca absorvida
const CORES := {TiposDeBloco.GRAMA: Color(0.30, 0.55, 0.22), TiposDeBloco.TERRA: Color(0.42, 0.29, 0.18), TiposDeBloco.PEDRA: Color(0.5, 0.5, 0.52),
	TiposDeBloco.AREIA: Color(0.85, 0.78, 0.5), TiposDeBloco.MADEIRA: Color(0.55, 0.38, 0.2)}
static var _vivos := 0


## Puxa para `centro` tudo o que a skill puxa dentro de `raio`: inimigos/jogadores atacáveis (menos o autor) e corpos rígidos soltos. Devolve quantos puxou.
## A velocidade horizontal e vertical vira "até o centro" a `forca` m/s (mais devagar perto, sem ultrapassar), então o corpo gruda no centro em vez de passar.
static func puxar(arvore: SceneTree, autor: Node, centro: Vector3, raio: float, forca: float) -> int:
	var n := 0
	for alvo in AlvosDeGolpe.todos(arvore):
		if alvo == autor or not (alvo is CharacterBody3D) or not is_instance_valid(alvo):
			continue
		if CombatResolver.e_fogo_amigo(alvo, autor):
			continue
		var b := alvo as CharacterBody3D
		var d := centro - AlvosDeGolpe.centro(b)
		var dist := d.length()
		if dist > raio or dist < 0.01:
			continue
		var v := d / dist * minf(forca, dist * 4.0)
		b.velocity.x = v.x
		b.velocity.z = v.z
		b.velocity.y = v.y if dist > 0.8 else 0.0
		n += 1
	for no in arvore.get_nodes_in_group("objeto_solto"):
		if no is RigidBody3D and no.global_position.distance_to(centro) <= raio:
			(no as RigidBody3D).linear_velocity = (centro - no.global_position).normalized() * forca
			n += 1
	return n


## Tira até `maximo` blocos de dentro da esfera (centro, raio) e os faz voar até o centro. Amostra células aleatórias (uma esfera de 8 m tem milhares).
## Só blocos com ar em alguma face (a superfície): não escava túnel por baixo do chão. Devolve quantos tirou.
static func absorver_blocos(arvore: SceneTree, centro: Vector3, raio: float, maximo: int, rng: RandomNumberGenerator = null) -> int:
	if maximo <= 0:
		return 0
	var grade := SunaAcerto.grade(arvore, centro)
	if grade == null:
		return 0
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	var tirados := 0
	for i in 60:
		if tirados >= maximo:
			break
		var p := centro + Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.6, 1), rng.randf_range(-1, 1)).normalized() * raio * pow(rng.randf(), 0.6)
		var c := GradeVoxel.celula_em(p)
		var v := grade.obter(c)
		var tipo := v & TiposDeBloco.MASCARA_TIPO
		if tipo == TiposDeBloco.AR or tipo in TIPOS_QUE_FICAM or tipo == TiposDeBloco.AGUA:
			continue
		if not _exposto(grade, c):
			continue
		grade.definir(c, TiposDeBloco.AR)
		tirados += 1
		_cubo(arvore, (Vector3(c) + Vector3(0.5, 0.5, 0.5)) * GradeVoxel.BLOCO, centro, CORES.get(tipo, Color(0.45, 0.42, 0.4)))
	return tirados


static func _exposto(g: GradeVoxel, c: Vector3i) -> bool:
	for d in [Vector3i.UP, Vector3i.DOWN, Vector3i.LEFT, Vector3i.RIGHT, Vector3i(0, 0, 1), Vector3i(0, 0, -1)]:
		if g.obter(c + d) == TiposDeBloco.AR:
			return true
	return false


static func _cubo(arvore: SceneTree, de: Vector3, ate: Vector3, cor: Color) -> void:
	if _vivos >= MAX_CUBOS or arvore.current_scene == null:
		return
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3.ONE * GradeVoxel.BLOCO * 0.8
	m.mesh = b
	var mat := StandardMaterial3D.new()
	mat.albedo_color = cor
	mat.roughness = 1.0
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	arvore.current_scene.add_child(m)
	m.global_position = de
	_vivos += 1
	var t := m.create_tween()
	var lado := (ate - de).cross(Vector3.UP).normalized() * randf_range(-1.2, 1.2)      # curva em espiral
	var meio := de.lerp(ate, 0.5) + lado + Vector3.UP * randf_range(0.2, 1.0)
	t.tween_property(m, "global_position", meio, 0.25).set_ease(Tween.EASE_OUT)
	t.tween_property(m, "global_position", ate, 0.3).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(m, "scale", Vector3.ONE * 0.1, 0.3)
	t.tween_callback(func() -> void:
		_vivos -= 1
		m.queue_free())
	m.rotation = Vector3(randf() * TAU, randf() * TAU, 0.0)
	var g := m.create_tween().set_loops(4)
	g.tween_property(m, "rotation:y", m.rotation.y + TAU, 0.55)
