class_name MaguMagu
extends Node
# ============================================================================
#  MAGU MAGU NO MI — AS QUATRO TÉCNICAS (29/11/2026). A ÚNICA Magu do jogo: recriação da feita na Unreal (`~/dev/unreal-magu-magu`) por cima do
#  modo história. A antiga (Punho/Onda/Cão/Erupção) saiu. Mesmo molde da Hie: um nó filho do `ControladorFrutaDoMod`; `MaguRegras` guarda os números.
#
#  TODAS SEGURAM: apertar carrega (corpo paralisado, só a mira gira; o efeito aparece parado); soltar dispara (energia e recarga ao soltar).
#   Z  Inugami Guren  — cabeça de cão à frente; ao soltar o jogador avança com ela, que perfura e detona (`MaguCabeca`)
#   X  Dai Funka      — braço de lava GIGANTE no ombro apontando para a mira; ao soltar, o MESMO braço voa e explode (`MaguBraco`)
#   C  Ryusei Kazan   — braço de lava erguido; ao soltar, 12 meteoros saem da PONTA do braço em arco e caem em volta da mira (`MaguMeteoro`)
#   V  Corpo de Magma — o corpo vira o monstro de lava; soltar inicia a forma; clique: gotas dos braços (`MaguMonstro`)
#
#  REDE: o servidor roda a lógica e dá TODO o dano; os outros peers recebem eventos (`mostrar_magu` → `aplicar_remoto`) e desenham cópias SEM dano.
# ============================================================================

const ID := "magu_magu"
const POSE_Z := "magu_z_prep"
const POSE_Z_SOCO := "magu_z_soco"
const POSE_X := "magu_braco_x"
const POSE_C := "magu_braco_c"

var controlador: Node
var ativo := false                  # gesto em curso (segurando, avançando, chuva, forma)
## Técnica cuja tecla está SEGURADA ("" = nenhuma): o corpo fica paralisado (mesmo no ar) até soltar; soltar dispara.
var segurando := ""
var _t_seg := 0.0
var _liberou := false               # soltou antes do preparo mínimo: dispara assim que ele acabar
var _braco: MaguBraco
var _cabeca: MaguCabeca
var _avanco_resta := 0.0            # Z: tempo do avanço (o corpo corre com a cabeça)
var _avanco_dir := Vector3.FORWARD
var _preso_resta := 0.0             # C: preso durante a chuva
var _chuva := false
var _chuva_t := 0.0
var _chuva_i := 0
var _chuva_centro := Vector3.ZERO
var _chuva_tomado := {}
var _chuva_presa := false          # a tecla C segue apertada: a chuva continua, no ponto que a mira marca agora
var _mira_t := 0.0
# V: monstro de lava
var _monstro: MaguMonstro
var _dominio: MaguDominio
var _forma_resta := 0.0             # s que a forma ainda dura
var _aura_t := 0.0
var _aura_tomado := {}
var _gota_tomado := {}
var _gota_cd := 0.0
var _gota_espera := -1.0            # s até as gotas saírem das mãos (o recuo dos braços)
var _clicando := false
var _vel_salva := 1.0
var ultimo: Node                    # último projétil/efeito criado (teste e depuração)


func ator() -> Player:
	return controlador.ator


func numero_de(t: String) -> int:
	return int(MaguRegras.NUMERO.get(t, 0))


func _cena() -> Node:
	return get_tree().current_scene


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
		return AlvosDeGolpe.ponto_mirado(a.get_world_3d(), inicio, frente, 60.0, [a.get_rid()])
	return olhos + a._mira_do_voo().normalized() * 20.0


## Direção da mira (3D) e sua projeção horizontal.
func direcao_da_mira() -> Vector3:
	var a := ator()
	if is_instance_valid(a._cam):
		return -a._cam.global_basis.z
	return a._mira_do_voo().normalized()


## Para onde o braço gigante aponta: do ombro ao PONTO que o retículo marca (a câmera olha de cima; apontar pela direção dela erraria o que se mira).
func mira_do_braco() -> Vector3:
	var d := ponto_mirado() - (_pes() + Vector3.UP * 1.45)
	return d.normalized() if d.length() > 3.0 else direcao_da_mira()


