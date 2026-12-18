class_name AkumaNativa
extends Node
# ============================================================================
#  CONTROLE DAS FRUTAS YAMI/MORI/RIKI (06/12/2026). Nó filho do `ControladorFrutaDoMod`, igual à Suna/Magu: o servidor valida (energia, recarga, corpo livre),
#  cria o `AkumaEfeito` COM dano e avisa os outros peers (`mostrar_akuma` → `aplicar_remoto`), que criam o mesmo efeito SEM dano com a mesma semente.
#  Aperta e dispara (sem segurar). Z move o corpo: o servidor liga o dash se o jogador é dele; se o dono é um convidado, o evento "dash" chega nele e ele mesmo
#  se move (o servidor não manda na posição de outro cliente).
# ============================================================================

signal golpe_usado(tecla: String)     # um golpe saiu (quem desenha o próprio corpo anima por aqui)

var controlador: Node
var fruta_id := ""
var ativo := false
var tremor_resta := 0.0
var tremor_total := 1.0
var tremor_amp := 0.0
var _dash_resta := 0.0
var _dash_vel := Vector3.ZERO
var _dash_voa := false
var _contador := 0
var segurando := ""                   # Yami X: a tecla está segura (esfera na palma, corpo parado)
var _esfera: YamiEsfera
var _pantano: YamiPantano
var _solto_cedo := false
var _golpes := {}                     # tecla -> AkumaGolpe vivo (golpes próprios, `golpes/`)
var _preso := false                   # o golpe segurado próprio segura o corpo no lugar
var _segurado_ha := 0.0
var _dash_manda_y := false            # o movimento do golpe decide também a vertical (salto, mergulho, voo)
const TECLAS := ["Z", "X", "C", "V", "B", "N", "F"]
## Zoans nativas: toda técnica pode ser SEGURADA pela tecla (pedido do dono, 13/12). A Yami fica de fora.
const ZOANS := ["neko_neko_leopard", "neko_neko_sabertiger", "uo_uo_seiryu", "ryu_ryu_brachiosaurus", "ryu_ryu_pachycephalosaurus",
	"ryu_ryu_pteranodon", "batto_batto", "inu_inu_wolf", "inu_inu_okuchi_no_makami"]
const Espera = preload("res://src/combat/akumas/golpes/espera.gd")
const KanaboSeiryu = preload("res://src/combat/akumas/seiryu_kanabo.gd")
var kanabo_seiryu: Node
const POSE_X := "yami_x"
const POSE_C := "black_hole"                   # a pose antiga do Barba Negra: pernas abertas, mão no chão


func _ready() -> void:
	if fruta_id == "uo_uo_seiryu":
		kanabo_seiryu = KanaboSeiryu.new()
		kanabo_seiryu.name = "KanaboEquipado"
		kanabo_seiryu.controlador = controlador
		add_child(kanabo_seiryu)


func ator() -> Player:
	return controlador.ator


func numero_de(t: String) -> int:
	return AkumaRegras.numero(fruta_id, t)


func _pes() -> Vector3:
	return controlador.pe()


## A mira de quem usa: a câmera (dono local) ou o facing replicado (convidado visto pelo servidor).
func _mira() -> Vector3:
	var a := ator()
	if a._is_authority and is_instance_valid(a._cam):
		return -a._cam.global_basis.z
	return RosaDosVentos.frente(a.net_facing)


func ponto_mirado() -> Vector3:
	var a := ator()
	var olhos := _pes() + Vector3.UP * 1.6
	var frente := _mira()
	var inicio := olhos
	if a._is_authority and is_instance_valid(a._cam):
		inicio = a._cam.global_position + frente * maxf(0.0, (olhos - a._cam.global_position).dot(frente))
	return AlvosDeGolpe.ponto_mirado(a.get_world_3d(), inicio, frente, 40.0, [a.get_rid()])


func _horizontal() -> Vector3:
	var d := _mira()
	d.y = 0.0
	return d.normalized() if d.length_squared() > 0.0001 else -ator().global_basis.z


