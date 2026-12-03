class_name MokuMoku
extends Node
## Moku Moku do Unreal (kit canônico, 02/12/2026) integrada ao controlador do Modo História; substitui a Moku traduzida do mod.
## Mesmo molde da `GuraGura`: segurar arma (corpo preso, fumaça na mão), soltar dispara depois do preparo. Servidor decide e fere; convidados só desenham.
const POSE_CARGA := {"Z": "gura_z_prep", "X": "gura_x_prep", "C": "gura_c_prep", "V": "gura_v_lift"}
const POSE_GOLPE := {"Z": "gura_z_soco", "X": "gura_x_arremesso", "C": "gura_z_soco", "V": "gura_v_tpose"}
var controlador: Node
var segurando := ""
var tempo := 0.0
var liberou := false
var mira_cliente := Vector3.ZERO
var investida := 0.0               # segundos que faltam do jato do White Launcher (o corpo é levado)
var dir_investida := Vector3.FORWARD
var _c_fumaca_t := 0.0             # quanto o corpo ainda fica em fumaça depois do C (o jato dura 0,28 s: curto demais para ler a transformação)
var ultimo: MokuEfeito             # o último efeito disparado (para os testes)
var corpo: MokuCorpo               # F: Corpo de Fumaça (voo livre)


func _ready() -> void:
	corpo = MokuCorpo.new()
	corpo.name = "CorpoDeFumaca"
	corpo.moku = self
	add_child(corpo)


func ator() -> Player:
	return controlador.ator


func direcao() -> Vector3:
	var d: Vector3 = mira_cliente if controlador.servidor() and not ator()._is_authority and mira_cliente.length_squared() > 0.001 else controlador.olhar()
	return d.normalized() if d.length_squared() > 0.001 else Vector3.FORWARD


func iniciar(t: String) -> bool:
	var a := ator()
	if not controlador.servidor() or not controlador.fruta_ativa() or a.morrendo:
		return false
	if corpo.ativo and MokuRegras.NUMERO.has(t):
		corpo.desligar()                  # apertar técnica desfaz a forma de fumaça (regra das logias), mesmo se o golpe não sair
	if not a.corpo_livre_para_golpe():
		return false
	if segurando != "" or investida > 0.0 or not MokuRegras.NUMERO.has(t):
		return false
	if controlador.recarga_da_tecnica(MokuRegras.NUMERO[t]) > 0.0 or a.energy + 0.001 < float(MokuRegras.CUSTO[t]):
		return false
	segurando = t
	tempo = 0.0
	liberou = false
	a.velocity = Vector3.ZERO
	a.set_meta("custom_pose", POSE_CARGA[t])
	_fumaca_da_carga(a, t)
	controlador.mostrar_moku("iniciar", {"tecla": t})
	return true


const SOM_CARGA := {"Z": "moku_punho_carga", "X": "moku_cipo_carga", "C": "moku_lancador_carga", "V": "moku_white_out_carga"}
const SOM_GOLPE := {"Z": "moku_punho_soco", "X": "moku_cipo_sobe", "C": "moku_lancador_tiro", "V": "moku_white_out_nuvem"}


func _fumaca_da_carga(a: Node3D, t: String) -> void:
	var mao := a.global_position + Vector3.UP * 1.1 + direcao() * 0.5
	MokuFumaca.nuvem(get_tree(), mao, 4, 1.2, 0.7, 0.6)
	MokuFumaca.fiapos(get_tree(), mao, 8, 2.2)
	MokuFumaca.som(get_tree(), SOM_CARGA.get(t, "moku_sopro"), a.global_position, -4.0)


func soltar(t: String) -> bool:
	if t != segurando:
		return false
	liberou = true
	if tempo >= float(MokuRegras.PREPARO[t]):
		_disparar()
	return true


