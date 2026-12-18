class_name ConversaComNpc
extends Node
# ============================================================================
#  CONVERSA COM NPC (04/12/2026, pedido do dono): TODA conversa com um NPC vira uma cena enquadrada.
#    • o NPC é assentado no chão (`NpcDaIlha.assentar_no_chao`);
#    • o jogador é posto à FRENTE dele (a frente do NPC é −Z; bloqueada por parede/vão, tenta outros ângulos em volta) e os dois se olham;
#    • câmera própria por cima do ombro do jogador, horizonte nivelado e inclinação limitada (`plano`), puxada para dentro se houver parede;
#    • o jogador fica IMORTAL enquanto a fala (`CaixaDeFalaCinematografica`) ou a loja do NPC estiverem abertas (`proteger`/`protegido`).
#  Quem manda começar é a `HistoriaHud` (`_conversar_com` e `abrir_loja`); o fim é detectado aqui: nem fala nem loja abertas por 2 quadros seguidos.
#  Cutscene que começa no meio (aceitar missão toca `CenaDeMissao`) guarda ESTA câmera como "a de antes": a câmera só é solta depois que a cena acaba.
#  Co-op: o convidado avisa o servidor (`GameFlow._conversa_na_historia`); o servidor só protege quem está a ≤ ALCANCE_DO_SERVIDOR de um NPC, por prazo curto renovado.
#  GATILHO: enquadramento por NPC (ex.: NPC sentado, balcão) → campo `conversa` na FICHA lido em `plano`; hoje um enquadramento serve a todos.
# ============================================================================

const DISTANCIA := 1.6                 # m entre o NPC e o jogador (colisores: 0,45 + ~0,4 + folga)
const ANGULOS := [0.0, 35.0, -35.0, 70.0, -70.0, 110.0, -110.0, 150.0, -150.0, 180.0]   # graus em volta da frente do NPC
const DESNIVEL_MAX := 1.0              # m: lugar com chão mais alto/baixo que isto em relação ao NPC não serve
const FOV := 50.0
const INCLINACAO_MIN := -14.0          # graus: a câmera nunca olha mais para baixo que isto…
const INCLINACAO_MAX := 4.0            # …nem mais para cima
const ATRAS_DO_JOGADOR := 1.6         # m: a câmera atrás do ombro
const AO_LADO := 0.95                  # m: deslocada para o lado (o jogador ocupa um terço da tela, o NPC o centro)
const PERTO_MINIMO := 0.55             # m: com parede atrás, a câmera não chega mais perto que isto do jogador
const PRAZO_LOCAL_MS := 1500           # imunidade local: renovada a cada quadro; se a conversa travar, expira sozinha
const PRAZO_REDE_MS := 12000           # imunidade no servidor (convidado): renovada a cada RENOVAR_REDE
const RENOVAR_REDE := 4.0
const ALCANCE_DO_SERVIDOR := 4.5       # m: o servidor só aceita conversa de convidado com um NPC até aqui
const SAIR_DO_LUGAR := 2.0             # m: andou mais que isto do lugar da conversa → a imunidade não vale
const META := "conversa_imune"

var hud: Node = null                   # `HistoriaHud`: `conversa_aberta()` diz se a fala/loja do NPC seguem abertas

var _npc: Node3D = null
var _jogador: Node3D = null
var _giro_do_npc := 0.0
var _camera: Camera3D = null
var _camera_antes: Camera3D = null
var _ativa := false
var _ociosos := 0
var _relogio_rede := 0.0
var _soltar_camera := false            # conversa acabou durante uma cutscene: solta a câmera quando ela acabar
var _base := Transform3D()             # enquadramento sem desvio (a câmera olhando os dois)
var _base_da_janela := false          # já escolheu o ombro para a loja aberta (corte seco uma vez, ao abrir)
var _desvio := 0.0                     # rad: giro extra para o NPC sair de trás da janela da loja
const GIRO_POR_S := 6.0                # suavização do giro (1/s)


func ativa() -> bool:
	return _ativa


func npc() -> Node3D:
	return _npc if _ativa else null


func camera() -> Camera3D:
	return _camera


