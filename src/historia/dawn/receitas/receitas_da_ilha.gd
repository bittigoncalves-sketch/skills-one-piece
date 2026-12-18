class_name ReceitasDaIlha
extends RefCounted
## RECEITAS DA FOGUEIRA (04/12/2026, docs/DAWN_VEGETACAO_PLANO.md §5) — só regras, sem cena: o que se cozinha com o que se colheu.
## Ingredientes e pratos são itens das `Provisoes` (estoque do B). Quem mostra é a `LojaDaFogueira` (janela de loja).
const Provisoes := preload("res://src/historia/tripulantes/provisoes.gd")

## id do prato → ingredientes {item: quantidade}. A ordem é a da janela (do simples ao raro).
const RECEITAS := {
	"torta_de_amora": {"amora": 4, "pao": 1},
	"ensopado_de_cogumelos": {"cogumelo_marrom": 2, "agua_potavel": 1},
	"cha_de_ervas": {"camomila": 1, "erva_cura": 1, "agua_potavel": 1},
	"carne_com_ervas": {"carne_assada": 1, "erva_cura": 1},
	"tonico_da_mata": {"cogumelo_vermelho": 1, "erva_cura": 1, "mel": 1},
	"tonico_do_lume": {"cogumelo_lume": 1, "erva_cura": 1, "mel": 1},
}


## Quantas vezes dá para cozinhar este prato com o estoque de agora (0 = falta algo).
static func quantas(prog: ProgressaoDoPersonagem, prato: String) -> int:
	if not RECEITAS.has(prato):
		return 0
	var estoque: Dictionary = Provisoes.estado(prog).estoque
	var n := 999
	for item: String in RECEITAS[prato]:
		n = mini(n, int(estoque.get(item, 0)) / int(RECEITAS[prato][item]))
	return n


## O que falta para uma vez: {item: quantas faltam}. Vazio = dá para cozinhar.
static func falta(prog: ProgressaoDoPersonagem, prato: String) -> Dictionary:
	var r := {}
	var estoque: Dictionary = Provisoes.estado(prog).estoque
	for item: String in RECEITAS.get(prato, {}):
		var precisa := int(RECEITAS[prato][item]) - int(estoque.get(item, 0))
		if precisa > 0:
			r[item] = precisa
	return r


## Cozinha uma vez: tira os ingredientes e guarda o prato, tudo ou nada.
static func cozinhar(prog: ProgressaoDoPersonagem, prato: String) -> bool:
	if quantas(prog, prato) < 1:
		return false
	var estoque: Dictionary = Provisoes.estado(prog).estoque
	for item: String in RECEITAS[prato]:
		estoque[item] = int(estoque[item]) - int(RECEITAS[prato][item])
	Provisoes.guardar(prog, prato, 1)
	prog.mudou.emit()
	return true


## "4 Amora + 1 Pão".
static func texto_dos_ingredientes(prato: String) -> String:
	var partes: PackedStringArray = []
	for item: String in RECEITAS.get(prato, {}):
		partes.append("%d %s" % [int(RECEITAS[prato][item]), str(Provisoes.ITENS[item].nome)])
	return " + ".join(partes)
