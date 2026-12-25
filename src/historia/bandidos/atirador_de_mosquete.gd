class_name AtiradorDeMosquete
extends Node
# ============================================================================
#  ATIRADOR DE MOSQUETE (26/11/2026, pedido do dono: mosquete personalizado para os bandidos, com tempo de recarga e animação de recarga).
#  Filho de um `PersonagemMinePiece` cujo corpo é um dos bandidos atiradores (`VariantesDeHumanoide.ATIRADORES`: `bandit_m3`, `bandit_f2`).
#  Ciclo: PRONTO → MIRANDO (`MIRAR_S`, braços erguidos) → TIRO (bala de `DamageZone`, coice) → RECARREGANDO (`AnimacaoDoMosquete`, `RECARGA_S`) → PRONTO.
#  Entre dois tiros passam `INTERVALO` s (mira + recarga). Mantém distância: recua de perto, avança de longe (`dirige`, chamado pelo cérebro).
#  Números são ESCOLHA minha (o dono não deu): 12 de dano como o aliado atirador; recarga LONGA de propósito — o mosquete é de um tiro só,
#  quem se aproxima ganha o duelo. GATILHO: ajustar no playtest (`DANO`, `RECARGA_S`).
# ============================================================================
enum Estado { PRONTO, MIRANDO, RECARREGANDO }

const ALCANCE := 42.0
const DISTANCIA_IDEAL := Vector2(10.0, 26.0)
const MIRAR_S := 1.1                   # tempo para ler o laser e sair da frente
const TRAVA_S := 0.3                   # no fim da mira o laser trava: dá para esquivar
const BOCA_LOCAL := Vector3(0.0, 0.06, -1.05)      # a boca do cano no modelo do mosquete
const RECARGA_S := AnimacaoDoMosquete.DURACAO_DA_RECARGA
const INTERVALO := MIRAR_S + RECARGA_S
const DANO := 5.0      # 18/12/2026: ~20 dos 100 de vida com o tiro cheio (nível 60); ~7 no nível 1
const VELOCIDADE_DA_BALA := 85.0
const RAIO_DA_BALA := 0.2

var corpo: PersonagemMinePiece
var estado := Estado.PRONTO
var disparos := 0
var segurar := false                   # a `Formacao` segura a mira até o atirador chegar ao lugar dele
var ultimo_projetil: Node = null
var _t := 0.0
var _clipes_ok := false
var _arma: Node3D
var _mao: Node3D
var _laser: MeshInstance3D
var _mira := Vector3.ZERO             # o ponto em que o laser aponta (e para onde a bala vai)
## CO-OP (23/12/2026): o convidado pode ser o alvo, então vê o laser antes do tiro. O anfitrião manda começo, trava e fim (confiáveis) e a mira a
## cada MIRA_S (não confiável); lá o mesmo nó só desenha (`so_visual`: sem alvo, sem bala, sem dano).
enum Mira { COMECOU, SEGUE, TRAVOU, ATIROU, PAROU }
const MIRA_S := 0.1
var so_visual := false
var _mandada := Mira.PAROU             # anfitrião: a última fase mandada
var _mira_t := 0.0
var _mira_vista := Vector3.ZERO        # convidado: o último ponto recebido


func _ready() -> void:
	corpo = get_parent() as PersonagemMinePiece
	if corpo != null:
		_clipes_ok = AnimacaoDoMosquete.instalar(corpo.player_de_animacao())
		_trocar_o_mosquete()


## Remaster (17/12/2026): o mosquete de caixas do corpo dá lugar ao modelo novo, no mesmo osso (as animações de mira e recarga seguem valendo).
func _trocar_o_mosquete() -> void:
	var cena := ItensDoRemaster.cena("mosquete")
	var mao := corpo.find_child("itemMainHand", true, false) as Node3D
	if cena == null or mao == null:
		return
	if mao is MeshInstance3D:
		(mao as MeshInstance3D).mesh = null
	for filho in mao.find_children("*", "MeshInstance3D", true, false):
		(filho as MeshInstance3D).visible = false
	var novo := cena.instantiate() as Node3D
	novo.name = "MosqueteDoRemaster"
	mao.add_child(novo)
	novo.top_level = true                  # a orientação é do código: o punho fica na mão e o cano aponta para a mira
	_arma = novo
	_mao = mao