func iniciar(t: String) -> bool:
	var a := ator()
	var g := AkumaRegras.golpe(fruta_id, t)
	if g.is_empty() or not controlador.servidor() or not controlador.fruta_ativa() or a.morrendo:
		return false
	var vivo := _golpe_vivo(t)
	if vivo != null and not vivo.encerrado():          # combo / segunda etapa: não paga de novo nem exige corpo livre
		var antes: Array = [vivo.mira, vivo.ponto]
		vivo.mira = _mira()
		vivo.ponto = ponto_mirado()
		if vivo.repetir():
			controlador.mostrar_akuma("repetir", {"tecla": t, "mira": vivo.mira, "ponto": vivo.ponto})
			golpe_usado.emit(t)
			return true
		vivo.mira = antes[0]
		vivo.ponto = antes[1]
	if not a.corpo_livre_para_golpe():
		return false
	if segurando != "" or controlador.recarga_da_tecnica(numero_de(t)) > 0.0 or a.energy + 0.001 < float(g.custo):
		return false
	var dados := {}
	var novo: AkumaGolpe = null
	if str(g.tipo) == "golpe":
		if _ocupado():
			return false
		dados = {"tecla": t, "dir": _horizontal(), "mira": _mira(), "ponto": ponto_mirado(), "origem": a.global_position,
			"semente": (get_instance_id() ^ ((_contador + 1) * 7919) ^ int(Time.get_ticks_msec())) & 0x7fffffff}
		novo = _montar_golpe(a, dados, true)
		if novo == null or novo.recusa():          # recusado (terreno/alvo): não cobra nem inicia recarga
			if novo != null:
				novo.free()
			return false
		novo.mirar_assistido()
		dados.merge({"dir": novo.dir, "mira": novo.mira, "ponto": novo.ponto}, true)
	a.gastar_energia(float(g.custo))
	controlador._sincronizar_para_o_mod()
	controlador.iniciar_recarga(numero_de(t), float(g.recarga))
	_contador += 1
	if str(g.tipo) == "golpe":
		return _iniciar_golpe(a, novo, dados, g)
	if str(g.tipo) == "esfera":
		return _iniciar_esfera(a, g)
	if str(g.tipo) == "pantano":
		return _iniciar_pantano(a, g)
	if fruta_id in ZOANS:                                  # molde antigo (Lobos): arma e só executa na soltura
		var espera: AkumaGolpe = Espera.new()
		_vestir_golpe(espera, a, {"tecla": t, "dir": _horizontal(), "mira": _mira(), "ponto": ponto_mirado()}, true)
		(espera as Espera).ao_soltar = _executar_molde.bind(t, g)
		return _iniciar_golpe(a, espera, {"tecla": t, "dir": espera.dir, "mira": espera.mira, "origem": a.global_position, "semente": 1}, g)
	_executar_molde(t, g)
	PoderDaFruta.ativacao(a, fruta_id, float(g.custo))
	return true


## Técnica dos 4 tipos (investida/projétil/campo/pulsos) na mira de agora.
func _executar_molde(t: String, g: Dictionary) -> void:
	var a := ator()
	if not is_instance_valid(a) or a.morrendo:
		return
	var dir := _horizontal()
	var ponto := ponto_mirado()
	var semente := (get_instance_id() ^ (_contador * 7919) ^ int(Time.get_ticks_msec())) & 0x7fffffff
	AkumaEfeito.criar(a, fruta_id, t, true, dir, ponto, a.global_position, semente)
	controlador.mostrar_akuma("golpe", {"fruta": fruta_id, "tecla": t, "dir": dir, "ponto": ponto, "origem": a.global_position, "semente": semente})
	golpe_usado.emit(t)
	if str(g.tipo) == "investida":
		var dur := float(g.distancia) / float(g.velocidade)
		iniciar_dash(dir * float(g.velocidade), dur, fruta_id != "riki_riki")      # no servidor, a cópia de um convidado é empurrada em `_physics_process`
		if not a._is_authority:
			controlador.mostrar_akuma("dash", {"vel": dir * float(g.velocidade), "dur": dur, "voa": fruta_id != "riki_riki"})


