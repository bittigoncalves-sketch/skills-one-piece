class_name YamiPantano
extends Node3D
# ============================================================================
#  YAMI C — PÂNTANO NEGRO (09/12/2026, pedido do dono; substitui o Buraco Negro do C, que ficava repetitivo ao lado do X)
#    Segurar C: os BLOCOS do mapa sob o usuário viram a fonte da skill: coluna a coluna (`expansao` m/s, até `raio`) o topo do chão é INFECTADO — uma laje negra com veios
#    brilhantes colada ao bloco (segue o relevo; sem disco flutuando). A área de efeito são esses blocos e o espaço ACIMA deles (até 30 m): lá a gravidade puxa para baixo.
#    Sem grade de blocos (cena de teste com piso físico) cai no disco plano antigo.
#    Dentro dela: quem está no ar é puxado para dentro, a gravidade triplica (extra = `gravidade_extra` × g), geppo desligado (jogadores), a pressão fere em tiques
#    e as estruturas AFUNDAM aos poucos (blocos acima do chão somem e descem). O usuário fica imune (`YamiImunidade`, a mesma primitiva do Z e do X).
#    Soltar C (ou acabar o tempo): LIBERAÇÃO — tudo o que estava preso é lançado para cima; as estruturas da área perdem a colisão (blocos saem do mundo
#    temporariamente, a grade os repõe) e sobem como cubos.
#  Fora da massa: água (a grade nunca a arranca) e o Kairoseki (gancho: `YamiImunidade`/futuro metal imune — ainda sem metal para marcar).
#  Servidor (`com_dano`): dano, corpos que não são jogadores. Todos os peers: visual, blocos (mesma semente) e o efeito sobre o jogador LOCAL (a autoridade dele manda no movimento).
# ============================================================================

enum Estado { ESPALHA, LIBERA, FIM }

var dono: Node3D
var com_dano := true
var g: Dictionary = {}
var semente := 1
var estado := Estado.ESPALHA
var t := 0.0
var raio_atual := 0.0
var encerrou := false                       # a liberação já aconteceu (o `AkumaNativa` solta o corpo)
var _rng := RandomNumberGenerator.new()
var _c1 := Color.WHITE
var _c2 := Color.BLACK
var _centro := Vector3.ZERO
var _chao_y := 0.0
var _massa: MeshInstance3D
var _veias: MeshInstance3D
var _grade: GradeVoxel                       # blocos do mapa onde o pântano se espalha (null = piso físico simples, disco antigo)
var _c0 := Vector3i.ZERO                     # célula do centro
var _colunas := {}                           # Vector2i(x, z) da célula -> y (mundo) do chão físico infectado
var _offsets: Array = []                     # colunas candidatas [dx, dz, distância], da mais próxima à mais longa
var _prox_col := 0
var _laje_mm: MultiMesh                      # laje negra sobre cada bloco infectado
var _brilho_mm: MultiMesh                    # veios luminosos por cima da laje
var _mat_laje: StandardMaterial3D
var _mat_brilho: StandardMaterial3D
var _borda: MeshInstance3D                   # anel fino de rachaduras luminosas no limite da massa (referência do Codex, yami_0912_pantano_negro_c.png)
var _tique := 0.0
var _prox_bloco := 0.0
var _afundados := 0
var _tomado := {}
var _sem_geppo := {}                        # id do jogador local -> valor anterior de can_double_jump
var _fim_em := 0.0
var _afundaveis := YamiAfundaveis.new()          # animais e plantas dentro da massa (D3, 09/12/2026)
static var _cubos := 0
const MAX_CUBOS := 56


static func criar(quem: Node3D, dano: bool, sem: int) -> YamiPantano:
	var p := YamiPantano.new()
	p.dono = quem
	p.com_dano = dano
	p.semente = sem
	quem.get_tree().current_scene.add_child(p)
	return p


