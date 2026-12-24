extends Node
## Quem põe os personagens selvagens no mapa: cada um mora a `AFASTADO` m do lugar onde o NPC dele fica, aparece quando o jogador chega perto, volta
## `VOLTA_S` depois de fugir e some para sempre depois de capturado (é o único de cada).
const Selvagem := preload("res://src/historia/captura/personagem_selvagem.gd")
const LUGARES := {"zoro": "npc_rika", "helmeppo": "npc_rika", "dadan": "npc_dadan", "rika": "npc_rika", "nami": "npc_nami_ot", "robin": "npc_igaram"}      # Robin: Whiskey Peak, onde aparece na história
const DESVIO := {"zoro": Vector3(28, 0, 6), "helmeppo": Vector3(-24, 0, -20), "dadan": Vector3(20, 0, 18), "rika": Vector3(-14, 0, 24), "nami": Vector3(22, 0, -16), "robin": Vector3(-20, 0, 14)}
const APARECE := 150.0
const SOME := 210.0
const VOLTA_S := 300.0

var progressao: ProgressaoDoPersonagem
var jogador_de: Callable
var mapa := {}
var vivos := {}                    # id → nó
var _espera := {}                  # id → s até voltar
var _relogio := 0.0
var _casas := {}                   # id → Vector3 (do mapa)


func _ready() -> void:
	for p: Dictionary in mapa.get("pecas", []):
		for id in LUGARES:
			if str(p.get("modelo", "")) == LUGARES[id] and not _casas.has(id):
				_casas[id] = (p.get("posicao", Vector3.ZERO) as Vector3) + DESVIO[id]


## Já está na tripulação (ou já foi): não há dois.
func capturado(id: String) -> bool:
	var recrutas := progressao.dados_de("recrutas")
	for k in recrutas:
		if recrutas[k] is Dictionary and str((recrutas[k] as Dictionary).get("classe", "")) == id:
			return true
	return false


func _process(delta: float) -> void:
	for id in _espera.keys():
		_espera[id] -= delta
		if _espera[id] <= 0.0:
			_espera.erase(id)
	_relogio -= delta
	if _relogio > 0.0:
		return
	_relogio = 1.0
	var j: Node3D = jogador_de.call() if jogador_de.is_valid() else null
	if j == null or progressao == null:
		return
	for id: String in _casas:
		var casa: Vector3 = _casas[id]
		var longe := Vector2(j.global_position.x - casa.x, j.global_position.z - casa.z).length()
		var no: Variant = vivos.get(id)
		if is_instance_valid(no):
			if longe > SOME and not (no as Node).has_meta("em_captura"):
				(no as Node).queue_free()
			continue
		if longe <= APARECE and not ZonaDeCombate.luta_com_chefe and not _espera.has(id) and not capturado(id) and not (VilaDestruida.esta(progressao) and Vector2(casa.x, casa.z).length() < 400.0):      # a vila destruída (ilha na origem) não tem mais gente
			nascer(id, casa)


## Pousa no chão sob (e sobre) o ponto; sem chão carregado, tenta de novo no próximo segundo.
func nascer(id: String, casa: Vector3) -> Node3D:
	var mundo := get_viewport().find_world_3d()
	var raio := PhysicsRayQueryParameters3D.create(casa + Vector3.UP * 60.0, casa + Vector3.DOWN * 60.0, 1)
	var chao := mundo.direct_space_state.intersect_ray(raio)
	if chao.is_empty() or chao.normal.y < 0.6:
		return null
	var s := Selvagem.new()
	if not s.montar(id):
		s.free()
		return null
	s.jogador_de = jogador_de
	s.casa = chao.position
	get_parent().add_child(s)
	s.global_position = chao.position + Vector3.UP * 0.1
	s.fugiu.connect(func(qual: String): _espera[qual] = VOLTA_S)
	vivos[id] = s
	return s
