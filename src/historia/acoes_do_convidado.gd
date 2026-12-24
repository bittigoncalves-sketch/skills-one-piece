extends Node
## AÇÕES DO CONVIDADO (24/12/2026): soco direcional, espada, guarda e leme. O convidado faz o gesto na tela dele e PEDE; dano e barco são
## decididos no anfitrião. O nó existe nos dois lados com o mesmo caminho: `ModoHistoria/AcoesDoConvidado`.

const Barco := preload("res://src/historia/navios/barco.gd")
const ALCANCE_DO_LEME := 14.0            # do corpo do convidado ao posto de comando
const PERIODO_DO_COMANDO := 0.1
const Canhoes := preload("res://src/historia/navios/canhoes.gd")
var _canhoes := {}                        # id do convidado → canhões (recarga)

signal xp_ganho(id: int, derrotou: bool)

var jogadores: Node3D                     # o nó `Players`
# convidado
var espelho: EspelhoDeEntidades
var jogador_de: Callable
var _navio: Node3D = null                 # o barco (fantoche) que estou conduzindo
var _posto_local := Vector3.ZERO
var _t := 0.0
# servidor
var _lemes := {}                          # id do convidado → barco de verdade


func _ready() -> void:
	name = "AcoesDoConvidado"


func _servidor() -> bool:
	return multiplayer.has_multiplayer_peer() and multiplayer.is_server()


func _corpo(id: int) -> Player:
	return jogadores.get_node_or_null(str(id)) as Player if jogadores != null else null


# ---------------------------------------------------------------- servidor
## Liga o corpo do convidado no anfitrião: cada golpe que acerta um inimigo vale XP.
func ligar_corpo(jogador: Player) -> void:
	var ex := jogador.combate_direcional as ExecutorCorpoACorpo
	if ex == null:
		return
	var id := jogador.get_multiplayer_authority()
	ex.contato.connect(func(_i, alvo: Node3D, resultado: int, _l, _p, _g) -> void:
		if resultado == ResolucaoDeContato.Resultado.ACERTO and is_instance_valid(alvo) and alvo.get("health") != null:
			xp_ganho.emit(id, float(alvo.get("health")) <= 0.0))


@rpc("any_peer", "call_remote", "reliable")
func _atacar(direcao: int) -> void:
	var j := _corpo(multiplayer.get_remote_sender_id())
	if not _servidor() or j == null or direcao < 0 or direcao >= GolpeDirecional.Direcao.size():
		return
	var ex := j.combate_direcional as ExecutorCorpoACorpo
	if ex != null:
		ex.pedir_ataque(direcao as GolpeDirecional.Direcao)      # o executor recusa o que o corpo não pode fazer agora


@rpc("any_peer", "call_remote", "reliable")
func _guarda(erguida: bool) -> void:
	var j := _corpo(multiplayer.get_remote_sender_id())
	if not _servidor() or j == null or j.combate_direcional == null:
		return
	if erguida:
		j.combate_direcional.erguer_guarda()
	else:
		j.combate_direcional.baixar_guarda()


@rpc("any_peer", "call_remote", "reliable")
func _pedir_leme() -> void:
	var id := multiplayer.get_remote_sender_id()
	var j := _corpo(id)
	if not _servidor() or j == null or _lemes.has(id):
		return
	var melhor: Node3D = null
	var menor := ALCANCE_DO_LEME
	for b: Node in get_tree().get_nodes_in_group("barcos_historia"):
		if b is Barco and not b.has_meta("piloto"):
			var d := (b as Barco).posto().distance_to(j.global_position)
			if d < menor:
				menor = d
				melhor = b
	if melhor == null or espelho == null:
		return
	var barco := melhor as Barco
	_lemes[id] = barco
	barco.set_meta("piloto", j.get_instance_id())
	barco.definir_pilotado(true)
	_leme_concedido.rpc_id(id, espelho._chave_no_servidor(barco), barco.to_local(barco.posto() + Vector3.UP * 0.85))


@rpc("any_peer", "call_remote", "unreliable_ordered")
func _comando(acelerador: float, leme: float) -> void:
	var barco: Variant = _lemes.get(multiplayer.get_remote_sender_id())
	if _servidor() and is_instance_valid(barco):
		(barco as Barco).definir_comando(acelerador, leme)         # o barco limita os valores


@rpc("any_peer", "call_remote", "reliable")
func _soltar_leme() -> void:
	if _servidor():
		liberar(multiplayer.get_remote_sender_id())


func liberar(id: int) -> void:
	var barco: Variant = _lemes.get(id)
	_lemes.erase(id)
	if is_instance_valid(barco):
		(barco as Barco).remove_meta("piloto")
		(barco as Barco).definir_pilotado(false)


