class_name ItensDoRemaster
extends RefCounted
# ============================================================================
#  ARMAS, FERRAMENTAS E ESPADAS DO REMASTER (17/12/2026, pedido do dono: substituem as existentes; sem equivalente, entram como novas).
#  Fonte ÚNICA de "qual modelo e qual ícone cada item usa". Os arquivos saem de `tools/mine_piece/montar_remaster_itens.py`
#  (`assets/models/remaster/<nome>.glb`, `assets/ui/remaster/<nome>.png`). Sem os arquivos, cada uso volta ao modelo/ícone anterior.
# ============================================================================
const MODELOS := "res://assets/models/remaster/%s.glb"
const ICONES := "res://assets/ui/remaster/%s.png"

## Espadas nomeadas (lote "espadas do Zoro"): item NOVO, mesmos golpes da espada da história — muda o modelo. O mestre ferreiro vende.
const ESPADAS := {
	"wado_ichimonji": {"nome": "Wado Ichimonji", "preco": 2000, "detalhe": "a espada branca do Zoro"},
	"sandai_kitetsu": {"nome": "Sandai Kitetsu", "preco": 200, "detalhe": "a lâmina amaldiçoada de bainha vermelha"},
	"enma": {"nome": "Enma", "preco": 3000, "detalhe": "a espada roxa que pertenceu a Oden"},
	# Espadas dos bandos (18/12/2026): mesmos golpes, muda o modelo e o preço.
	# TODO(dono): nomes e preços são meus (o Codex entregou só "Espada 02" a "06"). Ajuste estas cinco linhas como quiser.
	"facao_de_bordo": {"nome": "Facão de bordo", "preco": 150, "detalhe": "curto e gasto, de marujo"},
	"sabre_marfim": {"nome": "Sabre de marfim", "preco": 400, "detalhe": "curvo, de cabo branco com guarda-mão"},
	"espada_de_oficial": {"nome": "Espada de oficial", "preco": 700, "detalhe": "reta, de cabo listrado e guarda dourada"},
	"cimitarra_carmesim": {"nome": "Cimitarra carmesim", "preco": 900, "detalhe": "lâmina larga de cabo vermelho"},
	"lamina_da_caveira": {"nome": "Lâmina da caveira", "preco": 1800, "detalhe": "aço escuro com caveira dourada"},
	# Espada da esgrima básica: não é vendida; entra no inventário em build de desenvolvimento (`ESPADA_DE_TESTE`).
	"espada_de_esgrima": {"nome": "Espada de esgrima", "preco": 0, "detalhe": "a espada dos golpes novos", "teste": true},
}
## PREÇOS DE TESTE (18/12/2026, pedido do dono): espadas, mosquete e navios do remaster por 1 moeda. 0 = preços normais.
## GATILHO: voltar a 0 antes de entregar o jogo a outras pessoas.
static var preco_de_teste := 1          # variável só para os testes das lojas conferirem os preços normais


static func preco(normal: int) -> int:
	return preco_de_teste if preco_de_teste > 0 else normal


const ESPADA_PADRAO := "espada_de_ferro"
const ESPADA_DE_TESTE := "espada_de_esgrima"

## Item do inventário (id cru) → modelo que aparece na mão quando ele está selecionado na barra.
const NA_MAO := {
	"minecraft:iron_pickaxe": "picareta_de_ferro", "minecraft:iron_axe": "machado_de_ferro", "minecraft:iron_shovel": "pa_de_ferro",
	"minecraft:iron_sword": "espada_de_ferro", "arsenal:mosquete": "mosquete",
}
## Item do inventário → ícone novo (além dos de `NA_MAO`).
const SO_ICONE := {"arsenal:bala": "bala_de_canhao"}


static func cena(nome: String) -> PackedScene:
	var caminho := MODELOS % nome
	return load(caminho) as PackedScene if ResourceLoader.exists(caminho) else null


static func textura(nome: String) -> Texture2D:
	var caminho := ICONES % nome
	return load(caminho) as Texture2D if ResourceLoader.exists(caminho) else null


## Ícone de um item do inventário; null = não é do remaster (ou arquivo ausente).
static func icone(id: String) -> Texture2D:
	var nome: String = NA_MAO.get(id, SO_ICONE.get(id, ""))
	return textura(nome) if nome != "" else null


## Nome do modelo da espada da história para a escolha gravada no progresso ("" = a de ferro).
static func da_espada(escolha: String) -> String:
	return escolha if ESPADAS.has(escolha) else ESPADA_PADRAO
