class_name GuraGura
extends Node
## Gura do Unreal integrada ao controlador real do Modo História.
const POSE_CARGA := {"Z": "gura_z_prep", "X": "gura_x_prep", "C": "gura_c_prep", "V": "gura_v_lift"}
const POSE_GOLPE := {"Z": "gura_z_soco", "X": "gura_x_arremesso", "C": "gura_c_kabutsuchi", "V": "gura_v_tpose"}
var controlador: Node
var segurando := ""
var tempo := 0.0
var liberou := false
var efeito: GuraEfeito
var remoto: GuraEfeito
var projeteis_remotos := {}
var sequencia := 0
var mira_t := 0.0
var mira_cliente := Vector3.ZERO

func ator() -> Player:
	return controlador.ator

func direcao() -> Vector3:
	# 3D (01/12/2026): Z, X e C seguem a mira para cima e para baixo; só o V é horizontal por natureza (cola no solo).
	var d: Vector3 = mira_cliente if controlador.servidor() and not ator()._is_authority and mira_cliente.length_squared() > 0.001 else controlador.olhar()
	return d.normalized() if d.length_squared() > 0.001 else Vector3.FORWARD

func iniciar(t: String) -> bool:
	var a := ator()
	if not controlador.servidor() or not controlador.fruta_ativa() or a.morrendo or not a.corpo_livre_para_golpe():
		return false
	if segurando != "" or not GuraRegras.NUMERO.has(t):
		return false
	if controlador.recarga_da_tecnica(GuraRegras.NUMERO[t]) > 0.0 or a.energy + 0.001 < float(GuraRegras.CUSTO[t]):
		return false
	segurando = t
	tempo = 0.0
	liberou = false
	if t != "V":
		a.velocity = Vector3.ZERO
	a.set_meta("custom_pose", POSE_CARGA[t])
	efeito = GuraEfeito.criar(a, self, t, true)
	sequencia += 1
	efeito.id_lancamento = sequencia
	efeito.dir = direcao()
	controlador.mostrar_gura("iniciar", {"tecla": t, "dir": efeito.dir, "id": sequencia})
	GuraVisual.som(get_tree(), "gura_carga", a.global_position)
	return true

func soltar(t: String) -> bool:
	if t != segurando:
		return false
	liberou = true
	if tempo >= float(GuraRegras.PREPARO[t]):
		_disparar()
	return true

func _disparar() -> void:
	var t := segurando
	if t == "":
		return
	var a := ator()
	if not controlador.fruta_ativa() or a.morrendo or a.energy + 0.001 < float(GuraRegras.CUSTO[t]):
		cancelar()
		return
	segurando = ""
	liberou = false
	a.gastar_energia(float(GuraRegras.CUSTO[t]))
	controlador._sincronizar_para_o_mod()
	controlador.iniciar_recarga(GuraRegras.NUMERO[t], GuraRegras.RECARGA[t])
	var d := direcao()
	if is_instance_valid(efeito):
		efeito.soltar(d)
	controlador.mostrar_gura("soltar", {"tecla": t, "dir": d})
	efeito = null
	GuraFX._pose(a, POSE_GOLPE[t], 0.8)
	_som_do_golpe(t, a)
	if a._is_authority:
		GuraTrinca.lancar(get_tree(), 1.0 if t == "V" else 0.85)

