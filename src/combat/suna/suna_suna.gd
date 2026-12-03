class_name SunaSuna
extends Node
# ============================================================================
#  SUNA SUNA NO MI — AS QUATRO TÉCNICAS (29/11/2026). Recriação da feita na Unity (`~/dev/unity-suna-suna`) por cima do modo história, como a Magu e a Hie:
#  um nó filho do `ControladorFrutaDoMod`; `SunaRegras` guarda os números. TODAS SEGURAM: apertar carrega (corpo preso, só a mira gira; o efeito aparece
#  parado); soltar dispara (energia e recarga ao soltar).
#   Z  Desert Spada    — `SunaLamina`     X  Sables  — `SunaTornado`
#   C  Desert Girasole — `SunaGirasole`   V  Ground Secco — `SunaSecco`
#  Passiva Drenagem Desértica (`SunaAcerto.ferir`). REDE: o servidor roda a lógica e dá TODO o dano; os outros peers recebem eventos (`mostrar_suna` →
#  `aplicar_remoto`) e desenham cópias SEM dano.
# ============================================================================

const ID := "suna_suna"
const POSE := {"Z": "suna_z", "X": "suna_x", "C": "suna_c", "V": "suna_v"}

var controlador: Node
var ativo := false
var segurando := ""
var _t_seg := 0.0
var _liberou := false
var _lamina: SunaLamina
var _bala: SunaBala                # Z no AR: bala de areia supercomprimida (em vez da lâmina)
var tremor_resta := 0.0
var tremor_total := 1.0
var tremor_amp := 0.0
var _tornado: SunaTornado
var _girasole: SunaGirasole
var _secco: SunaSecco
var _mira_t := 0.0
var ultimo: Node


func ator() -> Player:
	return controlador.ator


func numero_de(t: String) -> int:
	return int(SunaRegras.NUMERO.get(t, 0))


func _pes() -> Vector3:
	return controlador.pe()


## O ponto que o retículo marca (a mira da câmera).
func ponto_mirado() -> Vector3:
	var a := ator()
	var olhos := _pes() + Vector3.UP * 1.6
	var cam: Camera3D = a._cam if is_instance_valid(a._cam) else null
	if cam != null:
		var frente := -cam.global_basis.z
		var inicio := cam.global_position + frente * maxf(0.0, (olhos - cam.global_position).dot(frente))
		return AlvosDeGolpe.ponto_mirado(a.get_world_3d(), inicio, frente, 25.0, [a.get_rid()])
	return olhos + a._mira_do_voo().normalized() * 12.0


func _horizontal() -> Vector3:
	var d := ponto_mirado() - _pes()
	d.y = 0.0
	if d.length_squared() > 0.25:
		return d.normalized()
	var a := ator()
	var f := -a._cam.global_basis.z if is_instance_valid(a._cam) else -a.global_basis.z
	f.y = 0.0
	return f.normalized() if f.length_squared() > 0.0001 else Vector3.FORWARD


func iniciar(t: String) -> bool:
	var a := ator()
	if not controlador.servidor() or not controlador.fruta_ativa() or a.morrendo or not a.corpo_livre_para_golpe():
		return false
	if segurando != "" or not SunaRegras.NUMERO.has(t):
		return false
	if controlador.recarga_da_tecnica(numero_de(t)) > 0.0 or a.energy + 0.001 < float(SunaRegras.CUSTO[t]):
		return false
	segurando = t
	_t_seg = 0.0
	_liberou = false
	ativo = true
	a.velocity = Vector3.ZERO if a.is_on_floor() else Vector3(0.0, a.velocity.y, 0.0)
	a.set_meta("custom_pose", POSE[t])
	var no_ar := t == "Z" and not a.is_on_floor()
	SunaVisual.som(get_tree(), "suna_bala_carga" if no_ar else ("suna_x_carga" if t == "X" else "suna_carga"), _pes(), -3.0)
	var h := _horizontal()
	var p := ponto_mirado()
	match t:
		"Z":
			if no_ar:                                                        # NO AR: bala de areia supercomprimida
				_bala = SunaBala.criar(a, true)
				_bala.dir = h
				ultimo = _bala
				controlador.mostrar_suna("bala", {"dir": h})
			else:
				_lamina = SunaLamina.criar(a, true)
				_lamina.dir = h
				ultimo = _lamina
				controlador.mostrar_suna("lamina", {"dir": h})
		"X":
			_tornado = SunaTornado.criar(a, true)
			_tornado.ponto = p
			ultimo = _tornado
			controlador.mostrar_suna("tornado", {"ponto": p})
		"C":
			_girasole = SunaGirasole.criar(a, true)
			_girasole.ponto = p
			ultimo = _girasole
			controlador.mostrar_suna("girasole", {"ponto": p})
		"V":
			_secco = SunaSecco.criar(a, true)
			ultimo = _secco
			controlador.mostrar_suna("secco", {})
	return true