func _disparar() -> void:
	var t := segurando
	if t == "":
		return
	var a := ator()
	if not controlador.fruta_ativa() or a.morrendo or a.energy + 0.001 < float(MokuRegras.CUSTO[t]):
		cancelar()
		return
	segurando = ""
	liberou = false
	a.gastar_energia(float(MokuRegras.CUSTO[t]))
	controlador._sincronizar_para_o_mod()
	controlador.iniciar_recarga(MokuRegras.NUMERO[t], MokuRegras.RECARGA[t])
	var d := direcao()
	var ponto := _ponto(t, a, d)
	ultimo = _lancar(t, a, d, ponto, true)
	controlador.mostrar_moku("soltar", {"tecla": t, "dir": d, "ponto": ponto})


## Onde o efeito nasce: Z/X à frente do peito, C no corpo, V no chão mirado.
func _ponto(t: String, a: Node3D, d: Vector3) -> Vector3:
	var plano := Vector3(d.x, 0.0, d.z).normalized() if Vector3(d.x, 0.0, d.z).length_squared() > 0.0001 else Vector3.FORWARD
	match t:
		"Z", "X": return a.global_position + Vector3.UP * 1.1 + plano * 0.8
		"C": return a.global_position + Vector3.UP * 0.9
	var olho: Vector3 = a.global_position + Vector3.UP * 1.6
	var cam := a.get_viewport().get_camera_3d() if a.is_inside_tree() and a._is_authority else null
	if cam != null:
		olho = cam.global_position
	var p := MokuRegras.mira_no_chao(olho, d, a.global_position)
	var solo := GuraVisual.chao(get_tree(), p, [a.get_rid()], 6.0, 20.0)
	return solo if solo != Vector3.INF else p


## Cria o efeito (servidor com dano; convidado só o desenho) e a resposta do corpo.
func _lancar(t: String, a: Player, d: Vector3, ponto: Vector3, com_dano: bool) -> MokuEfeito:
	var e := MokuEfeito.criar(a, t, com_dano, d, ponto)
	if t == "C":
		investida = MokuRegras.C_TEMPO
		dir_investida = e.dir
		_corpo_do_c(a, true)                       # pedido do dono (02/12): o corpo vira fumaça durante o C
		_c_fumaca_t = MokuRegras.C_TEMPO + MokuRegras.C_RECOMPOR
	if a.get_meta("custom_pose", "") in POSE_CARGA.values():
		a.remove_meta("custom_pose")
	GuraFX._pose(a, POSE_GOLPE[t], 0.7 if t != "V" else 1.0)
	MokuFumaca.som(get_tree(), SOM_GOLPE[t], a.global_position, -3.0)
	MokuFumaca.fiapos(get_tree(), a.global_position + Vector3.UP * 1.1 + e.dir * 0.6, 10, 4.0, e.dir * 3.0)
	return e


func _physics_process(dt: float) -> void:
	if investida > 0.0:
		investida = maxf(investida - dt, 0.0)
		if investida <= 0.0 and is_instance_valid(ator()):                        # o jato acaba: o corpo para (sem isto o embalo dobrava a distância, 17,9 m medidos)
			ator().velocity = Vector3(0.0, minf(ator().velocity.y, 0.0), 0.0)
	if _c_fumaca_t > 0.0:
		_c_fumaca_t -= dt
		if _c_fumaca_t <= 0.0 and is_instance_valid(ator()):
			_corpo_do_c(ator(), false)
	if not controlador.servidor() and is_instance_valid(ator()) and ator()._is_authority and segurando != "":
		controlador.pedir_mira_gura(controlador.olhar())
	if segurando == "":
		return
	var a := ator()
	if not is_instance_valid(a) or not controlador.fruta_ativa() or a.morrendo or a.get_meta("is_frozen", false):
		cancelar()
		return
	tempo += dt
	a.velocity = Vector3(0.0, minf(a.velocity.y, 0.0), 0.0)
	if (liberou and tempo >= float(MokuRegras.PREPARO[segurando])) or tempo >= MokuRegras.SEGURAR_MAXIMO:
		_disparar()


func paralisa() -> bool:
	return segurando != ""


func controla_movimento() -> bool:
	return segurando != "" or investida > 0.0 or corpo.ativo