func pronto() -> bool:
	return estado == Estado.PRONTO


## Segundos que faltam para o mosquete poder atirar de novo (0 = pronto para mirar).
func recarga_restante() -> float:
	return 0.0 if estado == Estado.PRONTO else (MIRAR_S - _t if estado == Estado.MIRANDO else 0.0) + (RECARGA_S - _t if estado == Estado.RECARREGANDO else RECARGA_S)


## O cérebro chama a cada decisão de andar: true = este nó anda por ele neste quadro.
func dirige(alvo: Node3D) -> bool:
	if corpo == null or alvo == null or not is_instance_valid(alvo):
		return false
	var para := alvo.global_position - corpo.global_position
	para.y = 0.0
	var d := para.length()
	if d > ALCANCE:
		return false
	var dir := para / maxf(d, 0.001)
	if estado == Estado.MIRANDO:
		corpo.andar(Vector3.ZERO)               # mira parado
	elif d < DISTANCIA_IDEAL.x:
		corpo.andar(-dir * corpo.velocidade_de_andar() * 0.8)
	elif d > DISTANCIA_IDEAL.y:
		corpo.andar(dir * corpo.velocidade_de_andar())
	else:
		corpo.andar(Vector3.ZERO)
	corpo.encarar(alvo.global_position)
	return true


func _alvo() -> Node3D:
	return corpo.cerebro.alvo if corpo != null and corpo.cerebro != null else null


## Anfitrião: conta ao convidado o que mudou desde o quadro anterior (um lugar só: a mira pode parar por morte, prisão, paralisia ou alvo longe).
func _contar_ao_convidado(delta: float) -> void:
	var fase := _mandada
	if estado != Estado.MIRANDO:
		if _mandada == Mira.PAROU:
			return
		fase = Mira.ATIROU if estado == Estado.RECARREGANDO else Mira.PAROU
	elif _mandada == Mira.PAROU:
		fase = Mira.COMECOU
	elif _t >= MIRAR_S - TRAVA_S:
		fase = Mira.TRAVOU
	else:
		_mira_t += delta
		if _mira_t < MIRA_S:
			return
		fase = Mira.SEGUE
	if fase == _mandada and fase == Mira.TRAVOU:
		return
	_mira_t = 0.0
	EspelhoDeEntidades.difundir_mira(corpo, fase, _mira)
	_mandada = Mira.PAROU if fase == Mira.ATIROU else fase


## Convidado: a fase que chegou. Um SEGUE atrasado não reacende o laser nem mexe na mira travada.
func ver_mira(fase: int, ponto: Vector3) -> void:
	match fase:
		Mira.COMECOU:
			estado = Estado.MIRANDO
			_t = 0.0
			_mira = ponto
			_mira_vista = ponto
			_mandada = fase
		Mira.SEGUE:
			if estado == Estado.MIRANDO and _mandada != Mira.TRAVOU:
				_mira_vista = ponto
		Mira.TRAVOU:
			_mira = ponto
			_mira_vista = ponto
			_mandada = fase
		Mira.ATIROU:
			estado = Estado.RECARREGANDO
			_t = 0.0
		Mira.PAROU:
			estado = Estado.PRONTO


func _passo_visual(delta: float) -> void:
	_t += delta
	if estado == Estado.MIRANDO:
		_mira = _mira.lerp(_mira_vista, clampf(delta * 14.0, 0.0, 1.0))
		if _t > MIRAR_S * 3.0:                  # o fim não chegou (anfitrião caiu): o laser não fica preso
			estado = Estado.PRONTO
	elif estado == Estado.RECARREGANDO and _t >= RECARGA_S:
		estado = Estado.PRONTO


