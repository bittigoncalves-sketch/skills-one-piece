class_name HieEra
extends Node3D
## V da Hie Hie: ICE AGE. O raio cresce até `ERA_RAIO` em `ERA_CRESCE` s e a zona dura `ERA_DURACAO` s. Os blocos dentro viram
## branco/azul pelo tom (`HieGelo`). Quem PISA no chão congelado congela; quem está NO AR (jogador) fica com deslocamento ×0,5 e gasto de
## energia ×2 (`Player._no_ar_gelado`). O dono é imune (é ele quem congela o ambiente).
## 28/11/2026: a onda também FERE (uma vez por alvo), CONGELA A ÁGUA em placas andáveis (`HieAguaGelo`) e ergue ESTALACTITES no chão
## congelado (`HieEstalactite`). Restrição: usar qualquer skill cancela (`cancelar`): solta os inimigos presos, tira os efeitos do dono e para a zona.

const GRUPO := "hie_era"
const PASSO := 0.1
var autor: Node3D
var _t := 0.0
var _tique := 0.0
var _id := 0
var _vestidos: Array[MeshInstance3D] = []      # malhas do jogador que levam a textura de gelo
var _gelo_do_corpo: StandardMaterial3D
var pintados_no_cenario := 0                   # modelos (casas, árvores, pedras) que receberam gelo (teste)
var cancelada := false                         # outra skill foi usada: a zona para de ferir/congelar e o resto derrete
var _acabou := false                           # fim natural ou cancelado: as placas/espetos derretem e o nó some depois
var _t_degelo := 0.0
var _feridos := {}                             # instance_id → true (a onda fere cada alvo UMA vez)
var _agua_a_criar: Array[Dictionary] = []      # {d, x, z, nivel}, ordenado pela distância: sobe com a onda
var _espetos_a_criar: Array[Dictionary] = []   # {d, ponto, altura}
var placas: Array[HieAguaGelo] = []
var espetos: Array[HieEstalactite] = []


func iniciar(quem: Node3D, pes: Vector3) -> void:
	autor = quem
	global_position = pes
	add_to_group(GRUPO)
	_id = HieGelo.adicionar(self, pes, 0.1, 0.0)
	pintados_no_cenario = HieGeloCenario.aplicar(get_tree(), pes, HieRegras.ERA_RAIO)      # casas, árvores e pedras na hora do disparo
	_vestir_o_dono()
	_planejar(pes)


## Onde há ÁGUA (placas) e onde nascem os ESTALACTITES; criados à medida que a onda cresce (`_crescer`).
func _planejar(pes: Vector3) -> void:
	var lado := HieRegras.AGUA_LADRILHO
	var n := int(ceil(HieRegras.ERA_RAIO / lado))
	for i in range(-n, n + 1):
		for j in range(-n, n + 1):
			var x := pes.x + float(i) * lado
			var z := pes.z + float(j) * lado
			var d := Vector2(x - pes.x, z - pes.z).length()
			var nivel := AguaDoMundo.nivel_em(x, z)
			if d <= HieRegras.ERA_RAIO and not is_nan(nivel):
				_agua_a_criar.append({"d": d, "x": x, "z": z, "nivel": nivel})
	_agua_a_criar.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.d) < float(b.d))
	for k in HieRegras.ESTALACTITES:
		var ang := randf() * TAU
		var d := sqrt(randf()) * HieRegras.ERA_RAIO
		if d < HieRegras.ESTALACTITE_LIVRE_AO_REDOR:
			continue
		var x := pes.x + cos(ang) * d
		var z := pes.z + sin(ang) * d
		var nivel := AguaDoMundo.nivel_em(x, z)
		var ponto := Vector3.INF
		if not is_nan(nivel):
			ponto = Vector3(x, nivel + HieRegras.AGUA_TOPO_ACIMA, z)          # espeto em cima da placa de gelo
		else:
			var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, pes.y + 15.0, z), Vector3(x, pes.y - 15.0, z), 1))
			if not hit.is_empty() and absf(hit.position.y - pes.y) < 8.0:
				ponto = hit.position
		if ponto != Vector3.INF:
			_espetos_a_criar.append({"d": d, "ponto": ponto, "altura": randf_range(HieRegras.ESTALACTITE_ALTURA_MIN, HieRegras.ESTALACTITE_ALTURA_MAX)})
	_espetos_a_criar.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.d) < float(b.d))


