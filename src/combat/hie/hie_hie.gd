class_name HieHie
extends Node
# ============================================================================
#  HIE HIE NO MI — AS QUATRO TÉCNICAS (27/11/2026). A ÚNICA Hie Hie do jogo: recriação da feita na Unreal
#  (`~/dev/unreal-hie-hie`), por cima do modo história. A da arena e a do mod (Ice Block/Ice Ball/Ice Age do Mine Piece)
#  saíram (decisão do dono, 27/11/2026). Mesmo molde da Ushi Ushi/Kira: um nó filho do `ControladorFrutaDoMod`.
#
#   Z  Tridentes   — 5 tridentes lado a lado, todos para o ponto mirado (`HieTridente`)
#   X  Águia       — águia rente ao chão congelando o caminho (`HieAguia`)
#   C  Ice Ball    — braço para o alto, bola azul na mão, disparo, despedaço (`HieBola`)
#   V  Ice Age     — blocos viram branco/azul, chão congelado congela, ar lento e energia ×2 (`HieEra`)
#
#  Números: `HieRegras`. Gelo nos blocos: `HieGelo`. Congelar alvo: `IceFX.congelar`. Offline (história); sem replicação em rede.
# ============================================================================

const ID := "hie_hie"
const POSE_BOLA := "hie_bola"
const POSE_SOCO := "hie_soco"
## Depois do disparo o braço ainda fica um instante no alto (a pose não some no mesmo quadro do tiro).
const RECUPERA_DA_BOLA := 0.3

var controlador: Node
var ativo := false                  # gesto em curso (segurando a tecla, ou o braço da Ice Ball ainda no alto)
## Técnica cuja tecla está SEGURADA ("" = nenhuma): o corpo fica paralisado (mesmo no ar) até soltar; soltar dispara.
var segurando := ""
var _t_segurando := 0.0
var _soco := false                 # V: o jogador está agachado socando o chão e PARADO até a onda terminar de crescer
var _bola: HieBola
var _pose_resta := 0.0              # s de jogo (física) que o braço ainda fica no alto
var ultimo: Node                    # o último projétil/zona criado (teste e depuração)


func ator() -> Player:
	return controlador.ator


func numero_de(t: String) -> int:
	return int(HieRegras.NUMERO.get(t, 0))


func _cena() -> Node:
	return get_tree().current_scene


func _pes() -> Vector3:
	return controlador.pe()


## O ponto que o retículo marca (a mira da câmera), igual para os 5 tridentes e para o disparo da bola.
func ponto_mirado() -> Vector3:
	var a := ator()
	var olhos := _pes() + Vector3.UP * 1.6
	var cam: Camera3D = a._cam if is_instance_valid(a._cam) else null
	if cam != null:
		var frente := -cam.global_basis.z
		var inicio := cam.global_position + frente * maxf(0.0, (olhos - cam.global_position).dot(frente))
		return AlvosDeGolpe.ponto_mirado(a.get_world_3d(), inicio, frente, HieRegras.ALCANCE_DA_MIRA, [a.get_rid()])
	return olhos + a._mira_do_voo().normalized() * 20.0


## APERTAR a tecla: começa a segurar (corpo paralisado). Nada é cobrado nem recarrega ainda: isso acontece ao SOLTAR.
func iniciar(t: String) -> bool:
	var a := ator()
	if not controlador.servidor() or not controlador.fruta_ativa() or a.morrendo or not a.corpo_livre_para_golpe():
		return false
	if segurando != "":
		return false
	var n := numero_de(t)
	if n == 0 or controlador.recarga_da_tecnica(n) > 0.0:
		return false
	if t == "C" and is_instance_valid(_bola):
		return false
	if a.energy + 0.001 < float(HieRegras.CUSTO[t]):
		return false
	segurando = t
	_t_segurando = 0.0
	ativo = true
	a.velocity = Vector3.ZERO
	if t == "C":
		_c_comecar()
	return true


## SOLTAR a tecla: dispara a técnica (cobra a energia e inicia a recarga agora).
func soltar(t: String) -> bool:
	if segurando != t:
		return false
	segurando = ""
	var a := ator()
	var n := numero_de(t)
	var custo: float = HieRegras.CUSTO[t]
	if not controlador.fruta_ativa() or a.morrendo or a.energy + 0.001 < custo:
		_cancelar_bola()
		_pose_resta = 0.0
		_soltar_pose()
		return false
	HieRestricao.liberar(get_tree(), a)                   # restrição: usar QUALQUER skill solta o gelo que prendia inimigos e acaba a Ice Age
	a.gastar_energia(custo)
	controlador._sincronizar_para_o_mod()
	controlador.iniciar_recarga(n, float(HieRegras.RECARGA[t]))
	match t:
		"Z": _z()
		"X": _x()
		"C": _c_disparar()
		"V": _v()
	PoderDaFruta.ativacao(a, ID, custo)
	if t != "C" and t != "V":
		ativo = false
	return true


## O corpo está preso por uma tecla segurada? (o controlador devolve velocidade ZERO, também no ar)
func paralisa() -> bool:
	return segurando != "" or _soco


