class_name SunaSecco
extends Node3D
## V — Ground Secco: o jogador se ajoelha e toca o chão; um anel seco cresce ao redor (segurando). Ao soltar, uma onda de dessecação vai a 20 m em 0,8 s: o chão
## vira DESERTO RACHADO (arte do Codex) e quem está dentro fica SECO — lento, dano contínuo com teto — enquanto a área durar (10 s) e mais 3 s depois de sair.

var dono: Node3D
var com_dano := true
var ativo := false
var raio_atual := 0.0
var secos: Array[Node3D] = []
var _colunas: Array = []                   # [distância, ponto] das colunas dentro do raio, em ordem
var _prox := 0
var _originais := {}                       # Vector3i → valor original do bloco (para a volta)
var _fx := 0.0
var _tomado := {}
var _ultima := {}                    # id → instante (s do golpe) em que esteve dentro pela última vez
var _idade := 0.0
var _t_ativo := 0.0
var _tique := 0.0
var _chao_seco: MeshInstance3D
var _anel: MeshInstance3D


static func criar(quem: Node3D, dano: bool) -> SunaSecco:
	var s := SunaSecco.new()
	s.dono = quem
	s.com_dano = dano
	quem.get_tree().current_scene.add_child(s)
	return s


func _ready() -> void:
	_chao_seco = SunaVisual.disco(self, SunaVisual.textura("areia_rachada_64"), 1.0, 8.0)
	_anel = SunaVisual.disco(self, SunaVisual.textura("areia_movedica_512"), 1.0, 1.0, true)
	(_anel.material_override as ShaderMaterial).set_shader_parameter("opacidade", 0.5)
	_posicionar()


func soltar() -> void:
	ativo = true
	_t_ativo = 0.0
	_tique = 0.0
	if is_instance_valid(dono):
		global_position = dono.global_position + Vector3.UP * 0.04
	if com_dano:
		_preparar_areia()


## Colunas de blocos dentro do raio da onda, em ordem de distância: a onda converte o bloco de cima de cada uma em AREIA conforme avança.
func _preparar_areia() -> void:
	_colunas.clear()
	_prox = 0
	var n := int(SunaRegras.V_RAIO / GradeVoxel.BLOCO) + 1
	for cx in range(-n, n + 1):
		for cz in range(-n, n + 1):
			var p := global_position + Vector3(cx * GradeVoxel.BLOCO, 0.0, cz * GradeVoxel.BLOCO)
			var d := Vector2(p.x - global_position.x, p.z - global_position.z).length()
			if d <= SunaRegras.V_RAIO:
				_colunas.append([d, p])
	_colunas.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))


func _revelar_areia() -> void:
	var g := SunaAcerto.grade(get_tree(), global_position)
	if g == null:
		_prox = _colunas.size()
		return
	while _prox < _colunas.size() and float(_colunas[_prox][0]) <= raio_atual:
		var t := SunaAcerto.topo(g, _colunas[_prox][1])
		_prox += 1
		if t.y == SunaAcerto.SEM_BLOCO:
			continue
		var antes := g.obter(t)
		if antes == GradeVoxel.AR or antes == GradeVoxel.AREIA:
			continue
		if _originais.is_empty() and SunaRegras.V_AREIA_VOLTA > 0.0:             # o relógio da volta começa na PRIMEIRA troca
			get_tree().create_timer(SunaRegras.V_AREIA_VOLTA).timeout.connect(SunaSecco._restaurar.bind(g, _originais))
		_originais[t] = antes
		g.definir(t, GradeVoxel.AREIA)


## Devolve os blocos ao tipo original (se ainda são areia: o jogador pode ter construído em cima ou quebrado).
static func _restaurar(g: GradeVoxel, originais: Dictionary) -> void:
	if not is_instance_valid(g):
		return
	for c: Vector3i in originais:
		if g.obter(c) == GradeVoxel.AREIA:
			g.definir(c, int(originais[c]))
		else:
			# Outra fruta pode ter quebrado a areia temporária antes de seu prazo.
			g.atualizar_original_de_fruta(c, GradeVoxel.AREIA, int(originais[c]))
	originais.clear()