## Som do golpe + o estalo de vidro quebrando que o Unreal toca ao lançar QUALQUER golpe. Roda no servidor e nos clientes.
func _som_do_golpe(t: String, a: Node3D) -> void:
	if not is_instance_valid(a):
		return
	GuraVisual.som(get_tree(), {"Z": "gura_hakua", "X": "gura_kaishin", "C": "gura_shingen", "V": "gura_shima"}[t], a.global_position, 1.0, -5.0)
	GuraVisual.som(get_tree(), "gura_vidro", a.global_position, 1.0, -8.0)   # o estalo soma com o som do golpe: -5/-8 dB mantêm a mixagem abaixo de 1,0 (medido)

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
	# V cola no solo: ao segurar, só a horizontal para (o corpo cai até o chão, sem flutuar); Z/X/C seguram no lugar.
	a.velocity = Vector3(0.0, minf(a.velocity.y, 0.0), 0.0) if segurando == "V" else Vector3.ZERO
	if is_instance_valid(efeito):
		efeito.dir = direcao()
	mira_t -= dt
	if mira_t <= 0.0:
		mira_t = 0.1
		controlador.mostrar_gura_mira(direcao())
	if (liberou and tempo >= float(GuraRegras.PREPARO[segurando])) or tempo >= GuraRegras.SEGURAR_MAXIMO:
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
		controlador.mostrar_gura("cancelar", {})

func estados() -> Array:
	var saida := []
	for t: String in ["Z", "X", "C", "V"]:
		var custo: float = GuraRegras.CUSTO[t]
		saida.append({"nome": GuraRegras.NOME[t], "tecla": t, "selecionada": false, "custo": custo,
			"recarga": controlador.recarga_da_tecnica(GuraRegras.NUMERO[t]), "recarga_total": float(GuraRegras.RECARGA[t]),
			"sem_energia": ator().energy + 0.001 < custo, "bloqueada": ator().max_energy + 0.001 < custo})
	return saida

func aplicar_remoto(evento: String, dados: Dictionary) -> void:
	match evento:
		"iniciar":
			if is_instance_valid(remoto):
				remoto.queue_free()
			var t := str(dados.get("tecla", ""))
			if not GuraRegras.NUMERO.has(t):
				return
			remoto = GuraEfeito.criar(ator(), self, t, false)
			remoto.id_lancamento = int(dados.get("id", 0))
			remoto.dir = dados.get("dir", Vector3.FORWARD)
			ator().set_meta("custom_pose", POSE_CARGA[t])
		"mira":
			if is_instance_valid(remoto) and not remoto.ativo:
				remoto.dir = dados.get("dir", Vector3.FORWARD)
		"soltar":
			var t := str(dados.get("tecla", ""))
			if is_instance_valid(remoto):
				remoto.soltar(dados.get("dir", Vector3.FORWARD))
				if t == "X":
					projeteis_remotos[remoto.id_lancamento] = weakref(remoto)
			if POSE_GOLPE.has(t):
				GuraFX._pose(ator(), POSE_GOLPE[t], 0.8)
			remoto = null
			_som_do_golpe(t, ator())
			if ator()._is_authority:
				GuraTrinca.lancar(get_tree(), 1.0 if t == "V" else 0.85)
		"explodir":
			var id := int(dados.get("id", 0))
			var referencia: WeakRef = projeteis_remotos.get(id)
			var projetil: GuraEfeito = referencia.get_ref() if referencia != null else null
			if is_instance_valid(projetil):
				projetil._explodir(dados.get("ponto", projetil.global_position))
			projeteis_remotos.erase(id)
		"bloco":
			var pos: Vector3 = dados.get("posicao", Vector3.INF)
			var grade := SunaAcerto.grade(get_tree(), pos)
			if grade != null:
				var cel: Vector3i = dados.get("celula", Vector3i.ZERO)
				var cor := GuraVisual.cor_do_bloco(grade.obter(cel))
				grade.definir(cel, GradeVoxel.AR)
				GuraVisual.pedras(get_tree(), GuraVisual.centro_da_celula(cel), cor)
		"vitima":
			var alvo := get_node_or_null(dados.get("caminho", NodePath()))
			if alvo != null:
				GuraTremor.aplicar(alvo, 0.16, 0.5)
		"cancelar":
			if is_instance_valid(remoto) and not remoto.ativo:
				remoto.queue_free()
			remoto = null
			if ator().get_meta("custom_pose", "") in POSE_CARGA.values():
				ator().remove_meta("custom_pose")
