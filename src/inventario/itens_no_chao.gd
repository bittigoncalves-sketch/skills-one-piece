class_name ItensNoChao
extends Node
## ITENS NO CHÃO (16/12/2026, pedido do dono): descartar na mochila NÃO apaga o item — ele cai no chão e quem passar perto pega, inclusive outro jogador
## (passar item no multiplayer). O mundo é do SERVIDOR (o anfitrião, ou o próprio jogador no modo solo): é ele quem cria, aceita o pegar e apaga; os outros
## processos só desenham (`ItemNoChao`). Mesmo modelo de rede do espelho de entidades: o servidor decide, o resto obedece.
## Limites: 200 itens no mundo (o mais antigo some primeiro), somem sozinhos em 5 min, quem largou espera 1,5 s para pegar de volta (senão o item voltaria na hora).

const ALCANCE_HORIZONTAL := 1.6
const ALTURA_DA_ORIGEM := 0.9              # a origem do jogador fica a ~0,9 m dos pés (centro da cápsula)
const ABAIXO_DOS_PES := 0.5                # o item pode estar até 0,5 m abaixo dos pés (degrau) ...
const ACIMA_DOS_PES := 2.0                 # ... e até 2 m acima (a altura do jogador)
const ESPERA_DE_QUEM_LARGOU := 1.5
const VIDA := 300.0
const MAXIMO := 200
const INTERVALO_DE_PEGAR := 0.1

var progressao: ProgressaoDoPersonagem
var jogador_de: Callable                   # () -> Player do processo (null = ainda sem jogador)
var avisar: Callable = Callable()          # (texto) -> void; o aviso da HUD
var jogador_do_peer: Callable = Callable() # (id do peer) -> Player; só o SERVIDOR usa, para conferir quem pede para pegar
## Só um convidado COM mochila define isto: `(id) -> int` = quantos cabem. Sem ele o convidado vê o item mas não pede para pegar.
var capacidade: Callable = Callable()
## `(id, n, dano, extra) -> void`: o convidado guarda o que o servidor entregou.
var receptor: Callable = Callable()
var itens := {}                            # uid -> ItemNoChao
var _proximo := 1
var _relogio := 0.0


func ligar(prog: ProgressaoDoPersonagem) -> void:
	progressao = prog
	prog.item_largado.connect(_ao_largar)


## O jogador deste processo largou algo: sai da frente dele com um arremesso curto.
func _ao_largar(id: String, n: int, dano: int, extra: Dictionary) -> void:
	var j: Node3D = jogador_de.call() if jogador_de.is_valid() else null
	if j == null or n <= 0:
		return
	var frente := -j.global_basis.z
	frente.y = 0.0
	frente = frente.normalized() if frente.length() > 0.01 else Vector3.FORWARD
	var origem := j.global_position + Vector3.UP * 1.3 + frente * 0.6
	var vel := frente * 3.2 + Vector3.UP * 2.2
	_criar_no_mundo(id, n, dano, extra, origem, vel, _meu_peer())


func _meu_peer() -> int:
	return get_multiplayer().get_unique_id() if get_multiplayer().has_multiplayer_peer() else 1


func _servidor() -> bool:
	var mp := get_multiplayer()
	return not mp.has_multiplayer_peer() or mp.is_server()


## Os outros processos conectados (convidados do co-op); vazio no modo solo.
func _convidados() -> PackedInt32Array:
	var mp := get_multiplayer()
	return mp.get_peers() if mp.has_multiplayer_peer() and not mp.multiplayer_peer is OfflineMultiplayerPeer else PackedInt32Array()


func _gf() -> Node:
	return get_node("/root/GameFlow")


## SERVIDOR: cria o item e conta aos convidados.
func _criar_no_mundo(id: String, n: int, dano: int, extra: Dictionary, de: Vector3, vel: Vector3, dono: int) -> ItemNoChao:
	var it := _criar(id, n, dano, extra, de, vel, dono)
	for c in _convidados():
		_gf().rpc_id(c, "_item_chao_criar", it.uid, id, n, dano, extra, de, vel, dono)
	return it


## Cria o item no mundo deste processo. Devolve o `ItemNoChao`.
func _criar(id: String, n: int, dano: int, extra: Dictionary, de: Vector3, vel: Vector3, dono: int, uid := 0) -> ItemNoChao:
	if uid == 0:
		uid = _proximo
		_proximo += 1
	while itens.size() >= MAXIMO:
		_remover(_mais_antigo())
	var it := ItemNoChao.new()
	it.iniciar(uid, id, n, dano, extra, de, vel)
	it.dono_peer = dono
	it.espera = ESPERA_DE_QUEM_LARGOU
	itens[uid] = it
	add_child(it)
	return it


func _mais_antigo() -> int:
	var melhor := -1
	var idade := -1.0
	for u in itens:
		if (itens[u] as ItemNoChao).idade > idade:
			idade = (itens[u] as ItemNoChao).idade
			melhor = u
	return melhor


## Tira do mundo e, no servidor, conta aos convidados.
func _remover(uid: int) -> void:
	if not itens.has(uid):
		return
	_apagar(uid)
	if _servidor():
		for c in _convidados():
			_gf().rpc_id(c, "_item_chao_remover", uid)


func _mudar_quantidade(it: ItemNoChao, n: int) -> void:
	it.definir_quantidade(n)
	if _servidor():
		for c in _convidados():
			_gf().rpc_id(c, "_item_chao_quantidade", it.uid, n)


