class_name AkumaAcerto
extends RefCounted
## Quem as frutas Yami/Mori/Riki podem ferir e como (molde de `SunaAcerto`, sem a passiva da Suna). SÓ o servidor chama o que fere/mexe em corpos; a remoção de
## blocos roda em todos os peers com a mesma semente (a grade é local a cada peer).

const MAX_CUBOS := 48
const TIPOS_QUE_FICAM := [TiposDeBloco.BASALTO]        # base do mapa: nunca arrancada
const CORES_DE_BLOCO := {TiposDeBloco.GRAMA: Color(0.30, 0.55, 0.22), TiposDeBloco.TERRA: Color(0.42, 0.29, 0.18), TiposDeBloco.PEDRA: Color(0.5, 0.5, 0.52),
	TiposDeBloco.AREIA: Color(0.85, 0.78, 0.5), TiposDeBloco.MADEIRA: Color(0.55, 0.38, 0.2)}
static var _vivos := 0


static func alvos(arvore: SceneTree, autor: Node) -> Array[Node3D]:
	var saida: Array[Node3D] = []
	for a in AlvosDeGolpe.todos(arvore):
		if a is Node3D and a != autor and MundoMinePiece.atacavel(autor, a) and not CombatResolver.e_fogo_amigo(a, autor):
			saida.append(a as Node3D)
	return saida


static func perto(arvore: SceneTree, autor: Node, ponto: Vector3, raio: float) -> Array[Node3D]:
	var saida: Array[Node3D] = []
	for a in alvos(arvore, autor):
		if AlvosDeGolpe.distancia_ao_corpo(a, ponto) <= raio:
			saida.append(a)
	return saida


## Dano. `de` = origem do golpe (o inimigo do Mine Piece empurra para longe dela); `Vector3.ZERO` = sem empurrão do Minecraft (dano de tique de campo que puxa).
## O dano do autor é multiplicado pela passiva da fruta (meta `passiva_dano`: Riki ×1,25).
static func ferir(autor: Node, alvo: Node3D, dano: float, de: Vector3, empurrao := Vector3.ZERO, atordoar := 0.3, janela := true) -> void:
	if not is_instance_valid(alvo) or dano <= 0.0:
		return
	if autor != null and is_instance_valid(autor):
		dano *= float(autor.get_meta("passiva_dano", 1.0)) * FatorDeTecnica.de(autor)      # técnica acompanha o nível (09/12/2026)
	var spec := DamageSpec.avulso(dano).para_cast()
	CombatResolver.aplicar(alvo, dano, spec.cast_id, 0.0, de, empurrao, atordoar, 0.0, false, null, autor, janela)
	CombatResolver.encerrar(spec.cast_id)


## Mola até `centro` a `forca` m/s: nunca passa do centro (grudam em vez de atravessar). Em 3D o corpo também sobe/desce até o centro.
static func sugar(alvo: Node3D, centro: Vector3, forca: float, em_3d := true) -> void:
	if not (alvo is CharacterBody3D):
		return
	var b := alvo as CharacterBody3D
	var d := centro - AlvosDeGolpe.centro(b)
	if not em_3d:
		d.y = 0.0
	var dist := d.length()
	if dist < 0.6:
		b.velocity = Vector3.ZERO
		return
	var v := d / dist * minf(forca, dist * 4.0)
	b.velocity.x = v.x
	b.velocity.z = v.z
	if em_3d and dist > 0.8:
		b.velocity.y = v.y


## Prende o corpo no lugar na horizontal (raízes).
static func travar(alvo: Node3D) -> void:
	if alvo is CharacterBody3D:
		(alvo as CharacterBody3D).velocity.x = 0.0
		(alvo as CharacterBody3D).velocity.z = 0.0


## Atira o corpo para fora de `centro` (horizontal `forca`, vertical `subida`).
static func atirar(alvo: Node3D, centro: Vector3, forca: float, subida := 5.0) -> void:
	if alvo is CharacterBody3D:
		var b := alvo as CharacterBody3D
		var f := b.global_position - centro
		f.y = 0.0
		f = f.normalized() if f.length_squared() > 0.01 else Vector3.FORWARD
		b.velocity.x = f.x * forca
		b.velocity.z = f.z * forca
		b.velocity.y = maxf(b.velocity.y, subida)