## Golpe próprio (classe em `golpes/`): o servidor cria com dano, os outros peers criam o mesmo sem dano.
func _iniciar_golpe(a: Player, golpe: AkumaGolpe, dados: Dictionary, g: Dictionary) -> bool:
	var t := golpe.tecla
	var retem: bool = fruta_id in ZOANS and not g.get("segurar", false)      # Zoan: tecla presa = golpe armado
	golpe.retencao = retem
	dados["retencao"] = retem
	_por_na_cena(a, golpe)
	controlador.mostrar_akuma("golpe2", dados)
	if g.get("segurar", false) or retem:
		segurando = t
		_segurado_ha = 0.0
		_preso = bool(g.get("parado", true))
		ativo = _preso
	golpe_usado.emit(t)
	PoderDaFruta.ativacao(a, fruta_id, float(g.custo))
	return true


func _ocupado() -> bool:
	for k in _golpes:
		var golpe := _golpe_vivo(k)
		if golpe != null and golpe.ocupa():
			return true
	return false


func _por_na_cena(a: Player, golpe: AkumaGolpe) -> void:
	_golpes[golpe.tecla] = golpe
	a.get_tree().current_scene.add_child(golpe)


func _montar_golpe(a: Player, d: Dictionary, com_dano: bool) -> AkumaGolpe:
	var t := str(d.get("tecla", "Z"))
	var golpe := AkumaGolpes.novo(fruta_id, t)
	if golpe == null:
		if not bool(d.get("retencao", false)):
			return null
		golpe = Espera.new()
	_vestir_golpe(golpe, a, d, com_dano)
	return golpe


func _vestir_golpe(golpe: AkumaGolpe, a: Player, d: Dictionary, com_dano: bool) -> void:
	var t := str(d.get("tecla", "Z"))
	golpe.dono = a
	golpe.nativa = self
	golpe.fruta = fruta_id
	golpe.tecla = t
	golpe.g = AkumaRegras.golpe(fruta_id, t)
	golpe.com_dano = com_dano
	golpe.dir = d.get("dir", Vector3.FORWARD)
	golpe.mira = d.get("mira", golpe.dir)
	golpe.ponto = d.get("ponto", Vector3.ZERO)
	golpe.origem = d.get("origem", a.global_position)
	golpe.semente = int(d.get("semente", 1))
	golpe.retencao = bool(d.get("retencao", false))


func _golpe_vivo(t: String) -> AkumaGolpe:
	var golpe = _golpes.get(t)
	return golpe if is_instance_valid(golpe) and not golpe.is_queued_for_deletion() else null


func _soltar_golpe(carga: float, mira_solta: Vector3, ponto_solto: Vector3) -> void:
	var golpe := _golpe_vivo(segurando)
	segurando = ""
	_preso = false
	ativo = _dash_resta > 0.0
	if golpe == null:
		return
	golpe.carga = carga
	golpe.mira = mira_solta
	golpe.ponto = ponto_solto
	var h := Vector3(mira_solta.x, 0.0, mira_solta.z)
	if h.length_squared() > 0.0001:
		golpe.dir = h.normalized()
	golpe.soltar()


## Movimento pedido por um golpe (servidor). O dono convidado recebe o mesmo movimento e se move sozinho.
func mover_dono(vel: Vector3, dur: float, manda_y := false) -> void:
	iniciar_dash(vel, dur, manda_y, manda_y)
	if not ator()._is_authority:
		controlador.mostrar_akuma("dash", {"vel": vel, "dur": dur, "voa": manda_y, "manda_y": manda_y})


func teleportar_dono(destino: Vector3) -> void:
	ator().global_position = destino
	if not ator()._is_authority:
		controlador.mostrar_akuma("teleporte", {"destino": destino})


## Yami X: o servidor cria a esfera (com dano), avisa os outros peers e segura o corpo; a pose do braço é a meta `custom_pose`.
func _iniciar_esfera(a: Player, g: Dictionary) -> bool:
	segurando = "X"
	ativo = true
	a.velocity = Vector3.ZERO if a.is_on_floor() else Vector3(0.0, a.velocity.y, 0.0)
	a.set_meta("custom_pose", POSE_X)
	_esfera = YamiEsfera.criar(a, true, self)
	controlador.mostrar_akuma("esfera_ini", {})
	PoderDaFruta.ativacao(a, fruta_id, float(g.custo))
	return true


