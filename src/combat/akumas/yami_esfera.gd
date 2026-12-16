class_name YamiEsfera
extends Node3D
const CapturaYami := preload("res://src/combat/akumas/yami_captura.gd")
# ============================================================================
#  YAMI X — ESFERA NEGRA EM 3 ETAPAS (09/12/2026, pedido do dono)
#    CARGA  a esfera nasce na palma (braço à frente), cresce enquanto a tecla é segurada (máx. `carga_max` s). Ela ganha gravidade: o inimigo mais próximo em
#           `atracao_blocos` blocos é sugado (sem IA, sem mover, sem atacar) e o usuário fica imune; todo golpe que o atingiria é recusado pela imunidade
#           (`YamiImunidade`), espaguetificado para dentro da esfera e somado a `absorvido`. A câmera do dono segue a esfera (inimigo "dentro" dela).
#    VOO    soltar dispara; o inimigo preso vai junto.
#    FIM    no impacto/fim da vida tudo é liberado: dano do golpe + o absorvido, em área, e o inimigo solto pelo estouro.
#  Servidor (`com_dano`): imunidade, captura, dano. Os outros peers recebem os eventos (`AkumaNativa`) e desenham o mesmo, sem dano.
#  Kairoseki (metal futuro): a imunidade o ignora (ver `YamiImunidade.bloqueia`); anular/cancelar a esfera fica para quando o metal existir.
# ============================================================================

enum Estado { CARGA, VOO, FIM }

var dono: Node3D
var com_dano := true
var g: Dictionary = {}
var nativa: Node                      # AkumaNativa que a criou (envia o evento "absorver" aos outros peers)
var estado := Estado.CARGA
var t_carga := 0.0
var absorvido := 0.0
var alvo: Node3D
var _captura: Node
var _campo := 0
var _c1 := Color.WHITE
var _c2 := Color.BLACK
var _raio_visual: Node3D
var _vel := Vector3.ZERO
var _vida := 0.0
var _t := 0.0
var _busca := 0.0
var _fios := 0
var _fim_em := 0.0
var _dentro := false
var _prisao: YamiPrisao                # o jogador preso, no cliente que o comanda (D2)
var _preso_avisado := false
var _anel: MeshInstance3D              # anel violeta separado da esfera (referência do Codex, art_src/references/akuma_remake_codex/yami/yami_0912_esfera_negra_x.png)


static func criar(quem: Node3D, dano: bool, nativa_dono: Node) -> YamiEsfera:
	var e := YamiEsfera.new()
	e.dono = quem
	e.com_dano = dano
	e.nativa = nativa_dono
	quem.get_tree().current_scene.add_child(e)
	return e


func _ready() -> void:
	g = AkumaRegras.golpe("yami_yami", "X")
	var cores := AkumaRegras.cores("yami_yami")
	_c1 = cores[0]
	_c2 = cores[1]
	_campo = get_instance_id()
	_raio_visual = Node3D.new()
	add_child(_raio_visual)
	AkumaVisual.esfera_negra(_raio_visual, float(g.raio), _c1)
	AkumaVisual.nuvem(_raio_visual, float(g.raio) * 1.6, _c1, 28, true, 0.5, 0.14)
	_anel = AkumaVisual.disco(_raio_visual, float(g.raio) * 1.9, _c1, _c2, 2.6, 2.0, 0.62)
	_anel.rotation_degrees = Vector3(72.0, 0.0, 18.0)
	_raio_visual.scale = Vector3.ONE * 0.3
	global_position = _palma()
	AkumaVisual.som(get_tree(), "whoosh", global_position, 0.5)
	if com_dano:
		YamiImunidade.ligar(dono, "x")
		YamiImunidade.registrar_absorvedor(dono, self)
	var cam: Variant = dono.get("_camera")          # sem tipo `CameraRig`: tipar puxa o ScreenFX (autoload) para a compilação dos testes em --script
	if dono.get("_is_authority") == true and cam != null:
		cam.seguir_foco(self)


## A palma da mão direita: à frente e um pouco à direita do peito, na direção da mira horizontal.
func _palma() -> Vector3:
	var frente := Vector3.FORWARD
	if dono.get("_is_authority") == true and is_instance_valid(dono.get("_cam")):
		frente = -(dono.get("_cam") as Camera3D).global_basis.z
	elif dono.get("net_facing") != null:
		frente = RosaDosVentos.frente(dono.get("net_facing"))
	frente.y = 0.0
	frente = frente.normalized() if frente.length_squared() > 0.0001 else -dono.global_basis.z
	var direita := frente.cross(Vector3.UP)
	return dono.global_position + Vector3.UP * 1.45 + frente * 1.0 + direita * 0.3


func _physics_process(dt: float) -> void:
	if not is_instance_valid(dono):
		queue_free()
		return
	_t += dt
	if is_instance_valid(_anel) and estado != Estado.FIM:
		AkumaVisual.girar(_anel, _t * 2.2)
	match estado:
		Estado.CARGA: _passo_carga(dt)
		Estado.VOO: _passo_voo(dt)
		Estado.FIM:
			if _t >= _fim_em:
				queue_free()