static func lentidao(alvo: Node, fator: float, segundos: float) -> void:
	if is_instance_valid(alvo):
		Lentidao.aplicar_local(alvo, fator, segundos)


## Corpos rígidos soltos (objetos do jogo) também são puxados para o centro.
static func puxar_objetos(arvore: SceneTree, centro: Vector3, raio: float, forca: float) -> void:
	for no in arvore.get_nodes_in_group("objeto_solto"):
		if no is RigidBody3D and no.global_position.distance_to(centro) <= raio:
			(no as RigidBody3D).linear_velocity = (centro - no.global_position).normalized() * forca


# ---------------------------------------------------------------------------------------------- blocos
## A grade de blocos do mundo; o mapa real tem várias (uma por ilha): a que tem bloco naquela coluna, senão a primeira. null se não há.
static func grade(arvore: SceneTree, perto_de := Vector3.INF) -> GradeVoxel:
	if arvore == null:
		return null
	var g := arvore.get_nodes_in_group(GradeVoxel.GRUPO)
	if g.is_empty():
		return null
	if perto_de != Vector3.INF and g.size() > 1:
		for n in g:
			if n is GradeVoxel and _tem_bloco_na_coluna(n as GradeVoxel, perto_de):
				return n as GradeVoxel
	return g[0] as GradeVoxel


static func _tem_bloco_na_coluna(g: GradeVoxel, p: Vector3) -> bool:
	var c := GradeVoxel.celula_em(p)
	for dy in range(4, -17, -1):
		if g.obter(Vector3i(c.x, c.y + dy, c.z)) != GradeVoxel.AR:
			return true
	return false


## Tira até `maximo` blocos EXPOSTOS (com ar numa face: não escava túnel) de dentro da esfera e os faz voar em espiral até `centro`. Amostra células
## aleatórias com o `rng` (a mesma semente em todos os peers => os mesmos blocos). Devolve quantos tirou.
static func arrancar_blocos(arvore: SceneTree, centro: Vector3, raio: float, maximo: int, rng: RandomNumberGenerator, cores_recolhidas: Array = []) -> int:
	if maximo <= 0:
		return 0
	var g := grade(arvore, centro)
	if g == null:
		return 0
	var tirados := 0
	for i in 60:
		if tirados >= maximo:
			break
		var p := centro + Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.6, 1), rng.randf_range(-1, 1)).normalized() * raio * pow(rng.randf(), 0.6)
		var c := GradeVoxel.celula_em(p)
		var tipo := g.obter(c) & TiposDeBloco.MASCARA_TIPO
		if tipo == TiposDeBloco.AR or tipo in TIPOS_QUE_FICAM or tipo == TiposDeBloco.AGUA or not _exposto(g, c):
			continue
		g.destruir_por_fruta(c)
		tirados += 1
		var cor: Color = CORES_DE_BLOCO.get(tipo, Color(0.45, 0.42, 0.4))
		if cores_recolhidas.size() < 24:
			cores_recolhidas.append(cor)
		cubo_voando(arvore, (Vector3(c) + Vector3(0.5, 0.5, 0.5)) * GradeVoxel.BLOCO, centro, cor)
	return tirados


static func _exposto(g: GradeVoxel, c: Vector3i) -> bool:
	for d in [Vector3i.UP, Vector3i.DOWN, Vector3i.LEFT, Vector3i.RIGHT, Vector3i(0, 0, 1), Vector3i(0, 0, -1)]:
		if g.obter(c + d) == TiposDeBloco.AR:
			return true
	return false


static func cubo_voando(arvore: SceneTree, de: Vector3, ate: Vector3, cor: Color) -> void:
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
	var lado := (ate - de).cross(Vector3.UP).normalized() * randf_range(-1.2, 1.2)
	var meio := de.lerp(ate, 0.5) + lado + Vector3.UP * randf_range(0.2, 1.0)
	t.tween_property(m, "global_position", meio, 0.25).set_ease(Tween.EASE_OUT)
	t.tween_property(m, "global_position", ate, 0.3).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(m, "scale", Vector3.ONE * 0.1, 0.3)
	t.tween_callback(func() -> void:
		_vivos -= 1
		m.queue_free())
	m.rotation = Vector3(randf() * TAU, randf() * TAU, 0.0)
	var giro := m.create_tween().set_loops(4)
	giro.tween_property(m, "rotation:y", m.rotation.y + TAU, 0.55)