## Yami C: segura a tecla, a massa se espalha; soltar (ou os 7 s) libera. O corpo fica parado na pose do Barba Negra.
func _iniciar_pantano(a: Player, g: Dictionary) -> bool:
	segurando = "C"
	ativo = true
	a.velocity = Vector3.ZERO if a.is_on_floor() else Vector3(0.0, a.velocity.y, 0.0)
	a.set_meta("custom_pose", POSE_C)
	var semente := (get_instance_id() ^ (_contador * 7919) ^ int(Time.get_ticks_msec())) & 0x7fffffff
	_pantano = YamiPantano.criar(a, true, semente)
	controlador.mostrar_akuma("pantano_ini", {"semente": semente})
	PoderDaFruta.ativacao(a, fruta_id, float(g.custo))
	return true


func _encerrar_pantano() -> void:
	segurando = ""
	ativo = false
	var a := ator()
	if is_instance_valid(a) and a.get_meta("custom_pose", "") == POSE_C:
		a.remove_meta("custom_pose")
	_pantano = null


func soltar(t: String) -> bool:
	if segurando != t or not controlador.servidor():
		return true
	if fruta_id != "yami_yami":
		var mira_solta := _mira()
		var ponto_solto := ponto_mirado()
		var carga := _segurado_ha
		var golpe := _golpe_vivo(t)
		if golpe != null:                       # assistência na soltura, antes de avisar os outros peers
			golpe.mira = mira_solta
			golpe.ponto = ponto_solto
			var plano := Vector3(mira_solta.x, 0.0, mira_solta.z)
			if plano.length_squared() > 0.0001:
				golpe.dir = plano.normalized()
			golpe.carga = carga
			golpe.mirar_assistido()
			mira_solta = golpe.mira
			ponto_solto = golpe.ponto
		controlador.mostrar_akuma("soltar", {"carga": carga, "mira": mira_solta, "ponto": ponto_solto})
		_soltar_golpe(carga, mira_solta, ponto_solto)
		return true
	if t == "C":
		if is_instance_valid(_pantano):
			_pantano.liberar()
			controlador.mostrar_akuma("pantano_soltar", {})
		_encerrar_pantano()
		return true
	if is_instance_valid(_esfera) and _esfera.t_carga < float(AkumaRegras.golpe(fruta_id, t).get("carga_min", 0.0)):
		_solto_cedo = true
		return true                    # soltou cedo demais: continua carregando até o minimoimo (o disparo sai em `_physics_process`)
	_disparar_esfera()
	return true


func _disparar_esfera() -> void:
	if segurando == "":
		return
	segurando = ""
	_solto_cedo = false
	ativo = false
	var a := ator()
	if is_instance_valid(a) and a.get_meta("custom_pose", "") == POSE_X:
		a.remove_meta("custom_pose")
	var dir := _horizontal()
	var ponto := ponto_mirado()
	if is_instance_valid(_esfera):
		_esfera.lancar(dir, ponto)
		controlador.mostrar_akuma("esfera_soltar", {"dir": dir, "ponto": ponto})
	_esfera = null


## O corpo corre `dur` s a `vel` (X/Z). `voa`: não cai durante a investida (Yami vira névoa, Mori vira madeira viva; a Riki é peso, cai normal).
func iniciar_dash(vel: Vector3, dur: float, voa := false, manda_y := false) -> void:
	_dash_manda_y = manda_y
	_dash_vel = vel
	_dash_resta = dur
	_dash_voa = voa
	ativo = true
	if fruta_id == "yami_yami" and controlador.servidor():                  # Yami Z: imune a dano durante a investida (pedido do dono, 09/12/2026)
		YamiImunidade.ligar(ator(), "z")


func paralisa() -> bool:
	return segurando != "" and (fruta_id == "yami_yami" or _preso)


func controla_movimento() -> bool:
	return _dash_resta > 0.0 or paralisa()


func velocidade(atual: Vector3) -> Vector3:
	if _preso and _dash_resta <= 0.0:
		return Vector3(0.0, minf(atual.y, 0.0), 0.0)
	if _dash_manda_y and _dash_resta > 0.0:
		return _dash_vel
	if segurando == "X" and fruta_id == "yami_yami":
		return Vector3.ZERO                                         # X segurado: suspenso no lugar, NÃO cai (decisão do dono, 09/12/2026)
	if segurando == "C" and fruta_id == "yami_yami":
		return Vector3(0.0, minf(atual.y, 0.0), 0.0)                # C segurado: parado na horizontal, mas CAI normalmente (exceção do dono)
	return Vector3(_dash_vel.x, 0.0 if _dash_voa else atual.y, _dash_vel.z)