## Começa a conversa com `npc_alvo`. Só NPC de verdade (grupo "npc"): fogueira, baú… que abrem loja não enquadram.
func comecar(jogador: Node3D, npc_alvo: Node) -> void:
	if jogador == null or not (npc_alvo is Node3D) or not npc_alvo.is_in_group("npc") or not npc_alvo.is_inside_tree():
		return
	if _ativa:
		if npc_alvo == _npc:
			return                     # fala → loja do mesmo NPC: a cena continua
		terminar()
	_soltar_camera_ja()
	_ativa = true
	_ociosos = 0
	_npc = npc_alvo as Node3D
	_npc.set_meta("em_conversa", true)          # o NPC não vaga durante a conversa (`VagarDoNpc`)
	_jogador = jogador
	_giro_do_npc = _npc.global_rotation.y
	if _npc.has_method("assentar_no_chao"):
		_npc.call("assentar_no_chao")
	# Montado (cavalo, bicicleta, caranguejo) ou no leme: quem leva o corpo é o veículo — não teleporta, só enquadra.
	# O balcão da Makino separa os dois: procurar outra posição em volta dela
	# pode atravessar o balcão ou escolher uma superfície sobre o bar.
	var preso := bool(_jogador.get_meta("montado", false)) or bool(_jogador.get_meta("pilotando", false)) or str(_npc.get("tipo")) == "npc_makino"
	var lugar := Vector3.INF if preso else lugar_do_jogador(_npc, _jogador)
	if lugar != Vector3.INF:
		_jogador.global_position = lugar + Vector3.UP * _meia_altura(_jogador)      # a origem do Player é o CENTRO da cápsula
		if "velocity" in _jogador:
			_jogador.set("velocity", Vector3.ZERO)
	_virar_um_para_o_outro()
	soltar(_jogador)                   # o "lugar" da imunidade é o NOVO (depois do teleporte)
	proteger(_jogador, PRAZO_LOCAL_MS)
	_avisar_servidor(true)
	_ligar_camera()


## Encerra a cena: devolve câmera (ou agenda, se houver cutscene), giro do NPC e a vida normal.
func terminar() -> void:
	if not _ativa:
		return
	_ativa = false
	if is_instance_valid(_npc):
		_npc.global_rotation.y = _giro_do_npc
		_npc.set_meta("em_conversa", false)
	if is_instance_valid(_jogador):
		soltar(_jogador)
		if _jogador.has_meta("frente_forcada"):
			_jogador.remove_meta("frente_forcada")
	_avisar_servidor(false)
	_npc = null
	if CenaCinematografica.alguma_rodando(get_tree()):
		_soltar_camera = true          # a cena guardou a nossa câmera como "a de antes": solta quando ela acabar
	else:
		_soltar_camera_ja()
	_jogador = null


func _process(delta: float) -> void:
	if _soltar_camera and not CenaCinematografica.alguma_rodando(get_tree()):
		_soltar_camera_ja()
	if not _ativa:
		return
	if not is_instance_valid(_npc) or not is_instance_valid(_jogador) or not _npc.is_inside_tree():
		terminar()
		return
	var aberta: bool = hud != null and hud.has_method("conversa_aberta") and bool(hud.call("conversa_aberta"))
	_ociosos = 0 if aberta else _ociosos + 1
	if _ociosos >= 2:                  # 2 quadros: a fala acaba e a loja abre no MESMO quadro, mas a ordem dos _process não é garantida
		terminar()
		return
	proteger(_jogador, PRAZO_LOCAL_MS)
	_acompanhar_a_janela(delta)
	_relogio_rede -= delta
	if _relogio_rede <= 0.0:
		_avisar_servidor(true)


func _exit_tree() -> void:
	terminar()
	_soltar_camera_ja()


# ------------------------------------------------------------------ lugar do jogador