func _ready() -> void:
	g = AkumaRegras.golpe("yami_yami", "C")
	var cores := AkumaRegras.cores("yami_yami")
	_c1 = cores[0]
	_c2 = cores[1]
	_rng.seed = semente
	_centro = _chao(dono.global_position)
	_chao_y = _centro.y
	global_position = _centro
	_massa = _disco_plano(1.0, Color(0.0, 0.0, 0.0, 1.0), 0.04)
	_veias = AkumaVisual.disco(self, 1.0, _c1, _c2, 1.2, 9.0, 0.0)
	_veias.position.y = 0.07
	_borda = AkumaVisual.disco(self, 1.0, _c1, _c2, 3.2, 16.0, 0.84)
	_borda.position.y = 0.09
	_massa.scale = Vector3(0.05, 1.0, 0.05)
	_veias.scale = Vector3(0.05, 1.0, 0.05)
	_borda.scale = Vector3(0.05, 1.0, 0.05)
	_grade = AkumaAcerto.grade(get_tree(), _centro)
	if _grade != null:
		_preparar_blocos()
		_massa.visible = false
		_veias.visible = false
		_borda.visible = false
	AkumaVisual.nuvem(self, float(g.raio) * 0.5, _c1, 40, true, 1.2, 0.2).position.y = 1.2
	AkumaVisual.som(get_tree(), "whoosh", _centro, 0.4)
	AkumaNativa.tremer_de(dono, float(g.tremor[0]), float(g.tremor[1]))
	if com_dano:
		YamiImunidade.ligar(dono, "c")


## Lajes sobre os blocos: duas MultiMesh (negra + veios), uma instância por coluna infectada; `visible_instance_count` cresce com a infecção.
func _preparar_blocos() -> void:
	_c0 = GradeVoxel.celula_em(_centro)
	var r := int(ceil(float(g.raio) / GradeVoxel.BLOCO)) + 1
	for dx in range(-r, r + 1):
		for dz in range(-r, r + 1):
			var d := Vector2((dx + 0.5) * GradeVoxel.BLOCO - fposmod(_centro.x, GradeVoxel.BLOCO) + 0.0, (dz + 0.5) * GradeVoxel.BLOCO - fposmod(_centro.z, GradeVoxel.BLOCO)).length()
			if d <= float(g.raio) + 0.5:
				_offsets.append([dx, dz, d])
	_offsets.sort_custom(func(a: Array, b: Array) -> bool: return a[2] < b[2])
	_mat_laje = StandardMaterial3D.new()
	_mat_laje.albedo_color = Color(0.0, 0.0, 0.0, 1.0)
	_mat_laje.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat_laje.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_brilho = StandardMaterial3D.new()
	_mat_brilho.albedo_color = Color(_c1.r, _c1.g, _c1.b, 0.85)
	_mat_brilho.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat_brilho.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_brilho.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_laje_mm = _multimesh(Vector3(GradeVoxel.BLOCO * 1.004, 0.1, GradeVoxel.BLOCO * 1.004), _mat_laje)
	_brilho_mm = _multimesh(Vector3(GradeVoxel.BLOCO * 0.62, 0.03, GradeVoxel.BLOCO * 0.62), _mat_brilho)


func _multimesh(tam: Vector3, mat: Material) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var bm := BoxMesh.new()
	bm.size = tam
	mm.mesh = bm
	mm.instance_count = _offsets.size()
	mm.visible_instance_count = 0
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.top_level = true                        # coordenadas de mundo (o nó acompanha o centro, não a rotação dos discos)
	add_child(mi)
	return mm


## Infecta as colunas que o raio já alcançou: acha o topo do chão perto da altura do centro (até 3 células acima, 7 abaixo), ignora água, mede a altura FÍSICA do chão por raio e cola a laje nela.
func _infectar_colunas() -> void:
	var feitas := 0
	while _prox_col < _offsets.size() and float(_offsets[_prox_col][2]) <= raio_atual:
		var o: Array = _offsets[_prox_col]
		_prox_col += 1
		var cx: int = _c0.x + int(o[0])
		var cz: int = _c0.z + int(o[1])
		for cy in range(_c0.y + 3, _c0.y - 8, -1):
			var tipo := _grade.obter(Vector3i(cx, cy, cz)) & TiposDeBloco.MASCARA_TIPO
			if tipo == TiposDeBloco.AR:
				continue
			if tipo != TiposDeBloco.AGUA:                                          # água nunca é infectada (o chão abaixo dela também não)
				var topo := Vector3((cx + 0.5) * GradeVoxel.BLOCO, float(cy + 1) * GradeVoxel.BLOCO, (cz + 0.5) * GradeVoxel.BLOCO)
				var q := PhysicsRayQueryParameters3D.create(topo + Vector3(0, 0.6, 0), topo - Vector3(0, 1.4, 0), 1)   # chão FÍSICO: meio-blocos/rampas ficam abaixo do topo da célula
				var hit := get_world_3d().direct_space_state.intersect_ray(q)
				if not hit.is_empty():
					topo.y = (hit.position as Vector3).y
				_colunas[Vector2i(cx, cz)] = topo.y
				var k := _colunas.size() - 1
				_laje_mm.set_instance_transform(k, Transform3D(Basis.IDENTITY, topo + Vector3(0, 0.04, 0)))
				_brilho_mm.set_instance_transform(k, Transform3D(Basis.IDENTITY, topo + Vector3(0, 0.1, 0)))
				feitas += 1
			break
	if feitas > 0:
		_laje_mm.visible_instance_count = _colunas.size()
		_brilho_mm.visible_instance_count = _colunas.size()


