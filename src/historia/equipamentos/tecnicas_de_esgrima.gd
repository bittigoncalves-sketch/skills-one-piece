class_name TecnicasDeEsgrima
extends Node
## Z, X, C e V da esgrima. Filho da `EspadaDaHistoria`: pede o golpe ao executor (que trava o corpo e toca o clipe) e solta as ondas nos
## instantes da animação. Se o golpe for interrompido, as ondas que faltam não saem.

const NOMES := {"Z": "Corte à distância", "X": "Sequência de cortes", "C": "Corte gigante", "V": "Combo relâmpago"}
const CUSTO := {"Z": 20.0, "X": 35.0, "C": 50.0, "V": 60.0}
const RECARGA := {"Z": 3.0, "X": 6.0, "C": 10.0, "V": 14.0}
## Por onda: dano, tamanho, vida (s; alcance = 19 m/s × vida) e cores.
const ONDA := {
	"Z": {"dano": 45.0, "escala": 1.0, "vida": 0.6, "rolos": [-35.0], "cor": Color(0.55, 1.0, 0.97), "luz": Color(0.05, 0.9, 0.88)},
	"X": {"dano": 24.0, "escala": 0.7, "vida": 0.55, "rolos": [50.0, -50.0, 25.0, -25.0], "cor": Color(0.55, 1.0, 0.97), "luz": Color(0.05, 0.9, 0.88)},
	"C": {"dano": 120.0, "escala": 2.1, "vida": 0.75, "rolos": [78.0], "cor": Color(1.0, 0.86, 0.5), "luz": Color(1.0, 0.62, 0.1)},
	"V": {"dano": 32.0, "escala": 0.8, "vida": 0.22, "rolos": [45.0, -45.0, 70.0, 90.0], "cor": Color(0.9, 0.7, 1.0), "luz": Color(0.7, 0.3, 1.0)},
}
const ALCANCE_DO_AVANCO := 12.0
const DISTANCIA_DO_ALVO := 1.8
const INSTANTE_DO_AVANCO := 0.31

var recarga := {"Z": 0.0, "X": 0.0, "C": 0.0, "V": 0.0}

var _arma: Node
var _jogador: Node3D
var _ex: ExecutorCorpoACorpo
var _slot := ""
var _acao := -1
var _proximo := 0
var _destino := Vector3.INF
var _preso: Node3D                  # o alvo do V, parado enquanto o combo dura


func _ready() -> void:
	_arma = get_parent()
	_jogador = _arma.get_parent() as Node3D
	_ex = _jogador.get("combate_direcional")


func disponivel() -> bool:
	return Esgrima.ligada and _arma != null and bool(_arma.get("ativa")) and not _arma.espada_de_pura_fruta()


func estado_da_tecla(slot: String) -> Dictionary:
	var custo: float = CUSTO[slot]
	return {"recarga": float(recarga[slot]), "recarga_total": float(RECARGA[slot]), "custo": custo,
		"bloqueada": float(_jogador.max_energy) + 0.001 < custo,
		"sem_energia": float(_jogador.energy) + 0.001 < custo}


## true se a técnica começou (só então cobra energia e recarga).
func usar(slot: String) -> bool:
	if not disponivel() or not CUSTO.has(slot) or not is_instance_valid(_ex) or _ex.ator == null:
		return false
	if float(recarga[slot]) > 0.0 or float(_jogador.energy) + 0.001 < float(CUSTO[slot]):
		return false
	if not _jogador.corpo_livre_para_golpe() or not _ex.ator.pode_iniciar():
		return false
	if not _ex.estado in [ExecutorCorpoACorpo.Estado.NEUTRO, ExecutorCorpoACorpo.Estado.GUARDA, ExecutorCorpoACorpo.Estado.BAIXANDO] \
			or float(_ex.get("_t_recuperacao_pendente")) > 0.0:
		return false
	_destino = Vector3.INF
	_preso = null
	if slot == "V":
		_mirar_no_alvo()                     # antes do golpe: o clipe nasce olhando para onde o corpo está virado
	var encaixe: GolpeDirecional.Direcao = Esgrima.TECNICAS[slot].encaixe
	if not _ex.pedir_ataque(encaixe) or _ex.estado != ExecutorCorpoACorpo.Estado.PREPARO:
		return false
	_jogador.gastar_energia(float(CUSTO[slot]))
	recarga[slot] = float(RECARGA[slot])
	_slot = slot
	_acao = _ex.id_acao
	_proximo = 0
	if _preso != null:
		var dura: float = Esgrima.TECNICAS[slot].duracao
		PresoNoCombo.prender(_preso, dura)
		PresoNoCombo.imunizar(_jogador, dura)
	return true


## V: o inimigo vivo mais perto. Sem ninguém no alcance, o combo sai no lugar.
func _mirar_no_alvo() -> void:
	var alvo: Node3D = null
	var menor := ALCANCE_DO_AVANCO
	for no in _jogador.get_tree().get_nodes_in_group("enemy"):
		var n := no as Node3D
		if n == null or n.get("health") == null or float(n.get("health")) <= 0.0:
			continue
		var d := n.global_position.distance_to(_jogador.global_position)
		if d < menor:
			menor = d
			alvo = n
	if alvo == null:
		return
	var rumo := alvo.global_position - _jogador.global_position
	rumo.y = 0.0
	if rumo.length() < 0.1:
		return
	_preso = alvo
	_jogador.set("_yaw", atan2(-rumo.x, -rumo.z))
	_destino = alvo.global_position - rumo.normalized() * DISTANCIA_DO_ALVO


func _physics_process(delta: float) -> void:
	for slot in recarga:
		recarga[slot] = maxf(0.0, float(recarga[slot]) - delta * Lentidao.fator(_jogador))
	if _acao < 0:
		return
	if not is_instance_valid(_ex) or _ex.id_acao != _acao or _ex.golpe_atual == null:
		_acao = -1
		if _preso != null:
			PresoNoCombo.soltar(_jogador, _preso)          # golpe interrompido: ninguém fica preso nem imune
			_preso = null
		return
	var t := float(_ex.get("_t_acao"))
	if _destino != Vector3.INF and t >= INSTANTE_DO_AVANCO:
		var passo := _destino - _jogador.global_position
		(_jogador as CharacterBody3D).move_and_collide(Vector3(passo.x, maxf(passo.y, 0.0), passo.z))  # parede no caminho para antes
		_destino = Vector3.INF
	var instantes: Array = Esgrima.TECNICAS[_slot].instantes
	while _proximo < instantes.size() and t >= float(instantes[_proximo]):
		_soltar_onda()
		_proximo += 1


func _soltar_onda() -> void:
	var o: Dictionary = ONDA[_slot]
	var frente: Vector3 = _ex.ator.base_do_corpo() * Vector3.FORWARD
	var origem := _jogador.global_position + Vector3.UP * 0.3 + frente * 0.9
	var mult := 1.0
	if str(_arma.get("lamina_ef")) != "":
		mult = clampf(float(LaminasEpicFight.dados(str(_arma.get("lamina_ef"))).get("multiplicador", 1.0)), 0.6, 1.6)
	var onda := CorteHorizontal.criar(_jogador, origem, frente, float(o.dano) * mult, o.cor, o.luz)
	onda.escala = float(o.escala)
	onda.vida = float(o.vida)
	onda.forte = true
	onda.inclinacao = (o.rolos as Array)[_proximo % (o.rolos as Array).size()]
	_ex.ator.tremer_camera(0.25 if _slot == "C" else 0.1)