## Segurando: preso (só cai). No jato do White Launcher: o corpo vai na direção mirada. F: voo livre.
func velocidade(atual: Vector3, dt := 1.0 / 60.0, q: MoveFrame = null) -> Vector3:
	if corpo.ativo and q != null and segurando == "" and investida <= 0.0:
		return corpo.velocidade(dt, q)
	if investida > 0.0:
		return MokuRegras.velocidade_do_jato(dir_investida, ator().is_on_floor())
	return Vector3(0.0, minf(atual.y, 0.0), 0.0)


## Esconde/mostra o modelo durante o jato do C. Marca própria (não a do F): o F desliga ao iniciar técnica e não pode
## apagar a forma do C no meio. A fumaça que ocupa o lugar do corpo é a forma `jato` do efeito; aqui só o "puf" de entrada e saída.
func _corpo_do_c(a: Player, fumaca: bool) -> void:
	if not is_instance_valid(a) or a.get_meta("moku_c_fumaca", false) == fumaca:
		return
	a.set_meta("moku_c_fumaca", fumaca)
	MokuVeu.garantir(get_tree())
	a._atualizar_visibilidade_corpo()
	var peito := a.global_position + Vector3.UP * 1.0
	MokuFumaca.nuvem(get_tree(), peito, 8, 1.8, 1.0, 2.5)


func cancelar() -> void:
	if is_instance_valid(corpo) and corpo.ativo:
		if controlador.servidor(): corpo.desligar()
		else: corpo._aplicar(false)
	var tinha := segurando != ""
	segurando = ""
	liberou = false
	investida = 0.0
	var a := ator()
	_c_fumaca_t = 0.0
	if is_instance_valid(a) and a.get_meta("moku_c_fumaca", false):
		_corpo_do_c(a, false)
	if is_instance_valid(a) and a.get_meta("custom_pose", "") in POSE_CARGA.values():
		a.remove_meta("custom_pose")
	if tinha and is_instance_valid(controlador) and controlador.is_inside_tree():
		controlador.mostrar_moku("cancelar", {})


func estados() -> Array:
	var saida := []
	for t: String in ["Z", "X", "C", "V"]:
		var custo: float = MokuRegras.CUSTO[t]
		saida.append({"nome": MokuRegras.NOME[t], "tecla": t, "selecionada": false, "custo": custo,
			"recarga": controlador.recarga_da_tecnica(MokuRegras.NUMERO[t]), "recarga_total": float(MokuRegras.RECARGA[t]),
			"sem_energia": ator().energy + 0.001 < custo, "bloqueada": ator().max_energy + 0.001 < custo})
	saida.append({"nome": MokuRegras.F_NOME + (" (%d s)" % ceili(corpo.restante) if corpo.ativo else ""), "tecla": "F", "selecionada": corpo.ativo,
		"custo": MokuRegras.F_CUSTO, "recarga": controlador.recarga_da_tecnica(MokuRegras.F_NUMERO), "recarga_total": MokuRegras.F_RECARGA,
		"sem_energia": ator().energy + 0.001 < MokuRegras.F_CUSTO, "bloqueada": false})
	return saida


## Convidados: o servidor manda iniciar/soltar/cancelar; aqui só desenho (sem dano, sem gastar energia).
func aplicar_remoto(evento: String, dados: Dictionary) -> void:
	var a := ator()
	if not is_instance_valid(a):
		return
	match evento:
		"iniciar":
			var t := str(dados.get("tecla", ""))
			if POSE_CARGA.has(t):
				a.set_meta("custom_pose", POSE_CARGA[t])
				_fumaca_da_carga(a, t)
		"soltar":
			var t := str(dados.get("tecla", ""))
			if MokuRegras.NUMERO.has(t):
				_lancar(t, a, dados.get("dir", Vector3.FORWARD), dados.get("ponto", a.global_position), false)
		"corpo":
			corpo._aplicar(bool(dados.get("ligado", false)))
		"tremor":
			TremorDeImpacto.em(get_tree(), dados.get("ponto", a.global_position), float(dados.get("forca", 0.0)))
		"cancelar":
			if a.get_meta("custom_pose", "") in POSE_CARGA.values():
				a.remove_meta("custom_pose")