func pronta_para_soltar() -> bool:
	return estado == Estado.CARGA and t_carga >= float(g.carga_max)


# ------------------------------------------------------------------------------------------------ CARGA
func _passo_carga(dt: float) -> void:
	t_carga += dt
	global_position = _palma()
	var k := clampf(t_carga / float(g.carga_max), 0.0, 1.0)
	_raio_visual.scale = Vector3.ONE * lerpf(0.3, 1.0, k)
	if com_dano:
		_passo_atracao(dt)


func _passo_atracao(dt: float) -> void:
	if not is_instance_valid(alvo):
		alvo = null
		_busca -= dt
		if _busca <= 0.0:
			_busca = 0.3
			_escolher_alvo()
	if alvo == null:
		return
	if alvo.is_in_group("player"):
		_prender_jogador()                 # jogador inimigo: o cliente DELE o leva até a esfera (o servidor não move corpo remoto)
		return
	_captura = CapturaYami.tomar(alvo, dono, _campo)
	if _captura == null:
		return
	_captura.puxar_para(global_position, float(g.atracao_vel), dt)
	if not _dentro and AlvosDeGolpe.centro(alvo).distance_to(global_position) < 1.6:
		_dentro = true
		_esconder_alvo(true)


func _escolher_alvo() -> void:
	var alcance := float(g.atracao_blocos) * GradeVoxel.BLOCO
	var melhor: Node3D = null
	var d_melhor := INF
	for a in AkumaAcerto.alvos(get_tree(), dono):
		var d := a.global_position.distance_to(global_position)
		if d <= alcance and d < d_melhor:
			d_melhor = d
			melhor = a
	alvo = melhor


## D2 (09/12/2026): jogador inimigo atraído. Servidor: imunidade durante a atração ("não leva dano", decisão do dono) + avisa os peers; cada peer prende o corpo
## que ele mesmo comanda (`prender_local`). Os outros mortos seguem pelo `CapturaYami`.
func _prender_jogador() -> void:
	if _preso_avisado or not is_instance_valid(alvo):
		return
	_preso_avisado = true
	YamiImunidade.ligar(alvo, "preso")
	var autoridade: int = alvo.get_multiplayer_authority()
	prender_local(autoridade)
	if is_instance_valid(nativa):
		nativa.controlador.mostrar_akuma("preso", {"autoridade": autoridade})


## Em CADA peer: se o jogador que ESTE peer comanda é o `autoridade`, prende-o na esfera.
func prender_local(autoridade: int) -> void:
	for p in get_tree().get_nodes_in_group("player"):
		if p != dono and p is Player and p.get("_is_authority") == true and p.get_multiplayer_authority() == autoridade:
			if is_instance_valid(_prisao):
				_prisao.cancelar()
			_prisao = YamiPrisao.prender(p as Player, self)


func soltar_prisao_local() -> void:
	if is_instance_valid(_prisao):
		_prisao.cancelar()
	_prisao = null


func _desprender_jogador(com_impulso: Vector3) -> void:
	if alvo != null and is_instance_valid(alvo) and alvo.is_in_group("player"):
		YamiImunidade.desligar(alvo, "preso")
		if com_impulso != Vector3.ZERO and alvo.has_method("receber_arremesso"):
			alvo.receber_arremesso(com_impulso)
	soltar_prisao_local()
	if _preso_avisado and is_instance_valid(nativa):
		nativa.controlador.mostrar_akuma("preso_fim", {})
	_preso_avisado = false


## O inimigo some dentro da esfera (visual do corpo oculto); volta ao ser liberado.
func _esconder_alvo(sim: bool) -> void:
	if not is_instance_valid(alvo) or alvo.is_in_group("player"):
		return
	var visual: Variant = alvo.get("_char_model")
	if visual == null:
		visual = alvo.get("_visual")
	if visual is Node3D and is_instance_valid(visual):
		(visual as Node3D).visible = not sim


## Chamado por `YamiImunidade.bloqueia` no servidor: o golpe recusado engrossa a esfera.
func absorver(dano: float, origem: Vector3) -> void:
	absorvido = minf(absorvido + maxf(dano, 0.0), float(g.absorve_max))
	if origem != Vector3.ZERO:
		fio(origem)
		if is_instance_valid(nativa):
			nativa.controlador.mostrar_akuma("absorver", {"origem": origem})


