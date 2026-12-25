class_name HieBola
extends Node3D
## C da Hie Hie: a ICE BALL. O jogador estica um braço para o alto; a bola azul nasce EM CIMA da mão (cresce em `BOLA_CARGA`,
## longe do chão — nunca colide com ele), é DISPARADA como projétil (quase reto) rumo ao ponto mirado e se despedaça ao atingir
## qualquer coisa: fragmentos de gelo + o local congelado (blocos em 3,2 m e quem estiver perto).

enum Fase { CARGA, VOO }
var autor: Node3D
## `ancora.call(diametro) -> Vector3`: onde a bola fica sobre a mão enquanto carrega. `mira.call() -> Vector3`: o ponto que o retículo marca.
var ancora: Callable
var mira: Callable
var fase := Fase.CARGA
var _t := 0.0
var _vel := Vector3.ZERO
var _modelo: Node3D
var _forma := SphereShape3D.new()
var disparada_em := 0.0
var _resto_de_cubos := 0.0
var _diametro := HieRegras.BOLA_DIAMETRO     # o tamanho com que sai (o que cresceu enquanto segurava)


func _ready() -> void:
	_modelo = HieVisual.modelo("hie_bola", "ice_ball", 0.01)
	add_child(_modelo)
	if ancora.is_valid():
		global_position = ancora.call(0.0)


func diametro() -> float:
	return HieRegras.BOLA_DIAMETRO * clampf(_t / HieRegras.BOLA_CARGA, 0.0, 1.0) if fase == Fase.CARGA else _diametro


## O jogador soltou a tecla: a bola é DISPARADA com o tamanho que já tinha (soltar antes de crescer = bola pequena).
func soltar() -> void:
	if fase == Fase.CARGA:
		_disparar()


func _physics_process(dt: float) -> void:
	_t += dt
	_modelo.rotation.y += dt * 3.0
	if fase == Fase.CARGA:
		var d := diametro()
		_modelo.scale = Vector3.ONE * maxf(d, 0.01)
		if not is_instance_valid(autor) or (autor.get("morrendo") == true):
			queue_free()
			return
		if ancora.is_valid():
			global_position = ancora.call(d)
		_soltar_cubos(dt, d)
		return                                    # segurando: a bola espera no alto; só SOLTAR (ou o limite do `HieHie`) dispara
	_voar(dt)


## Segurando a bola, minicubos de gelo se soltam da superfície dela e caem ao redor (quanto maior a bola, mais soltam).
func _soltar_cubos(dt: float, d: float) -> void:
	_resto_de_cubos += HieRegras.BOLA_CUBOS_POR_SEGUNDO * dt * clampf(d / HieRegras.BOLA_DIAMETRO, 0.2, 1.0)
	while _resto_de_cubos >= 1.0:
		_resto_de_cubos -= 1.0
		var dir := Vector3(randf_range(-1.0, 1.0), randf_range(-0.6, 1.0), randf_range(-1.0, 1.0)).normalized()
		HieFragmento.solto(get_tree(), global_position + dir * (d * 0.5), dir * randf_range(0.8, 1.8), randf_range(0.05, 0.1), randf_range(0.6, 1.0))


func _disparar() -> void:
	_diametro = maxf(diametro(), HieRegras.BOLA_DIAMETRO_MINIMO)
	_modelo.scale = Vector3.ONE * _diametro
	fase = Fase.VOO
	disparada_em = _t
	var alvo: Vector3 = mira.call() if mira.is_valid() else global_position + Vector3.FORWARD * 20.0
	var d := alvo - global_position
	if d.length() < 2.0:
		d = (-autor.global_basis.z) if is_instance_valid(autor) else Vector3.FORWARD
	_vel = d.normalized() * HieRegras.BOLA_VELOCIDADE


func _voar(dt: float) -> void:
	if _t - disparada_em > HieRegras.BOLA_VIDA:
		_despedacar(global_position, Vector3.UP, null)
		return
	_vel.y -= 9.8 * HieRegras.BOLA_GRAVIDADE * dt
	var raio := _diametro * 0.5
	var novo := global_position + _vel * dt
	for amostra: Vector3 in [global_position.lerp(novo, 0.5), novo]:
		for a in HieAcerto.alvos(get_tree(), autor):
			if AlvosDeGolpe.distancia_ao_corpo(a, amostra) <= raio:
				HieAcerto.ferir(autor, a, HieRegras.BOLA_DANO, HieRegras.BOLA_GELO, amostra, Vector3(_vel.x, 0.0, _vel.z).normalized() * HieRegras.BOLA_EMPURRAO + Vector3.UP * HieRegras.BOLA_EMPURRAO * HieRegras.ELEVACAO_DO_EMPURRAO)   # a bola desce em diagonal: empurra na HORIZONTAL (+ para cima)
				_despedacar(amostra, -_vel.normalized(), a)
				return
	_forma.radius = raio * 0.75
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _forma
	q.transform = Transform3D(Basis.IDENTITY, novo)
	q.collision_mask = 1
	if autor is CollisionObject3D:
		q.exclude = [(autor as CollisionObject3D).get_rid()]
	if not get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty():
		var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position, novo + _vel.normalized() * raio, 1))
		_despedacar(hit.position if not hit.is_empty() else novo, hit.normal if not hit.is_empty() else -_vel.normalized(), null)
		return
	global_position = novo


## Direção horizontal do impacto para o alvo (a onda do despedaço empurra para fora).
func _para_fora(a: Node3D, onde: Vector3) -> Vector3:
	var d := AlvosDeGolpe.centro(a) - onde
	d.y = 0.0
	return d.normalized() if d.length_squared() > 0.001 else Vector3.UP


func _despedacar(onde: Vector3, normal: Vector3, direto: Node3D) -> void:
	set_physics_process(false)
	HieGelo.adicionar(self, onde, HieRegras.DESPEDACAR_RAIO, HieRegras.CHAO_CONGELADO)           # o local congela (blocos)
	for a in HieAcerto.perto(get_tree(), autor, onde, HieRegras.DESPEDACAR_RAIO):
		if a != direto:                                                                              # o acertado em cheio já levou tudo
			HieAcerto.ferir(autor, a, HieRegras.BOLA_DANO * 0.5, HieRegras.BOLA_GELO * 0.6, onde, _para_fora(a, onde) * HieRegras.DESPEDACAR_EMPURRAO + Vector3.UP * HieRegras.DESPEDACAR_EMPURRAO * HieRegras.ELEVACAO_DO_EMPURRAO)
	HieFragmento.estilhaco(get_tree(), onde, normal, HieRegras.BOLA_FRAGMENTOS)
	queue_free()