func _jatos(dt: float) -> void:
	_fx -= dt
	if _fx <= 0.0 and _t_ativo < SunaRegras.V_ONDA + 0.5:             # jatos de areia saindo do chão na frente da onda
		_fx = 0.05
		for i in 3:
			var ang := randf() * TAU
			var r := maxf(1.0, raio_atual)
			SunaVisual.jato(get_tree(), global_position + Vector3(cos(ang) * r, 0.0, sin(ang) * r), 5, 7.5, 0.12, 1.2, 40.0)


func _posicionar() -> void:
	if is_instance_valid(dono):
		var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(dono.global_position + Vector3.UP * 0.5, dono.global_position + Vector3.DOWN * 4.0, 1))
		global_position = (hit.position if not hit.is_empty() else dono.global_position) + Vector3.UP * 0.05


func _physics_process(dt: float) -> void:
	_idade += dt
	if not ativo:
		_posicionar()
		raio_atual = lerpf(0.6, 3.0, clampf(_idade / SunaRegras.PREPARO["V"], 0.0, 1.0))      # o anel seco abre ao redor da mão
		_anel.scale = Vector3.ONE * raio_atual
		_anel.rotate_y(deg_to_rad(60.0) * dt)
		_chao_seco.scale = Vector3.ONE * raio_atual * 0.8
		(_chao_seco.material_override as ShaderMaterial).set_shader_parameter("opacidade", 0.7)
		return
	_t_ativo += dt
	raio_atual = SunaRegras.raio_da_onda(_t_ativo)
	_chao_seco.scale = Vector3.ONE * raio_atual
	(_chao_seco.material_override as ShaderMaterial).set_shader_parameter("opacidade", 0.95 * SunaRegras.opacidade_do_deserto(_t_ativo))
	_anel.scale = Vector3.ONE * (raio_atual + 0.5)
	(_anel.material_override as ShaderMaterial).set_shader_parameter("opacidade", 0.5 * (1.0 - clampf(_t_ativo / (SunaRegras.V_ONDA + 0.6), 0.0, 1.0)))
	if com_dano:
		_revelar_areia()
		_secar(dt)
	_jatos(dt)
	if _t_ativo >= SunaRegras.V_DURACAO:
		queue_free()


func _secar(dt: float) -> void:
	_tique -= dt
	var tick := _tique <= 0.0
	if tick:
		_tique = SunaRegras.V_TIQUE
	for a in SunaAcerto.alvos(get_tree(), dono):
		var d := a.global_position - global_position
		d.y = 0.0
		if d.length() <= raio_atual:
			_ultima[a.get_instance_id()] = _t_ativo
			if not secos.has(a):
				secos.append(a)
			a.set_meta("suna_seco", true)
			SunaAcerto.lentidao(a, SunaRegras.V_LENTO, SunaRegras.V_RESIDUAL)         # renovada enquanto dentro; dura mais 3 s depois de sair
			if tick:
				var id := a.get_instance_id()
				var dano := SunaRegras.permitido(float(_tomado.get(id, 0.0)), SunaRegras.V_DANO_TIQUE, SunaRegras.V_TETO)
				_tomado[id] = float(_tomado.get(id, 0.0)) + dano
				SunaAcerto.ferir_sem_empurrao(dono, a, dano)
	for a in secos.duplicate():
		if not is_instance_valid(a) or _t_ativo - float(_ultima.get(a.get_instance_id(), 0.0)) > SunaRegras.V_RESIDUAL:
			if is_instance_valid(a):
				a.remove_meta("suna_seco")
			secos.erase(a)


func _exit_tree() -> void:
	for a in secos:
		if is_instance_valid(a):
			a.remove_meta("suna_seco")