func _chao(p: Vector3) -> Vector3:
	var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 3.0, p + Vector3.DOWN * 12.0, 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	return hit.position if not hit.is_empty() else p


## Um disco chato preto absoluto (a massa) com leve brilho na borda; muda de tamanho só pela escala.
func _disco_plano(raio: float, cor: Color, altura: float) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var cil := CylinderMesh.new()
	cil.top_radius = raio
	cil.bottom_radius = raio
	cil.height = altura
	cil.radial_segments = 40
	cil.rings = 1
	m.mesh = cil
	var mat := StandardMaterial3D.new()
	mat.albedo_color = cor
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.position.y = 0.05
	add_child(m)
	return m


func _physics_process(dt: float) -> void:
	if not is_instance_valid(dono):
		queue_free()
		return
	t += dt
	match estado:
		Estado.ESPALHA: _passo_espalha(dt)
		Estado.LIBERA:
			var k := clampf((t - _fim_em + 0.8) / 0.8, 0.0, 1.0)
			AkumaVisual.alfa(_veias, 1.0 - k)
			AkumaVisual.alfa(_borda, 1.0 - k)
			if _grade != null:
				_mat_laje.albedo_color.a = 1.0 - k
				_mat_brilho.albedo_color.a = 0.85 * (1.0 - k)
			if _t_libera_acabou():
				estado = Estado.FIM
				queue_free()
		Estado.FIM:
			queue_free()


func _t_libera_acabou() -> bool:
	return t >= _fim_em


func _passo_espalha(dt: float) -> void:
	raio_atual = minf(float(g.raio), float(g.expansao) * t)
	var e := maxf(raio_atual, 0.05)
	if _grade != null:
		_infectar_colunas()
		_mat_brilho.albedo_color.a = 0.6 + 0.3 * sin(t * 6.0)                  # os veios pulsam
	else:
		_massa.scale = Vector3(e, 1.0, e)
		_veias.scale = Vector3(e, 1.0, e)
		_borda.scale = Vector3(e, 1.0, e)
		AkumaVisual.girar(_veias, t * 1.6)
		AkumaVisual.girar(_borda, -t * 0.4)
	if t >= _prox_bloco and _afundados < int(g.afunda_blocos):
		_prox_bloco = t + 0.12
		_afundar_lote()
	_efeito_nos_jogadores_locais(dt)
	_afundaveis.atualizar(get_tree(), _centro, raio_atual, t, Callable(self, "_dentro") if _grade != null else Callable())
	if com_dano:
		_efeito_nos_corpos(dt)
		_efeito_nos_animais(dt)
	if t >= float(g.duracao):
		liberar()


# ------------------------------------------------------------------------------------------------ dentro da massa
func _dentro(p: Vector3) -> bool:
	if _grade != null:                                                        # blocos infectados e o espaço acima deles (30 m); 1,5 m para baixo cobre quem afunda no bloco
		var c := GradeVoxel.celula_em(p)
		var cy: Variant = _colunas.get(Vector2i(c.x, c.z))
		if cy == null:
			return false
		var topo := float(cy)
		return p.y >= topo - 1.5 and p.y <= topo + 30.0
	var d := Vector2(p.x - _centro.x, p.z - _centro.z).length()
	return d <= raio_atual and p.y >= _chao_y - 2.0 and p.y <= _chao_y + 30.0


## Servidor: tudo o que não é jogador (inimigos, animais, objetos). A gravidade extra e a atração valem para quem está dentro; a pressão fere em tiques.
func _efeito_nos_corpos(dt: float) -> void:
	_tique -= dt
	var tique := _tique <= 0.0
	if tique:
		_tique = float(g.tique)
	for a in AkumaAcerto.alvos(get_tree(), dono):
		if not _dentro(a.global_position):
			continue
		if a is CharacterBody3D and not a.is_in_group("player"):
			_puxar_corpo(a as CharacterBody3D, dt)
		if tique:
			var id := a.get_instance_id()
			var dano := AkumaRegras.permitido(float(_tomado.get(id, 0.0)), float(g.dano_tique), float(g.teto))
			_tomado[id] = float(_tomado.get(id, 0.0)) + dano
			AkumaAcerto.ferir(dono, a, dano, Vector3.ZERO, Vector3.ZERO, 0.2)
	AkumaAcerto.puxar_objetos(get_tree(), _centro, raio_atual, float(g.atracao))