## Onde o jogador fica: à frente do NPC (a frente é −Z), ou o primeiro ângulo livre em volta. INF = nenhum lugar serve (não teleporta).
func lugar_do_jogador(alvo: Node3D, jogador: Node3D) -> Vector3:
	var espaco := alvo.get_world_3d().direct_space_state
	var excluir: Array[RID] = _rids(alvo) + _rids(jogador)
	var frente := -alvo.global_basis.z
	frente.y = 0.0
	frente = frente.normalized() if frente.length() > 0.01 else Vector3.FORWARD
	var peito := alvo.global_position + Vector3.UP * 1.0
	for graus in ANGULOS:
		var dir := frente.rotated(Vector3.UP, deg_to_rad(graus))
		var ponto := alvo.global_position + dir * DISTANCIA
		# Nada entre o NPC e o lugar (parede, balcão, grade).
		var q := PhysicsRayQueryParameters3D.create(peito, ponto + Vector3.UP * 1.0)
		q.exclude = excluir
		if not espaco.intersect_ray(q).is_empty():
			continue
		# Chão sob o lugar, perto da altura do NPC (sem cair de píer nem subir em telhado).
		var qc := PhysicsRayQueryParameters3D.create(ponto + Vector3.UP * (DESNIVEL_MAX + 0.5), ponto + Vector3.DOWN * (DESNIVEL_MAX + 0.5))
		qc.exclude = excluir
		var chao := espaco.intersect_ray(qc)
		if chao.is_empty():
			continue
		var y := float((chao["position"] as Vector3).y)
		if absf(y - alvo.global_position.y) > DESNIVEL_MAX:
			continue
		ponto.y = y
		# Corpo do jogador cabe ali (esfera na altura do peito).
		var forma := SphereShape3D.new()
		forma.radius = 0.32
		var qf := PhysicsShapeQueryParameters3D.new()
		qf.shape = forma
		qf.transform = Transform3D(Basis(), ponto + Vector3.UP * 0.95)
		qf.exclude = excluir
		if not espaco.intersect_shape(qf, 1).is_empty():
			continue
		return ponto + Vector3.UP * 0.02
	return Vector3.INF


func _virar_um_para_o_outro() -> void:
	var v := _npc.global_position - _jogador.global_position
	v.y = 0.0
	if v.length() < 0.01:
		return
	var yaw := atan2(-v.x, -v.z)                  # a frente do jogador (e do NPC) é −Z
	var modelo: Variant = _jogador.get("_char_model")
	if modelo is Node3D:
		(modelo as Node3D).rotation.y = yaw
	_jogador.set_meta("frente_forcada", yaw)     # o Player segura o corpo virado enquanto a meta existir
	if "_yaw" in _jogador:
		_jogador.set("_yaw", yaw)                 # ao sair, a câmera do jogador já olha para o NPC
	var locomocao: Variant = _jogador.get("_loco_chao")
	if locomocao is Object and "rumo" in locomocao:
		locomocao.set("rumo", yaw)
	_npc.global_rotation.y = yaw + PI            # o NPC olha de volta


# ------------------------------------------------------------------ câmera

func _ligar_camera() -> void:
	if _camera == null:
		_camera_antes = get_viewport().get_camera_3d()
		_camera = Camera3D.new()
		_camera.name = "CameraDaConversa"
		add_child(_camera)
	var de := _sem_parede(_rids(_npc) + _rids(_jogador))
	var p := plano(_npc.global_position, _altura(_npc), _pes(_jogador), _altura(_jogador))
	_camera.fov = FOV
	_camera.global_position = de
	_camera.look_at(p["para"], Vector3.UP)
	_base = _camera.global_transform
	_desvio = 0.0
	_camera.current = true


