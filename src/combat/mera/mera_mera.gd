class_name MeraMera
extends Node
## Mera Mera no Modo História: X (Hiken), C (Enjōmō) e V (Dai Enkai: Entei) autorais. O Z NÃO passa por aqui:
## é o Kagerō do fluxo do mod (decisão do dono, 02/12/2026: "o Z pode manter a mesma ideia").
## Mesmo contrato do `GuraGura`: segurar carrega, soltar dispara; só o servidor fere; os clientes recebem eventos e desenham.
const POSE_CARGA := {"X": "mera_x_prep", "C": "mera_c_prep", "V": "mera_v_prep"}
const POSE_GOLPE := {"X": "mera_x_soco", "C": "mera_c_circulo", "V": "mera_v_arremesso"}
var controlador: Node
var segurando := ""
var tempo := 0.0
var liberou := false
var efeito: MeraEfeito
var remoto: MeraEfeito
var projeteis_remotos := {}
var sequencia := 0
var mira_t := 0.0
var mira_cliente := Vector3.ZERO

func ator() -> Player:
	return controlador.ator

func direcao() -> Vector3:
	var d: Vector3 = mira_cliente if controlador.servidor() and not ator()._is_authority and mira_cliente.length_squared() > 0.001 else controlador.olhar()
	return d.normalized() if d.length_squared() > 0.001 else Vector3.FORWARD

func iniciar(t: String) -> bool:
	var a := ator()
	if not controlador.servidor() or not controlador.fruta_ativa() or a.morrendo or not a.corpo_livre_para_golpe():
		return false
	if segurando != "" or not MeraRegras.NOME.has(t):
		return false
	if controlador.recarga_da_tecnica(MeraRegras.NUMERO[t]) > 0.0 or a.energy + 0.001 < float(MeraRegras.CUSTO[t]):
		return false
	segurando = t
	tempo = 0.0
	liberou = false
	a.velocity = Vector3(0.0, minf(a.velocity.y, 0.0), 0.0)
	a.set_meta("custom_pose", POSE_CARGA[t])
	efeito = MeraEfeito.criar(a, self, t, true)
	sequencia += 1
	efeito.id_lancamento = sequencia
	efeito.dir = direcao()
	controlador.mostrar_mera("iniciar", {"tecla": t, "dir": efeito.dir, "id": sequencia})
	MeraVisual.som(get_tree(), "mera_carga", a.global_position, 1.0 if t != "V" else 0.7, -6.0)
	return true

func soltar(t: String) -> bool:
	if t != segurando:
		return false
	liberou = true
	if tempo >= float(MeraRegras.PREPARO[t]):
		_disparar()
	return true

func _disparar() -> void:
	var t := segurando
	if t == "":
		return
	var a := ator()
	if not controlador.fruta_ativa() or a.morrendo or a.energy + 0.001 < float(MeraRegras.CUSTO[t]):
		cancelar()
		return
	segurando = ""
	liberou = false
	a.gastar_energia(float(MeraRegras.CUSTO[t]))
	controlador._sincronizar_para_o_mod()
	controlador.iniciar_recarga(MeraRegras.NUMERO[t], MeraRegras.RECARGA[t])
	var d := direcao()
	var dados := {"tecla": t, "dir": d}
	if is_instance_valid(efeito):
		var centro := Vector3.INF
		var carga := -1.0
		if t == "C":
			centro = efeito._centro_da_mira()
			dados["ponto"] = centro
		elif t == "V":
			carga = MeraRegras.carga_v(efeito.idade)
			dados["carga"] = carga
		efeito.soltar(d, centro, carga)
	controlador.mostrar_mera("soltar", dados)
	efeito = null
	_pose_do_golpe(t, a)

## Pose do golpe pela duração dela; só limpa se ainda for a nossa (o jogador encadeia golpes).
func _pose_do_golpe(t: String, a: Node3D) -> void:
	if not is_instance_valid(a):
		return
	var nome: String = POSE_GOLPE[t]
	a.set_meta("custom_pose", nome)
	get_tree().create_timer(float(MeraPoses.DURACAO[nome])).timeout.connect(func() -> void:
		if is_instance_valid(a) and a.get_meta("custom_pose", "") == nome:
			a.remove_meta("custom_pose"))