func soltar(t: String) -> bool:
	if segurando != t:
		return false
	_liberou = true
	if _t_seg >= float(SunaRegras.PREPARO[t]):
		return _disparar()
	return true


func _disparar() -> bool:
	var t := segurando
	if t == "":
		return false
	segurando = ""
	_liberou = false
	var a := ator()
	var custo: float = SunaRegras.CUSTO[t]
	if not controlador.fruta_ativa() or a.morrendo or a.energy + 0.001 < custo:
		cancelar()
		return false
	a.gastar_energia(custo)
	controlador._sincronizar_para_o_mod()
	controlador.iniciar_recarga(numero_de(t), float(SunaRegras.RECARGA[t]))
	if a.get_meta("custom_pose", "") == POSE[t]:
		a.remove_meta("custom_pose")
	match t:
		"Z":
			if is_instance_valid(_bala):
				var rumo := (ponto_mirado() - _bala.global_position).normalized()
				_bala.soltar(rumo)
				controlador.mostrar_suna("bala_soltar", {"dir": rumo})
				_bala = null
			else:
				if is_instance_valid(_lamina):
					_lamina.soltar()
				controlador.mostrar_suna("lamina_soltar", {"dir": _lamina.dir if is_instance_valid(_lamina) else _horizontal()})
				_lamina = null
		"X":
			if is_instance_valid(_tornado):
				_tornado.soltar()
			controlador.mostrar_suna("tornado_soltar", {})
			_tornado = null
			tremer(0.03, 0.6)                                                # tremor leve ao soltar o tornado
		"C":
			if is_instance_valid(_girasole):
				_girasole.soltar()
			controlador.mostrar_suna("girasole_soltar", {})
			_girasole = null
		"V":
			if is_instance_valid(_secco):
				_secco.soltar()
			controlador.mostrar_suna("secco_soltar", {})
			_secco = null
			SunaVisual.som(get_tree(), "suna_secco", _pes(), -2.0)
			tremer(SunaRegras.V_TREMOR, 1.1)                                 # o jogo TREME quando o V dispara
	SunaVisual.som(get_tree(), {"Z": "suna_disparo", "X": "suna_tornado", "C": "suna_c_poco", "V": "suna_v_onda"}[t], _pes())
	PoderDaFruta.ativacao(a, ID, custo)
	ativo = false
	return true


func paralisa() -> bool:
	return segurando != ""


func controla_movimento() -> bool:
	return paralisa()


func velocidade(atual: Vector3) -> Vector3:
	return Vector3.ZERO if ator().is_on_floor() else Vector3(0.0, atual.y, 0.0)      # no ar a gravidade continua: segura o Z no ar caindo, sem pairar


## Treme a câmera do jogador por `seg` segundos, com `amp` metros de amplitude inicial (um tremor mais forte substitui um mais fraco).
func tremer(amp: float, seg: float) -> void:
	if amp * seg >= tremor_amp * tremor_resta:
		tremor_amp = amp
		tremor_resta = seg
		tremor_total = seg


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
	var a := ator()
	if not is_instance_valid(a) or segurando == "":
		return
	_t_seg += dt
	a.velocity = Vector3.ZERO if a.is_on_floor() else Vector3(0.0, a.velocity.y, 0.0)
	if not controlador.fruta_ativa() or a.morrendo or a.get_meta("is_frozen", false):
		cancelar()
		return
	var h := _horizontal()
	var p := ponto_mirado()
	if is_instance_valid(_lamina):
		_lamina.atualizar(h)
	if is_instance_valid(_bala):
		_bala.atualizar(h)
	if is_instance_valid(_tornado):
		_tornado.atualizar(p)
	if is_instance_valid(_girasole):
		_girasole.atualizar(p)
	_mira_t -= dt
	if _mira_t <= 0.0:                                         # a mira ao vivo para as cópias dos outros peers (perder um pacote não importa)
		_mira_t = 0.1
		controlador.mostrar_suna_mira(h, p)
	if (_liberou and _t_seg >= float(SunaRegras.PREPARO[segurando])) or _t_seg >= SunaRegras.SEGURAR_MAXIMO:
		_disparar()