func _apagar(uid: int) -> void:
	var it: ItemNoChao = itens.get(uid)
	itens.erase(uid)
	if it != null and is_instance_valid(it):
		it.queue_free()


func _physics_process(dt: float) -> void:
	_relogio += dt
	if _servidor():
		for u in itens.keys():
			if (itens[u] as ItemNoChao).idade >= VIDA:
				_remover(u)
	if _relogio < INTERVALO_DE_PEGAR:
		return
	_relogio = 0.0
	_pegar_perto()


## O jogador deste processo encostou num item pousado? Pega o que couber; o resto fica no chão.
func _pegar_perto() -> void:
	var j: Node3D = jogador_de.call() if jogador_de.is_valid() else null
	if j == null or (progressao == null and not capacidade.is_valid()):
		return
	for u in itens.keys():
		var it: ItemNoChao = itens.get(u)
		if it == null or not it.pousou:
			continue
		if it.espera > 0.0 and it.dono_peer == _meu_peer():
			continue
		if not _ao_alcance(it, j, 1.0):
			continue
		if _servidor():
			_entregar_a_mim(it)
		else:
			_pedir_ao_servidor(it)


## CONVIDADO: pede o item ao servidor, dizendo quantos cabem na mochila dele. O servidor confere tudo de novo.
func _pedir_ao_servidor(it: ItemNoChao) -> void:
	if not capacidade.is_valid() or not receptor.is_valid():
		return
	var cabe := int(capacidade.call(it.id))
	if cabe <= 0 or it.pedido_em > 0.0:
		return
	it.pedido_em = 1.0                                   # um pedido por segundo por item (a resposta leva um instante)
	_gf().rpc_id(1, "_item_chao_pegar", it.uid, cabe)


## O item está ao alcance do jogador `j`? `folga` alarga a caixa (o servidor tolera a defasagem da rede).
func _ao_alcance(it: ItemNoChao, j: Node3D, folga: float) -> bool:
	var d := it.global_position - j.global_position
	var acima_dos_pes := d.y + ALTURA_DA_ORIGEM
	return Vector2(d.x, d.z).length() <= ALCANCE_HORIZONTAL * folga and acima_dos_pes >= -ABAIXO_DOS_PES * folga and acima_dos_pes <= ACIMA_DOS_PES * folga


func _entregar_a_mim(it: ItemNoChao) -> void:
	if not _servidor():
		return
	if not progressao.pode_pegar(it.id, it.extra):
		return
	var pegou := it.quantidade
	if ItensDoJogo.e_do_jogo(it.id):
		progressao.ao_pegar(it.id, it.extra)
		pegou = it.quantidade
		_remover(it.uid)
	else:
		var pilha := InventarioMinecraft.nova(it.id, it.quantidade)
		pilha.dano = it.dano
		var resto := progressao.inventario.inserir(pilha)
		pegou = it.quantidade - resto.quantidade
		if pegou <= 0:
			return                                     # mochila cheia: fica no chão
		if resto.quantidade > 0:
			_mudar_quantidade(it, resto.quantidade)
		else:
			_remover(it.uid)
	if avisar.is_valid():
		avisar.call("Pegou %d × %s" % [pegou, RegrasDeItens.nome(it.id)])


# ------------------------------------------------------------------ rede (chamado pelo GameFlow)
## CONVIDADO: o servidor criou um item.
func receber_criado(uid: int, id: String, n: int, dano: int, extra: Dictionary, de: Vector3, vel: Vector3, dono: int) -> void:
	if _servidor() or itens.has(uid):
		return
	_criar(id, n, dano, extra, de, vel, dono, uid)


func receber_removido(uid: int) -> void:
	if not _servidor():
		_apagar(uid)


func receber_quantidade(uid: int, n: int) -> void:
	var it: ItemNoChao = itens.get(uid)
	if it != null and not _servidor():
		it.definir_quantidade(n)


## SERVIDOR: um convidado chegou/voltou à cena e pede o que já está no chão.
func enviar_tudo_a(peer: int) -> void:
	if not _servidor():
		return
	for u in itens:
		var it: ItemNoChao = itens[u]
		_gf().rpc_id(peer, "_item_chao_criar", it.uid, it.id, it.quantidade, it.dano, it.extra, it.global_position, Vector3.ZERO, it.dono_peer)


## SERVIDOR: o convidado `peer` quer pegar `uid` e disse que cabem `cabe`. Confere o item, a distância e a espera, e então entrega.
func atender_pedido(peer: int, uid: int, cabe: int) -> void:
	if not _servidor():
		return
	var it: ItemNoChao = itens.get(uid)
	var j: Node3D = jogador_do_peer.call(peer) if jogador_do_peer.is_valid() else null
	if it == null or j == null or cabe <= 0 or not it.pousou:
		return
	if it.espera > 0.0 and it.dono_peer == peer:
		return
	if not _ao_alcance(it, j, 1.6):                      # folga: o convidado vê o item um pouco defasado
		return
	var leva := mini(cabe, it.quantidade)
	var extra := it.extra
	if leva >= it.quantidade:
		_remover(uid)
	else:
		_mudar_quantidade(it, it.quantidade - leva)
	_gf().rpc_id(peer, "_item_chao_entregar", it.id, leva, it.dano, extra)


## CONVIDADO: o servidor entregou o item pedido.
func receber_entrega(id: String, n: int, dano: int, extra: Dictionary) -> void:
	if receptor.is_valid():
		receptor.call(id, n, dano, extra)
	if avisar.is_valid():
		avisar.call("Pegou %d × %s" % [n, RegrasDeItens.nome(id)])