func _horizontal() -> Vector3:
	var d := direcao_da_mira()
	d.y = 0.0
	return d.normalized() if d.length_squared() > 0.0001 else -ator().global_basis.z


## APERTAR a tecla: começa a segurar. Nada é cobrado nem recarrega ainda: isso acontece ao SOLTAR.
func iniciar(t: String) -> bool:
	var a := ator()
	if not controlador.servidor() or not controlador.fruta_ativa() or a.morrendo or not a.corpo_livre_para_golpe():
		return false
	if segurando != "" or _avanco_resta > 0.0 or _preso_resta > 0.0 or _forma_resta > 0.0:
		return false
	var n := numero_de(t)
	if n == 0 or controlador.recarga_da_tecnica(n) > 0.0:
		return false
	if a.energy + 0.001 < float(MaguRegras.CUSTO[t]):
		return false
	segurando = t
	_t_seg = 0.0
	_liberou = false
	ativo = true
	a.velocity = Vector3.ZERO
	match t:
		"Z": _z_comecar()
		"X": _x_comecar()
		"C": _c_comecar()
		"V": _v_comecar()
	return true


## SOLTAR a tecla: dispara (se o preparo mínimo já passou; senão, assim que passar).
func soltar(t: String) -> bool:
	if t == "C" and _chuva_presa:
		_parar_de_chover()
		return true
	if segurando != t:
		return false
	_liberou = true
	if _t_seg >= float(MaguRegras.PREPARO[t]):
		return _disparar()
	return true


func _disparar() -> bool:
	var t := segurando
	if t == "":
		return false
	segurando = ""
	_liberou = false
	var a := ator()
	var custo: float = MaguRegras.CUSTO[t]
	if not controlador.fruta_ativa() or a.morrendo or a.energy + 0.001 < custo:
		cancelar()
		return false
	a.gastar_energia(custo)
	controlador._sincronizar_para_o_mod()
	controlador.iniciar_recarga(numero_de(t), float(MaguRegras.RECARGA[t]))
	match t:
		"Z": _z_soltar()
		"X": _x_soltar()
		"C": _c_soltar()
		"V": _v_soltar()
	PoderDaFruta.ativacao(a, ID, custo)
	if t == "X":
		ativo = false
	return true


## O corpo está preso? (segurando uma tecla, preso na chuva do C, ou correndo com a cabeça do Z — o controlador manda a velocidade)
func paralisa() -> bool:
	return segurando != "" or _preso_resta > 0.0


func controla_movimento() -> bool:
	return paralisa() or _avanco_resta > 0.0


func velocidade(atual: Vector3) -> Vector3:
	if _avanco_resta > 0.0:
		var v := MaguRegras.Z_DISTANCIA_DO_AVANCO / MaguRegras.Z_DURACAO_DO_AVANCO
		return Vector3(_avanco_dir.x * v, atual.y, _avanco_dir.z * v)
	return Vector3.ZERO


# ---------------------------------------------------------------------------------------------- Z
func _z_comecar() -> void:
	_cabeca = MaguCabeca.criar(ator(), true)
	_cabeca.mira = _horizontal()
	ultimo = _cabeca
	ator().set_meta("custom_pose", POSE_Z)
	controlador.mostrar_magu("cabeca", {"ligado": true, "mira": _horizontal()})


func _z_soltar() -> void:
	if is_instance_valid(_cabeca):
		_cabeca.mira = _horizontal()
		_cabeca.soltar()
	_avanco_dir = _horizontal()
	_avanco_resta = MaguRegras.Z_DURACAO_DO_AVANCO
	ator().set_meta("custom_pose", POSE_Z_SOCO)
	MaguVisual.som(get_tree(), "magu_disparo", _pes())
	controlador.mostrar_magu("cabeca_soltar", {"mira": _avanco_dir})


# ---------------------------------------------------------------------------------------------- X
func _x_comecar() -> void:
	_braco = MaguBraco.criar(ator(), true, float(MaguRegras.PREPARO["X"]), true)
	_braco.mira = mira_do_braco()
	ultimo = _braco
	ator().set_meta("custom_pose", POSE_X)
	MaguVisual.som(get_tree(), "magu_carga", _pes())
	controlador.mostrar_magu("braco", {"ligado": true, "gigante": true, "mira": mira_do_braco()})


