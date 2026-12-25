extends "res://src/historia/npcs/loja_de_frutas.gd"
## LOJA DO DIO (23/12/2026, pedido do dono: "o dio irá vender flechas de stand"). Mesma compra, preço e aviso da vendedora de frutas, só com as flechas.


func fala() -> String:
	return "Você se aproxima de mim? Então leve a flecha... se tiver coragem de cravá-la no peito."


func linhas(prog: ProgressaoDoPersonagem, bib: BibliotecaDeModelos) -> Array[Dictionary]:
	var saida: Array[Dictionary] = []
	for item in super.linhas(prog, bib):
		if ItensDeFruta.e_flecha(ItensDeFruta.tag_akuma(str(item.get("id", "")))):
			saida.append(item)
	return saida