func cancelar() -> void:
	var t := segurando
	segurando = ""
	_liberou = false
	ativo = false
	for e: Node in [_lamina, _bala, _tornado, _girasole, _secco]:
		if is_instance_valid(e):
			e.queue_free()
	_bala = null
	_lamina = null
	_tornado = null
	_girasole = null
	_secco = null
	var a := ator()
	if is_instance_valid(a) and a.get_meta("custom_pose", "") in POSE.values():
		a.remove_meta("custom_pose")
	if t != "" and is_instance_valid(controlador) and controlador.is_inside_tree():
		controlador.mostrar_suna("cancelar", {})


func _exit_tree() -> void:
	segurando = ""


func estados() -> Array:
	var saida := []
	var a := ator()
	for t: String in ["Z", "X", "C", "V"]:
		var n := numero_de(t)
		var custo: float = SunaRegras.CUSTO[t]
		saida.append({"nome": SunaRegras.NOME[t], "tecla": t, "selecionada": false, "custo": custo,
			"recarga": controlador.recarga_da_tecnica(n), "recarga_total": float(SunaRegras.RECARGA[t]),
			"sem_energia": a.energy + 0.001 < custo, "bloqueada": a.max_energy + 0.001 < custo})
	return saida


# ---------------------------------------------------------------------------------------------- REDE: cópias só visuais nos outros peers
var _r_lamina: SunaLamina
var _r_bala: SunaBala
var _r_tornado: SunaTornado
var _r_girasole: SunaGirasole
var _r_secco: SunaSecco


func aplicar_remoto(evento: String, d: Dictionary) -> void:
	var a := ator()
	if not is_instance_valid(a):
		return
	match evento:
		"lamina":
			if is_instance_valid(_r_lamina):
				_r_lamina.queue_free()
			_r_lamina = SunaLamina.criar(a, false)
			_r_lamina.dir = d.get("dir", Vector3.FORWARD)
		"lamina_soltar":
			if is_instance_valid(_r_lamina):
				_r_lamina.dir = d.get("dir", _r_lamina.dir)
				_r_lamina.soltar()
				_r_lamina = null
		"bala":
			if is_instance_valid(_r_bala):
				_r_bala.queue_free()
			_r_bala = SunaBala.criar(a, false)
			_r_bala.dir = d.get("dir", Vector3.FORWARD)
		"bala_soltar":
			if is_instance_valid(_r_bala):
				_r_bala.soltar(d.get("dir", _r_bala.dir))
				_r_bala = null
		"tornado":
			if is_instance_valid(_r_tornado):
				_r_tornado.queue_free()
			_r_tornado = SunaTornado.criar(a, false)
			_r_tornado.ponto = d.get("ponto", Vector3.ZERO)
		"tornado_soltar":
			if is_instance_valid(_r_tornado):
				_r_tornado.soltar()
				_r_tornado = null
		"girasole":
			if is_instance_valid(_r_girasole):
				_r_girasole.queue_free()
			_r_girasole = SunaGirasole.criar(a, false)
			_r_girasole.ponto = d.get("ponto", Vector3.ZERO)
		"girasole_soltar":
			if is_instance_valid(_r_girasole):
				_r_girasole.soltar()
				_r_girasole = null
		"secco":
			if is_instance_valid(_r_secco):
				_r_secco.queue_free()
			_r_secco = SunaSecco.criar(a, false)
		"secco_soltar":
			if is_instance_valid(_r_secco):
				_r_secco.soltar()
				_r_secco = null
		"mira":
			if is_instance_valid(_r_lamina):
				_r_lamina.atualizar(d.get("dir", Vector3.FORWARD))
			if is_instance_valid(_r_bala):
				_r_bala.atualizar(d.get("dir", Vector3.FORWARD))
			if is_instance_valid(_r_tornado):
				_r_tornado.atualizar(d.get("ponto", Vector3.ZERO))
			if is_instance_valid(_r_girasole):
				_r_girasole.atualizar(d.get("ponto", Vector3.ZERO))
		"cancelar":
			for e: Node in [_r_lamina, _r_bala, _r_tornado, _r_girasole, _r_secco]:
				if is_instance_valid(e):
					e.queue_free()
			_r_lamina = null
			_r_bala = null
			_r_tornado = null
			_r_girasole = null
			_r_secco = null
