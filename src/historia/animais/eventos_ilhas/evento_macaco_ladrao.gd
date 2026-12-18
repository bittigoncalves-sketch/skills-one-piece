extends Node
## MACACO LADRÃO (Ilha dos Macacos, 04/12/2026, docs/FAUNA_ILHAS_1_E_2_PLANO.md §4). Um macaco pula ao lado do jogador, leva 10 % das
## moedas (até 80; `EventosDasIlhas.roubo`) e foge. Encostar nele e apertar E, ou derrubá-lo, devolve o roubo + bônus. 90 s: ele some na mata.
const COR := Color(1.0, 0.9, 0.2)
const ALCANCE := 2.6
## Foge de longe e corre quase como o jogador correndo (dá para alcançar, não de graça).
const FICHA_DE_LADRAO := {"comportamento": "presa", "corrida": 7.0, "alerta": 30.0, "vida": 40.0}

var dono: EventosDaDawn
var ladrao: AnimalDaIlha
var roubado := 0
var t := 0.0
var _fim := ""


func iniciar() -> bool:
	var j := dono.jogador()
	if j == null or dono.progressao == null:
		return false
	roubado = EventosDasIlhas.roubo(dono.progressao.ouro)
	if roubado <= 0:
		return false
	ladrao = dono.populacao.criar_de_evento(dono.biblioteca, "fauna_macaco", j.global_position, 3.0, FICHA_DE_LADRAO, null, dono.ilha)
	if ladrao == null:
		return false
	dono.progressao.ouro -= roubado
	ladrao.set_meta("ladrao", true)
	EventosDaDawn.farol(ladrao, COR, 30.0)
	ladrao.morreu.connect(func(_a: AnimalDaIlha) -> void: _fim = "derrubado")
	ladrao._fugir_de(j.global_position)
	dono.avisar("UM MACACO ROUBOU %d MOEDAS!  ·  alcance-o (farol amarelo) e aperte E" % roubado)
	return true


func atualizar(delta: float) -> bool:
	t += delta
	if _fim == "pego" or _fim == "derrubado":
		dono.avisar("Moedas de volta!  ·  " + dono.premiar(0, roubado + EventosDasIlhas.BONUS_DO_LADRAO))
		return true
	if not is_instance_valid(ladrao):
		return true
	if t >= float(dono.regras.eventos["ladrao"]["duracao"]):
		dono.avisar("O macaco sumiu na mata com %d moedas..." % roubado)
		return true
	return false


func _perto() -> bool:
	var j := dono.jogador()
	return j != null and is_instance_valid(ladrao) and ladrao.vivo() and ladrao.global_position.distance_to(j.global_position) <= ALCANCE


## Tecla E (via `EventosDaDawn.interagir`): agarra o ladrão.
func interagir() -> bool:
	if not _perto() or not _fim.is_empty():
		return false
	_fim = "pego"
	return true


func dica() -> String:
	return "E: agarrar o macaco ladrão" if _perto() and _fim.is_empty() else ""


func encerrar() -> void:
	if is_instance_valid(ladrao) and not ladrao.is_queued_for_deletion():
		dono.populacao.remover_de_evento(ladrao)