func _crescer() -> void:
	var r := raio()
	while not _agua_a_criar.is_empty() and float(_agua_a_criar[0].d) <= r:
		var c: Dictionary = _agua_a_criar.pop_front()
		placas.append(HieAguaGelo.criar(self, c.x, c.z, c.nivel))
	while not _espetos_a_criar.is_empty() and float(_espetos_a_criar[0].d) <= r:
		var e: Dictionary = _espetos_a_criar.pop_front()
		espetos.append(HieEstalactite.criar(self, autor, e.ponto, e.altura))


func raio() -> float:
	return HieRegras.raio_da_era(_t)


func _physics_process(dt: float) -> void:
	if _acabou:
		_t_degelo += dt
		if _t_degelo >= HieRegras.AGUA_DEGELO + 0.5:
			queue_free()
		return
	_t += dt
	HieGelo.definir_raio(_id, raio())
	_crescer()
	_tique -= dt
	if _tique <= 0.0:
		_tique = PASSO
		_efeitos()
	if _t >= HieRegras.ERA_DURACAO:
		_encerrar()


func _no_chao(a: Node3D) -> bool:
	if a is Player:
		return (a as Player).pisando()
	if a is CharacterBody3D:
		return (a as CharacterBody3D).is_on_floor()
	return true                                                       # bicho/boneco sem corpo de personagem: sempre "no chão"


func _efeitos() -> void:
	var r := raio()
	for a: Node in AlvosDeGolpe.todos(get_tree()):
		if not (a is Node3D) or a == autor or not MundoMinePiece.atacavel(autor, a):
			continue
		var p := (a as Node3D).global_position
		if Vector2(p.x - global_position.x, p.z - global_position.z).length() > r:
			continue
		if not _feridos.has(a.get_instance_id()):
			_feridos[a.get_instance_id()] = true
			var fora := Vector3(p.x - global_position.x, 0.0, p.z - global_position.z)
			fora = fora.normalized() if fora.length_squared() > 0.001 else Vector3.UP
			HieAcerto.ferir(autor, a, HieRegras.ERA_DANO, 0.0, p, fora * HieRegras.ERA_EMPURRAO + Vector3.UP * HieRegras.ERA_EMPURRAO * HieRegras.ELEVACAO_DO_EMPURRAO)
			if not is_instance_valid(a):
				continue
		if _no_chao(a as Node3D):
			if HieGelo.congelado_em(p):
				HieAcerto.congelar(autor, a, HieRegras.ERA_GELO)
		elif a is Player:
			a.set_meta("hie_era_ate", HieGelo.agora() + 0.35)


## O corpo do jogador ganha a TEXTURA DE GELO (Codex) enquanto a Ice Age dura.
func _vestir_o_dono() -> void:
	var modelo: Node3D = autor.get("_char_model") if autor != null else null
	if modelo == null:
		return
	_gelo_do_corpo = HieVisual.material("gelo_branco", Color(1.0, 1.0, 1.0, 0.85), 0.0, true)
	_gelo_do_corpo.uv1_triplanar = true
	_gelo_do_corpo.uv1_scale = Vector3.ONE * 1.4
	for mi: Node in modelo.find_children("*", "MeshInstance3D", true, false):
		if (mi as MeshInstance3D).material_overlay == null:
			(mi as MeshInstance3D).material_overlay = _gelo_do_corpo
			_vestidos.append(mi as MeshInstance3D)


func _despir_o_dono() -> void:
	for mi in _vestidos:
		if is_instance_valid(mi) and mi.material_overlay == _gelo_do_corpo:
			mi.material_overlay = null
	_vestidos.clear()


func _encerrar() -> void:
	HieGelo.definir_vida(_id, HieRegras.CHAO_CONGELADO)               # o chão degela depois
	_comecar_degelo()


## Outra skill foi usada (`HieRestricao`): para de ferir/congelar, tira os efeitos do dono e o gelo ergue-se derretendo.
## Quem estava preso já foi solto por `HieRestricao.liberar`.
func cancelar() -> void:
	if _acabou:
		return
	cancelada = true
	if is_instance_valid(autor):
		autor.remove_meta("hie_era_ate")
	HieGelo.definir_vida(_id, HieRegras.CHAO_CONGELADO)
	_comecar_degelo()


func _comecar_degelo() -> void:
	_acabou = true
	_despir_o_dono()
	for p in placas:
		if is_instance_valid(p):
			p.derreter(HieRegras.AGUA_DEGELO)
	for e in espetos:
		if is_instance_valid(e):
			e.derreter(HieRegras.AGUA_DEGELO)
	_agua_a_criar.clear()
	_espetos_a_criar.clear()


func _exit_tree() -> void:
	_despir_o_dono()
