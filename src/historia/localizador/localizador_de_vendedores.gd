class_name LocalizadorDeVendedores
extends Node
# ============================================================================
#  LOCALIZADOR (04/12/2026, pedido do dono: "um item no inventário chamado localizador representado por uma bússola que aponta como
#  nas missões, porém este aponta para cada npc que vende algo").
#
#  O item `localizador` nasce na MOCHILA (`ItensDoJogo.NA_MOCHILA`); arrastado para a barra e ATIVO, mostra a MESMA bússola das missões
#  (`bussola_hud.gd`, modo ponto) logo acima da barra de itens, apontando para um vendedor:
#    • ao ativar, o vendedor MAIS PERTO;
#    • BOTÃO DIREITO passa para o próximo, do mais perto ao mais longe, e volta ao primeiro (a HUD repassa o clique: `proximo`);
#    • o rótulo diz quem é, a distância e a posição na fila ("Armeiro (2/9)").
#  "Vende algo" = NPC da ilha com loja cujo `LojaDeNpc.vende()` é true (a corrida e o treino só inscrevem).
#  A fila é a da ILHA ONDE O JOGADOR ESTÁ (o mapa montado tem 44 vendedores em 14 ilhas: percorrer todos no botão direito seria uma
#  maratona — medido em `test_localizador_e_cartas`). No mar ou numa ilha sem vendedor, valem todos, do mais perto ao mais longe.
#  GATILHO: se o dono quiser achar vendedor de OUTRA ilha, um segundo modo (segurar o botão direito = todas as ilhas).
# ============================================================================

const ITEM := "localizador"
const ACIMA_DA_BARRA := 92.0             # px entre o topo da barra de itens e o centro da bússola

var progressao: ProgressaoDoPersonagem
var npcs: NpcsDaIlha
var jogador_de: Callable
var hud: Node
var ilha_de: Callable = Callable()       # (Vector3) -> String: `ModoHistoria.Ilhas_ilha_em`

var bussola: Control
var _alvo: Node3D
var _ativo_antes := false


func _ready() -> void:
	name = "LocalizadorDeVendedores"
	if hud != null:
		bussola = preload("res://src/ui/bussola_hud.gd").new()
		bussola.set("progressao", progressao)
		bussola.set("jogador_de", jogador_de)
		bussola.set("ponto_de_missao", Callable(self, "ponto"))
		hud.add_child(bussola)
		bussola.name = "BussolaDoLocalizador"


func ativo() -> bool:
	return progressao != null and progressao.item_em_uso() == ITEM


## Os vendedores vivos, do mais perto ao mais longe do jogador.
func vendedores() -> Array[NpcDaIlha]:
	var saida: Array[NpcDaIlha] = []
	if npcs == null:
		return saida
	for n in npcs.npcs:
		if not is_instance_valid(n) or not n.is_inside_tree():
			continue
		var loja := n.loja()
		if loja != null and loja.vende():
			saida.append(n)
	var j := _jogador()
	if j != null and ilha_de.is_valid():
		var aqui := str(ilha_de.call(j.global_position))
		var da_ilha := saida.filter(func(n: NpcDaIlha) -> bool: return not aqui.is_empty() and str(ilha_de.call(n.global_position)) == aqui)
		if not da_ilha.is_empty():
			saida.assign(da_ilha)
	if j != null:
		var p := j.global_position
		saida.sort_custom(func(a: NpcDaIlha, b: NpcDaIlha) -> bool: return a.global_position.distance_squared_to(p) < b.global_position.distance_squared_to(p))
	return saida


func alvo() -> Node3D:
	return _alvo if is_instance_valid(_alvo) else null


## Botão direito com o localizador na mão: o próximo vendedor da fila (do mais perto ao mais longe), voltando ao primeiro. Devolve o novo alvo.
func proximo() -> Node3D:
	var fila := vendedores()
	if fila.is_empty():
		_alvo = null
		return null
	var i := fila.find(alvo())
	_alvo = fila[(i + 1) % fila.size()] if i >= 0 else fila[0]
	_rotular(fila)
	return _alvo


## O ponto da agulha (a bússola chama todo quadro): só com o item ativo.
func ponto() -> Variant:
	if not ativo():
		return null
	var a := alvo()
	return a.global_position if a != null else null


func _process(_delta: float) -> void:
	var agora := ativo()
	if agora and not _ativo_antes:
		_alvo = null                                  # ao ativar, recomeça pelo mais perto
	_ativo_antes = agora
	if bussola == null:
		return
	if not agora:
		bussola.visible = false
		return
	var fila := vendedores()
	if alvo() == null or not fila.has(alvo()):
		_alvo = fila[0] if not fila.is_empty() else null
	if alvo() == null:
		bussola.visible = false
		return
	_rotular(fila)
	var barra: Control = hud.get("_barra") if hud != null else null
	if barra != null and barra.is_visible_in_tree():
		var r := barra.get_global_rect()
		bussola.position = Vector2(r.get_center().x - bussola.size.x * 0.5, r.position.y - ACIMA_DA_BARRA - bussola.size.y * 0.5)


func _rotular(fila: Array[NpcDaIlha]) -> void:
	var a := alvo() as NpcDaIlha
	if bussola != null and a != null:
		bussola.set("nome_do_ponto", "%s (%d/%d)" % [a.nome(), fila.find(a) + 1, fila.size()])


func _jogador() -> Node3D:
	return jogador_de.call() if jogador_de.is_valid() else null