# ---------------------------------------------------------------- convidado
@rpc("any_peer", "call_remote", "reliable")
func premio(nivel_inimigo: int, tipo: int, alvos: Array, ato: String, bau: Array) -> void:
	var cena := get_parent()
	if multiplayer.get_remote_sender_id() == 1 and cena.has_method("premio_de_abate"):
		cena.premio_de_abate(nivel_inimigo, tipo, alvos, ato, bau)


## Liga os pedidos ao corpo local (o `jogador` que este convidado controla).
func ligar_local(jogador: Player) -> void:
	var ex := jogador.combate_direcional as ExecutorCorpoACorpo
	if ex == null:
		return
	ex.golpe_iniciado.connect(func(golpe: GolpeDirecional, _id: int) -> void: _atacar.rpc_id(1, int(golpe.direcao)))
	ex.estado_mudou.connect(func(anterior: int, novo: int) -> void:
		if novo == ExecutorCorpoACorpo.Estado.GUARDA:
			_guarda.rpc_id(1, true)
		elif anterior == ExecutorCorpoACorpo.Estado.GUARDA:
			_guarda.rpc_id(1, false))


@rpc("any_peer", "call_remote", "reliable")
func _leme_concedido(chave: String, posto_local: Vector3) -> void:
	if multiplayer.get_remote_sender_id() != 1 or espelho == null:
		return
	var navio := espelho.no_de(chave)
	var j: Player = jogador_de.call()
	if navio == null or j == null:
		_soltar_leme.rpc_id(1)
		return
	_navio = navio
	_posto_local = posto_local
	j.navegacao = self                        # o `Player` chama `atualizar`/`sair` como faz com o leme do anfitrião
	j.velocity = Vector3.ZERO


func _unhandled_input(evento: InputEvent) -> void:
	var k := evento as InputEventKey
	if k == null or not k.pressed or k.echo or (k.keycode != KEY_Y and k.physical_keycode != KEY_Y) or _servidor() or not jogador_de.is_valid():
		return
	var j: Player = jogador_de.call()
	if j == null:
		return
	if ativo():
		sair()
	elif j.navegacao == null and espelho != null and espelho.navio_perto(j.global_position, ALCANCE_DO_LEME + 8.0):
		_pedir_leme.rpc_id(1)
	else:
		return                                    # sem barco do anfitrião por perto: o Y segue para montaria, barco próprio ou doma
	get_viewport().set_input_as_handled()


func ativo() -> bool:
	return is_instance_valid(_navio)


func atualizar(delta: float) -> bool:
	var j: Player = jogador_de.call()
	if not ativo() or j == null:
		return false
	if j.health <= 0:
		sair(true)
		return false
	var hud := get_tree().get_first_node_in_group("hud")
	var livre: bool = hud == null or not hud.is_menu_open()
	var acelerador := float(Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)) - float(Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))
	var leme := float(Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	_t -= delta
	if _t <= 0.0:
		_t = PERIODO_DO_COMANDO
		_comando.rpc_id(1, acelerador if livre else 0.0, leme if livre else 0.0)
	j.global_position = _navio.global_transform * _posto_local
	j.velocity = Vector3.ZERO
	return true


func sair(_forcar := false, _preservar := false) -> bool:
	var j: Player = jogador_de.call() if jogador_de.is_valid() else null
	if j != null and j.navegacao == self:
		j.navegacao = null
	_navio = null
	if multiplayer.has_multiplayer_peer() and not multiplayer.is_server():
		_soltar_leme.rpc_id(1)
	return true


func liberar_para_captura() -> bool:
	return sair(true)


## Clique no leme: o anfitrião dispara (a tripulação a bordo é a dele).
func disparar_canhoes(lado: int) -> int:
	if ativo():
		_pedir_canhoes.rpc_id(1, lado)
	return 0


@rpc("any_peer", "call_remote", "reliable")
func _pedir_canhoes(lado: int) -> void:
	var id := multiplayer.get_remote_sender_id()
	var barco: Variant = _lemes.get(id)
	if not _servidor() or absi(lado) != 1 or not is_instance_valid(barco):
		return
	var comando: Variant = get_parent().get("_navegacao")
	if not _canhoes.has(id):
		_canhoes[id] = Canhoes.new()                               # a recarga é por piloto
	var r: Dictionary = _canhoes[id].disparar(barco, lado, comando.tripulacao.size() if comando != null else 0, _corpo(id))
	var texto := "Bordo %s: %d canhões" % ["esquerdo" if lado < 0 else "direito", int(r.tiros)] if int(r.tiros) > 0 else str(r.motivo)
	if texto != "Recarregando":
		_aviso_do_leme.rpc_id(id, texto)


@rpc("any_peer", "call_remote", "reliable")
func _aviso_do_leme(texto: String) -> void:
	var hud: Variant = get_parent().get("_hud")
	if multiplayer.get_remote_sender_id() == 1 and hud != null:
		hud.avisar(texto)
