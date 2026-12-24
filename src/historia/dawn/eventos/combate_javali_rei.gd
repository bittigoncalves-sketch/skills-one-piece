extends Node
## Golpes do JAVALI-REI, chefe do evento "Caçada ao Javali-Rei" (04/12/2026, docs/DAWN_FAUNA_E_EVENTOS_PLANO.md §3.1 E1).
## Dois golpes, ambos com AVISO VERMELHO no chão (o `AvisoVermelho` do Gorila-rei: o que se vê é exatamente o que machuca):
##   • investida — faixa à frente; ele raspa a pata (aviso), dispara em linha reta e fere uma vez quem está na faixa.
##     ERRAR (não acertar ninguém) = ATORDOADO por `atordoado` s: a janela de contra-ataque que dá graça à luta;
##   • pisada — disco curto à frente quando o alvo está perto (cabeçada + patas dianteiras no chão).
## Dano na escala do mod, como o Gorila-rei (config_gorila.gd: 28 ≈ 27 % da vida do nível 14); o Javali-Rei bate um pouco menos.
## Só o servidor decide (co-op: o convidado vê o corpo replicado, como os outros bichos).

const Aviso := preload("res://src/historia/bosses/gorila_rei/aviso_vermelho.gd")
const GRAVIDADE := 32.0
## Impacto do clipe `attack` do Blender (10 quadros a 24 q/s): a cabeçada chega aqui.
const IMPACTO_DO_ATTACK := 10.0 / 24.0

@export var intervalo := 1.1
@export var investida_aviso := 1.0
@export var investida_comprimento := 18.0
@export var investida_largura := 3.4
@export var investida_velocidade := 21.0
@export var investida_dano := 30.0          # pontos dos 100 de vida (18/12/2026)
@export var investida_recarga := 5.5
@export var atordoado := 2.2           # errou a investida
@export var recuperacao_acerto := 0.8
@export var pisada_aviso := 0.75
@export var pisada_raio := 3.4
@export var pisada_alcance := 3.0      # centro do disco à frente
@export var pisada_dano := 25.0
@export var pisada_recuperacao := 0.7
@export var pisada_recarga := 3.0

var corpo: AnimalDaIlha
var golpe := ""                        # "" | investida | pisada
var etapa := ""                        # aviso | correndo | recuperacao
var t := 0.0
var ficou_atordoado := false           # a última investida errou (lido pelo teste e pelas estrelas)
var _alvo: Node3D
var _aviso: Node3D
var _ap: AnimationPlayer
var _clipe := ""
var _recargas := {}
var _intervalo := 1.5
var _direcao := Vector3.FORWARD
var _de := Vector3.ZERO
var _acertou := false
var _travado := false                  # a mira parou de seguir o alvo
var _morto := false
var _pausado := false                  # paralisia de chefe: o convidado do co-op vê o vermelho parar também
var _cast := 0
static var _proximo_cast := 740000     # faixa própria de ids de golpe (o Gorila usa 700000+)


func _ready() -> void:
	_aviso = Aviso.new()
	_aviso.name = "AvisoVermelho"
	add_child(_aviso)
	for filho in corpo._modelo.find_children("*", "AnimationPlayer", true, false):
		_ap = filho
		break
	if _ap != null:
		for nome in ["idle", "walk", "run"]:
			if _ap.has_animation(nome):
				_ap.get_animation(nome).loop_mode = Animation.LOOP_LINEAR
	corpo.animador.exclusivo = true
	_tocar("idle")


func ativo() -> bool:
	return not golpe.is_empty()


func _tocar(nome: String, velocidade := 1.0, mistura := 0.15) -> void:
	if _ap == null or not _ap.has_animation(nome):
		return
	if _clipe == nome and _ap.is_playing() and absf(_ap.speed_scale - velocidade) < 0.01:
		return
	_clipe = nome
	_ap.play(nome, mistura, velocidade)


func _e_servidor() -> bool:
	return not multiplayer.has_multiplayer_peer() or multiplayer.is_server()


func _frente() -> Vector3:
	return Vector3(sin(corpo._yaw), 0.0, cos(corpo._yaw))


func _pes() -> Vector3:
	return corpo.global_position


func _centro_da_pisada() -> Vector3:
	return _pes() + _direcao * pisada_alcance