func _x_soltar() -> void:
	if not is_instance_valid(_braco):
		return
	var dir := mira_do_braco()
	_braco.mira = dir
	_braco.voar(dir, MaguRegras.X_VELOCIDADE)              # O MESMO braço se solta do ombro e voa
	_braco.explodiu.connect(_x_explodiu)
	ultimo = _braco
	_braco = null
	ator().remove_meta("custom_pose")
	MaguVisual.som(get_tree(), "magu_disparo", _pes())
	controlador.mostrar_magu("braco_voar", {"dir": dir})


func _x_explodiu(onde: Vector3) -> void:
	controlador.mostrar_magu("braco_explodiu", {"onde": onde})


# ---------------------------------------------------------------------------------------------- C
func _c_comecar() -> void:
	_braco = MaguBraco.criar(ator(), false, float(MaguRegras.PREPARO["C"]), true)
	ultimo = _braco
	ator().set_meta("custom_pose", POSE_C)
	MaguVisual.som(get_tree(), "magu_chuva", _pes(), -3.0)
	controlador.mostrar_magu("braco", {"ligado": true, "gigante": false, "mira": Vector3.FORWARD})


func _c_soltar() -> void:
	_chuva = true
	_chuva_t = 0.0
	_chuva_i = 0
	_chuva_tomado.clear()
	_chuva_centro = ponto_mirado()
	_preso_resta = MaguRegras.C_BRACO_SEGURADO
	ativo = true


## Soltou o C (ou a energia acabou): termina a leva começada, no mínimo os 12 meteoros de sempre, e o braço recolhe.
func _parar_de_chover() -> void:
	if not _chuva_presa:
		return
	_chuva_presa = false
	_preso_resta = maxf(MaguRegras.C_BRACO_SEGURADO - _chuva_t, 0.4)
	if _chuva_i > MaguRegras.C_METEOROS:                     # chuva longa: a recarga conta do fim dela
		controlador.iniciar_recarga(numero_de("C"), float(MaguRegras.RECARGA["C"]))


func _teto_da_chuva(alvo: Node3D, quer: float) -> float:
	var id := alvo.get_instance_id()
	var d := MaguRegras.permitido(float(_chuva_tomado.get(id, 0.0)), quer, MaguRegras.C_TETO)
	_chuva_tomado[id] = float(_chuva_tomado.get(id, 0.0)) + d
	return d


func _chao_em(x: float, z: float, y_ref: float) -> float:
	var hit := ator().get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, y_ref + 40.0, z), Vector3(x, y_ref - 80.0, z), 1))
	return hit.position.y if not hit.is_empty() else y_ref


func _lancar_meteoro(i: int) -> void:
	var a := ator()
	var topo: Vector3 = _braco.ponta if is_instance_valid(_braco) else a.global_position + Vector3.UP * 2.2
	var off := MaguRegras.meteoro_deslocamento(i % MaguRegras.C_METEOROS)
	var alvo := Vector3(_chuva_centro.x + off.x, 0.0, _chuva_centro.z + off.y)
	alvo.y = _chao_em(alvo.x, alvo.z, _chuva_centro.y)
	var t := MaguRegras.meteoro_tempo_de_voo(Vector2(alvo.x - topo.x, alvo.z - topo.z).length())
	var v := MaguRegras.velocidade_balistica(topo, alvo, t)
	ultimo = MaguMeteoro.lancar(a, topo, v, true, Callable(self, "_teto_da_chuva"))
	controlador.mostrar_magu("meteoro", {"origem": topo, "vel": v})


# ---------------------------------------------------------------------------------------------- V
## V (09/12/2026): DOMÍNIO DE LAVA no lugar do corpo de monstro. Apertar só segura o preparo (corpo parado); soltar abre a onda de lava (`MaguDominio`) e o dono segue livre.
## O corpo de monstro (`MaguMonstro`, aura, gotas) fica no código sem ser chamado — GATILHO: apagar `_forma_resta`/`_aura`/`_gota*`/`MaguMonstro` quando o dono aprovar o domínio no playtest.
func _v_comecar() -> void:
	pass


