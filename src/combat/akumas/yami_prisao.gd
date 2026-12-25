class_name YamiPrisao
extends Node
## O jogador PRESO pela esfera negra do X (D2, 09/12/2026): vive só no cliente que comanda o corpo (a autoridade manda no movimento; o servidor não move jogador remoto).
## Reaproveita o estado que o `Player` já tem para "capturado" (`iniciar_captura_vento`/meta `captura_vento`): sem entrada, sem técnicas, sem golpes, sem pulo, velocidade zerada
## e a câmera continua livre. Este nó é o "controlador" dessa meta (precisa de `cancelar()`): leva o corpo até a esfera e o acompanha no voo.
## Nunca fica preso para sempre: solta se a esfera some, se o servidor manda soltar, se o corpo morre ou passados `LIMITE_S` s.

const LIMITE_S := 7.0
const VEL_ATRACAO := 16.0
const VEL_SEGUIR := 60.0

var jogador: Player
var esfera: Node3D
var _t := 0.0
var _encerrado := false


static func prender(quem: Player, onde: Node3D) -> YamiPrisao:
	if quem == null or not is_instance_valid(quem) or quem.esta_capturado_pelo_vento():
		return null
	var p := YamiPrisao.new()
	p.name = "YamiPrisao"
	p.jogador = quem
	p.esfera = onde
	quem.add_child(p)
	quem.iniciar_captura_vento(p)
	return p


func _physics_process(dt: float) -> void:
	if _encerrado:
		return
	_t += dt
	if not is_instance_valid(jogador) or jogador.health <= 0.0 or not is_instance_valid(esfera) or _t > LIMITE_S:
		cancelar()
		return
	var para := esfera.global_position - jogador.global_position - Vector3.UP * 0.9
	var vel := VEL_SEGUIR if para.length() < 2.5 else VEL_ATRACAO
	jogador.velocity = Vector3.ZERO
	jogador.move_and_collide(para.limit_length(vel * dt))


## Chamado pelo `Player` (morte, outra captura) e pela esfera ao liberar. Idempotente.
func cancelar() -> void:
	if _encerrado:
		return
	_encerrado = true
	if is_instance_valid(jogador) and jogador.has_meta("captura_vento") and jogador.get_meta("captura_vento") == self:
		jogador.remove_meta("captura_vento")
	queue_free()


func _exit_tree() -> void:
	cancelar()