## Loja aberta (04/12/2026, visto nas fotos: a janela central cobria o NPC): a câmera gira em torno do próprio eixo vertical até a cabeça
## do NPC cair no meio da MAIOR faixa livre ao lado da janela (pelo retângulo real dela: o dono pode movê-la, ela encolhe em tela pequena).
func _acompanhar_a_janela(delta: float) -> void:
	if _camera == null:
		return
	var alvo := 0.0
	var janela: Control = hud.call("janela_de_loja") if hud != null and hud.has_method("janela_de_loja") and bool(hud.call("loja_aberta")) else null
	if janela != null:
		var tela := get_viewport().get_visible_rect().size
		var r := janela.get_global_transform() * Rect2(Vector2.ZERO, janela.size)
		var rosto := _npc.global_position + Vector3.UP * _altura(_npc) * 0.75
		if not _base_da_janela:
			_base_da_janela = true
			_base = _melhor_base_para_a_janela(tela, r, rosto)
			_desvio = desvio_para_a_janela(_base, _camera.fov, tela, r, rosto)     # corte seco ao abrir a loja (sem varrer a tela)
		alvo = desvio_para_a_janela(_base, _camera.fov, tela, r, rosto)
	elif _base_da_janela:
		_base_da_janela = false
	_desvio = lerpf(_desvio, alvo, 1.0 - exp(-GIRO_POR_S * delta))
	_camera.global_transform = Transform3D(Basis(Vector3.UP, _desvio) * _base.basis, _base.origin)


## Loja aberta: o ombro (direito/esquerdo) em que a cabeça do JOGADOR fica mais longe do rosto do NPC na tela depois do giro —
## visto na foto da parede (04/12/2026): girar para a faixa livre punha a cabeça do jogador bem na frente do NPC.
func _melhor_base_para_a_janela(tela: Vector2, janela: Rect2, rosto: Vector3) -> Transform3D:
	var excluir := _rids(_npc) + _rids(_jogador)
	var cabeca_jog := _pes(_jogador) + Vector3.UP * _altura(_jogador) * 0.92
	var para: Vector3 = plano(_npc.global_position, _altura(_npc), _pes(_jogador), _altura(_jogador))["para"]
	var melhor := _base
	var melhor_sep := -1.0
	for ordem in [[1.0, -1.0], [-1.0, 1.0]]:
		var de := _sem_parede(excluir, ordem)
		if de.is_equal_approx(para):
			continue
		var base := Transform3D(Basis.looking_at(para - de, Vector3.UP), de)
		var giro := desvio_para_a_janela(base, _camera.fov, tela, janela, rosto)
		var final := Transform3D(Basis(Vector3.UP, giro) * base.basis, de)
		var sep := separacao_angular(final, rosto, cabeca_jog)
		if sep > melhor_sep + 0.02:
			melhor_sep = sep
			melhor = base
	return melhor


## Ângulo (rad) entre as direções da câmera `t` para `a` e para `b`; se `b` estiver mais longe que `a`, não tampa: devolve PI.
static func separacao_angular(t: Transform3D, a: Vector3, b: Vector3) -> float:
	var da := a - t.origin
	var db := b - t.origin
	if db.length() >= da.length():
		return PI
	return da.normalized().angle_to(db.normalized())


## Quanto girar (rad, em torno do eixo vertical) a câmera `base` para o `ponto` cair no centro da maior faixa da `tela` fora do retângulo `janela`.
static func desvio_para_a_janela(base: Transform3D, fov_vertical: float, tela: Vector2, janela: Rect2, ponto: Vector3) -> float:
	var esquerda := janela.position.x
	var direita := tela.x - janela.end.x
	if maxf(esquerda, direita) < tela.x * 0.08:
		return 0.0                     # janela ocupa a tela toda: nada a fazer
	var x_alvo := esquerda * 0.5 if esquerda > direita else janela.end.x + direita * 0.5
	var meia_h := tan(deg_to_rad(fov_vertical) * 0.5) * tela.x / maxf(tela.y, 1.0)
	var angulo_alvo := atan((2.0 * x_alvo / tela.x - 1.0) * meia_h)      # + = à direita do centro
	var local := base.affine_inverse() * ponto
	var angulo_agora := atan2(local.x, -local.z)
	return angulo_agora - angulo_alvo  # girar +θ (para a esquerda) leva o ponto para a direita da tela


func _soltar_camera_ja() -> void:
	_soltar_camera = false
	if _camera == null:
		return
	if _camera.current and _camera_antes != null and is_instance_valid(_camera_antes):
		_camera_antes.current = true
	_camera.queue_free()
	_camera = null
	_camera_antes = null