## Espaguetificação do ataque: uma risca luminosa que se estica da origem do golpe até o núcleo e some. Teto de fios vivos para não pesar.
func fio(origem: Vector3) -> void:
	if _fios >= 10 or estado == Estado.FIM:
		return
	_fios += 1
	var m := MeshInstance3D.new()
	var caixa := BoxMesh.new()
	caixa.size = Vector3(0.06, 0.06, 1.0)
	m.mesh = caixa
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = _c1
	mat.emission_enabled = true
	mat.emission = _c1
	mat.emission_energy_multiplier = 3.0
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.top_level = true
	add_child(m)
	m.global_position = origem
	if origem.distance_to(global_position) > 0.1:
		m.look_at(global_position, Vector3.UP)
	var dist := origem.distance_to(global_position)
	m.scale = Vector3(1.0, 1.0, maxf(dist, 1.0))
	var tw := m.create_tween().set_parallel(true)
	tw.tween_property(m, "scale", Vector3(0.05, 0.05, 0.05), 0.35).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	tw.tween_property(m, "global_position", global_position, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(func() -> void:
		_fios -= 1
		m.queue_free())


# ------------------------------------------------------------------------------------------------ VOO
func lancar(direcao: Vector3, ponto: Vector3) -> void:
	if estado != Estado.CARGA:
		return
	estado = Estado.VOO
	_t = 0.0
	_vida = float(g.vida)
	var base := direcao.normalized() if direcao.length_squared() > 0.001 else -dono.global_basis.z
	if ponto != Vector3.ZERO and ponto.distance_to(global_position) > 2.0:
		base = (ponto - global_position).normalized()
	_vel = base * float(g.velocidade)
	if com_dano:
		YamiImunidade.desligar(dono, "x")                          # a imunidade acaba no disparo
	AkumaVisual.som(get_tree(), "cannon", global_position, 0.5)
	AkumaNativa.tremer_de(dono, 0.3, 0.3)


func _passo_voo(dt: float) -> void:
	var de := global_position
	global_position += _vel * dt
	_vida -= dt
	if com_dano and is_instance_valid(_captura) and is_instance_valid(alvo):
		_captura.puxar_para(global_position, 200.0, dt)        # o inimigo vai dentro
	var q := PhysicsRayQueryParameters3D.create(de, global_position, 1)
	if dono is CollisionObject3D:
		q.exclude = [dono.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	var bateu := not hit.is_empty()
	if bateu:
		global_position = hit.position
	elif com_dano:
		for a in AkumaAcerto.perto(get_tree(), dono, global_position, float(g.raio)):
			if a != alvo:
				bateu = true
				break
	if bateu or _vida <= 0.0:
		_explodir()


func _explodir() -> void:
	estado = Estado.FIM
	_fim_em = _t + 0.9
	var onde := global_position
	var raio := float(g.explosao) * (1.0 + clampf(absorvido / maxf(float(g.absorve_max), 1.0), 0.0, 1.0) * 0.5)    # a carga absorvida alarga o estouro
	_raio_visual.visible = false
	AkumaVisual.estouro(get_tree(), onde, _c1, _c2, raio * 0.5, 48, 6.0 + raio)
	AkumaVisual.onda(get_tree(), onde, raio * 1.2, _c1, _c2, 0.6)
	AkumaVisual.som(get_tree(), "impact", onde, 0.5)
	AkumaNativa.tremer_de(dono, 0.8, 0.7)
	if com_dano:
		var total := float(g.dano) + absorvido
		_esconder_alvo(false)
		if alvo != null and is_instance_valid(alvo) and alvo.is_in_group("player"):
			YamiImunidade.desligar(alvo, "preso")          # a imunidade vale só durante a atração: o estouro o fere
		for a in AkumaAcerto.perto(get_tree(), dono, onde, raio):
			AkumaAcerto.ferir(dono, a, total, onde, Vector3.ZERO, 0.6)
		_liberar_captura(onde)
	_soltar_camera()


func _liberar_captura(onde: Vector3) -> void:
	if alvo != null and is_instance_valid(alvo):
		var dir := alvo.global_position - onde
		dir.y = 0.0
		dir = dir.normalized() if dir.length_squared() > 0.01 else Vector3.FORWARD
		if alvo.is_in_group("player"):
			_desprender_jogador(dir * 8.0 + Vector3.UP * 5.0)
		else:
			CapturaYami.soltar(alvo.get_instance_id(), _campo, dir * 8.0 + Vector3.UP * 5.0)
	alvo = null
	_captura = null


func _soltar_camera() -> void:
	var cam: Variant = dono.get("_camera")
	if cam != null and cam.tem_foco():
		cam.soltar_foco()


## Aborta sem estouro (dono morreu/atordoado/trocou de fruta): solta o inimigo, devolve a câmera e a imunidade.
func cancelar() -> void:
	if estado != Estado.FIM:
		estado = Estado.FIM
		_fim_em = _t
		_esconder_alvo(false)
		_liberar_captura(global_position)
		_soltar_camera()
		if com_dano:
			YamiImunidade.desligar(dono, "x")
	queue_free()


func _exit_tree() -> void:
	soltar_prisao_local()
	if is_instance_valid(dono):
		if com_dano:
			YamiImunidade.desligar(dono, "x")
		_soltar_camera()
	if alvo != null and is_instance_valid(alvo):
		_esconder_alvo(false)
		_liberar_captura(global_position)