func _v_soltar() -> void:
	var a := ator()
	_dominio = MaguDominio.criar(a, true)
	ultimo = _dominio
	controlador.mostrar_magu("dominio", {})


func _v_acabar() -> void:
	_forma_resta = 0.0
	_gota_espera = -1.0
	_clicando = false
	var a := ator()
	if is_instance_valid(a):
		a.speed_multiplier = _vel_salva
	if is_instance_valid(_monstro):
		_monstro.queue_free()
	_monstro = null
	if is_instance_valid(controlador) and controlador.is_inside_tree():
		controlador.mostrar_magu("monstro", {"ligado": false})


func forma_ativa() -> bool:
	return _forma_resta > 0.0


## CLIQUE do mouse na forma de monstro: os dois braços arremessam uma rajada de gotas de lava (segurar repete no ritmo da recarga).
func clique(apertou: bool) -> void:
	_clicando = apertou
	if apertou:
		_tentar_gotas()


func _tentar_gotas() -> bool:
	var a := ator()
	if _forma_resta <= 0.0 or _gota_cd > 0.0 or _gota_espera >= 0.0 or segurando != "" or a.morrendo or not is_instance_valid(_monstro):
		return false
	_gota_cd = MaguRegras.GOTA_RECARGA
	_gota_espera = MaguRegras.GOTA_SOLTAR
	_monstro.arremessar()
	MaguVisual.som(get_tree(), "magu_carga", _pes(), -6.0)
	controlador.mostrar_magu("arremesso", {})
	return true


func _alvo_das_gotas() -> Vector3:
	var a := ator()
	var olhos := _pes() + Vector3.UP * 1.6
	var dir := direcao_da_mira()
	var melhor: Node3D = null
	var melhor_cos := MaguRegras.GOTA_AJUDA_DE_MIRA
	for t in MaguAcerto.alvos(get_tree(), a):
		var ate := t.global_position - olhos
		var d := ate.length()
		if d < 1.0 or d > MaguRegras.GOTA_ALCANCE:
			continue
		var cs := dir.dot(ate / d)
		if cs > melhor_cos:
			melhor_cos = cs
			melhor = t
	return melhor.global_position if melhor != null else ponto_mirado()


func _teto_das_gotas(alvo: Node3D, quer: float) -> float:
	var id := alvo.get_instance_id()
	var d := MaguRegras.permitido(float(_gota_tomado.get(id, 0.0)), quer, MaguRegras.V_TETO_GOTAS)
	_gota_tomado[id] = float(_gota_tomado.get(id, 0.0)) + d
	return d


func _soltar_gotas() -> void:
	var a := ator()
	if not is_instance_valid(_monstro):
		return
	var centro := _alvo_das_gotas()
	for mao in 2:
		var de := _monstro.mao(mao)
		for i in MaguRegras.GOTAS_POR_MAO:
			var para := centro + MaguRegras.gota_deslocamento(i, mao)
			var t := clampf(de.distance_to(para) / MaguRegras.GOTA_VELOCIDADE, 0.25, 1.6)
			var v := MaguRegras.velocidade_balistica(de, para, t)
			ultimo = MaguGota.lancar(a, de, v, true, Callable(self, "_teto_das_gotas"))
			controlador.mostrar_magu("gota", {"origem": de, "vel": v})
	MaguVisual.som(get_tree(), "magu_disparo", _pes(), -4.0)


func _aura() -> void:
	var a := ator()
	var centro := a.global_position
	for t in MaguAcerto.perto(get_tree(), a, centro, MaguRegras.V_RAIO_DA_AURA):
		var id := t.get_instance_id()
		var d := MaguRegras.permitido(float(_aura_tomado.get(id, 0.0)), MaguRegras.V_DANO_AURA, MaguRegras.V_TETO_AURA)
		_aura_tomado[id] = float(_aura_tomado.get(id, 0.0)) + d
		if d > 0.0:
			MaguAcerto.ferir(a, t, d, centro, MaguAcerto.empurrao_de(t, centro, MaguRegras.EMPURRAO["V_AURA"]))