func _physics_process(delta: float) -> void:
	if so_visual:
		_passo_visual(delta)
		return
	_contar_ao_convidado(delta)
	if corpo == null or not corpo.vivo() or corpo.esta_caido():
		if estado == Estado.MIRANDO:
			estado = Estado.PRONTO
		_t = 0.0 if estado != Estado.RECARREGANDO else _t
		return
	if PresoNoCombo.preso(corpo) or ReacaoDeGolpe.paralisado(corpo) or bool(corpo.get_meta("is_frozen", false)) or corpo.interrompido():      # preso não mira nem atira
		if estado == Estado.MIRANDO:
			estado = Estado.PRONTO
			_t = 0.0
		return
	match estado:
		Estado.PRONTO:
			var alvo := _alvo()
			if not segurar and alvo != null and is_instance_valid(alvo) and _distancia(alvo) <= ALCANCE and _linha_livre(alvo):
				estado = Estado.MIRANDO
				_t = 0.0
				_mira = _peito(alvo)
				if _clipes_ok:
					corpo.tocar_clipe(AnimacaoDoMosquete.MIRAR, MIRAR_S + 0.2)
		Estado.MIRANDO:
			_t += delta
			var alvo := _alvo()
			if alvo == null or not is_instance_valid(alvo) or _distancia(alvo) > ALCANCE:
				estado = Estado.PRONTO
				return
			if _t < MIRAR_S - TRAVA_S:
				_mira = _peito(alvo)
			if _t >= MIRAR_S:
				if _linha_livre(alvo):
					disparar(alvo)
				estado = Estado.RECARREGANDO
				_t = 0.0
				if _clipes_ok:
					corpo.tocar_clipe(AnimacaoDoMosquete.RECARREGAR, RECARGA_S)
		Estado.RECARREGANDO:
			_t += delta
			if _t >= RECARGA_S:
				estado = Estado.PRONTO
				_t = 0.0


## A cada quadro (depois da animação): o rifle na mão, apontado; o laser enquanto mira.
func _process(_delta: float) -> void:
	if so_visual:
		var cam := corpo.get_viewport().get_camera_3d()
		if cam != null and estado != Estado.MIRANDO and cam.global_position.distance_squared_to(corpo.global_position) > VidaDoNpc.LONGE * VidaDoNpc.LONGE:
			return                              # longe só importa o laser
	_apontar_a_arma()
	_desenhar_o_laser()


func _direcao_do_cano() -> Vector3:
	var frente := -corpo.global_transform.basis.z.normalized()
	match estado:
		Estado.MIRANDO:
			return (_mira - _mao.global_position).normalized()
		Estado.RECARREGANDO:
			return (frente * 0.35 + Vector3.UP * 0.9).normalized()      # cano para cima, carregando pela boca
		_:
			return (frente * 0.85 - Vector3.UP * 0.4 - corpo.global_transform.basis.x.normalized() * 0.3).normalized()      # cruzado, para baixo


func _apontar_a_arma() -> void:
	if not is_instance_valid(_arma) or not is_instance_valid(_mao) or not _arma.is_inside_tree():
		return
	var dir := _direcao_do_cano()
	var cima := Vector3.UP if absf(dir.y) < 0.98 else corpo.global_transform.basis.z
	var tamanho := _mao.global_basis.get_scale()
	_arma.global_transform = Transform3D(Basis.looking_at(dir, cima).scaled_local(tamanho), _mao.global_position)
	if estado != Estado.RECARREGANDO:              # na recarga a mão esquerda faz o serviço (clipe)
		_apoiar_a_mao_esquerda(dir)


## Gira o braço esquerdo (depois da animação) até a mão encostar no cano: escolhe, ao longo dele, o ponto que o braço alcança.
func _apoiar_a_mao_esquerda(dir: Vector3) -> void:
	var braco := corpo.find_child("left_arm", true, false) as Node3D
	var palma := corpo.find_child("itemOffHand", true, false) as Node3D
	if braco == null or palma == null:
		return
	var ombro := braco.global_position
	var atual := palma.global_position - ombro
	var alcance := atual.length()
	var apoio := _arma.global_position
	var erro := INF
	for i in 13:
		var ponto := _arma.global_position + dir * (0.05 + 0.05 * i)
		var e := absf(ombro.distance_to(ponto) - alcance)
		if e < erro:
			erro = e
			apoio = ponto
	var querer := apoio - ombro
	if atual.length_squared() < 0.0001 or querer.length_squared() < 0.0001:
		return
	var giro := Quaternion(atual.normalized(), querer.normalized())
	braco.global_basis = Basis(giro) * braco.global_basis


## A boca do cano no mundo (sem a arma nova: um ponto à frente do peito).
func ponta_do_cano() -> Vector3:
	return _arma.global_transform * BOCA_LOCAL if is_instance_valid(_arma) and _arma.is_inside_tree() else boca()