## O enquadramento (puro, testável): câmera atrás do ombro direito do jogador, olhando para a cabeça do NPC puxada um pouco para o jogador
## (os dois no quadro). A altura da câmera é corrigida para a inclinação caber em [INCLINACAO_MIN, INCLINACAO_MAX].
static func plano(npc_pos: Vector3, npc_altura: float, jog_pos: Vector3, jog_altura: float, lado := 1.0) -> Dictionary:
	var f := jog_pos - npc_pos                   # do NPC para o jogador
	f.y = 0.0
	f = f.normalized() if f.length() > 0.01 else Vector3.BACK
	var direita := Vector3.UP.cross(f).normalized() * lado
	var cabeca_npc := npc_pos + Vector3.UP * npc_altura * 0.92
	var cabeca_jog := jog_pos + Vector3.UP * jog_altura * 0.92
	var para := cabeca_npc.lerp(cabeca_jog, 0.22)
	var de := jog_pos + f * ATRAS_DO_JOGADOR + direita * AO_LADO + Vector3.UP * jog_altura * 1.12
	var horiz := Vector2(para.x - de.x, para.z - de.z).length()
	var incl := rad_to_deg(atan2(para.y - de.y, horiz))
	var corrigida := clampf(incl, INCLINACAO_MIN, INCLINACAO_MAX)
	if not is_equal_approx(incl, corrigida):
		de.y = para.y - tan(deg_to_rad(corrigida)) * horiz
	return {"de": de, "para": para}


static func inclinacao(de: Vector3, para: Vector3) -> float:
	return rad_to_deg(atan2(para.y - de.y, Vector2(para.x - de.x, para.z - de.z).length()))


## Parede entre os dois e a câmera: tenta o ombro direito, depois o esquerdo (os raios saem da cabeça do NPC E da do jogador);
## sem saída, puxa a câmera do ombro direito para antes da primeira parede (nunca mais perto que PERTO_MINIMO da cabeça do jogador).
func _sem_parede(excluir: Array[RID], lados: Array = [1.0, -1.0]) -> Vector3:
	var espaco := _npc.get_world_3d().direct_space_state
	var cabeca_npc := _npc.global_position + Vector3.UP * _altura(_npc) * 0.92
	var cabeca_jog := _pes(_jogador) + Vector3.UP * _altura(_jogador) * 0.92
	var primeiro := Vector3.INF
	for lado in lados:
		var de: Vector3 = plano(_npc.global_position, _altura(_npc), _pes(_jogador), _altura(_jogador), lado)["de"]
		if primeiro == Vector3.INF:
			primeiro = de
		if _livre(espaco, cabeca_npc, de, excluir) and _livre(espaco, cabeca_jog, de, excluir):
			return de
	# Sem ombro livre: gira a câmera num arco em volta do ponto entre os dois (mesma distância e altura) — o rosto do NPC continua no quadro.
	var meio := (cabeca_npc + cabeca_jog) * 0.5
	for graus in [25.0, -25.0, 50.0, -50.0, 75.0, -75.0]:
		var giro := (primeiro - meio).rotated(Vector3.UP, deg_to_rad(graus))
		var tentativa := meio + giro
		if _livre(espaco, cabeca_npc, tentativa, excluir) and _livre(espaco, cabeca_jog, tentativa, excluir):
			return tentativa
	# Nenhum ângulo livre: aproxima ao longo da linha cabeça do jogador → câmera até antes da parede.
	var dir := (primeiro - cabeca_jog).normalized()
	var longe := cabeca_jog.distance_to(primeiro)
	var passo := longe
	while passo > PERTO_MINIMO:
		passo -= 0.15
		var tentativa := cabeca_jog + dir * passo
		if _livre(espaco, cabeca_npc, tentativa, excluir) and _livre(espaco, cabeca_jog, tentativa, excluir):
			return tentativa
	return cabeca_jog + dir * PERTO_MINIMO


static func _livre(espaco: PhysicsDirectSpaceState3D, de: Vector3, ate: Vector3, excluir: Array[RID]) -> bool:
	var q := PhysicsRayQueryParameters3D.create(de, ate)
	q.exclude = excluir
	return espaco.intersect_ray(q).is_empty()


## Pés de quem conversa: a origem do NPC já é o pé; a do Player fica ACIMA dos pés (o colisor sobe com a escala: `Player._aplicar_escala`).
static func _pes(no: Node3D) -> Vector3:
	return no.global_position - Vector3.UP * _meia_altura(no)


