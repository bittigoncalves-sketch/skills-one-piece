class_name CliqueDaLuta
extends ControladorFrutaMinePiece
## CLIQUE DO CORPO A CORPO NAS FRUTAS SEM CLIQUE PRÓPRIO (23/12/2026, pedido do dono): o mesmo soco da Luta (botão esquerdo; segurar repete),
## com a fruta equipada. É um 2º controlador, só com a técnica 1 da Luta, ao lado do controlador da fruta: as teclas e as recargas dela não mudam.
## Fruta que ganhar `M1` em `AkumaRegras` deixa de receber este nó sozinha (`cabe`).
const NOME := "CliqueDaLuta"


static func do_jogador(jogador: Node) -> CliqueDaLuta:
	return jogador.get_node_or_null(NOME) as CliqueDaLuta if jogador != null else null


## Fruta equipada (não a Luta nem mãos vazias) que não tem golpe no clique.
static func cabe(id: String) -> bool:
	return not id.is_empty() and id != CatalogoFrutasMinePiece.LUTA and AkumaRegras.golpe(id, "M1").is_empty()


## Põe ou tira o nó conforme a fruta. Chamado em todos os peers por `ModoHistoria.equipar_fruta`, para os avisos de rede acharem o par.
static func ajustar(jogador: Node, id: String) -> void:
	var no := do_jogador(jogador)
	if cabe(id) and no == null:
		no = CliqueDaLuta.new()
		no.name = NOME
		no.fruta_id = CatalogoFrutasMinePiece.LUTA
		jogador.add_child(no)
	elif not cabe(id) and no != null:
		jogador.remove_child(no)
		no.queue_free()


func fruta_ativa() -> bool:
	return is_instance_valid(ator) and cabe(ator.current_fruit_id) and ator.capacidades.can_attack and ator.capacidades.can_use_fruit


func mapa_de_teclas() -> Dictionary:
	return {"CLIQUE": 1}


func _physics_process(delta: float) -> void:
	var fruta := ControladorFrutaMinePiece.de(ator) if ativo else null
	if fruta != null and fruta.ativo:
		cancelar()
	super(delta)


## A técnica da fruta tem a vez: o soco não começa por cima dela.
func comecar() -> bool:
	var fruta := ControladorFrutaMinePiece.de(ator)
	if (fruta != null and fruta.ativo) or ator.has_meta(META) or ator._pilotado_por_fruta():
		return false
	return super()
