class_name CargaAdiada
extends Node
# ============================================================================
#  CARGA ADIADA (19/12/2026, pedido do dono: "o que não precisar carregar não deve carregar neste momento"). O que é de ilha
#  DISTANTE fica para depois do jogador nascer: a colisão do relevo (conta numa thread, uma ilha por vez) e os blocos do fundo
#  do mar (até 3 ms por quadro). Quem chegar antes da vez chama `garantir(ilha)` e a ilha é feita na hora (`StreamingDeIlhas.carregar`).
# ============================================================================

const NOME := "CargaAdiada"
const ORCAMENTO_US := 3000            # por quadro, para não engasgar quem já está jogando

var _ilhas := {}              # id da ilha → Callable que conta (thread) e devolve o que `_prontas` aplica
var _aplicar := {}            # id da ilha → Callable(resultado) na thread principal
var _fila: Array[Callable] = []     # trabalhos curtos da thread principal (um por quadro)
var _em_conta := ""
var _tarefa := -1
var _resultado: Variant


func adiar_ilha(id: String, contar: Callable, aplicar: Callable) -> void:
	_ilhas[id] = contar
	_aplicar[id] = aplicar


func adiar(trabalho: Callable) -> void:
	_fila.append(trabalho)


func pendentes() -> int:
	return _ilhas.size() + _fila.size()


## A ilha precisa estar pronta AGORA (o jogador está indo para lá).
func garantir(id: String) -> void:
	if not _ilhas.has(id):
		return
	if _em_conta == id:
		_colher()
	else:
		_fechar(id, (_ilhas[id] as Callable).call())


func _process(_delta: float) -> void:
	var limite := Time.get_ticks_usec() + ORCAMENTO_US
	while not _fila.is_empty() and Time.get_ticks_usec() < limite:
		(_fila.pop_back() as Callable).call()
	if _em_conta != "":
		if WorkerThreadPool.is_task_completed(_tarefa):
			_colher()
	elif not _ilhas.is_empty():
		_em_conta = _ilhas.keys()[0]
		var contar: Callable = _ilhas[_em_conta]
		_tarefa = WorkerThreadPool.add_task(func() -> void: _resultado = contar.call())
	elif _fila.is_empty():
		set_process(false)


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