## Animais (grupo `animais`, fora de `AlvosDeGolpe`): gravidade ×3 e atração, SEM dano de pressão — o Pântano não os mata. Os visuais afundam em `YamiAfundaveis`.
func _efeito_nos_animais(dt: float) -> void:
	for a in get_tree().get_nodes_in_group("animais"):
		if a is CharacterBody3D and YamiAfundaveis.animal_afundavel(a) and _dentro((a as Node3D).global_position):
			_puxar_corpo(a as CharacterBody3D, dt)


func _puxar_corpo(b: CharacterBody3D, dt: float) -> void:
	b.velocity.y -= 9.8 * float(g.gravidade_extra) * dt                    # gravidade: 1 g (do corpo) + extra = 3 g
	if not b.is_on_floor():                                                    # no ar: é puxado para dentro da massa
		var rumo := _centro - b.global_position
		rumo.y = 0.0
		if rumo.length_squared() > 0.25:
			b.velocity += rumo.normalized() * float(g.atracao) * dt


## Cada peer, só no jogador que ele comanda (a autoridade manda no movimento): gravidade ×3 em cima da massa e geppo desligado (o pulo do chão continua).
func _efeito_nos_jogadores_locais(dt: float) -> void:
	for p in get_tree().get_nodes_in_group("player"):
		if p == dono or not (p is CharacterBody3D) or p.get("_is_authority") != true:
			continue
		var id: int = p.get_instance_id()
		var dentro := _dentro((p as Node3D).global_position)
		if dentro:
			var corpo := p as CharacterBody3D
			corpo.velocity.y -= 9.8 * float(g.gravidade_extra) * dt
			if not corpo.is_on_floor():
				var rumo := _centro - corpo.global_position
				rumo.y = 0.0
				if rumo.length_squared() > 0.25:
					corpo.velocity += rumo.normalized() * float(g.atracao) * dt
			if not _sem_geppo.has(id) and p.get("capacidades") != null:
				_sem_geppo[id] = p.capacidades.can_double_jump
				p.capacidades.can_double_jump = false
		elif _sem_geppo.has(id):
			_devolver_geppo(id)


func _devolver_geppo(id: int) -> void:
	var p: Object = instance_from_id(id)
	if p != null and is_instance_valid(p) and p.get("capacidades") != null:
		p.capacidades.can_double_jump = bool(_sem_geppo[id])
	_sem_geppo.erase(id)


# ------------------------------------------------------------------------------------------------ estruturas
## Blocos de estrutura (acima do chão da massa, fora de 2,2 m do usuário, expostos, nunca água/base) saem do mundo e descem como cubos que se desfazem.
func _afundar_lote() -> void:
	var grade := AkumaAcerto.grade(get_tree(), _centro)
	if grade == null or raio_atual < 1.0:
		return
	var feitos := 0
	for i in 40:
		if feitos >= int(g.lote):
			break
		var ang := _rng.randf() * TAU
		var r := raio_atual * sqrt(_rng.randf())
		var p := _centro + Vector3(cos(ang) * r, _rng.randf_range(0.6, 7.0), sin(ang) * r)
		if Vector2(p.x - dono.global_position.x, p.z - dono.global_position.z).length() < 2.2:
			continue
		if _grade != null and not _dentro(p):
			continue
		var c := GradeVoxel.celula_em(p)
		var tipo := grade.obter(c) & TiposDeBloco.MASCARA_TIPO
		if tipo == TiposDeBloco.AR or tipo in AkumaAcerto.TIPOS_QUE_FICAM or tipo == TiposDeBloco.AGUA or not AkumaAcerto._exposto(grade, c):
			continue
		if grade.destruir_por_fruta(c):
			feitos += 1
			_afundados += 1
			_cubo(grade, c, AkumaAcerto.CORES_DE_BLOCO.get(tipo, Color(0.4, 0.38, 0.38)), -2.2)