## Da origem até a sola (m). Player: metade da cápsula menos o quanto ela foi erguida (hoje sempre COLISOR_BASE.y / 2 = 0,8).
static func _meia_altura(no: Node3D) -> float:
	var col: Variant = no.get("_colisor")
	if col is CollisionShape3D and is_instance_valid(col):
		var forma := (col as CollisionShape3D).shape
		var alt := 0.0
		if forma is CapsuleShape3D:
			alt = (forma as CapsuleShape3D).height
		elif forma is BoxShape3D:
			alt = (forma as BoxShape3D).size.y
		return maxf(alt * 0.5 - (col as CollisionShape3D).position.y, 0.0)
	return 0.0


## Altura do corpo (m) acima dos pés.
static func _altura_do_corpo(no: Node3D) -> float:
	var col: Variant = no.get("_colisor")
	if col is CollisionShape3D and is_instance_valid(col):
		var forma := (col as CollisionShape3D).shape
		if forma is CapsuleShape3D:
			return (forma as CapsuleShape3D).height
		if forma is BoxShape3D:
			return (forma as BoxShape3D).size.y
	return 1.75


static func _altura(no: Node3D) -> float:
	if no.has_method("altura_da_cabeca"):
		return float(no.call("altura_da_cabeca"))
	return _altura_do_corpo(no)


## O corpo e os corpos-filhos (o Player tem a `HurtboxDeCombate`, um StaticBody3D que os raios veriam como parede).
static func _rids(no: Node) -> Array[RID]:
	var saida: Array[RID] = []
	if no is CollisionObject3D:
		saida.append((no as CollisionObject3D).get_rid())
	for filho in no.find_children("*", "CollisionObject3D", true, false):
		saida.append((filho as CollisionObject3D).get_rid())
	return saida


# ------------------------------------------------------------------ imortalidade

## O jogador não toma dano até `agora + prazo_ms`, enquanto não sair SAIR_DO_LUGAR do lugar onde a conversa o pôs.
static func proteger(jogador: Node3D, prazo_ms: int) -> void:
	var onde: Vector3 = jogador.global_position
	if jogador.has_meta(META):
		onde = (jogador.get_meta(META) as Dictionary).get("onde", onde)
	jogador.set_meta(META, {"ate": Time.get_ticks_msec() + prazo_ms, "onde": onde})


static func soltar(jogador: Node) -> void:
	if jogador.has_meta(META):
		jogador.remove_meta(META)


## Chamado por `Player.take_damage`: true = o golpe some (sem dano e sem empurrão).
static func protegido(jogador: Node3D) -> bool:
	if not jogador.has_meta(META):
		return false
	var m: Dictionary = jogador.get_meta(META)
	if Time.get_ticks_msec() > int(m.get("ate", 0)) or jogador.global_position.distance_to(m.get("onde", jogador.global_position)) > SAIR_DO_LUGAR:
		jogador.remove_meta(META)
		return false
	return true


func _avisar_servidor(conversando: bool) -> void:
	_relogio_rede = RENOVAR_REDE
	var mp := multiplayer
	if mp == null or not mp.has_multiplayer_peer() or mp.is_server():
		return                         # sozinho ou anfitrião: a cópia local É a do servidor
	var flow := get_node_or_null("/root/GameFlow")
	if flow != null and flow.has_method("_conversa_na_historia"):
		flow.rpc_id(1, "_conversa_na_historia", conversando)


## Lado do SERVIDOR (convidado pediu): só protege com um NPC vivo por perto; prazo curto, renovado pelo convidado.
static func pedido_do_convidado(jogador: Node3D, conversando: bool) -> bool:
	if jogador == null:
		return false
	if not conversando:
		soltar(jogador)
		return true
	for n in jogador.get_tree().get_nodes_in_group("npc"):
		if n is Node3D and (n as Node3D).global_position.distance_to(jogador.global_position) <= ALCANCE_DO_SERVIDOR:
			proteger(jogador, PRAZO_REDE_MS)
			return true
	return false