# ---------------------------------------------------------------------------------------------- por quadro
func _physics_process(dt: float) -> void:
	var a := ator()
	if not is_instance_valid(a):
		return
	if segurando != "":
		_t_seg += dt
		a.velocity = Vector3.ZERO
		if not controlador.fruta_ativa() or a.morrendo or a.get_meta("is_frozen", false):
			cancelar()
			return
		var dir := mira_do_braco() if segurando == "X" else _horizontal()
		if is_instance_valid(_cabeca):
			_cabeca.mira = _horizontal()
		if is_instance_valid(_braco) and _braco.gigante:
			_braco.mira = dir
		_mira_t -= dt
		if _mira_t <= 0.0 and (segurando == "X" or segurando == "Z"):                 # a mira ao vivo para as cópias dos outros peers
			_mira_t = 0.1
			controlador.mostrar_magu_mira(dir)
		if segurando == "C" and not _liberou and _t_seg >= float(MaguRegras.PREPARO["C"]):      # braço pronto: chove enquanto a tecla estiver presa
			_chuva_presa = _disparar()
			return
		if (_liberou and _t_seg >= float(MaguRegras.PREPARO[segurando])) or _t_seg >= MaguRegras.SEGURAR_MAXIMO:
			_disparar()
		return
	if _avanco_resta > 0.0:
		_avanco_resta -= dt
		if _avanco_resta <= 0.0 and a.get_meta("custom_pose", "") == POSE_Z_SOCO:
			a.remove_meta("custom_pose")
	if _chuva:
		_chuva_t += dt
		if _chuva_presa:
			_preso_resta = MaguRegras.C_BRACO_SEGURADO
			_chuva_centro = ponto_mirado()
			if a.get_meta("is_frozen", false):
				_parar_de_chover()
		while (_chuva_presa or _chuva_i < MaguRegras.C_METEOROS) and _chuva_t >= MaguRegras.meteoro_tempo(_chuva_i):
			if _chuva_i > 0 and _chuva_i % MaguRegras.C_METEOROS == 0:          # leva nova: paga e zera o teto por alvo
				var custo: float = MaguRegras.CUSTO["C"] * MaguRegras.C_CUSTO_POR_LEVA_A_MAIS
				if a.energy < custo:
					_parar_de_chover()
					break
				a.gastar_energia(custo)
				controlador._sincronizar_para_o_mod()
				_chuva_tomado.clear()
			_lancar_meteoro(_chuva_i)
			_chuva_i += 1
	if _preso_resta > 0.0:
		_preso_resta -= dt
		a.velocity = Vector3.ZERO
		if _preso_resta <= 0.0:
			_chuva = false
			if is_instance_valid(_braco):
				_braco.recolher()
				_braco = null
			controlador.mostrar_magu("braco", {"ligado": false, "gigante": false, "mira": Vector3.FORWARD})
			if a.get_meta("custom_pose", "") == POSE_C:
				a.remove_meta("custom_pose")
	if _forma_resta > 0.0:
		_forma_resta -= dt
		_aura_t -= dt
		_gota_cd = maxf(0.0, _gota_cd - dt)
		if _aura_t <= 0.0:
			_aura_t = MaguRegras.V_INTERVALO_DA_AURA
			_aura()
		if _gota_espera >= 0.0:
			_gota_espera -= dt
			if _gota_espera < 0.0:
				_gota_espera = -1.0
				_soltar_gotas()
		if _clicando:
			_tentar_gotas()
		if _forma_resta <= 0.0 or a.morrendo:
			_v_acabar()
	if _avanco_resta <= 0.0 and _preso_resta <= 0.0 and not _chuva and _forma_resta <= 0.0:
		ativo = false
	if not controlador.fruta_ativa() or a.morrendo:
		cancelar()


func cancelar() -> void:
	if _forma_resta > 0.0 or is_instance_valid(_monstro):
		_v_acabar()
	segurando = ""
	_liberou = false
	_chuva = false
	_chuva_presa = false
	_preso_resta = 0.0
	_avanco_resta = 0.0
	ativo = false
	if is_instance_valid(_cabeca) and _cabeca.fase == MaguCabeca.Fase.SEGURANDO:
		_cabeca.queue_free()
	_cabeca = null
	if is_instance_valid(_braco):
		_braco.recolher()
	_braco = null
	var a := ator()
	if is_instance_valid(a) and a.get_meta("custom_pose", "") in [POSE_Z, POSE_Z_SOCO, POSE_X, POSE_C]:
		a.remove_meta("custom_pose")
	if is_instance_valid(controlador) and controlador.is_inside_tree():
		controlador.mostrar_magu("cancelar", {})