## Liberação: o que estava preso sobe. Corpos ganham impulso para cima; as estruturas da área perdem a colisão (blocos removidos) e sobem como cubos.
func liberar() -> void:
	if estado != Estado.ESPALHA:
		return
	estado = Estado.LIBERA
	encerrou = true
	_fim_em = t + 0.9
	var raio := raio_atual
	AkumaVisual.estouro(get_tree(), _centro + Vector3.UP * 0.5, _c1, _c2, raio * 0.4, 56, 8.0)
	AkumaVisual.onda(get_tree(), _centro, raio * 1.15, _c1, _c2, 0.7)
	AkumaVisual.som(get_tree(), "impact", _centro, 0.4)
	AkumaNativa.tremer_de(dono, float(g.tremor_fim[0]), float(g.tremor_fim[1]))
	for id in _sem_geppo.keys():
		_devolver_geppo(id)
	if com_dano:
		for a in AkumaAcerto.alvos(get_tree(), dono):
			if _dentro(a.global_position) and a is CharacterBody3D:
				(a as CharacterBody3D).velocity.y = float(g.impulso_subida)
		YamiImunidade.desligar(dono, "c")
	for p in get_tree().get_nodes_in_group("player"):                          # o jogador local dentro da massa também sobe
		if p != dono and p is CharacterBody3D and p.get("_is_authority") == true and _dentro((p as Node3D).global_position):
			(p as CharacterBody3D).velocity.y = float(g.impulso_subida)
	_afundaveis.liberar(get_tree())
	if com_dano:
		for a in get_tree().get_nodes_in_group("animais"):
			if a is CharacterBody3D and YamiAfundaveis.animal_afundavel(a) and _dentro((a as Node3D).global_position):
				(a as CharacterBody3D).velocity.y = float(g.impulso_subida)
	_subir_estruturas(raio)


func _subir_estruturas(raio: float) -> void:
	var grade := AkumaAcerto.grade(get_tree(), _centro)
	if grade == null:
		return
	var feitos := 0
	for i in int(g.liberta_blocos) * 4:
		if feitos >= int(g.liberta_blocos):
			break
		var ang := _rng.randf() * TAU
		var r := raio * sqrt(_rng.randf())
		var p := _centro + Vector3(cos(ang) * r, _rng.randf_range(0.6, 9.0), sin(ang) * r)
		var c := GradeVoxel.celula_em(p)
		var tipo := grade.obter(c) & TiposDeBloco.MASCARA_TIPO
		if tipo == TiposDeBloco.AR or tipo in AkumaAcerto.TIPOS_QUE_FICAM or tipo == TiposDeBloco.AGUA:
			continue
		if Vector2(p.x - dono.global_position.x, p.z - dono.global_position.z).length() < 1.5:
			continue
		if _grade != null and not _dentro(p):
			continue
		if grade.destruir_por_fruta(c):
			feitos += 1
			_cubo(grade, c, AkumaAcerto.CORES_DE_BLOCO.get(tipo, Color(0.4, 0.38, 0.38)), 14.0)


## Um cubo visual no lugar do bloco tirado; `desloc_y` < 0 afunda e encolhe, > 0 sobe girando e some. Teto de cubos vivos (a grade já removeu o bloco de verdade).
func _cubo(_grade: GradeVoxel, c: Vector3i, cor: Color, desloc_y: float) -> void:
	if _cubos >= MAX_CUBOS or get_tree().current_scene == null:
		return
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3.ONE * GradeVoxel.BLOCO * 0.92
	m.mesh = b
	var mat := StandardMaterial3D.new()
	mat.albedo_color = cor.darkened(0.55)
	mat.roughness = 1.0
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	get_tree().current_scene.add_child(m)
	var de := (Vector3(c) + Vector3(0.5, 0.5, 0.5)) * GradeVoxel.BLOCO
	m.global_position = de
	_cubos += 1
	var subindo := desloc_y > 0.0
	var dur := 0.9 if subindo else 0.7
	var tw := m.create_tween().set_parallel(true)
	tw.tween_property(m, "global_position", de + Vector3(randf_range(-1.0, 1.0), desloc_y, randf_range(-1.0, 1.0)), dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN if subindo else Tween.EASE_OUT)
	tw.tween_property(m, "scale", Vector3.ONE * 0.05, dur)
	tw.tween_property(m, "rotation", Vector3(randf_range(-4.0, 4.0), randf_range(-4.0, 4.0), 0.0), dur)
	tw.chain().tween_callback(func() -> void:
		_cubos -= 1
		m.queue_free())


func _exit_tree() -> void:
	if estado == Estado.ESPALHA:
		_afundaveis.devolver_tudo(get_tree())
	for id in _sem_geppo.keys():
		_devolver_geppo(id)
	if com_dano and is_instance_valid(dono):
		YamiImunidade.desligar(dono, "c")
