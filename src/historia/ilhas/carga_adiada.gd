class_name CargaAdiada
extends Node
# ============================================================================
#  CARGA ADIADA (19/12/2026, pedido do dono: "o que não precisar carregar não deve carregar neste momento"). O que é de ilha
#  DISTANTE fica para depois do jogador nascer: a colisão do relevo (conta numa thread, uma ilha por vez) e os blocos do fundo
#  do mar (até 3 ms por quadro). Quem chegar antes da vez chama `garantir(ilha)` e a ilha é feita na hora (`StreamingDeIlhas.carregar`).
#  24/12/2026: só o que está a até `RAIO` do jogador é feito. Antes TUDO acabava feito, visitado ou não (~1 GB num PC de 8 GB).
# ============================================================================

const NOME := "CargaAdiada"
const ORCAMENTO_US := 3000            # por quadro, para não engasgar quem já está jogando
const RAIO := 900.0                   # m: acima do raio de carga das ilhas (700), para a conta terminar antes de o jogador chegar

## Onde está o jogador (`Vector3`) ou null. Sem este Callable, tudo é feito (testes e editor).
var olho: Callable
var _caixas := {}             # id da ilha → Rect2
var _longe: Array = []        # [centro (Vector2), trabalho] à espera de o jogador chegar perto
var _revisar := 0.0

var _ilhas := {}              # id da ilha → Callable que conta (thread) e devolve o que `_prontas` aplica
var _aplicar := {}            # id da ilha → Callable(resultado) na thread principal
var _fila: Array[Callable] = []     # trabalhos curtos da thread principal (um por quadro)
var _em_conta := ""
var _tarefa := -1
var _resultado: Variant


func adiar_ilha(id: String, contar: Callable, aplicar: Callable, caixa := Rect2()) -> void:
	_caixas[id] = caixa
	_ilhas[id] = contar
	_aplicar[id] = aplicar


func adiar(trabalho: Callable, centro := Vector2.INF) -> void:
	if centro == Vector2.INF or not olho.is_valid():
		_fila.append(trabalho)
	else:
		_longe.append([centro, trabalho])


func pendentes() -> int:
	return _ilhas.size() + _fila.size() + _longe.size()


## A ilha precisa estar pronta AGORA (o jogador está indo para lá).
func garantir(id: String) -> void:
	if not _ilhas.has(id):
		return
	if _em_conta == id:
		_colher()
	else:
		_fechar(id, (_ilhas[id] as Callable).call())


func _process(delta: float) -> void:
	var limite := Time.get_ticks_usec() + ORCAMENTO_US
	while not _fila.is_empty() and Time.get_ticks_usec() < limite:
		(_fila.pop_back() as Callable).call()
	if _em_conta != "":
		if WorkerThreadPool.is_task_completed(_tarefa):
			_colher()
		return
	_revisar -= delta
	if _revisar > 0.0:
		return
	_revisar = 0.5
	var onde: Variant = olho.call() if olho.is_valid() else null
	if olho.is_valid() and onde == null:
		return
	var aqui := Vector2.ZERO if onde == null else Vector2((onde as Vector3).x, (onde as Vector3).z)
	for k in range(_longe.size() - 1, -1, -1):
		if aqui.distance_to(_longe[k][0]) <= RAIO:
			_fila.append(_longe[k][1])
			_longe.remove_at(k)
	for id: String in _ilhas:
		if onde != null and aqui.distance_to(aqui.clamp((_caixas[id] as Rect2).position, (_caixas[id] as Rect2).end)) > RAIO:
			continue
		_em_conta = id
		var contar: Callable = _ilhas[id]
		_tarefa = WorkerThreadPool.add_task(func() -> void: _resultado = contar.call())
		break


func _colher() -> void:
	WorkerThreadPool.wait_for_task_completion(_tarefa)
	var id := _em_conta
	_em_conta = ""
	_fechar(id, _resultado)
	_resultado = null


func _fechar(id: String, resultado: Variant) -> void:
	(_aplicar[id] as Callable).call(resultado)
	_ilhas.erase(id)
	_aplicar.erase(id)


func _exit_tree() -> void:
	if _em_conta != "":
		WorkerThreadPool.wait_for_task_completion(_tarefa)
		_em_conta = ""
