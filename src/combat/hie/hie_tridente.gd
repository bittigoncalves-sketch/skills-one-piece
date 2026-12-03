class_name HieTridente
extends Node3D
## Z da Hie Hie: um dos 5 tridentes de gelo. Sai lado a lado dos outros, voa reto para o PONTO MIRADO (o mesmo dos cinco),
## fere e congela o primeiro alvo que tocar; no cenário, estilhaça e congela um pedaço pequeno do chão.

const RAIO := 0.45 * HieRegras.TRIDENTE_ESCALA
const GELO_NO_CHAO := 1.1
const VIDA_DO_GELO_NO_CHAO := 8.0
var autor: Node3D
var direcao := Vector3.FORWARD
var vida := HieRegras.TRIDENTE_VIDA
var _acabou := false


func iniciar(quem: Node3D, origem: Vector3, rumo: Vector3) -> void:
	autor = quem
	direcao = rumo.normalized()
	global_position = origem
	global_basis = Basis.looking_at(direcao, Vector3.UP if absf(direcao.y) < 0.98 else Vector3.RIGHT)
	add_child(HieVisual.modelo("hie_tridente", "tridente_gelo", 1.15 * HieRegras.TRIDENTE_ESCALA))


func _physics_process(dt: float) -> void:
	if _acabou:
		return
	vida -= dt
	if vida <= 0.0:
		queue_free()
		return
	var de := global_position
	var para := de + direcao * HieRegras.TRIDENTE_VELOCIDADE * dt
	for amostra: Vector3 in [de.lerp(para, 0.5), para]:                       # 0,5 m por quadro: duas amostras não deixam passar por um corpo
		for a in HieAcerto.alvos(get_tree(), autor):
			if AlvosDeGolpe.distancia_ao_corpo(a, amostra) <= RAIO:
				_acertar(a, amostra)
				return
	var excluir: Array[RID] = []
	if autor is CollisionObject3D:
		excluir.append((autor as CollisionObject3D).get_rid())
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(de, para + direcao * 0.4, 1, excluir))
	if not hit.is_empty():
		_bater(hit.position, hit.normal)
		return
	global_position = para


func _acertar(alvo: Node3D, onde: Vector3) -> void:
	_acabou = true
	HieAcerto.ferir(autor, alvo, HieRegras.TRIDENTE_DANO, HieRegras.TRIDENTE_GELO, onde, direcao * HieRegras.TRIDENTE_EMPURRAO + Vector3.UP * HieRegras.TRIDENTE_EMPURRAO * HieRegras.ELEVACAO_DO_EMPURRAO)
	HieFragmento.estilhaco(get_tree(), onde, -direcao, 5, 0.6)
	queue_free()


func _bater(onde: Vector3, normal: Vector3) -> void:
	_acabou = true
	HieGelo.adicionar(self, onde, GELO_NO_CHAO, VIDA_DO_GELO_NO_CHAO)
	HieFragmento.estilhaco(get_tree(), onde, normal, 5, 0.6)
	queue_free()