## Treme a câmera de quem tem câmera local (um tremor mais forte substitui um mais fraco).
func tremer(amp: float, seg: float) -> void:
	if amp * seg >= tremor_amp * tremor_resta:
		tremor_amp = amp
		tremor_resta = seg
		tremor_total = seg


## O tremor do jogador `quem` (o dono do golpe): sem controlador de fruta nativa, não faz nada.
static func tremer_de(quem: Node, amp: float, seg: float) -> void:
	var c = quem.get_node_or_null("FrutaMinePiece") if quem != null else null
	if c != null and c.get("akuma") != null and is_instance_valid(c.akuma):
		c.akuma.tremer(amp, seg)


func _process(dt: float) -> void:
	var a := ator()
	if not is_instance_valid(a) or not is_instance_valid(a._cam):
		return
	if tremor_resta > 0.0:
		tremor_resta = maxf(0.0, tremor_resta - dt)
		var k := tremor_resta / maxf(tremor_total, 0.001)
		a._cam.h_offset = randf_range(-1.0, 1.0) * tremor_amp * k
		a._cam.v_offset = randf_range(-1.0, 1.0) * tremor_amp * k
		if tremor_resta <= 0.0:
			tremor_amp = 0.0
			a._cam.h_offset = 0.0
			a._cam.v_offset = 0.0


func _physics_process(dt: float) -> void:
	if segurando != "" and fruta_id != "yami_yami":
		_segurado_ha += dt
		if controlador.servidor():
			var ag := ator()
			if not is_instance_valid(ag) or ag.morrendo or not controlador.fruta_ativa() or _golpe_vivo(segurando) == null:
				cancelar()
			elif _segurado_ha >= float(AkumaRegras.golpe(fruta_id, segurando).get("carga_max", 2.0)):
				soltar(segurando)
	elif segurando == "C" and controlador.servidor():
		var ac := ator()
		if not is_instance_valid(_pantano) or not is_instance_valid(ac) or ac.morrendo or not controlador.fruta_ativa():
			cancelar()
		elif _pantano.encerrou:                                                # os 7 s acabaram: a massa já liberou sozinha
			controlador.mostrar_akuma("pantano_soltar", {})
			_encerrar_pantano()
	elif segurando != "" and fruta_id == "yami_yami" and controlador.servidor():
		var a0 := ator()
		var minimo := float(AkumaRegras.golpe(fruta_id, segurando).get("carga_min", 0.0))
		if not is_instance_valid(_esfera) or not is_instance_valid(a0) or a0.morrendo or not controlador.fruta_ativa():
			cancelar()
		elif _esfera.pronta_para_soltar() or (_solto_cedo and _esfera.t_carga >= minimo):
			_disparar_esfera()
	if _dash_resta > 0.0:
		var a := ator()
		if is_instance_valid(a) and not a._is_authority and controlador.servidor():
			a.move_and_collide((_dash_vel if _dash_manda_y else Vector3(_dash_vel.x, 0.0, _dash_vel.z)) * dt)       # a cópia não roda a física própria: o servidor a acompanha para o golpe e a sincronia não puxar de volta
		_dash_resta = maxf(0.0, _dash_resta - dt)
		if _dash_resta <= 0.0:
			ativo = false
			_soltar_imunidade_z()


func cancelar() -> void:
	_dash_resta = 0.0
	ativo = false
	for golpe in _golpes.values():
		if is_instance_valid(golpe):
			golpe.cancelar()
	_golpes.clear()
	if fruta_id != "yami_yami":
		segurando = ""
		_preso = false
	elif segurando == "C":
		if is_instance_valid(_pantano):
			_pantano.liberar()
			controlador.mostrar_akuma("pantano_soltar", {})
		_encerrar_pantano()
	elif segurando != "":
		segurando = ""
		_solto_cedo = false
		var a := ator()
		if is_instance_valid(a) and a.get_meta("custom_pose", "") == POSE_X:
			a.remove_meta("custom_pose")
		if is_instance_valid(_esfera):
			_esfera.cancelar()
			controlador.mostrar_akuma("esfera_fim", {})
		_esfera = null
	_soltar_imunidade_z()