# ------------------------------------------------------------------ escolha
## Chamado pelo cérebro do animal a cada quadro de perseguição.
func escolher(quem: Node3D, d: float) -> void:
	if ativo() or _intervalo > 0.0 or _morto or not _e_servidor():
		return
	if d <= pisada_alcance + pisada_raio * 0.6 and float(_recargas.get("pisada", 0.0)) <= 0.0:
		iniciar("pisada", quem)
	elif d >= 5.0 and d <= investida_comprimento and float(_recargas.get("investida", 0.0)) <= 0.0:
		iniciar("investida", quem)


func iniciar(nome: String, quem: Node3D) -> void:
	_alvo = quem
	golpe = nome
	etapa = "aviso"
	t = 0.0
	_acertou = false
	ficou_atordoado = false
	_proximo_cast += 1
	_cast = _proximo_cast
	corpo.estado = AnimalDaIlha.Estado.PERSEGUINDO
	_virar_para_alvo(1.0)
	_direcao = _frente()
	_aviso.vestir(Aviso.nivel_do_dano(investida_dano if nome == "investida" else pisada_dano))
	if nome == "investida":
		_aviso.faixa(_pes(), _pes() + _direcao * investida_comprimento, investida_largura)
		_tocar("walk", 2.4, 0.1)                       # raspa as patas no lugar
		PoderVfx.tremor(corpo, 0.25)
		EventosDaDawn.som(corpo, "entity.hoglin.angry", 0.7, 1.6)   # rugido junto da faixa vermelha: o aviso também se OUVE
	else:
		_aviso.disco(_centro_da_pisada(), pisada_raio)
		_tocar("attack", IMPACTO_DO_ATTACK / pisada_aviso, 0.1)
	_travado = false
	var corre := nome == "investida"
	EspelhoDeEntidades.difundir_desenho(_aviso, investida_aviso if corre else pisada_aviso, investida_comprimento / investida_velocidade if corre else 0.0)


func _virar_para_alvo(peso: float) -> void:
	if _alvo == null or not is_instance_valid(_alvo):
		return
	var para := _alvo.global_position - _pes()
	para.y = 0.0
	if para.length() > 0.1:
		corpo._yaw = lerp_angle(corpo._yaw, atan2(para.x, para.z), clampf(peso, 0.0, 1.0))
		corpo._visual.rotation.y = corpo._yaw


# ------------------------------------------------------------------ quadro a quadro
## `true` = o golpe controla o corpo neste quadro.
func atualizar(delta: float) -> bool:
	if _morto or not _e_servidor():
		return false
	if not corpo.vivo():
		cancelar()
		return false
	if _pausado:
		_pausado = false
		_parar_clipe(false)
		EspelhoDeEntidades.difundir_pausa(corpo, _aviso, false)
	for k in _recargas.keys():
		_recargas[k] = maxf(0.0, float(_recargas[k]) - delta)
	_intervalo = maxf(0.0, _intervalo - delta)
	if golpe.is_empty():
		return false
	t += delta
	match etapa:
		"aviso":
			_parar(delta)
			var dur := investida_aviso if golpe == "investida" else pisada_aviso
			if t / dur < 0.6:                          # mira acompanha até 60 %, depois trava (dá tempo de sair da faixa)
				_virar_para_alvo(6.0 * delta)
				_direcao = _frente()
				if golpe == "investida":
					_aviso.faixa(_pes(), _pes() + _direcao * investida_comprimento, investida_largura)
				else:
					_aviso.disco(_centro_da_pisada(), pisada_raio)
				EspelhoDeEntidades.acompanhar_aviso(_aviso)
			elif not _travado:
				_travado = true
				EspelhoDeEntidades.acompanhar_aviso(_aviso, true)
			_aviso.preencher(t / dur)
			if t >= dur:
				_contato()
		"correndo":
			_correr(delta)
		"recuperacao":
			_parar(delta)
			var espera := atordoado if ficou_atordoado else (recuperacao_acerto if golpe == "investida" else pisada_recuperacao)
			if t >= espera:
				_finalizar()
	return true


func _contato() -> void:
	t = 0.0
	if golpe == "investida":
		etapa = "correndo"
		_de = _pes()
		_tocar("run", 1.8, 0.05)
		return
	_aviso.estourar()
	PoderVfx.tremor(corpo, 0.45)
	var c := _centro_da_pisada()
	_ferir(func(p: Vector3) -> bool: return Aviso.dentro_disco(p, c, pisada_raio), pisada_dano, 9.0, 6.0, c)
	_recargas["pisada"] = pisada_recarga
	etapa = "recuperacao"