func _exit_tree() -> void:
	segurando = ""
	_avanco_resta = 0.0
	_preso_resta = 0.0


## Estado das 4 técnicas para o HUD (mesmo formato da Hie/Ushi).
func estados() -> Array:
	var saida := []
	var a := ator()
	for t: String in ["Z", "X", "C", "V"]:
		var n := numero_de(t)
		var custo: float = MaguRegras.CUSTO[t]
		saida.append({"nome": MaguRegras.NOME[t], "tecla": t, "selecionada": false, "custo": custo,
			"recarga": controlador.recarga_da_tecnica(n), "recarga_total": float(MaguRegras.RECARGA[t]),
			"sem_energia": a.energy + 0.001 < custo, "bloqueada": a.max_energy + 0.001 < custo})
	return saida


# ---------------------------------------------------------------------------------------------- REDE: cópias só visuais nos outros peers
var _remoto_braco: MaguBraco
var _remoto_cabeca: MaguCabeca
var _remoto_braco_voando: MaguBraco
var _remoto_monstro: MaguMonstro


func aplicar_remoto(evento: String, d: Dictionary) -> void:
	var a := ator()
	if not is_instance_valid(a):
		return
	match evento:
		"cabeca":
			if is_instance_valid(_remoto_cabeca):
				_remoto_cabeca.queue_free()
			_remoto_cabeca = MaguCabeca.criar(a, false)
			_remoto_cabeca.mira = d.get("mira", Vector3.FORWARD)
		"cabeca_soltar":
			if is_instance_valid(_remoto_cabeca):
				_remoto_cabeca.mira = d.get("mira", Vector3.FORWARD)
				_remoto_cabeca.soltar()
		"braco":
			if bool(d.get("ligado", false)):
				if is_instance_valid(_remoto_braco):
					_remoto_braco.queue_free()
				var g := bool(d.get("gigante", false))
				_remoto_braco = MaguBraco.criar(a, g, float(MaguRegras.PREPARO["X" if g else "C"]), false)
				_remoto_braco.mira = d.get("mira", Vector3.FORWARD)
			elif is_instance_valid(_remoto_braco):
				_remoto_braco.recolher()
				_remoto_braco = null
		"braco_mira":
			if is_instance_valid(_remoto_braco):
				_remoto_braco.mira = d.get("dir", Vector3.FORWARD)
			if is_instance_valid(_remoto_cabeca):
				_remoto_cabeca.mira = d.get("dir", Vector3.FORWARD)
		"braco_voar":
			if is_instance_valid(_remoto_braco):
				_remoto_braco.voar(d.get("dir", Vector3.FORWARD), MaguRegras.X_VELOCIDADE)
				_remoto_braco_voando = _remoto_braco
				_remoto_braco = null
		"braco_explodiu":
			if is_instance_valid(_remoto_braco_voando):
				_remoto_braco_voando.forcar_explosao(d.get("onde", Vector3.ZERO))
				_remoto_braco_voando = null
		"meteoro":
			MaguMeteoro.lancar(a, d.get("origem", Vector3.ZERO), d.get("vel", Vector3.ZERO), false)
		"gota":
			MaguGota.lancar(a, d.get("origem", Vector3.ZERO), d.get("vel", Vector3.ZERO), false)
		"dominio":
			MaguDominio.criar(a, false)
		"monstro":
			if bool(d.get("ligado", false)):
				if not is_instance_valid(_remoto_monstro):
					_remoto_monstro = MaguMonstro.criar(a, false)
			elif is_instance_valid(_remoto_monstro):
				_remoto_monstro.queue_free()
				_remoto_monstro = null
		"arremesso":
			if is_instance_valid(_remoto_monstro):
				_remoto_monstro.arremessar()
		"cancelar":
			if is_instance_valid(_remoto_cabeca) and _remoto_cabeca.fase == MaguCabeca.Fase.SEGURANDO:
				_remoto_cabeca.queue_free()
			if is_instance_valid(_remoto_braco):
				_remoto_braco.recolher()
				_remoto_braco = null
