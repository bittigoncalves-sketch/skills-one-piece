class_name Vestes
extends RefCounted
## Roupas como ARMADURA DE COURO (pedido do dono, 16/12/2026). O que o personagem veste na personalização (chapéu, roupa de cima, calça, sapatos) é, ao mesmo tempo,
## uma peça de armadura nos 4 slots da mochila: item `veste:<categoria>:<opção>`. Tirar a peça do slot (para a mochila, para o mouse ou descartando) TIRA a roupa do
## personagem; recolocá-la no slot veste de novo. A defesa é a do couro do Minecraft (capacete 1, peitoral 3, calça 2, bota 1 = 7 pontos no máximo).
##
## Decisão: a roupa da personalização continua uma escolha livre (guarda-roupa infinito, só no começo da campanha); o ITEM só nasce do que está vestido. Peça que o
## jogador tira vira item de verdade (pode guardar, descartar ou recolocar), não some.
## GATILHO: se o dono quiser roupas obtidas no jogo (loja/baú), a loja passa a vender `veste:*` — o resto (slot, defesa, visual) já cobre.

const PREFIXO := "veste:"
## categoria da aparência → índice da peça de armadura (0 cabeça, 1 peito, 2 pernas, 3 pés)
const PECAS := {"acc_cabeca": 0, "roupa": 1, "calca": 2, "sapatos": 3}
## Pontos de armadura de couro por peça (índice da peça).
const PONTOS := [1, 3, 2, 1]
const ICONES := ["leather_helmet", "leather_chestplate", "leather_leggings", "leather_boots"]


static func e_de(id: String) -> bool:
	return id.begins_with(PREFIXO)


static func id_do_item(categoria: String, opcao: String) -> String:
	return "%s%s:%s" % [PREFIXO, categoria, opcao]


static func categoria_de(id: String) -> String:
	return id.get_slice(":", 1) if e_de(id) else ""


static func opcao_de(id: String) -> String:
	return id.get_slice(":", 2) if e_de(id) else ""


## Peça de armadura (0–3) a que o item pertence; −1 se não é veste.
static func peca_de(id: String) -> int:
	return int(PECAS.get(categoria_de(id), -1))


static func nome(id: String) -> String:
	var tabela: Dictionary = preload("res://src/player/aparencia_historia.gd").OPCOES.get(categoria_de(id), {})
	return "%s (couro)" % str(tabela.get(opcao_de(id), opcao_de(id)))


static func icone(id: String) -> Texture2D:
	var p := peca_de(id)
	return RegrasDeItens.icone("minecraft:" + ICONES[p]) if p >= 0 else null


## Item que representa o que a aparência veste nessa categoria ("" = nada vestido).
static func item_da_aparencia(aparencia: Dictionary, categoria: String) -> String:
	var opcao := str(aparencia.get(categoria, "original"))
	return "" if opcao == "original" or opcao == "nenhuma" else id_do_item(categoria, opcao)


## Armadura de metal (os pontos do Minecraft), por material: cabeça, peito, pernas, pés.
const PONTOS_DO_MATERIAL := {"golden": [2, 5, 3, 1], "chainmail": [2, 5, 4, 1], "iron": [2, 6, 5, 2], "diamond": [3, 8, 6, 3], "netherite": [3, 8, 6, 3]}


## Defesa de um item num slot de armadura (0 se não for peça reconhecida).
static func pontos_do_item(id: String) -> int:
	var peca := RegrasDeItens.peca_de_armadura(id)
	if peca < 0:
		return 0
	var material := id.get_slice(":", id.get_slice_count(":") - 1).get_slice("_", 0)
	return int((PONTOS_DO_MATERIAL.get(material, PONTOS) as Array)[peca])


## Pontos de armadura de couro do que está vestido.
static func pontos_da_aparencia(aparencia: Dictionary) -> int:
	var total := 0
	for categoria: String in PECAS:
		if not str(aparencia.get(categoria, "original")) in ["original", "nenhuma"]:
			total += int(PONTOS[PECAS[categoria]])
	return total
