class_name VilaDestruida
extends Node
## A VILA QUE NÃO SOBREVIVE (17/12/2026, pedido do dono). Sair da Ilha Inicial e chegar a outra ilha sem ter vencido o Buggy (ou perder para a
## Alvida) destrói a vila PARA SEMPRE neste save: somem os NPCs, casas, plantações, cais e barcos ancorados; ficam a natureza, o relevo e os
## inimigos. No lugar do cais sobra um bote. Sem aviso (escolha do dono). Estado em `prog.sistemas["vila"]`.
const Ilhas := preload("res://src/historia/ilhas/ilhas.gd")
const CHAVE := "vila"
const CAIS_DESTRUIDO := "cais_destruido"      # origem da frota: o ponto do antigo cais
const BOTE := "boat"
## Onde se renasce com a vila destruída e onde o bote fica (18/12/2026, pedido do dono: nascer onde era a vila, com o bote perto). O centro
## da vila está a 110 m da água; por isso é o bairro do porto, com o bote ~30 m à frente (chão medido ali: 0,9 m).
const RENASCER := Vector3(232.0, 2.0, 20.0)
const CAIS_DO_BOTE := Vector3(262.0, 0.0, 20.0)
const NATUREZA: Array[String] = ["floresta_", "palm", "pine_", "tree", "rock", "pedra", "pinheiro", "cerejeira", "arvore"]

var progressao: ProgressaoDoPersonagem
var streaming: StreamingDeIlhas


static func esta(prog: ProgressaoDoPersonagem) -> bool:
	return prog != null and bool((prog.sistemas.get(CHAVE, {}) as Dictionary).get("destruida", false))


static func sobrevive(p: Dictionary) -> bool:
	if str(p.get("tipo", "")) != "modelo":
		return true
	var modelo := str(p.get("modelo", ""))
	return NATUREZA.any(func(prefixo: String): return modelo.begins_with(prefixo))


## Chegou a uma ilha (o `DetectorDeIlha`). Destrói se veio da Inicial sem vencer o Buggy.
func ao_chegar(id: String) -> void:
	if id.is_empty() or progressao == null:
		return
	var d: Dictionary = progressao.sistemas.get(CHAVE, {})
	var anterior := str(d.get("ultima", ""))
	if id == anterior:
		return
	d["ultima"] = id
	progressao.sistemas[CHAVE] = d
	if anterior == Ilhas.INICIAL and not RegrasDoDesafioBuggy.venceu_o_buggy(progressao):
		destruir()
	else:
		progressao.mudou.emit()


func destruir() -> void:
	if esta(progressao):
		return
	var d: Dictionary = progressao.sistemas.get(CHAVE, {})
	d["destruida"] = true
	progressao.sistemas[CHAVE] = d
	dar_o_bote(progressao)
	progressao.mudou.emit()
	aplicar()


## Sobra um bote no antigo cais: sem ele o jogador ficaria preso numa ilha sem vendedor.
static func dar_o_bote(prog: ProgressaoDoPersonagem) -> void:
	if not prog.barcos.has(BOTE):
		prog.barcos[BOTE] = true
	prog.gravar_dados("frota", {"ativo": BOTE, "origem": CAIS_DESTRUIDO})


## Tira a vila da partição e, se a ilha está montada, desmonta: ela volta já destruída quando o jogador chegar perto.
func aplicar() -> void:
	if streaming == null or not esta(progressao):
		return
	tirar_da_particao(streaming)
	var espelho := get_parent().get_node_or_null("EspelhoDeEntidades") if get_parent() != null else null
	if espelho != null and multiplayer.has_multiplayer_peer() and multiplayer.is_server():
		espelho._difundir(&"vila_destruida", [])


## Só o mapa, sem save nem bote: também serve ao convidado do co-op.
static func tirar_da_particao(streaming: StreamingDeIlhas) -> void:
	streaming.particao[Ilhas.INICIAL] = (streaming.particao.get(Ilhas.INICIAL, []) as Array).filter(sobrevive)
	if streaming.esta_carregada(Ilhas.INICIAL):
		streaming.descarregar(Ilhas.INICIAL)
