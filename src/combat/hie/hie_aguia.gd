class_name HieAguia
extends Node3D
## X da Hie Hie: águia de gelo que percorre o caminho à frente rente ao chão, congelando o CHÃO (uma zona a cada 2 m) e o que acertar.

const RAIO_DE_ACERTO := 1.5
const ESPACO_DO_GELO := 2.0
const SALTO_MAXIMO := 1.8              # degrau de terreno que ela ainda sobe; acima disso a águia se desfaz
var autor: Node3D
var direcao := Vector3.FORWARD
var _percorrido := 0.0
var _ultimo_gelo := -99.0
var _ja := {}
var _t := 0.0
var _modelo: Node3D


func iniciar(quem: Node3D, origem: Vector3, rumo: Vector3) -> void:
	autor = quem
	direcao = Vector3(rumo.x, 0.0, rumo.z).normalized()
	if direcao.length_squared() < 0.01:
		direcao = Vector3.FORWARD
	global_position = origem
	global_basis = Basis.looking_at(direcao, Vector3.UP)
	_modelo = HieVisual.modelo("hie_aguia", "aguia_de_gelo", 0.55)
	add_child(_modelo)


func _chao(em: Vector3) -> Dictionary:
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(em + Vector3.UP * 3.0, em + Vector3.DOWN * 8.0, 1))


func _physics_process(dt: float) -> void:
	_t += dt
	var passo := HieRegras.AGUIA_VELOCIDADE * dt
	var novo := global_position + direcao * passo
	var chao := _chao(novo)
	if chao.is_empty() or chao.position.y - (global_position.y - HieRegras.AGUIA_ALTURA) > SALTO_MAXIMO:
		_acabar()
		return
	novo.y = chao.position.y + HieRegras.AGUIA_ALTURA + sin(_t * 9.0) * 0.12      # bate asas: sobe e desce
	global_position = novo
	_modelo.rotation.z = sin(_t * 9.0) * 0.18
	_percorrido += passo
	if _percorrido - _ultimo_gelo >= ESPACO_DO_GELO:
		_ultimo_gelo = _percorrido
		HieGelo.adicionar(self, chao.position, HieRegras.AGUIA_RAIO_DO_CHAO, HieRegras.CHAO_CONGELADO)
	for a in HieAcerto.alvos(get_tree(), autor):
		if not _ja.has(a.get_instance_id()) and AlvosDeGolpe.distancia_ao_corpo(a, global_position) <= RAIO_DE_ACERTO:
			_ja[a.get_instance_id()] = true
			HieAcerto.ferir(autor, a, HieRegras.AGUIA_DANO, HieRegras.AGUIA_GELO, global_position, direcao * HieRegras.AGUIA_EMPURRAO + Vector3.UP * HieRegras.AGUIA_EMPURRAO * HieRegras.ELEVACAO_DO_EMPURRAO)
	if _percorrido >= HieRegras.AGUIA_ALCANCE:
		_acabar()


func _acabar() -> void:
	HieFragmento.estilhaco(get_tree(), global_position, Vector3.UP, 8, 0.7)
	queue_free()