func _desenhar_o_laser() -> void:
	var ligado := estado == Estado.MIRANDO and corpo != null and corpo.vivo() and corpo.is_inside_tree()
	if not ligado:
		if is_instance_valid(_laser):
			_laser.visible = false
		return
	if _laser == null:
		_laser = MeshInstance3D.new()
		var caixa := BoxMesh.new()
		caixa.size = Vector3(0.025, 0.025, 1.0)
		_laser.mesh = caixa
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color = Color(1.0, 0.05, 0.05, 0.85)
		mat.emission_enabled = true
		mat.emission = Color(1.0, 0.0, 0.0)
		mat.emission_energy_multiplier = 2.0
		_laser.material_override = mat
		_laser.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_laser.top_level = true
		add_child(_laser)
	var de := ponta_do_cano()
	var dir := (_mira - de).normalized()
	var ate := de + dir * ALCANCE
	var q := PhysicsRayQueryParameters3D.create(de, ate, 1, [corpo.get_rid()])
	var r := corpo.get_world_3d().direct_space_state.intersect_ray(q)
	if not r.is_empty():
		ate = r["position"]
	var comprimento := maxf(de.distance_to(ate), 0.05)
	var cima := Vector3.UP if absf(dir.y) < 0.98 else Vector3.RIGHT
	_laser.global_transform = Transform3D(Basis.looking_at(dir, cima).scaled_local(Vector3(1.0, 1.0, comprimento)), (de + ate) * 0.5)
	_laser.visible = true


func _distancia(alvo: Node3D) -> float:
	return corpo.global_position.distance_to(alvo.global_position)


func _peito(alvo: Node3D) -> Vector3:
	return alvo.call("centro_do_corpo") if alvo.has_method("centro_do_corpo") else alvo.global_position + Vector3.UP * 1.0


func boca() -> Vector3:
	var frente := -corpo.global_transform.basis.z
	return corpo.global_position + Vector3.UP * corpo.altura_base * 0.72 + frente * 0.9


func _linha_livre(alvo: Node3D) -> bool:
	if not corpo.is_inside_tree():
		return false
	var q := PhysicsRayQueryParameters3D.create(boca(), _peito(alvo), 1, [corpo.get_rid()])
	var r := corpo.get_world_3d().direct_space_state.intersect_ray(q)
	return r.is_empty() or r["collider"] is CharacterBody3D or r["collider"] is Area3D


func disparar(alvo: Node3D) -> Node:
	var origem := boca()
	var dir := ((_mira if estado == Estado.MIRANDO else _peito(alvo)) - origem).normalized()
	var mundo := corpo.get_parent()
	var zona := DamageZone.new()
	mundo.add_child(zona)
	zona.global_position = origem
	zona.look_at(origem + dir, Vector3.UP if absf(dir.y) < 0.99 else Vector3.RIGHT)
	zona.setup(DANO * preload("res://src/historia/status_do_jogador.gd").fator_de_tiro(preload("res://src/ui/barras_de_criaturas.gd").nivel_de(corpo)), 5.0, dir * VELOCIDADE_DA_BALA, ALCANCE / VELOCIDADE_DA_BALA + 0.3, corpo, RAIO_DA_BALA)
	zona.is_projectile = true
	zona.feedback_global = false
	# Sem fogo amigo: o bando (todo o grupo "enemy") atravessa a bala.
	zona._hit[corpo] = true
	for e in get_tree().get_nodes_in_group("enemy"):
		zona._hit[e] = true
	zona.add_child(_rastro())
	_clarao(mundo, origem)
	var som := get_node_or_null("/root/AudioFX")
	if som != null and som.has_method("pistol"):
		som.call("pistol", mundo, origem, 1.0)
	disparos += 1
	ultimo_projetil = zona
	return zona


func _rastro() -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var caixa := BoxMesh.new()
	caixa.size = Vector3(0.06, 0.06, 1.3)
	m.mesh = caixa
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.85, 0.5)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.7, 0.3)
	mat.emission_energy_multiplier = 3.0
	m.material_override = mat
	m.position.z = 0.65
	return m


func _clarao(mundo: Node, origem: Vector3) -> void:
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.75, 0.35)
	luz.light_energy = 3.0
	luz.omni_range = 5.0
	mundo.add_child(luz)
	luz.global_position = origem
	var t := luz.create_tween()
	t.tween_property(luz, "light_energy", 0.0, 0.1)
	t.tween_callback(luz.queue_free)
