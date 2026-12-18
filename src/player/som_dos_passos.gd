extends RefCounted
## Cadência acompanha a distância realmente percorrida, não o tempo segurando W.
## O jogador informa quando os pés estão apoiados e a locomoção está ativa.

const DISTANCIA_ANDANDO := 1.65
const DISTANCIA_CORRENDO := 2.2
const SALTO_MAXIMO_DE_POSICAO := 1.0

var _ultima := Vector3.INF
var _distancia := 0.0
var _emitidos := 0


func atualizar(dono: Node3D, ativo: bool, correndo: bool, local: bool) -> void:
	if not is_instance_valid(dono) or not dono.is_inside_tree():
		return
	var atual := dono.global_position
	if _ultima == Vector3.INF:
		_ultima = atual
		return
	var deslocamento := Vector2(atual.x - _ultima.x, atual.z - _ultima.z).length()
	_ultima = atual
	if not ativo or deslocamento > SALTO_MAXIMO_DE_POSICAO:
		_distancia = 0.0
		return
	_distancia += deslocamento
	var intervalo := DISTANCIA_CORRENDO if correndo else DISTANCIA_ANDANDO
	if _distancia >= intervalo:
		_distancia = fmod(_distancia, intervalo)
		_emitidos += 1
		AudioFX.passo_do_jogador(dono.get_tree().current_scene, atual, correndo, local)