func _physics_process(dt: float) -> void:
	if not controlador.servidor() and is_instance_valid(ator()) and ator()._is_authority and is_instance_valid(remoto) and not remoto.ativo:
		mira_t -= dt
		if mira_t <= 0.0:
			mira_t = 0.1
			controlador.pedir_mira_gura(controlador.olhar())
	if segurando == "":
		return
	var a := ator()
	if not is_instance_valid(a) or not controlador.fruta_ativa() or a.morrendo or a.get_meta("is_frozen", false):
		cancelar()
		return
	tempo += dt
	a.velocity = Vector3(0.0, minf(a.velocity.y, 0.0), 0.0)         # segurando: preso (cai até o chão, sem flutuar)
	if is_instance_valid(efeito):
		efeito.dir = direcao()
	mira_t -= dt
	if mira_t <= 0.0:
		mira_t = 0.1
		controlador.mostrar_mera_mira(direcao())
	if (liberou and tempo >= float(MeraRegras.PREPARO[segurando])) or tempo >= MeraRegras.SEGURAR_MAXIMO:
		_disparar()

func paralisa() -> bool:
	return segurando != ""

func cancelar() -> void:
	var tinha_carga := segurando != ""
	segurando = ""
	liberou = false
	if is_instance_valid(efeito):
		efeito.queue_free()
	efeito = null
	var a := ator()
	if is_instance_valid(a) and a.get_meta("custom_pose", "") in POSE_CARGA.values():
		a.remove_meta("custom_pose")
	if tinha_carga and is_instance_valid(controlador) and controlador.is_inside_tree():
		controlador.mostrar_mera("cancelar", {})

## As três técnicas autorais para o HUD (o Z entra pelo fluxo do mod, no controlador).
func estados() -> Array:
	var saida := []
	for t: String in ["X", "C", "V"]:
		var custo: float = MeraRegras.CUSTO[t]
		saida.append({"nome": MeraRegras.NOME[t], "tecla": t, "selecionada": false, "custo": custo,
			"recarga": controlador.recarga_da_tecnica(MeraRegras.NUMERO[t]), "recarga_total": float(MeraRegras.RECARGA[t]),
			"sem_energia": ator().energy + 0.001 < custo, "bloqueada": ator().max_energy + 0.001 < custo})
	return saida

func aplicar_remoto(evento: String, dados: Dictionary) -> void:
	match evento:
		"iniciar":
			if is_instance_valid(remoto):
				remoto.queue_free()
			var t := str(dados.get("tecla", ""))
			if not MeraRegras.NOME.has(t):
				return
			remoto = MeraEfeito.criar(ator(), self, t, false)
			remoto.id_lancamento = int(dados.get("id", 0))
			remoto.dir = dados.get("dir", Vector3.FORWARD)
			ator().set_meta("custom_pose", POSE_CARGA[t])
		"mira":
			if is_instance_valid(remoto) and not remoto.ativo:
				remoto.dir = dados.get("dir", Vector3.FORWARD)
		"soltar":
			var t := str(dados.get("tecla", ""))
			if is_instance_valid(remoto):
				remoto.soltar(dados.get("dir", Vector3.FORWARD), dados.get("ponto", Vector3.INF), float(dados.get("carga", -1.0)))
				if t == "X" or t == "V":
					projeteis_remotos[remoto.id_lancamento] = weakref(remoto)
			if POSE_GOLPE.has(t):
				_pose_do_golpe(t, ator())
			remoto = null
		"explodir":
			var id := int(dados.get("id", 0))
			var referencia: WeakRef = projeteis_remotos.get(id)
			var projetil: MeraEfeito = referencia.get_ref() if referencia != null else null
			if is_instance_valid(projetil):
				var ponto: Vector3 = dados.get("ponto", projetil.global_position)
				if projetil.tecla == "X":
					projetil._explodir_x(ponto, null)
				else:
					projetil.carga = float(dados.get("carga", projetil.carga))
					projetil._explodir_v(ponto)
			projeteis_remotos.erase(id)
		"cancelar":
			if is_instance_valid(remoto) and not remoto.ativo:
				remoto.queue_free()
			remoto = null
			if ator().get_meta("custom_pose", "") in POSE_CARGA.values():
				ator().remove_meta("custom_pose")