func _soltar_imunidade_z() -> void:
	if fruta_id == "yami_yami" and is_instance_valid(ator()):
		YamiImunidade.desligar(ator(), "z")


func _exit_tree() -> void:
	_soltar_imunidade_z()


func estados() -> Array:
	var saida := []
	var a := ator()
	for t: String in TECLAS:
		var g := AkumaRegras.golpe(fruta_id, t)
		if g.is_empty():
			continue
		var custo := float(g.custo)
		saida.append({"nome": str(g.nome), "tecla": t, "selecionada": false, "custo": custo,
			"recarga": controlador.recarga_da_tecnica(numero_de(t)), "recarga_total": float(g.recarga),
			"sem_energia": a.energy + 0.001 < custo, "bloqueada": a.max_energy + 0.001 < custo})
	return saida


## Eventos do servidor nos OUTROS peers: desenham o golpe sem dano; "dash" liga o movimento no dono se ele é local.
func aplicar_remoto(evento: String, d: Dictionary) -> void:
	var a := ator()
	if not is_instance_valid(a):
		return
	match evento:
		"golpe":
			AkumaEfeito.criar(a, str(d.get("fruta", fruta_id)), str(d.get("tecla", "Z")), false, d.get("dir", Vector3.FORWARD), d.get("ponto", Vector3.ZERO),
				d.get("origem", a.global_position), int(d.get("semente", 1)))
		"golpe2":
			var novo := _montar_golpe(a, d, false)
			if novo != null:
				_por_na_cena(a, novo)
			if a._is_authority:
				var gr := AkumaRegras.golpe(fruta_id, str(d.get("tecla", "Z")))
				if gr.get("segurar", false) or d.get("retencao", false):      # quem joga também trava enquanto segura
					segurando = str(d.get("tecla", "Z"))
					_segurado_ha = 0.0
					_preso = bool(gr.get("parado", true))
		"repetir":
			var vivo := _golpe_vivo(str(d.get("tecla", "Z")))
			if vivo != null:
				vivo.mira = d.get("mira", vivo.mira)
				vivo.ponto = d.get("ponto", vivo.ponto)
				vivo.repetir()
		"soltar":
			if segurando == "":
				for k in _golpes:
					if _golpe_vivo(k) != null and (_golpe_vivo(k).retencao or AkumaRegras.golpe(fruta_id, k).get("segurar", false)):
						segurando = k
			_soltar_golpe(float(d.get("carga", 0.0)), d.get("mira", Vector3.FORWARD), d.get("ponto", Vector3.ZERO))
		"teleporte":
			if a._is_authority:
				a.global_position = d.get("destino", a.global_position)
		"esfera_ini":
			if is_instance_valid(_esfera):
				_esfera.cancelar()
			_esfera = YamiEsfera.criar(a, false, self)
		"esfera_soltar":
			if is_instance_valid(_esfera):
				_esfera.lancar(d.get("dir", Vector3.FORWARD), d.get("ponto", Vector3.ZERO))
			_esfera = null
		"esfera_fim":
			if is_instance_valid(_esfera):
				_esfera.cancelar()
			_esfera = null
		"pantano_ini":
			if is_instance_valid(_pantano):
				_pantano.liberar()
			_pantano = YamiPantano.criar(a, false, int(d.get("semente", 1)))
		"pantano_soltar":
			if is_instance_valid(_pantano):
				_pantano.liberar()
			_pantano = null
		"preso":
			if is_instance_valid(_esfera):
				_esfera.prender_local(int(d.get("autoridade", 0)))
		"preso_fim":
			if is_instance_valid(_esfera):
				_esfera.soltar_prisao_local()
		"absorver":
			if is_instance_valid(_esfera):
				_esfera.fio(d.get("origem", Vector3.ZERO))
		"dash":
			if a._is_authority:
				iniciar_dash(d.get("vel", Vector3.ZERO), float(d.get("dur", 0.0)), bool(d.get("voa", false)), bool(d.get("manda_y", false)))