func _z() -> void:
	var alvo := ponto_mirado()
	var olhos := _pes() + Vector3.UP * 1.3
	var plano := alvo - olhos
	plano.y = 0.0
	if plano.length_squared() < 0.01:
		plano = -ator().global_basis.z
		plano.y = 0.0
	plano = plano.normalized()
	var direita := plano.cross(Vector3.UP).normalized()
	var origem := olhos + plano * 0.9
	for desloc in HieRegras.tridente_posicoes(direita, Vector3.UP):
		var de := origem + desloc
		var d := alvo - de
		d = d.normalized() if d.length() > 2.0 else plano                      # alvo colado: segue a mira
		var t := HieTridente.new()
		_cena().add_child(t)
		t.iniciar(ator(), de, d)
		ultimo = t


func _x() -> void:
	var alvo := ponto_mirado()
	var plano := alvo - _pes()
	plano.y = 0.0
	if plano.length_squared() < 0.01:
		plano = -ator().global_basis.z
	plano = plano.normalized()
	var ag := HieAguia.new()
	_cena().add_child(ag)
	ag.iniciar(ator(), _pes() + plano * 1.5 + Vector3.UP * HieRegras.AGUIA_ALTURA, plano)
	ultimo = ag
	HieFragmento.jorro(get_tree(), _pes() + Vector3.UP * 1.0, 0.45, HieRegras.AGUIA_CUBOS_NA_PARTIDA)      # minicubos de gelo saem do jogador no disparo


func _c_comecar() -> void:
	var b := HieBola.new()
	b.autor = ator()
	b.ancora = Callable(self, "_acima_da_mao")
	b.mira = Callable(self, "ponto_mirado")
	_cena().add_child(b)
	_bola = b
	ultimo = b
	_pose_resta = RECUPERA_DA_BOLA
	ator().set_meta("custom_pose", POSE_BOLA)


func _c_disparar() -> void:
	if is_instance_valid(_bola):
		_bola.soltar()                                    # a bola sai com o tamanho que chegou a ter
	_pose_resta = RECUPERA_DA_BOLA                        # o braço fica no alto mais um instante


## Onde a bola fica enquanto carrega: EM CIMA da mão do braço esticado (a mão fica a ~2,1 m do chão), nunca perto do solo.
func _acima_da_mao(diametro: float) -> Vector3:
	var a := ator()
	var direita := Vector3.RIGHT
	if is_instance_valid(a._cam):
		var f := -a._cam.global_basis.z
		f.y = 0.0
		if f.length_squared() > 0.01:
			direita = f.normalized().cross(Vector3.UP)
	return _pes() + Vector3.UP * (2.1 + diametro * 0.5 + 0.05) + direita * 0.22


func _v() -> void:
	var e := HieEra.new()
	_cena().add_child(e)
	e.iniciar(ator(), _pes())
	ultimo = e
	_soco = true                                          # pose de soco no chão e corpo preso até o V terminar de crescer
	ativo = true
	_pose_resta = HieRegras.ERA_CRESCE
	ator().velocity = Vector3.ZERO
	ator().set_meta("custom_pose", POSE_SOCO)


func _physics_process(dt: float) -> void:
	if not ativo:
		return
	var a := ator()
	if _soco:
		a.velocity = Vector3.ZERO
	if segurando != "":
		_t_segurando += dt
		a.velocity = Vector3.ZERO
		if not controlador.fruta_ativa() or a.morrendo or a.get_meta("is_frozen", false):
			cancelar()
			return
		if segurando == "C":
			_pose_resta = RECUPERA_DA_BOLA                # segurando a bola: o braço fica no alto
		if _t_segurando >= HieRegras.SEGURAR_MAXIMO:
			soltar(segurando)                             # trava de segurança
		return
	_pose_resta -= dt
	if not controlador.fruta_ativa() or a.morrendo:
		cancelar()
		return
	if _pose_resta <= 0.0:
		_soltar_pose()


func _soltar_pose() -> void:
	ativo = false
	_soco = false
	var a := ator()
	if is_instance_valid(a) and a.get_meta("custom_pose", "") in [POSE_BOLA, POSE_SOCO]:
		a.remove_meta("custom_pose")


func _cancelar_bola() -> void:
	if is_instance_valid(_bola) and _bola.fase == 0:      # só a que ainda carrega; a que já voa segue sozinha
		_bola.queue_free()
	_bola = null


func cancelar() -> void:
	segurando = ""
	_cancelar_bola()
	_soltar_pose()


func _exit_tree() -> void:
	cancelar()


## Estado das 4 técnicas para o HUD (mesmo formato da Ushi).
func estados() -> Array:
	var saida := []
	var a := ator()
	for t: String in ["Z", "X", "C", "V"]:
		var n := numero_de(t)
		var custo: float = HieRegras.CUSTO[t]
		saida.append({"nome": HieRegras.NOME[t], "tecla": t, "selecionada": false, "custo": custo,
			"recarga": controlador.recarga_da_tecnica(n), "recarga_total": float(HieRegras.RECARGA[t]),
			"sem_energia": a.energy + 0.001 < custo, "bloqueada": a.max_energy + 0.001 < custo})
	return saida