func _correr(delta: float) -> void:
	var passo := _direcao * investida_velocidade
	corpo.velocity.x = passo.x
	corpo.velocity.z = passo.z
	corpo.velocity.y = maxf(corpo.velocity.y - GRAVIDADE * delta, -30.0)
	corpo.move_and_slide()
	_ferir(func(p: Vector3) -> bool: return Aviso.dentro_faixa(p, _de, _pes() + _direcao * 2.0, investida_largura + 0.8),
		investida_dano, 13.0, 7.0, _de, true)
	var andou := Vector2(_pes().x - _de.x, _pes().z - _de.z).length()
	var parou := corpo.get_real_velocity().length() < 2.0 and t > 0.15
	if andou >= investida_comprimento - 0.5 or parou:
		_aviso.estourar()
		_recargas["investida"] = investida_recarga
		ficou_atordoado = not _acertou
		if parou:
			PoderVfx.tremor(corpo, 0.5)                # bateu de cara em algo
		_tocar("damage" if ficou_atordoado else "idle", 0.35 if ficou_atordoado else 1.0, 0.1)
		etapa = "recuperacao"
		t = 0.0


func _finalizar() -> void:
	golpe = ""
	etapa = ""
	ficou_atordoado = false
	_aviso.esconder()
	_intervalo = intervalo
	_tocar("idle")


func _parar(delta: float) -> void:
	corpo.velocity.x = 0.0
	corpo.velocity.z = 0.0
	corpo.velocity.y = maxf(corpo.velocity.y - GRAVIDADE * delta, -30.0)
	corpo.move_and_slide()


# ------------------------------------------------------------------ dano (mesmo caminho do Gorila-rei: CombatResolver)
func _ferir(dentro: Callable, dano: float, empurrao: float, subida: float, origem: Vector3, uma_vez := false) -> void:
	if _acertou and uma_vez:
		return
	var alvos: Array[Node] = []
	alvos.append_array(corpo.get_tree().get_nodes_in_group("player"))
	alvos.append_array(corpo.get_tree().get_nodes_in_group("pets_historia"))
	for n in alvos:
		var a := n as Node3D
		if a == null or a == corpo or not _vivo(a) or not a.has_method("take_damage"):
			continue
		if not dentro.call(a.global_position):
			continue
		var para := Vector3(a.global_position.x - origem.x, 0.0, a.global_position.z - origem.z)
		para = para.normalized() if para.length() > 0.1 else _frente()
		var d := dano * float(corpo.get_meta("fator_dano_nivel", 1.0)) / StatusDoJogador.ESCALA_DA_VIDA      # config em pontos da vida de 100
		CombatResolver.aplicar(a, d, _cast, d, corpo.global_position, para * empurrao + Vector3.UP * subida, 0.4, 0.0, false, null, corpo)
		_acertou = true


func _vivo(n: Node3D) -> bool:
	if n == null or not is_instance_valid(n) or not n.is_inside_tree():
		return false
	var vida: Variant = n.get("health")
	return vida == null or float(vida) > 0.0


func locomocao() -> void:
	if ativo() or _morto:
		return
	var v := Vector2(corpo.velocity.x, corpo.velocity.z).length()
	if v > 4.0:
		_tocar("run", clampf(v / 6.0, 0.7, 1.6))
	elif v > 0.4:
		_tocar("walk", clampf(v / 1.6, 0.6, 1.6))
	else:
		_tocar("idle")


func reagir_ao_golpe() -> void:
	if golpe.is_empty() and _clipe in ["idle", "walk"]:
		_tocar("damage", 1.0, 0.05)


func morreu() -> void:
	_morto = true
	cancelar()
	_tocar("death", 1.0, 0.1)


## `ReacaoDeGolpe.paralisar`: até retomar, `atualizar` não roda.
func pausar() -> void:
	if ativo() and etapa != "recuperacao" and not _pausado:
		_pausado = true
		_parar_clipe(true)
		EspelhoDeEntidades.difundir_pausa(corpo, _aviso, true)


## O gesto espera junto com o vermelho; senão a pata chega ao chão antes do dano.
func _parar_clipe(sim: bool) -> void:
	if _ap != null:
		_ap.speed_scale = 0.0 if sim else 1.0


func cancelar() -> void:
	if _pausado:
		_parar_clipe(false)
	_pausado = false
	golpe = ""
	etapa = ""
	if is_instance_valid(_aviso):
		_aviso.esconder()
